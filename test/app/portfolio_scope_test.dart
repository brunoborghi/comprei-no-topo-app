import 'dart:async';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Bloc extends Mock implements PortfolioBloc {}

void main() {
  testWidgets('an import supersedes a read only for its originating session', (
    tester,
  ) async {
    final bloc = _Bloc();
    const current = PortfolioState(
      ownerId: 'B',
      isAuthenticated: true,
      readInProgress: true,
    );
    when(() => bloc.state).thenReturn(current);
    late PortfolioRefresh refresh;
    late PortfolioProducts products;
    late PortfolioEntries entries;
    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: bloc,
        child: Builder(
          builder: (context) {
            refresh = context.read<PortfolioRefresh>();
            products = context.read<PortfolioProducts>();
            entries = context.read<PortfolioEntries>();
            return const SizedBox();
          },
        ),
      ),
    );
    final previous = current.copyWith(ownerId: 'A');
    refresh.reloadAfterImport(previous);
    refresh.retry(current);
    refresh.reloadAfterImport(current);
    verifyNever(
      () => bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'A',
          isAuthenticated: true,
        ),
      ),
    );
    verify(
      () => bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'B',
          isAuthenticated: true,
        ),
      ),
    ).called(1);
    products.updateValuation(previous, ticker: 'TEST3', manualBalanceBrl: 1.0);
    products.updateValuation(current, ticker: 'TEST3', manualBalanceBrl: 1.0);
    verify(
      () => bloc.add(
        const PortfolioAssetValuationUpdated(
          ticker: 'TEST3',
          manualBalanceBrl: 1.0,
        ),
      ),
    ).called(1);
    entries.discardDraft('A');
    verifyNever(() => bloc.discardDraft('A'));
  });

  testWidgets(
    'only the current session can reconcile, confirm a preview or read its backup',
    (tester) async {
      final bloc = _Bloc();
      const current = PortfolioState(
        ownerId: 'B',
        isAuthenticated: true,
        lastResetBackupJson: 'backup B',
        snapshot: PortfolioSnapshot(revision: 3, resetPreview: 'preview'),
      );
      when(() => bloc.state).thenReturn(current);
      late PortfolioMaintenance maintenance;
      late PortfolioRecovery recovery;
      await tester.pumpWidget(
        AppPortfolioScope.value(
          value: bloc,
          child: Builder(
            builder: (context) {
              maintenance = context.read<PortfolioMaintenance>();
              recovery = context.read<PortfolioRecovery>();
              return const SizedBox();
            },
          ),
        ),
      );
      final previous = current.copyWith(ownerId: 'A');
      maintenance.reconcile(previous);
      verifyNever(() => bloc.add(const PortfolioReconcileRequested()));
      expect(recovery.backupFor(previous), isNull);
      expect(recovery.backupFor(current), 'backup B');
      recovery.reset(previous, confirmPhrase: 'ZERAR', preview: 'preview');
      recovery.reset(
        current.copyWith(snapshot: const PortfolioSnapshot(revision: 2)),
        confirmPhrase: 'ZERAR',
        preview: 'preview',
      );
      recovery.reset(current, confirmPhrase: 'ZERAR', preview: 'old');
      verifyNever(
        () => bloc.add(
          const PortfolioResetRequested(confirmPhrase: 'ZERAR', preview: 'old'),
        ),
      );
      recovery.reset(current, confirmPhrase: 'ZERAR', preview: 'preview');
      verify(
        () => bloc.add(
          const PortfolioResetRequested(
            confirmPhrase: 'ZERAR',
            preview: 'preview',
          ),
        ),
      ).called(1);
      maintenance.reconcile(current);
      verify(() => bloc.add(const PortfolioReconcileRequested())).called(1);
    },
  );

  testWidgets(
    'the feed tracks the original BLoC, rejects stale retries and releases its subscription',
    (tester) async {
      final bloc = _Bloc();
      final changes = StreamController<PortfolioState>.broadcast();
      addTearDown(changes.close);
      const a = PortfolioState(ownerId: 'A', isAuthenticated: true);
      const b = PortfolioState(ownerId: 'B', isAuthenticated: true);
      var current = a;
      when(() => bloc.state).thenAnswer((_) => current);
      final stream = changes.stream;
      when(() => bloc.stream).thenAnswer((_) => stream);
      when(() => bloc.isClosed).thenReturn(false);
      late PortfolioRefresh actions;
      late PortfolioFeed feed;
      var builds = 0;
      await tester.pumpWidget(
        AppPortfolioScope.value(
          value: bloc,
          child: Builder(
            builder: (context) {
              builds++;
              actions = context.read<PortfolioRefresh>();
              feed = context.read<PortfolioFeed>();
              final owner = context.select<PortfolioFeed, String>(
                (source) => source.state.ownerId,
              );
              return Text(owner, textDirection: TextDirection.ltr);
            },
          ),
        ),
      );
      expect(feed.state, same(a));
      expect(feed.stream, same(stream));
      expect(changes.hasListener, isTrue);
      expect(find.text('A'), findsOneWidget);
      current = a.copyWith(readInProgress: true);
      changes.add(current);
      await tester.pump();
      actions.retry(a);
      current = b;
      changes.add(current);
      await tester.pump();
      expect(find.text('B'), findsOneWidget);
      expect(builds, 2);
      actions.retry(a);
      actions.retry(b.copyWith(isAuthenticated: false));
      verifyNever(
        () => bloc.add(
          const PortfolioSubscriptionRequested(
            ownerId: 'A',
            isAuthenticated: true,
          ),
        ),
      );
      actions.retry(b);
      verify(
        () => bloc.add(
          const PortfolioSubscriptionRequested(
            ownerId: 'B',
            isAuthenticated: true,
          ),
        ),
      ).called(1);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(changes.hasListener, isFalse);
      verifyNever(bloc.close);
    },
  );
}

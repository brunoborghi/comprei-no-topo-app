import 'package:flutter/services.dart' show LogicalKeyboardKey;

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/live_quote_model.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _Search extends MockBloc<MarketSearchEvent, MarketSearchState>
    implements MarketSearchBloc {}

class _Import extends MockBloc<SmartImportEvent, SmartImportState>
    implements SmartImportBloc {}

void main() {
  const initial = PortfolioState(
    ownerId: 'fixture',
    isAuthenticated: true,
    status: PortfolioLoadStatus.ready,
  );
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(
      const PortfolioSubscriptionRequested(
        ownerId: 'fixture',
        isAuthenticated: true,
      ),
    );
    registerFallbackValue(const SmartImportReset());
  });

  _Portfolio portfolio() {
    final bloc = _Portfolio();
    when(() => bloc.state).thenReturn(initial);
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.newAttemptId()).thenReturn('attempt-test');
    return bloc;
  }

  void size(WidgetTester tester, double width, double height) {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> host(
    WidgetTester tester,
    _Portfolio bloc,
    Widget body, {
    bool dark = false,
    double scale = 1,
  }) async {
    await tester.pumpWidget(
      BlocProvider<PortfolioBloc>.value(
        value: bloc,
        child: MaterialApp(
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(body: body),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(CntFieldWell))
        .first,
    matching: find.byType(TextField),
  );

  test('V10 profile DTO does not collapse known zero, missing price or negative P/L', () {
    final missing = DynamicAssetProfileModel.fromJson({
      'fundamentals': {'pl': -2.0, 'pvp': 0.0},
    }).entity;
    final zero = DynamicAssetProfileModel.fromJson({
      'price': 0,
      'fundamentals': {'pl': -2.0, 'pvp': 0.0},
    }).entity;
    expect(missing.priceAvailable, isFalse);
    expect(zero.priceAvailable, isTrue);
    expect(zero.price, 0);
    expect(zero.fundamentals.pl, -2);
    expect(zero.fundamentals.pvp, 0);
    expect(zero.fundamentals.roePct, isNull);
  });

  for (final dark in [false, true]) {
    for (final width in [
      320.0,
      360.0,
      390.0,
      679.0,
      680.0,
      1039.0,
      1040.0,
      1200.0,
      1440.0,
    ]) {
      testWidgets(
        'V04 sale opens with blank quantity and cancels $width dark=$dark',
        (tester) async {
          size(tester, width, 640);
          final bloc = portfolio();
          final search = _Search();
          when(() => search.state).thenReturn(const MarketSearchState());
          when(() => search.stream).thenAnswer((_) => const Stream.empty());
          when(() => search.close()).thenAnswer((_) async {});
          getIt.registerFactory<MarketSearchBloc>(() => search);
          addTearDown(() => getIt.unregister<MarketSearchBloc>());
          await host(
            tester,
            bloc,
            Builder(
              builder: (context) => TextButton(
                onPressed: () => QuickComposerSheet.show(
                  context,
                  initialTxType: TransactionType.venda,
                ),
                child: const Text('Abrir venda'),
              ),
            ),
            dark: dark,
            scale: width == 320 ? 2 : 1,
          );
          await tester.tap(find.text('Abrir venda'));
          await tester.pumpAndSettle();
          expect(find.text('Registrar venda'), findsOneWidget);
          expect(
            tester.widget<TextField>(field('Quantidade')).controller!.text,
            isEmpty,
          );
          expect(tester.takeException(), isNull);
          if (width == 320 || width == 390) {
            tester.view.viewInsets = const FakeViewPadding(bottom: 280);
            addTearDown(tester.view.resetViewInsets);
            await tester.pumpAndSettle();
            await tester.ensureVisible(find.text('Confirmar venda real'));
            expect(tester.takeException(), isNull);
          }
          await tester.ensureVisible(find.text('Cancelar'));
          await tester.tap(find.text('Cancelar'));
          await tester.pumpAndSettle();
          verifyNever(() => bloc.add(any()));
          expect(find.text('Abrir venda'), findsOneWidget);
          await tester.tap(find.text('Abrir venda'));
          await tester.pumpAndSettle();
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(find.text('Registrar venda'), findsNothing);
          verifyNever(() => bloc.add(any()));
        },
      );
    }
    for (final viewport in [
      const Size(360, 640),
      const Size(432, 532),
      const Size(390, 844),
      const Size(1200, 900),
    ]) {
      testWidgets(
        'V15 import initialization recovery, tabs and resize $viewport dark=$dark',
        (tester) async {
          size(tester, viewport.width, viewport.height);
          final bloc = portfolio();
          final import = _Import();
          when(() => import.state).thenReturn(const SmartImportIdle());
          when(() => import.stream).thenAnswer((_) => const Stream.empty());
          when(() => import.close()).thenAnswer((_) async {});
          var tries = 0;
          getIt.registerFactory<SmartImportBloc>(() {
            if (++tries == 1) throw StateError('synthetic startup failure');
            return import;
          });
          addTearDown(() => getIt.unregister<SmartImportBloc>());
          await host(
            tester,
            bloc,
            Builder(
              builder: (context) => TextButton(
                onPressed: () => SmartImportExportSheet.show(context),
                child: const Text('Abrir arquivos'),
              ),
            ),
            dark: dark,
            scale: viewport.width == 360 ? 2 : 1,
          );
          await tester.tap(find.text('Abrir arquivos'));
          await tester.pumpAndSettle();
          expect(
            find.textContaining('Importação indisponível'),
            findsOneWidget,
          );
          await tester.tap(find.text('Exportar').first);
          await tester.pumpAndSettle();
          expect(
            find.text('Escolha o formato de exportação local'),
            findsOneWidget,
          );
          await tester.tap(find.text('Importar').first);
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Tentar novamente'));
          await tester.tap(find.text('Tentar novamente'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Selecionar arquivo'));
          expect(find.text('Selecionar arquivo'), findsOneWidget);
          tester.view.physicalSize = Size(
            viewport.width == 1200 ? 432 : 1200,
            532,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text('Selecionar arquivo'), findsOneWidget);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(find.text('Arquivos da carteira'), findsNothing);
          verifyNever(() => import.add(any()));
          verifyNever(() => bloc.add(any()));
        },
      );
    }
  }

  testWidgets(
    'form waits for matching response, preserves rejection, sends once per tap pair',
    (tester) async {
      size(tester, 1200, 900);
      final bloc = portfolio();
      final search = _Search();
      final states = StreamController<PortfolioState>();
      whenListen(bloc, states.stream, initialState: initial);
      when(() => search.state).thenReturn(const MarketSearchState());
      when(() => search.stream).thenAnswer((_) => const Stream.empty());
      when(() => search.close()).thenAnswer((_) async {});
      getIt.registerFactory<MarketSearchBloc>(() => search);
      addTearDown(() => getIt.unregister<MarketSearchBloc>());
      addTearDown(states.close);
      await host(
        tester,
        bloc,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => QuickComposerSheet.show(
              context,
              initialTxType: TransactionType.venda,
              initialTicker: 'TESTE3',
            ),
            child: const Text('Abrir venda'),
          ),
        ),
      );
      await tester.tap(find.text('Abrir venda'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Quantidade'), '2');
      // The input has a separate editorial label rather than native decoration.
      final unit = find.byType(TextField).at(2);
      await tester.enterText(unit, '10');
      final button = find.text('Confirmar venda real');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      verify(() => bloc.add(any(that: isA<PortfolioTransactionRecorded>())))
          .called(1);
      expect(find.text('Registrando…'), findsOneWidget);
      states.add(
        initial.copyWith(
          transactionStatus: PortfolioTransactionStatus.rejected,
          transactionAttemptId: 'attempt-test',
          transactionError: 'Falha de teste',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Falha de teste'), findsOneWidget);
      expect(
        tester.widget<TextField>(field('Quantidade')).controller!.text,
        '2',
      );
      expect(find.text('Confirmar venda real'), findsOneWidget);
      when(() => bloc.newAttemptId()).thenReturn('second-attempt');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      states.add(
        initial.copyWith(
          transactionStatus: PortfolioTransactionStatus.confirmed,
          transactionAttemptId: 'unrelated-attempt',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Registrar venda'), findsOneWidget);
      states.add(
        initial.copyWith(
          transactionStatus: PortfolioTransactionStatus.confirmed,
          transactionAttemptId: 'second-attempt',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Registrar venda'), findsNothing);
      expect(find.text('Abrir venda'), findsOneWidget);
    },
  );
}

import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/journey.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_bloc.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/pages/journey_page.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_share_card.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_skeleton.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/cnt_app.dart';
import '../../../support/journey_fixture.dart';
import '../../../support/journey_income_fixture.dart';

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _Files extends Mock implements TransferFiles {}

void main() {
  late _Portfolio portfolio;
  late StreamController<PortfolioState> changes;

  setUpAll(() {
    registerFallbackValue(TransferDocument('', '', Uint8List(0)));
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });
  setUp(() {
    portfolio = _Portfolio();
    changes = StreamController.broadcast();
  });
  tearDown(() => changes.close());

  Future<void> show(
    WidgetTester tester,
    PortfolioState state, {
    Size size = const Size(1440, 2400),
    double scale = 1,
    bool dark = true,
    bool masked = false,
    bool still = true,
    JourneyShare? share,
    List<IncomeStep> ownSteps = const [],
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    whenListen(portfolio, changes.stream, initialState: state);
    final privacy = await testPrivacy();
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: portfolio,
        child: BlocProvider.value(
          value: privacy,
          child: MaterialApp(
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            builder: (_, app) => MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: TextScaler.linear(scale),
                disableAnimations: still,
              ),
              child: app!,
            ),
            home: Scaffold(
              body: JourneyPage(
                share: share ?? (_, _) async => true,
                onTabChanged: (_) {},
                onOpenAsset: (_) {},
                create: () => JourneyBloc(const BuildJourney()),
                ownSteps: ownSteps,
                now: () => journeyNow,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> emit(WidgetTester tester, PortfolioState state) async {
    changes.add(state);
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  String written(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText, skipOffstage: false))
      .map((text) => text.text.toPlainText())
      .join('\n');

  String spoken(WidgetTester tester) {
    final found = <String>[];
    bool visit(SemanticsNode node) {
      found.addAll([node.label, node.value, node.tooltip, node.hint]);
      node.visitChildren(visit);
      return true;
    }

    visit(tester.getSemantics(find.byType(Scaffold).first));
    return found.join('\n');
  }

  final loaded = journeyPortfolio(journeySnapshot());
  const waiting = PortfolioState(
    ownerId: 'uid',
    isAuthenticated: true,
    status: PortfolioLoadStatus.loading,
    readInProgress: true,
  );

  testWidgets('abre com a carteira em memória, sem pedir nada a ela', (
    tester,
  ) async {
    await show(tester, loaded);
    expect(find.text('Marcos de 2026'), findsOneWidget);
    expect(find.byType(CntStoryStage), findsOneWidget);
    verifyNever(() => portfolio.add(any()));
  });

  for (final width in [390.0, 768.0, 1200.0, 1440.0]) {
    for (final (dark, scale) in [
      (true, 1.0),
      (false, 1.0),
      (true, 2.0),
      (false, 2.0),
    ]) {
      testWidgets('cabe em $width, escuro $dark, texto $scale', (tester) async {
        for (final state in [
          loaded,
          waiting,
          journeyPortfolio(const PortfolioSnapshot(revision: 1)),
          journeyPortfolio(journeySnapshot(revision: null)),
          const PortfolioState(
            ownerId: 'uid',
            isAuthenticated: true,
            status: PortfolioLoadStatus.failure,
          ),
        ]) {
          await tester.pumpWidget(const SizedBox());
          await show(
            tester,
            state,
            size: Size(width, 3200),
            dark: dark,
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          expect(find.text('Travessia'), findsOneWidget);
        }
      });
    }
  }

  testWidgets('os degraus lidos depois refazem os marcos', (tester) async {
    await show(tester, loaded);
    final before = tester.state(find.byType(CntStoryStage));
    expect(written(tester), isNot(contains('Proventos cobrem Aluguel')));
    // A média de 12 meses passa de 200 em 2026.
    await show(tester, loaded, ownSteps: [incomeStep('s1', 'Aluguel', 200)]);
    await tester.pump();
    expect(written(tester), contains('Proventos cobrem Aluguel'));
    expect(tester.state(find.byType(CntStoryStage)), same(before));
  });

  testWidgets('carregando, depois pronta', (tester) async {
    await show(tester, waiting);
    expect(find.byType(JourneySkeleton), findsOneWidget);
    await emit(tester, loaded);
    expect(find.byType(JourneySkeleton), findsNothing);
    expect(find.text('Marcos de 2026'), findsOneWidget);
  });

  testWidgets('carteira vazia', (tester) async {
    await show(tester, journeyPortfolio(const PortfolioSnapshot(revision: 1)));
    expect(find.byType(CntEmptyPortfolioState), findsOneWidget);
  });

  testWidgets('parcial avisa, não mostra marco e tenta de novo', (
    tester,
  ) async {
    await show(tester, journeyPortfolio(journeySnapshot(revision: null)));
    expect(find.text('Histórico parcial'), findsOneWidget);
    expect(find.byType(CntStoryStage), findsNothing);
    expect(find.textContaining('Marcos de'), findsNothing);
    await tester.tap(find.text('Tentar de novo'));
    verify(
      () => portfolio.add(any(that: isA<PortfolioSubscriptionRequested>())),
    ).called(1);
  });

  testWidgets('falha da carteira, com nova tentativa', (tester) async {
    await show(
      tester,
      const PortfolioState(
        ownerId: 'uid',
        isAuthenticated: true,
        status: PortfolioLoadStatus.failure,
      ),
    );
    expect(find.byType(CntLoadFailure), findsOneWidget);
    // Com uma leitura anterior, ela continua na tela.
    await emit(tester, loaded.copyWith(readFailed: true));
    expect(find.byType(CntLoadFailure), findsOneWidget);
    expect(find.text('Marcos de 2026'), findsOneWidget);
  });

  testWidgets('ano sem marcos mantém o palco e o índice', (tester) async {
    final base = journeySnapshot();
    await show(
      tester,
      journeyPortfolio(
        PortfolioSnapshot(
          revision: 1,
          transactions: [
            journeyTx('2026-02-10', type: TransactionType.aporte, ticker: null),
          ],
          consolidatedHistory: base.consolidatedHistory
              .where((point) => point.month.compareTo('2026-10') > 0)
              .toList(),
        ),
      ),
    );
    expect(find.byType(CntStoryStage), findsOneWidget);
    expect(find.text('Nenhum marco neste ano'), findsOneWidget);
  });

  testWidgets('outro titular recomeça no ano inicial', (tester) async {
    await show(tester, loaded);
    await tester.tap(find.text('2025').hitTestable().first);
    await tester.pump();
    await tester.pump();
    expect(find.text('Marcos de 2025'), findsOneWidget);
    await emit(tester, journeyPortfolio(journeySnapshot(), ownerId: 'outra'));
    expect(find.text('Marcos de 2026'), findsOneWidget);
  });

  testWidgets('a entrada roda uma vez por visita', (tester) async {
    await show(tester, loaded, still: false);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    await emit(tester, loaded.copyWith(readFailed: true));
    expect(find.byType(CntLoadFailure), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('com movimento reduzido, nada se anima', (tester) async {
    await show(tester, loaded);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('com valores ocultos, nenhum real na tela nem na leitura', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final money = RegExp(r'R\$\s*\d|\d+,\d{2}\b|\d reais');
    await show(tester, loaded);
    await tester.tap(find.byTooltip('Próximo'));
    await tester.pump();
    expect(written(tester), contains(money));
    await tester.pumpWidget(const SizedBox());
    await show(tester, loaded, masked: true);
    for (var i = 0; i < 7; i++) {
      expect(written(tester), isNot(contains(money)));
      expect(spoken(tester), isNot(contains(money)));
      await tester.tap(find.byTooltip('Próximo'));
      await tester.pump();
    }
    expect(written(tester), contains('MXRF11'));
    semantics.dispose();
  });

  group('compartilhar', () {
    Future<void> tapShare(WidgetTester tester) async {
      await tester.runAsync(() async {
        await tester.tap(find.text('Compartilhar'));
        for (var i = 0; i < 20; i++) {
          await tester.pump();
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await tester.pump();
    }

    testWidgets('entrega um PNG de 1080 × 1350 do ano escolhido', (
      tester,
    ) async {
      final sent = <(String, Uint8List)>[];
      await show(
        tester,
        loaded,
        share: (name, png) async {
          sent.add((name, png));
          return true;
        },
      );
      await tapShare(tester);
      final (name, png) = sent.single;
      expect(name, 'travessia-2026.png');
      expect(png.sublist(1, 4), 'PNG'.codeUnits);
      final header = ByteData.sublistView(png, 16, 24);
      expect((header.getUint32(0), header.getUint32(4)), (1080, 1350));
      expect(find.byType(JourneyShareCard), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a falha avisa e libera o botão', (tester) async {
      await show(tester, loaded, share: (_, _) async => false);
      await tapShare(tester);
      expect(
        find.textContaining('Não foi possível compartilhar'),
        findsOneWidget,
      );
      expect(find.text('Compartilhar').hitTestable(), findsOneWidget);
    });

    test('desistir não é erro; falhar é', () async {
      final files = _Files();
      final page = AppJourneyPage(files: () => files);
      for (final (result, sent) in <(Result<FileDelivery>, bool)>[
        (const Success(FileDelivery.delivered), true),
        (const Success(FileDelivery.dismissed), true),
        (const Success(FileDelivery.unconfirmed), true),
        (const Err(FileFailure(message: 'x')), false),
      ]) {
        when(() => files.share(any())).thenAnswer((_) async => result);
        expect(await page.share('a.png', Uint8List(1)), sent);
      }
      final document =
          verify(() => files.share(captureAny())).captured.first
              as TransferDocument;
      expect((document.name, document.mimeType), ('a.png', 'image/png'));
    });
  });
}

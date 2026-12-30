import 'package:comprei_no_topo_app/app/journey.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_journey_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_content.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_habits_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_income_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_header.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_index.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/cnt_app.dart';
import '../support/journey_app.dart';
import '../support/journey_fixture.dart';
import '../support/journey_income_fixture.dart';
import '../support/journey_tops_fixture.dart';

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio(super.initialState);
}

typedef _Opened = ({
  PortfolioAssetEntity asset,
  bool marketOnly,
  VoidCallback onChart,
});

/// A Travessia ligada como no app: os motores reais, com a rede e o Firestore
/// nas mãos do teste.
void main() {
  late HeldMarket market;
  late FakeJourneySettings settings;
  late GoRouter router;
  final opened = <_Opened>[];

  setUp(() async {
    await getIt.reset();
    addTearDown(getIt.reset);
    market = HeldMarket();
    settings = FakeJourneySettings([incomeStep('s1', 'Conta de luz', 100)]);
    SharedPreferences.setMockInitialValues({});
    registerJourney(
      market: market,
      settings: settings,
      preferences: SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      ),
    );
    opened.clear();
  });

  /// A carteira de sempre, com uma compra de WEGE3 no topo.
  PortfolioState wallet({List<PortfolioAssetEntity>? assets}) {
    final base = journeySnapshot();
    return journeyPortfolio(
      PortfolioSnapshot(
        revision: 7,
        transactions: [
          journeyTx('2023-03-15', ticker: null, type: TransactionType.aporte),
          topsBuy('2025-07-10'),
        ],
        assets: assets ?? [topsAsset('WEGE3')],
        consolidatedHistory: base.consolidatedHistory,
        returnReport: base.returnReport,
        dividendsSummary: base.dividendsSummary,
      ),
    );
  }

  Future<void> show(
    WidgetTester tester, {
    String at = '/travessia',
    PortfolioState? state,
    Size size = const Size(1440, 3200),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    final portfolio = _Portfolio(state ?? wallet());
    addTearDown(portfolio.close);
    router = GoRouter(
      initialLocation: at,
      routes: [
        GoRoute(
          path: '/travessia',
          builder: (_, state) => Scaffold(
            body: AppJourneyPage(
              tab: JourneyTab.parse(state.uri.queryParameters['tab']),
              now: () => journeyNow,
            ),
          ),
        ),
        GoRoute(path: '/mercado', builder: (_, _) => const Text('Mercado')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          BlocProvider<PrivacyCubit>.value(value: privacy),
          RepositoryProvider<PortfolioFeed>.value(
            value: PortfolioFeed(portfolio),
          ),
          Provider<AssetDestinations>.value(
            value: AssetDestinations(
              amend: ({required transactionId}) => const SizedBox(),
              compose: (
                _, {
                required initialTicker,
                required initialAssetClass,
              }) async {},
              details:
                  ({
                    required asset,
                    required marketOnly,
                    required embedInDrawer,
                    required showBackHeader,
                    required onAlert,
                    required onChart,
                  }) {
                    opened.add((
                      asset: asset,
                      marketOnly: marketOnly,
                      onChart: onChart,
                    ));
                    return Text('Raio-X de ${asset.ticker}');
                  },
            ),
          ),
        ],
        child: MaterialApp.router(
          theme: CntTheme.dark(),
          routerConfig: router,
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: app!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder button(JourneyTab tab) => find.widgetWithText(CntTabButton, tab.label);
  Future<void> open(WidgetTester tester, JourneyTab tab) async {
    await tester.tap(button(tab));
    await tester.pumpAndSettle();
  }

  testWidgets('abre na Linha, com os próximos passos e sem nota', (
    tester,
  ) async {
    await show(tester);
    expect(find.byType(CntJourneyChart), findsOneWidget);
    expect(find.text('Próximos passos'), findsOneWidget);
    expect(find.textContaining('Gerado por IA'), findsNothing);
    router.go(JourneyTab.habits.path);
    await tester.pumpAndSettle();
    expect(find.byType(JourneyHabitsTab), findsOneWidget);
  });

  testWidgets('os preços são pedidos uma vez, e nenhuma aba espera por eles', (
    tester,
  ) async {
    await show(tester, at: JourneyTab.retrospective.path);
    expect(find.byType(CntStoryStage), findsOneWidget);
    expect(find.text('Topos superados'), findsNothing);
    final page = tester.state(find.byType(JourneyContent));
    for (final tab in [
      JourneyTab.line,
      JourneyTab.tops,
      JourneyTab.income,
      JourneyTab.retrospective,
    ]) {
      await tester.tap(button(tab));
      // O esqueleto de Topos não para enquanto os preços não chegam.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(router.state.uri.toString(), tab.path);
    }
    expect(tester.state(find.byType(JourneyContent)), same(page));
    expect(market.symbols, ['WEGE3']);
    market.succeed(0, overcomeCloses);
    await tester.pumpAndSettle();
    // A Retrospectiva ganha as duas telas e o marco; o alto, a contagem.
    final index = find.byType(JourneyIndex);
    for (final label in ['Topos superados', 'Maior travessia']) {
      expect(
        find.descendant(of: index, matching: find.text(label)),
        findsOneWidget,
      );
    }
    expect(find.text('Topo superado em 14 meses'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(JourneyHeader),
        matching: find.text('Topos superados'),
      ),
      findsOneWidget,
    );
    await open(tester, JourneyTab.tops);
    expect(find.text('1 superado.'), findsOneWidget);
    expect(market.requests, hasLength(1));
    // Outra visita na mesma sessão.
    await tester.pumpWidget(const SizedBox());
    await show(tester, at: JourneyTab.tops.path);
    expect(find.text('1 superado.'), findsOneWidget);
    expect(market.requests, hasLength(1));
  });

  testWidgets('um degrau próprio vira marco, e a edição o refaz', (
    tester,
  ) async {
    await show(tester);
    expect(find.text('Proventos cobrem Conta de luz'), findsWidgets);
    settings.announce(
      JourneySettings(
        ownerId: 'uid',
        incomeSteps: [incomeStep('s2', 'Internet', 100)],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Proventos cobrem Conta de luz'), findsNothing);
    expect(find.text('Proventos cobrem Internet'), findsWidgets);
    // Um pedido dos degraus e um dos fechamentos: o repositório junta os dois.
    expect(settings.reads, 2);
    expect(market.requests, hasLength(1));
  });

  testWidgets('a aba Renda abre o editor de degraus', (tester) async {
    await show(tester, at: JourneyTab.income.path);
    expect(find.byType(JourneyIncomeTab), findsOneWidget);
    await tester.tap(find.text('Editar degraus'));
    await tester.pumpAndSettle();
    expect(find.text('Salvar'), findsOneWidget);
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets('a peça abre o Raio-X em $width, com ou sem posição', (
      tester,
    ) async {
      Future<void> tap(List<PortfolioAssetEntity> assets) async {
        await tester.pumpWidget(const SizedBox());
        await show(
          tester,
          at: JourneyTab.tops.path,
          state: wallet(assets: assets),
          size: Size(width, 3200),
        );
        if (!market.requests.last.answer.isCompleted) {
          market.succeed(market.requests.length - 1, overcomeCloses);
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byType(CntCrossingFrame));
        await tester.pumpAndSettle();
        expect(find.text('Raio-X de WEGE3'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      await tap([topsAsset('WEGE3')]);
      expect(opened.last.asset.quantity, 10);
      expect(opened.last.marketOnly, isFalse);
      opened.last.onChart();
      await tester.pumpAndSettle();
      expect(find.text('Raio-X de WEGE3'), findsNothing);
      expect(router.state.uri.toString(), '/mercado?symbol=WEGE3');

      await tap(const []);
      expect(opened.last.asset.quantity, 0);
      expect(opened.last.asset.assetClass, AssetClass.acoesBr);
      expect(opened.last.marketOnly, isTrue);
    });
  }
}

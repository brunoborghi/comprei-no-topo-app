import 'package:comprei_no_topo_app/app/insights/mirror.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/mirror_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/mirror_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/pages/compass_page.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/load_journey_candles.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_tops_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cnt_app.dart';
import '../support/journey_fixture.dart';
import '../support/journey_tops_fixture.dart';

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio(super.initialState);
  void set(PortfolioState state) => emit(state);
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  late HeldMarket market;
  late LoadJourneyCandles candles;
  late _Portfolio portfolio;
  late GoRouter router;
  setUp(() {
    market = HeldMarket();
    candles = LoadJourneyCandles(
      LoadMarketCandles(market),
      generation: () => 1,
    );
  });

  /// Doze compras: dez de WEGE3 (nove no dia da máxima), uma de PETR4 e uma de
  /// Renda Fixa, que não tem preço de mercado.
  PortfolioState wallet({
    String owner = 'uid',
    int? revision = 1,
  }) => journeyPortfolio(
    ownerId: owner,
    PortfolioSnapshot(
      revision: revision,
      transactions: [
        for (var i = 0; i < 9; i++) topsBuy('2025-07-10', id: 'top$i'),
        topsBuy('2025-07-10', id: 'low', price: 85),
        topsBuy('2025-07-10', ticker: 'PETR4'),
        topsBuy('2026-03-10', ticker: 'CDB', assetClass: AssetClass.rendaFixa),
        // Uma cancelada não conta.
        journeyTx('2026-03-10', ticker: 'WEGE3', status: 'Cancelado'),
      ],
      assets: [topsAsset('WEGE3'), topsAsset('PETR4')],
      returnReport: ReturnReport(
        revision: '1',
        through: '2026-12-28',
        legacy: false,
        // Com retorno diário, os pontos da carteira não trazem o retorno.
        management: ManagementReport(
          ManagementWindow(
            revision: '1',
            through: '2026-12-28',
            daily: true,
            fromOrigin: true,
            rdbSource: null,
            lastQuoteDate: null,
            lastCdiDate: null,
            lastPtaxDate: null,
            referencePaymentsThrough: null,
            months: [
              ManagementMonth(
                month: '2026-09',
                quality: 'verified',
                returnPct: 2,
              ),
              ManagementMonth(
                month: '2026-10',
                quality: 'verified',
                returnPct: -1,
              ),
              ManagementMonth(
                month: '2026-11',
                quality: 'verified',
                returnPct: 1,
              ),
            ],
          ),
          null,
          true,
        ),
        portfolio: ReturnSeries(
          scope: 'portfolio',
          points: [
            for (final (month, balance, flow) in const [
              ('2026-09', 1000.0, 0.0),
              ('2026-10', 1500.0, 500.0),
              ('2026-11', 2000.0, 500.0),
            ])
              ReturnPoint(
                input: ReturnInput(
                  month: month,
                  balance: balance,
                  capital: balance,
                  flow: flow,
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Future<void> open(
    WidgetTester tester, {
    InsightTab tab = InsightTab.espelho,
    PortfolioState? state,
  }) async {
    tester.view
      ..physicalSize = const Size(1440, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    portfolio = _Portfolio(state ?? wallet());
    addTearDown(portfolio.close);
    router = GoRouter(
      initialLocation: tab.path,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('outra página')),
        GoRoute(
          path: '/bussola',
          builder: (context, state) => MirrorHost(
            create: MirrorCubit.new,
            candles: () => candles,
            now: () => journeyNow,
            child: CompassPage(
              tab:
                  InsightTab.parse(state.uri.queryParameters['tab']) ??
                  InsightTab.achados,
              onTabChanged: (tab) => context.go(tab.path),
              sources: const InsightSources(mirror: mirrorSource),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PrivacyCubit>.value(value: privacy),
          RepositoryProvider<PortfolioFeed>.value(
            value: PortfolioFeed(portfolio),
          ),
        ],
        child: MaterialApp.router(
          theme: CntTheme.dark(),
          routerConfig: router,
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: Scaffold(body: app),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> answerAll(WidgetTester tester) async {
    for (final (i, symbol) in market.symbols.indexed) {
      market.succeed(i, symbol == 'WEGE3' ? overcomeCloses : const {});
    }
    await tester.pumpAndSettle();
  }

  testWidgets('as quatro leituras, com a amostra e o que ficou de fora', (
    tester,
  ) async {
    await open(tester);
    expect(market.symbols, unorderedEquals(['WEGE3', 'PETR4']));
    await answerAll(tester);
    // A compra a 85 foi avaliada e está fora do terço superior.
    expect(find.text('9 de 10 compras'), findsOneWidget);
    expect(find.text('90%'), findsOneWidget);
    expect(find.text('1 de 2 meses com aporte'), findsOneWidget);
    expect(find.text('12 de 12 compras'), findsOneWidget);
    expect(find.text('2 de 2 posições'), findsOneWidget);
    expect(find.text(MirrorCopy.skipped(2)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a segunda visita não faz requisição', (tester) async {
    await open(tester);
    await answerAll(tester);
    router.go(InsightTab.carta.path);
    await tester.pumpAndSettle();
    router.go(InsightTab.espelho.path);
    await tester.pumpAndSettle();
    expect(find.text('9 de 10 compras'), findsOneWidget);
    // Fora da página a cubit é encerrada, e a memória da sessão fica.
    router.go('/');
    await tester.pumpAndSettle();
    router.go(InsightTab.espelho.path);
    await tester.pumpAndSettle();
    expect(find.text('9 de 10 compras'), findsOneWidget);
    expect(market.requests, hasLength(2));
  });

  testWidgets('depois da Travessia, nenhuma requisição', (tester) async {
    final state = wallet();
    final journey = JourneyTopsCubit(const BuildJourney(), candles)
      ..setVisible(true)
      ..show((
        ownerId: 'uid',
        authenticated: true,
        revision: 1,
        input: journeyReading(state, now: journeyNow).input,
        assets: state.snapshot.assets,
      ));
    await tester.pump();
    await answerAll(tester);
    await journey.close();
    expect(market.requests, hasLength(2));
    await open(tester, state: state);
    await tester.pumpAndSettle();
    expect(find.text('9 de 10 compras'), findsOneWidget);
    expect(market.requests, hasLength(2));
  });

  testWidgets('só a aba aberta pede preços, e sair dela cancela', (
    tester,
  ) async {
    await open(tester, tab: InsightTab.achados);
    await tester.pumpAndSettle();
    expect(market.requests, isEmpty);
    router.go(InsightTab.espelho.path);
    await tester.pump();
    await tester.pump();
    expect(market.requests, hasLength(2));
    router.go(InsightTab.carta.path);
    await tester.pump();
    await tester.pump();
    expect(market.requests.every((r) => r.read.cancelled), isTrue);
  });

  testWidgets('sair da página cancela', (tester) async {
    await open(tester);
    router.go('/');
    await tester.pumpAndSettle();
    expect(market.requests, hasLength(2));
    expect(market.requests.every((r) => r.read.cancelled), isTrue);
  });

  testWidgets('a troca de titular cancela e ignora a resposta atrasada', (
    tester,
  ) async {
    await open(tester);
    portfolio.set(wallet(owner: 'outro'));
    await tester.pump();
    await tester.pump();
    final old = market.requests.take(2).toList();
    expect(old.every((r) => r.read.cancelled), isTrue);
    market
      ..succeed(0, overcomeCloses)
      ..succeed(1, overcomeCloses);
    await tester.pump();
    expect(find.textContaining('de 10 compras'), findsNothing);
    expect(market.requests, hasLength(4));
  });

  testWidgets('a falha de um ativo avisa, e tentar de novo pede só ele', (
    tester,
  ) async {
    await open(tester);
    final failed = market.symbols.indexOf('PETR4');
    market
      ..fail(failed)
      ..succeed(1 - failed, overcomeCloses);
    await tester.pumpAndSettle();
    expect(find.text('9 de 10 compras'), findsOneWidget);
    expect(
      find.text(
        'Não foi possível carregar os preços de 1 ativo. As compras dele não '
        'entraram em "Compras perto da máxima".',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Tentar de novo'));
    await tester.pump();
    await tester.pump();
    expect(market.symbols.skip(2), ['PETR4']);
    market.succeed(2, overcomeCloses);
    await tester.pumpAndSettle();
    expect(find.text('10 de 11 compras'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
  });

  testWidgets('sem a história inteira, nenhum número', (tester) async {
    await open(tester, state: wallet(revision: null));
    await tester.pumpAndSettle();
    expect(find.text('Tentar de novo'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(market.requests, isEmpty);
  });
}

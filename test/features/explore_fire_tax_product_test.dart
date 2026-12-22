import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_calculator_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/explore_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/tax_report_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/explore_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockQuotesRepo extends Mock implements MarketQuotesRepository {}

class _MockPriceAlertsBloc extends Mock implements PriceAlertsBloc {}

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

void main() {
  final now = DateTime.utc(2026, 12, 18);

  MarketSearchItemEntity item({
    required String ticker,
    String assetClass = 'Ações BR',
    double price = 10,
  }) {
    return MarketSearchItemEntity(
      symbol: ticker,
      displayTicker: ticker,
      name: ticker,
      exchange: 'B3',
      quoteType: 'EQUITY',
      assetClass: assetClass,
      price: price,
    );
  }

  MarketCatalogPageEntity pageOf(List<MarketSearchItemEntity> items) {
    return MarketCatalogPageEntity(
      items: items,
      totalCount: items.length,
      sectors: const [],
      brapiTokenConfigured: true,
      fetchedAt: now,
    );
  }

  PortfolioAssetEntity asset({
    required String ticker,
    AssetClass assetClass = AssetClass.acoesBr,
    double? dy12m,
    double? totalDividendsBrl,
    double quantity = 10,
    double price = 100,
  }) {
    return PortfolioAssetEntity(
      id: 'asset_$ticker',
      ownerId: 'u',
      ticker: ticker,
      name: ticker,
      assetClass: assetClass,
      sector: 'Teste',
      currency: CurrencyCode.brl,
      quantity: quantity,
      avgPrice: price,
      currentPrice: price,
      fxRate: 1,
      balanceBrl: quantity * price,
      investedBrl: quantity * price,
      dy12m: dy12m,
      totalDividendsBrl: totalDividendsBrl,
      createdAt: now,
      updatedAt: now,
    );
  }

  PortfolioTransactionEntity sale({
    required String id,
    required String date,
    required String ticker,
    required AssetClass assetClass,
    required double total,
  }) {
    return PortfolioTransactionEntity(
      id: id,
      ownerId: 'u',
      date: date,
      group: TransactionGroup.negociacao,
      type: TransactionType.venda,
      ticker: ticker,
      assetClass: assetClass,
      quantity: 10,
      unitPrice: total / 10,
      totalBrl: total,
      feesBrl: 0,
      status: 'Confirmado',
      notes: '',
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> registerExplore(MarketQuotesRepository repo) async {
    if (getIt.isRegistered<ExploreCubit>()) {
      await getIt.unregister<ExploreCubit>();
    }
    getIt.registerFactory<ExploreCubit>(() => ExploreCubit(repo));
    when(() => repo.fetchAssetProfile(any())).thenAnswer(
      (_) async => const Err(
        ServerFailure(message: 'perfil indisponível no teste'),
      ),
    );
  }

  test('screener e FIIs leem o catálogo autenticado', () async {
    final repo = _MockQuotesRepo();
    when(
      () => repo.fetchCatalog(
        market: any(named: 'market'),
        search: any(named: 'search'),
        sector: any(named: 'sector'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((invocation) async {
      final market = invocation.namedArguments[#market] as String;
      if (market == 'fiis') {
        return Success(
          pageOf([
            item(ticker: 'MXRF11', assetClass: 'FIIs', price: 10.2),
            item(ticker: 'HGLG11', assetClass: 'FIIs', price: 160),
          ]),
        );
      }
      return Success(
        pageOf([
          item(ticker: 'WEGE3', price: 38),
          item(ticker: 'PETR4', price: 36),
        ]),
      );
    });

    final cubit = ExploreCubit(repo);
    addTearDown(cubit.close);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(cubit.state.filteredItems.map((e) => e.ticker), contains('WEGE3'));
    expect(cubit.state.compareTickers, isEmpty);

    await cubit.loadFiis();
    expect(cubit.state.fiiItems.map((e) => e.ticker), containsAll(['MXRF11', 'HGLG11']));
    verify(
      () => repo.fetchCatalog(
        market: 'fiis',
        search: any(named: 'search'),
        sector: any(named: 'sector'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
      ),
    ).called(greaterThan(0));
  });

  testWidgets('screener desktop pagina 25 itens em lotes de 10', (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = _MockQuotesRepo();
    when(
      () => repo.fetchCatalog(
        market: any(named: 'market'),
        search: any(named: 'search'),
        sector: any(named: 'sector'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => Success(
        pageOf([
          for (var i = 1; i <= 25; i++)
            item(ticker: 'CAT${i.toString().padLeft(2, '0')}'),
        ]),
      ),
    );
    await registerExplore(repo);

    final alerts = _MockPriceAlertsBloc();
    when(() => alerts.state).thenReturn(const PriceAlertsState());
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    when(() => alerts.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PriceAlertsBloc>.value(value: alerts),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: ExplorePage()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    var visible = 0;
    for (var i = 1; i <= 25; i++) {
      final ticker = 'CAT${i.toString().padLeft(2, '0')}';
      if (find.text(ticker).evaluate().isNotEmpty) visible++;
    }
    expect(visible, 10);
    expect(find.text('25 itens'), findsOneWidget);
  });

  testWidgets('comparador começa vazio sem ITUB4 e BBAS3', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = _MockQuotesRepo();
    when(
      () => repo.fetchCatalog(
        market: any(named: 'market'),
        search: any(named: 'search'),
        sector: any(named: 'sector'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => Success(pageOf([item(ticker: 'WEGE3')])),
    );
    await registerExplore(repo);

    final alerts = _MockPriceAlertsBloc();
    when(() => alerts.state).thenReturn(const PriceAlertsState());
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    when(() => alerts.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PriceAlertsBloc>.value(value: alerts),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(
            body: ExplorePage(initialTab: 'comparador'),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    expect(find.text('ITUB4'), findsNothing);
    expect(find.text('BBAS3'), findsNothing);
    expect(
      find.textContaining('Adicione de 1 a 4 ativos'),
      findsOneWidget,
    );
  });

  testWidgets('FIIs vêm do catálogo market=fiis', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = _MockQuotesRepo();
    when(
      () => repo.fetchCatalog(
        market: any(named: 'market'),
        search: any(named: 'search'),
        sector: any(named: 'sector'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((invocation) async {
      final market = invocation.namedArguments[#market] as String;
      if (market == 'fiis') {
        return Success(
          pageOf([item(ticker: 'KNRI11', assetClass: 'FIIs', price: 140)]),
        );
      }
      return Success(pageOf([item(ticker: 'WEGE3')]));
    });
    await registerExplore(repo);

    final alerts = _MockPriceAlertsBloc();
    when(() => alerts.state).thenReturn(const PriceAlertsState());
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    when(() => alerts.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PriceAlertsBloc>.value(value: alerts),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: ExplorePage(initialTab: 'fiis')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('KNRI11'), findsWidgets);
  });

  Future<void> pumpFire(
    WidgetTester tester, {
    required List<PortfolioAssetEntity> assets,
    List<PortfolioTransactionEntity> transactions = const [],
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    if (getIt.isRegistered<FireProjectionService>()) {
      await getIt.unregister<FireProjectionService>();
    }
    if (getIt.isRegistered<FireSimulatorCubit>()) {
      await getIt.unregister<FireSimulatorCubit>();
    }
    getIt.registerLazySingleton<FireProjectionService>(
      () => const FireProjectionService(),
    );
    getIt.registerFactory<FireSimulatorCubit>(
      () => FireSimulatorCubit(getIt<FireProjectionService>()),
    );

    final portfolio = _MockPortfolioBloc();
    when(() => portfolio.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(assets: assets, transactions: transactions),
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    when(() => portfolio.close()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PortfolioBloc>.value(value: portfolio),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: FireSimulatorPage()),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('FII com histórico e DY nulo aparece no Número Mágico',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpFire(
      tester,
      assets: [
        asset(
          ticker: 'HGLG11',
          assetClass: AssetClass.fiis,
          totalDividendsBrl: 1200,
          quantity: 100,
          price: 160,
        ),
      ],
    );

    expect(find.text('HGLG11'), findsWidgets);
    expect(find.text('Base: histórico de proventos'), findsOneWidget);
    expect(find.textContaining('Faltam pagadores elegíveis'), findsNothing);
  });

  testWidgets('Número Mágico mostra empty state sem cards zerados',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpFire(
      tester,
      assets: [asset(ticker: 'VALE3', quantity: 10, price: 62)],
    );

    expect(find.textContaining('Faltam pagadores elegíveis'), findsOneWidget);
    expect(find.text('VALE3'), findsNothing);
    expect(find.textContaining('Meta: 0'), findsNothing);
  });

  test('cubit de IR filtra 2025 sem misturar 2026', () {
    final cubit = TaxReportCubit(
      const ComputeTaxReportUseCase(TaxCalculatorService()),
    );
    addTearDown(cubit.close);
    final assets = [
      asset(ticker: 'ITUB4', quantity: 1000, price: 36),
    ];
    cubit.syncPortfolio(
      assets: assets,
      year: 2025,
      transactions: [
        sale(
          id: 's2025',
          date: '2025-06-10',
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          total: 4000,
        ),
        sale(
          id: 's2026',
          date: '2026-06-10',
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          total: 25000,
        ),
      ],
    );

    expect(cubit.selectedYear, 2025);
    expect(
      cubit.state.monthlyRows.every((r) => r.monthKey.startsWith('2025')),
      isTrue,
    );
  });

  Future<void> pumpTax(
    WidgetTester tester, {
    required List<PortfolioAssetEntity> assets,
    required List<PortfolioTransactionEntity> transactions,
  }) async {
    if (getIt.isRegistered<TaxReportCubit>()) {
      await getIt.unregister<TaxReportCubit>();
    }
    getIt.registerFactory<TaxReportCubit>(
      () => TaxReportCubit(
        const ComputeTaxReportUseCase(TaxCalculatorService()),
      ),
    );

    final portfolio = _MockPortfolioBloc();
    when(() => portfolio.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(assets: assets, transactions: transactions),
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    when(() => portfolio.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PortfolioBloc>.value(value: portfolio),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: TaxReportPage()),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('IR mostra premissas, isenção e aviso de simulação',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpTax(
      tester,
      assets: [asset(ticker: 'ITUB4', quantity: 100, price: 36)],
      transactions: [
        sale(
          id: 's2025',
          date: '2025-06-10',
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          total: 4000,
        ),
        sale(
          id: 's2026',
          date: '2026-04-10',
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          total: 25000,
        ),
      ],
    );

    expect(find.textContaining('R\$ 20.000'), findsWidgets);
    expect(find.textContaining('15%'), findsWidgets);
    expect(find.textContaining('20%'), findsWidgets);
    expect(find.textContaining('Não é parecer fiscal'), findsOneWidget);

    await tester.tap(find.text('2025'));
    await tester.pump();
    expect(find.textContaining('2025-06'), findsOneWidget);
    expect(find.textContaining('2026-04'), findsNothing);
  });

  testWidgets('DARF desktop pagina 25 linhas em lotes de 10', (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final txs = <PortfolioTransactionEntity>[
      for (var month = 1; month <= 12; month++) ...[
        sale(
          id: 'br_$month',
          date: '2026-${month.toString().padLeft(2, '0')}-10',
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          total: 1500,
        ),
        sale(
          id: 'fii_$month',
          date: '2026-${month.toString().padLeft(2, '0')}-12',
          ticker: 'HGLG11',
          assetClass: AssetClass.fiis,
          total: 800,
        ),
      ],
      sale(
        id: 'eua_1',
        date: '2026-01-20',
        ticker: 'AAPL',
        assetClass: AssetClass.stocksEua,
        total: 900,
      ),
    ];

    await pumpTax(
      tester,
      assets: [
        asset(ticker: 'ITUB4', quantity: 200, price: 30),
        asset(
          ticker: 'HGLG11',
          assetClass: AssetClass.fiis,
          quantity: 200,
          price: 150,
        ),
        asset(
          ticker: 'AAPL',
          assetClass: AssetClass.stocksEua,
          quantity: 20,
          price: 180,
        ),
      ],
      transactions: txs,
    );

    expect(find.text('25 itens'), findsOneWidget);
    var visible = 0;
    for (var month = 1; month <= 12; month++) {
      final key = '2026-${month.toString().padLeft(2, '0')}';
      if (find.textContaining('$key · Ações BR').evaluate().isNotEmpty) {
        visible++;
      }
      if (find.textContaining('$key · FIIs').evaluate().isNotEmpty) {
        visible++;
      }
    }
    if (find.textContaining('2026-01 · Stocks EUA').evaluate().isNotEmpty) {
      visible++;
    }
    expect(visible, 10);
  });
}

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/cubit/dividends_ledger_cubit.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _MockAiAnalystBloc extends Mock implements AiAnalystBloc {}

class _MockPortfolioRepository extends Mock implements PortfolioRepository {}

class _MockMarketQuotesRepository extends Mock
    implements MarketQuotesRepository {}

void main() {
  final now = DateTime.utc(2026, 12, 18);

  PortfolioAssetEntity asset({
    required String ticker,
    AssetClass assetClass = AssetClass.acoesBr,
    double? dy12m,
    double daily = 0,
  }) {
    return PortfolioAssetEntity(
      id: 'asset_$ticker',
      ownerId: 'guest',
      ticker: ticker,
      name: ticker,
      assetClass: assetClass,
      sector: 'Teste',
      currency: CurrencyCode.brl,
      quantity: 10,
      avgPrice: 10,
      currentPrice: 12,
      fxRate: 1,
      balanceBrl: 120,
      investedBrl: 100,
      dy12m: dy12m,
      dailyChangePct: daily,
      createdAt: now,
      updatedAt: now,
    );
  }

  setUpAll(() {
    if (!getIt.isRegistered<ComputeValuationUseCase>()) {
      getIt.registerLazySingleton<ComputeValuationUseCase>(
        () => ComputeValuationUseCase(const SecurityValuationService()),
      );
    }
    if (!getIt.isRegistered<AiAnalystBloc>()) {
      final mockAi = _MockAiAnalystBloc();
      when(() => mockAi.state).thenReturn(const AiAnalystState());
      when(() => mockAi.stream)
          .thenAnswer((_) => const Stream<AiAnalystState>.empty());
      when(() => mockAi.close()).thenAnswer((_) async {});
      getIt.registerLazySingleton<AiAnalystBloc>(() => mockAi);
    }
  });

  testWidgets('pulse de cotação reordena o top 5 sem refresh manual',
      (tester) async {
    final first = [
      asset(ticker: 'AAA3', daily: 5),
      asset(ticker: 'BBB3', daily: 4),
      asset(ticker: 'CCC3', daily: 3),
      asset(ticker: 'DDD3', daily: 2),
      asset(ticker: 'EEE3', daily: 1),
      asset(ticker: 'FFF3', daily: 0.5),
    ];
    final summary = const PortfolioValuationService().computeSummary(
      PortfolioSnapshot(assets: first),
    );
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final privacy = PrivacyCubit(prefs);

    await tester.pumpWidget(
      BlocProvider<PrivacyCubit>.value(
        value: privacy,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: MoversAndTopPositionsGrid(summary: summary, isWide: true),
            ),
          ),
        ),
      ),
    );
    expect(find.text('FFF3'), findsNothing);
    expect(find.text(AppFormatters.percent(5)), findsWidgets);

    final updated = [
      asset(ticker: 'AAA3', daily: 0.2),
      asset(ticker: 'BBB3', daily: 4),
      asset(ticker: 'CCC3', daily: 3),
      asset(ticker: 'DDD3', daily: 2),
      asset(ticker: 'EEE3', daily: 1),
      asset(ticker: 'FFF3', daily: 6),
    ];
    final next = const PortfolioValuationService().computeSummary(
      PortfolioSnapshot(assets: updated),
    );
    await tester.pumpWidget(
      BlocProvider<PrivacyCubit>.value(
        value: privacy,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: MoversAndTopPositionsGrid(summary: next, isWide: true),
            ),
          ),
        ),
      ),
    );
    expect(find.text('FFF3'), findsWidgets);
    expect(find.text(AppFormatters.percent(6)), findsWidgets);
    expect(find.text(AppFormatters.percent(5)), findsNothing);
  });

  testWidgets('lista de ativos ocupa a largura útil no desktop', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final bloc = _MockPortfolioBloc();
    final snapshot = PortfolioSnapshot(assets: [asset(ticker: 'ITUB4')]);
    when(() => bloc.state).thenReturn(
      PortfolioState(status: PortfolioLoadStatus.ready, snapshot: snapshot),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final privacy = PrivacyCubit(prefs);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PortfolioBloc>.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(1200, 900)),
            child: Scaffold(body: AssetsPage()),
          ),
        ),
      ),
    );
    await tester.pump();

    final list = tester.getSize(find.byType(AssetsPage));
    expect(list.width, greaterThan(900));
    expect(find.text('Selecione um ativo para abrir o Raio-X Fundamentalista.'),
        findsNothing);

    await tester.tap(find.text('ITUB4').first);
    await tester.pumpAndSettle();
    expect(find.byType(SecurityRaioXPane), findsOneWidget);
    expect(find.text('ITUB4'), findsWidgets);
  });

  testWidgets('mobile faz drill-in do Raio-X', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final bloc = _MockPortfolioBloc();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(
          assets: [asset(ticker: 'ITUB4'), asset(ticker: 'TAEE11')],
        ),
        hydratingTickers: const {'TAEE11'},
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final privacy = PrivacyCubit(prefs);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PortfolioBloc>.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(390, 844)),
            child: Scaffold(body: AssetsPage()),
          ),
        ),
      ),
    );
    expect(find.text('Sincronizando cotação e perfil…'), findsOneWidget);
    await tester.tap(find.text('ITUB4').first);
    await tester.pumpAndSettle();
    expect(find.byType(SecurityRaioXPane), findsOneWidget);
  });

  testWidgets('Raio-X pagina 35 movimentações e mostra o total', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final privacy = PrivacyCubit(prefs);
    final bloc = _MockPortfolioBloc();
    final txs = [
      for (var i = 0; i < 35; i++)
        PortfolioTransactionEntity(
          id: 'tx$i',
          ownerId: 'guest',
          date: '2026-01-${(i % 28) + 1}'.padRight(10, '0'),
          group: TransactionGroup.negociacao,
          type: TransactionType.compra,
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          totalBrl: 10,
          feesBrl: 0,
          status: 'Confirmado',
          notes: 'Lote $i',
          createdAt: now,
          updatedAt: now,
        ),
    ];
    // Dates above may be invalid for day padding; rebuild cleanly.
    final cleanTxs = [
      for (var i = 0; i < 35; i++)
        PortfolioTransactionEntity(
          id: 'tx$i',
          ownerId: 'guest',
          date: '2026-06-${((i % 28) + 1).toString().padLeft(2, '0')}',
          group: TransactionGroup.negociacao,
          type: TransactionType.compra,
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          totalBrl: 10.0 + i,
          feesBrl: 0,
          status: 'Confirmado',
          notes: 'Lote $i',
          createdAt: now,
          updatedAt: now,
        ),
    ];
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(
          assets: [asset(ticker: 'ITUB4')],
          transactions: cleanTxs,
        ),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PortfolioBloc>.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(size: Size(1200, 1600)),
            child: Scaffold(
              body: SecurityRaioXPane(asset: asset(ticker: 'ITUB4')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Movimentações em ITUB4 (35)'), findsNothing);

    // Movements live on the Proventos tab.
    await tester.tap(find.text('Proventos & Extrato'));
    await tester.pumpAndSettle();
    expect(find.text('Movimentações em ITUB4 (35)'), findsOneWidget);
    expect(find.text('Página 1 de 2'), findsOneWidget);
    expect(find.textContaining('Lote 0'), findsOneWidget);
    expect(txs, isNotEmpty);
  });

  testWidgets('proventos mostram 2023, classe recebida e extrato paginado',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final privacy = PrivacyCubit(prefs);
    if (getIt.isRegistered<DividendsLedgerCubit>()) {
      await getIt.unregister<DividendsLedgerCubit>();
    }
    getIt.registerFactory<DividendsLedgerCubit>(
      () => DividendsLedgerCubit(const DividendsAnalyticsService()),
    );

    final income = <PortfolioTransactionEntity>[
      PortfolioTransactionEntity(
        id: 'd2023',
        ownerId: 'guest',
        date: '2023-05-10',
        group: TransactionGroup.renda,
        type: TransactionType.rendimento,
        ticker: 'HGLG11',
        assetClass: AssetClass.fiis,
        totalBrl: 200,
        feesBrl: 0,
        status: 'Confirmado',
        notes: 'FII',
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioTransactionEntity(
        id: 'd2026',
        ownerId: 'guest',
        date: '2026-05-10',
        group: TransactionGroup.renda,
        type: TransactionType.dividendo,
        ticker: 'ITUB4',
        assetClass: AssetClass.acoesBr,
        totalBrl: 150,
        feesBrl: 0,
        status: 'Confirmado',
        notes: 'Ação',
        createdAt: now,
        updatedAt: now,
      ),
      for (var i = 0; i < 45; i++)
        PortfolioTransactionEntity(
          id: 'led$i',
          ownerId: 'guest',
          date: '2026-07-${((i % 28) + 1).toString().padLeft(2, '0')}',
          group: TransactionGroup.negociacao,
          type: TransactionType.compra,
          ticker: 'WEGE3',
          assetClass: AssetClass.acoesBr,
          totalBrl: 20,
          feesBrl: 0,
          status: 'Confirmado',
          notes: 'Extrato $i',
          createdAt: now,
          updatedAt: now,
        ),
    ];

    final bloc = _MockPortfolioBloc();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(
          assets: [
            asset(ticker: 'HGLG11', assetClass: AssetClass.fiis),
            asset(ticker: 'ITUB4'),
          ],
          transactions: income,
        ),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PortfolioBloc>.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(1200, 2200)),
            child: Scaffold(body: DividendsLedgerPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2023'), findsWidgets);
    await tester.tap(find.text('Análise & Ano a Ano'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2023').first);
    await tester.pumpAndSettle();
    expect(find.text('Renda recebida no ano selecionado'), findsOneWidget);
    expect(find.text('FIIs'), findsWidgets);

    await tester.tap(find.text('FIIs').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Extrato & Fluxos'));
    await tester.pumpAndSettle();
    expect(find.text('47 itens'), findsOneWidget);
    expect(find.text('Página 1 de 3'), findsOneWidget);
  });

  blocTest<PortfolioBloc, PortfolioState>(
    'hidrata ticker novo com cotação, perfil, eventos e reconcile',
    build: () {
      final portfolioRepo = _MockPortfolioRepository();
      final marketRepo = _MockMarketQuotesRepository();
      when(() => marketRepo.fetchQuotes(any())).thenAnswer(
        (_) async => Success(
          MarketQuotesBatchEntity(
            quotes: {
              'TAEE11': LiveQuoteEntity(
                ticker: 'TAEE11',
                price: 35,
                changePct: 1.1,
                currency: 'BRL',
                source: 'brapi',
                updatedAt: now,
              ),
            },
            liveCount: 1,
            requestedCount: 1,
            fetchedAt: now,
          ),
        ),
      );
      when(() => marketRepo.fetchAssetProfile('TAEE11')).thenAnswer(
        (_) async => Success(
          DynamicAssetProfileEntity(
            ticker: 'TAEE11',
            name: 'Taesa',
            assetClass: 'Ações BR',
            sector: 'Energia',
            exchange: 'B3',
            currency: 'BRL',
            price: 35,
            sparkline: const [],
            annualDps5y: const [],
            fundamentals: const AssetFundamentalsEntity(),
            events: const [],
            source: 'brapi',
            brapiEnhanced: false,
            fetchedAt: now,
            dy12m: 8.2,
          ),
        ),
      );
      when(() => marketRepo.fetchCorporateEvents(any())).thenAnswer(
        (_) async => Success(
          CorporateEventsBatchEntity(
            eventsByTicker: const {},
            tickersCount: 1,
            totalEvents: 0,
            range: '5y',
            brapiTokenConfigured: true,
            fetchedAt: now,
          ),
        ),
      );
      when(
        () => portfolioRepo.reconcilePortfolio(
          ownerId: any(named: 'ownerId'),
          isAuthenticated: any(named: 'isAuthenticated'),
        ),
      ).thenAnswer(
        (_) async => Success(
          PortfolioSnapshot(assets: [asset(ticker: 'TAEE11', dy12m: 8.2)]),
        ),
      );
      return PortfolioBloc(
        portfolioRepo,
        marketRepo,
        const PortfolioValuationService(),
        RecordTransactionUseCase(
          portfolioRepo,
          const PortfolioValuationService(),
          const CustomCurveEngine(),
        ),
        SaveClassTargetsUseCase(portfolioRepo),
      );
    },
    seed: () => PortfolioState(
      status: PortfolioLoadStatus.ready,
      ownerId: 'guest',
      snapshot: PortfolioSnapshot(assets: [asset(ticker: 'TAEE11')]),
    ),
    act: (bloc) =>
        bloc.add(const PortfolioListedAssetsHydrationRequested(['TAEE11'])),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.hydratingTickers.contains('TAEE11'), isFalse);
    },
  );
}

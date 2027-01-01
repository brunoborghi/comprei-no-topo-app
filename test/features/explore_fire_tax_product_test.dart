import 'dart:async';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';

import 'package:dio/dio.dart' show DioException;

import 'tax_response.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_waterfall.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/compare_securities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_explore_catalog.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/explore_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/screener_stub.dart';
import '../support/tap_tab.dart';

class _MockFinancials extends Mock implements MarketIntelligenceRepository {}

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

  Future<void> registerExplore(MarketQuotesRepository repo) async {
    if (getIt.isRegistered<ExploreCatalogBloc>()) {
      await getIt.unregister<ExploreCatalogBloc>();
    }
    if (getIt.isRegistered<ExploreComparisonBloc>()) {
      await getIt.unregister<ExploreComparisonBloc>();
    }
    final metrics = _MockFinancials();
    stubScreenerDown(metrics);
    when(() => metrics.getCvmFinancials(any(), read: any(named: 'read')))
        .thenAnswer((_) async => const Success(null));
    getIt.registerFactory<ExploreComparisonBloc>(
      () => ExploreComparisonBloc(
        CompareSecurities(LoadExploreProfiles(repo), metrics),
      ),
    );
    getIt.registerFactory<ExploreCatalogBloc>(
      () => ExploreCatalogBloc(
        QueryExploreCatalog(repo),
        SearchScreener(screenerOver(repo)),
        LoadExploreProfiles(repo),
      ),
    );
    when(() => repo.fetchAssetProfile(any(), read: any(named: 'read')))
        .thenAnswer(
          (_) async =>
              const Err(ServerFailure(message: 'perfil indisponível no teste')),
        );
  }

  test(
    'Buscador e FIIs leem o buscador da API, cada um no seu mercado',
    () async {
      final repo = _MockQuotesRepo();
      when(
        () => repo.fetchCatalog(
          read: any(named: 'read'),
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

      final catalog = ExploreCatalogBloc(
        QueryExploreCatalog(repo),
        SearchScreener(screenerOver(repo)),
        LoadExploreProfiles(repo),
      );
      addTearDown(catalog.close);
      catalog.add(const CatalogRequested());
      await pumpEventQueue();
      expect(
        catalog.state.search.items.map((e) => e.ticker),
        contains('WEGE3'),
      );
      final comparison = ExploreComparisonBloc(
        CompareSecurities(LoadExploreProfiles(repo), _MockFinancials()),
      );
      addTearDown(comparison.close);
      expect(comparison.state.compareTickers, isEmpty);

      catalog.add(const CatalogRequested(funds: true));
      await pumpEventQueue();
      expect(
        catalog.state.funds.items.map((e) => e.ticker),
        containsAll(['MXRF11', 'HGLG11']),
      );
      verify(
        () => repo.fetchCatalog(
          read: any(named: 'read'),
          market: 'fiis',
          search: any(named: 'search'),
          sector: any(named: 'sector'),
          limit: any(named: 'limit'),
          page: any(named: 'page'),
        ),
      ).called(greaterThan(0));
    },
  );

  testWidgets('screener desktop pagina 25 itens em lotes de 10', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = _MockQuotesRepo();
    when(
      () => repo.fetchCatalog(
        read: any(named: 'read'),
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
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );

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

    await tester.tap(find.text('Comparar').first);
    await tester.pumpAndSettle();
    // A bandeja diz quantos e quais, e esvazia a comparação.
    expect(find.text('1 de 4'), findsOneWidget);
    expect(find.text('CAT01'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Esvaziar comparação'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 4'), findsNothing);
    expect(find.text('CAT01'), findsOneWidget);
    await tester.tap(find.text('Comparar').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comparar').last);
    await tester.pumpAndSettle();
    expect(find.text('Comparar até 4 ativos'), findsOneWidget);
    expect(find.text('1 de 4'), findsNothing);
  });

  testWidgets('comparador começa vazio sem ITUB4 e BBAS3', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = _MockQuotesRepo();
    when(
      () => repo.fetchCatalog(
        read: any(named: 'read'),
        market: any(named: 'market'),
        search: any(named: 'search'),
        sector: any(named: 'sector'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async => Success(pageOf([item(ticker: 'WEGE3')])));
    await registerExplore(repo);

    final alerts = _MockPriceAlertsBloc();
    when(() => alerts.state).thenReturn(const PriceAlertsState());
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    when(() => alerts.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PriceAlertsBloc>.value(value: alerts),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: ExplorePage(initialTab: 'comparador')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    expect(find.text('ITUB4'), findsNothing);
    expect(find.text('BBAS3'), findsNothing);
    expect(find.textContaining('Adicione de 1 a 4 ativos'), findsOneWidget);
  });

  testWidgets('FIIs vêm do buscador market=fiis', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = _MockQuotesRepo();
    when(
      () => repo.fetchCatalog(
        read: any(named: 'read'),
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
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );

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

  test('FIRE sem retorno e aporte no fim do mês', () {
    const svc = FireProjectionService();
    final r = svc.project(
      currentBalanceBrl: 0,
      monthlyContributionBrl: 100,
      targetMonthlyIncomeBrl: 4,
      expectedRealReturnPct: 0,
      horizonYears: 1,
    );
    expect(r.trajectory.last.baseBrl, 1200);
    expect(r.trajectory.last.conservativeBrl, lessThan(1200));
    expect(r.yearsToFireBase, 1);
    final first = svc.project(
      currentBalanceBrl: 0,
      monthlyContributionBrl: 100,
      targetMonthlyIncomeBrl: 0.334,
      expectedRealReturnPct: 12,
    );
    expect(first.yearsToFireBase, 2 / 12);
  });
  test('FIRE só considera recebimentos liquidados na janela', () {
    PortfolioTransactionEntity income(String date, [String status = 'Pago']) {
      return PortfolioTransactionEntity(
        id: date,
        ownerId: 'u',
        date: date,
        group: TransactionGroup.renda,
        type: TransactionType.dividendo,
        ticker: 'ABC',
        assetClass: AssetClass.fiis,
        quantity: 10,
        unitPrice: 12,
        totalBrl: 120,
        feesBrl: 0,
        status: status,
        notes: '',
        createdAt: now,
        updatedAt: now,
      );
    }

    final m = MagicNumberService(asOf: DateTime.utc(2027, 1, 5));
    final txs = [
      income('2027-01-05'),
      income('2027-01-06'),
      income('2026-01-05'),
      income('invalid'),
      income('2026-09-10', 'A receber'),
    ];
    expect(m.receivedLast12m('ABC', txs), 120);
    expect(
      m.magicUnits(
        asset(ticker: 'ABC', quantity: 10, price: 10).copyWith(fxRate: 5),
        txs,
      ),
      0,
    );
    expect(
      m.magicUnits(
        asset(ticker: "ABC", quantity: 10, price: 10, dy12m: 7),
        txs,
      ),
      172,
    );
    expect(
      m.magicUnits(
        asset(ticker: "ABC", quantity: 10, price: 10, dy12m: 6),
        txs,
      ),
      200,
    );
  });
  Future<void> pumpFire(
    WidgetTester tester, {
    required List<PortfolioAssetEntity> assets,
    PortfolioLoadStatus load = PortfolioLoadStatus.ready,
    Map<String, dynamic>? fire,
    bool dark = false,
    List<PortfolioTransactionEntity> transactions = const [],
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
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
        status: load,
        snapshot: PortfolioSnapshot(
          fire: decodeFireReference(fire),
          assets: assets,
          transactions: transactions,
        ),
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    when(() => portfolio.close()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: portfolio),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          home: const Scaffold(body: FireSimulatorPage()),
        ),
      ),
    );
    await tester.pump();
  }

  for (final dark in [true, false]) {
    for (final width in [390.0, 1440.0]) {
      testWidgets(
        'FIRE espera, falha, recuperação e edição $width dark=$dark',
        (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          for (final load in [
            PortfolioLoadStatus.loading,
            PortfolioLoadStatus.failure,
            PortfolioLoadStatus.ready,
          ]) {
            await pumpFire(tester, assets: [], dark: dark, load: load);
            await tester.pump(const Duration(milliseconds: 500));
            if (load == PortfolioLoadStatus.loading) {
              expect(find.byType(CntAreaSkeleton), findsWidgets);
              expect(find.text('Patrimônio alvo'), findsOneWidget);
              expect(find.text('Projeção do patrimônio'), findsOneWidget);
              expect(find.text('Parâmetros'), findsOneWidget);
              expect(find.textContaining('% alcançado'), findsNothing);
            }
            if (load == PortfolioLoadStatus.failure) {
              expect(find.byType(CntLoadFailure), findsOneWidget);
            }
          }
          Future<void> tap(String text) async {
            final f = find.text(text).first;
            await tester.ensureVisible(f);
            await tester.pumpAndSettle();
            await tester.tap(f);
            await tester.pumpAndSettle();
          }

          expect(
            tester
                .widget<Text>(find.textContaining('% alcançado').first)
                .maxLines,
            2,
          );
          expect(
            find.text('Composição do saldo · cenário base'),
            findsOneWidget,
          );
          expect(
            tester
                .widget<CntWaterfall>(find.byType(CntWaterfall))
                .steps
                .map((step) => step.label),
            contains('Rendimento'),
          );
          await tap('10 anos');
          expect(
            find.text('Resultado em ${DateTime.now().year + 10}'),
            findsOneWidget,
          );
          // A última ocorrência é a do painel, por cima da página.
          Finder field(String label) => find
              .byWidgetPredicate((w) => w is CntNumberField && w.label == label)
              .last;
          await tap('Editar valores');
          await tester.enterText(field('Renda mensal desejada'), '0');
          await tap('Simular');
          expect(find.text('A renda deve ser positiva'), findsOneWidget);
          await tester.enterText(field('Renda mensal desejada'), '1500,50');
          await tester.enterText(field('Saldo inicial'), '9000');
          await tap('Simular');
          expect(find.text('Patrimônio simulado'), findsOneWidget);
          await tap('Restaurar padrões');
          expect(find.text('Patrimônio'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  for (final width in [390.0, 1200.0]) {
    for (final dark in [false, true]) {
      testWidgets(
        'FIRE referência individual e livro parcial $width dark=$dark',
        (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await pumpFire(
            tester,
            assets: [],
            dark: dark,
            fire: const {
              'goal': {'monthlyIncomeBrl': 5000, 'swrPct': 5, 'revision': 7},
              'income': {
                'receivedBrl': 10,
                'announcedBrl': 7,
                'complete': false,
                'fromExclusive': '2024-12-31',
                'through': '2025-12-31',
                'origins': ['fixture'],
                'fxReferences': <Object?>[],
                'estimatedTaxCount': 0,
                'unresolved': 1,
              },
            },
          );
          expect(find.text('Meta de renda'), findsOneWidget);
          final assumptions = find.text('Premissas do cálculo');
          await tester.ensureVisible(assumptions);
          await tester.pumpAndSettle();
          await tester.tap(assumptions);
          await tester.pumpAndSettle();
          expect(find.textContaining('Renda mensal × 12'), findsOneWidget);
          Navigator.of(tester.element(find.textContaining('Renda mensal × 12')))
              .pop();
          await tester.pumpAndSettle();
          expect(find.text('Estimado · cobertura parcial'), findsOneWidget);
          expect(find.text('fixture'), findsNothing);
          final details = find.text('Detalhes dos proventos');
          await tester.ensureVisible(details);
          await tester.pumpAndSettle();
          await tester.tap(details);
          await tester.pumpAndSettle();
          expect(find.text('fixture'), findsOneWidget);
          expect(find.textContaining('Recebido em 12 meses'), findsOneWidget);
          expect(find.text('A receber'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets('FIRE projeta ao soltar o deslizante e aceita o valor digitado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpFire(tester, assets: []);
    await tester.pumpAndSettle();
    final cubit = tester
        .element(find.byType(FireKpiStrip))
        .read<FireSimulatorCubit>();
    final before = cubit.state.projection.yearsToFireBase;
    final slider = find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is CntSliderField && w.label == 'Aporte mensal',
      ),
      matching: find.byType(CntSlider),
    );
    final gesture = await tester.startGesture(tester.getCenter(slider));
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump();
    expect(cubit.state.projection.yearsToFireBase, before);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(cubit.state.monthlyContributionBrl, greaterThan(15000));
    expect(cubit.state.projection.yearsToFireBase, lessThan(before!));

    await tester.tap(find.text('8,5%'));
    await tester.pumpAndSettle();
    expect(cubit.state.expectedRealReturnPct, 8.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a meta alcançada pela carteira é comemorada uma vez só', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    if (getIt.isRegistered<DevicePreferences>()) {
      await getIt.unregister<DevicePreferences>();
    }
    getIt.registerSingleton<DevicePreferences>(prefs);
    addTearDown(() => getIt.unregister<DevicePreferences>());
    final rich = [asset(ticker: 'VALE3', quantity: 100000, price: 62)];
    const moment = 'Você alcançou sua meta de independência';

    // Sem meta confirmada, a sugestão do app não vale como conquista.
    await pumpFire(tester, assets: rich);
    await tester.pumpAndSettle();
    expect(find.textContaining(moment), findsNothing);

    Future<void> open() async {
      await tester.pumpWidget(const SizedBox());
      await pumpFire(
        tester,
        assets: rich,
        fire: const {
          'goal': {'monthlyIncomeBrl': 5000, 'swrPct': 5, 'revision': 7},
        },
      );
      await tester.pump(const Duration(seconds: 1));
    }

    await open();
    expect(find.textContaining(moment), findsOneWidget);
    await open();
    expect(find.textContaining(moment), findsNothing);
  });

  testWidgets('FII com histórico e DY nulo aparece no Número Mágico', (
    tester,
  ) async {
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
    expect(find.text('DY ou preço indisponível'), findsOneWidget);
    expect(
      find.text('Falta o período dos proventos para calcular'),
      findsOneWidget,
    );
    expect(find.textContaining('Faltam ativos com proventos'), findsNothing);
  });

  testWidgets('Cotas para mais uma por mês dizem quantas faltam', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpFire(
      tester,
      assets: [
        for (final (ticker, quantity) in [
          ('HGLG11', 82.0),
          ('KNCR11', 119.0),
          ('MXRF11', 200.0),
        ])
          asset(
            ticker: ticker,
            assetClass: AssetClass.fiis,
            quantity: quantity,
            price: 100,
            dy12m: 10,
          ),
      ],
    );
    expect(find.text('Faltam 38 cotas'), findsOneWidget);
    expect(find.text('Falta 1 cota'), findsOneWidget);
    expect(find.text('Alcançado'), findsOneWidget);
    expect(find.text('82 cotas de 120'), findsOneWidget);
  });

  testWidgets('Número Mágico mostra empty state sem cards zerados', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpFire(
      tester,
      assets: [asset(ticker: 'VALE3', quantity: 10, price: 62)],
    );

    expect(find.textContaining('Faltam ativos com proventos'), findsOneWidget);
    expect(find.text('VALE3'), findsNothing);
    expect(find.textContaining('de 0'), findsNothing);
  });

  Future<void> pumpTax(
    WidgetTester tester, {
    required List<PortfolioAssetEntity> assets,
    bool dark = false,
    PortfolioLoadStatus load = PortfolioLoadStatus.ready,
    required List<PortfolioTransactionEntity> transactions,
  }) async {
    if (getIt.isRegistered<TaxReportBloc>()) {
      await getIt.unregister<TaxReportBloc>();
    }
    getIt.registerFactory<TaxReportBloc>(() => taxResponse());

    final portfolio = _MockPortfolioBloc();
    when(() => portfolio.state).thenReturn(
      PortfolioState(
        status: load,
        snapshot: PortfolioSnapshot(assets: assets, transactions: transactions),
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    when(() => portfolio.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: portfolio),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          home: const Scaffold(body: TaxReportPage()),
        ),
      ),
    );
    await tester.pump();
  }

  for (final width in [360.0, 390.0, 1200.0, 1440.0]) {
    for (final dark in [false, true]) {
      testWidgets('IR remoto $width $dark', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await pumpTax(tester, assets: [], transactions: [], dark: dark);
        await tester.pumpAndSettle();
        expect(find.text('Sem vendas'), findsOneWidget);
        await tester.ensureVisible(find.text('Conferir informes'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Conferir informes'));
        await tester.pumpAndSettle();
        expect(find.text('Baixar modelo JSON'), findsOneWidget);
        Navigator.of(tester.element(find.text('Baixar modelo JSON'))).pop();
        await tester.pumpAndSettle();
        await tapTab(tester, find.text('Bens e Direitos'));
        await tester.pumpAndSettle();
        expect(find.text('CDB A'), findsOneWidget);
        expect(find.text('Conferir informe'), findsOneWidget);
        expect(find.text('Copiar referência'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
  test(
    'IR descarta resposta anterior e não reutiliza dados após falha',
    () async {
      final lateResult = Completer<TaxData>();
      final started = Completer<void>();
      final bloc = taxBloc((request) async {
        final year = request.queryParameters['year'] as int;
        if (year == 2024) {
          started.complete();
          return lateResult.future;
        }
        if (year == 2023) throw DioException(requestOptions: request);
        return taxPayload(year);
      });
      addTearDown(bloc.close);
      bloc.add(const TaxReportRequested(year: 2024));
      await started.future;
      await requestTax(bloc, const TaxReportRequested(year: 2025));
      lateResult.complete(taxPayload(2024));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.report?.year, 2025);
      await requestTax(bloc, const TaxReportRequested(year: 2023));
      expect(bloc.state.failed, isTrue);
      expect(bloc.state.report, isNull);
    },
  );
}

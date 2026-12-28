import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_range_bar.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/compare_securities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_explore_catalog.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/explore_page.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/technical_indicators_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Alerts extends Fake implements LiveMarketRepository {
  final pending = <Completer<Result<PriceAlertEntity>>>[];
  final sent = <PriceAlertEntity>[];
  @override
  Future<Result<PriceAlertEntity>> upsertPriceAlert({
    required String ownerId,
    required bool isAuthenticated,
    required PriceAlertEntity alert,
  }) {
    sent.add(alert);
    final result = Completer<Result<PriceAlertEntity>>();
    pending.add(result);
    return result.future;
  }
}

class _MockFinancials extends Mock implements MarketIntelligenceRepository {}

class _MockQuotesRepo extends Mock implements MarketQuotesRepository {}

class _MockPriceAlertsBloc extends Mock implements PriceAlertsBloc {}

void main() {
  final now = DateTime.utc(2026, 12, 18);

  MarketSearchItemEntity item(String ticker) {
    return MarketSearchItemEntity(
      symbol: ticker,
      displayTicker: ticker,
      name: ticker,
      exchange: 'B3',
      quoteType: 'EQUITY',
      assetClass: 'Ações BR',
      price: 20,
      changePct: -1.2,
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

  DynamicAssetProfileEntity profile(String ticker, double roe) {
    return DynamicAssetProfileEntity(
      ticker: ticker,
      name: ticker,
      assetClass: 'Ações BR',
      sector: 'Teste',
      exchange: 'B3',
      currency: 'BRL',
      price: 20,
      sparkline: const [],
      changePct: 53.04,
      fiftyTwoWeekLow: 12,
      fiftyTwoWeekHigh: 26,
      annualDps5y: const [],
      fundamentals: AssetFundamentalsEntity(
        pl: 8,
        pvp: 1.2,
        roePct: roe,
        lpa: 2.5,
        vpa: 16.67,
        valorMercadoBi: 80,
      ),
      events: const [],
      source: 'test',
      brapiEnhanced: false,
      fetchedAt: now,
    );
  }

  test(
    'Radar carrega sob demanda, atravessa vazio e chega à página 26',
    () async {
      final repo = _MockQuotesRepo();
      final calls = <int>[];
      when(
        () => repo.fetchCatalog(
          read: any(named: 'read'),
          market: any(named: 'market'),
          limit: any(named: 'limit'),
          page: any(named: 'page'),
          cursor: any(named: 'cursor'),
        ),
      ).thenAnswer((call) async {
        if (call.namedArguments[#market] != 'fiis') return Success(pageOf([]));
        final p = call.namedArguments[#page] as int;
        expect(call.namedArguments[#cursor], p == 1 ? null : 'c$p');
        calls.add(p);
        return Success(
          MarketCatalogPageEntity(
            items: [
              if (p == 1 || p == 26) item('ABCD11'),
              if (p == 26) item('LAST11'),
            ],
            totalCount: p == 26 ? 2 : 0,
            status: p == 26 ? 'end' : 'continue',
            nextCursor: p == 26 ? null : 'c${p + 1}',
            sectors: const [],
            brapiTokenConfigured: true,
            fetchedAt: now,
          ),
        );
      });
      final catalog = ExploreCatalogBloc(
        QueryExploreCatalog(repo),
        LoadExploreProfiles(repo),
      );
      catalog.add(const FundsRequested());
      await pumpEventQueue();
      expect(calls, [1]);
      for (var p = 2; p <= 26; p++) {
        catalog.add(const FundsRequested(append: true));
        await pumpEventQueue();
      }
      expect(calls, List.generate(26, (i) => i + 1));
      expect(catalog.state.fiiStatus, 'end');
      expect(catalog.state.fiiItems.map((i) => i.ticker), ['ABCD11', 'LAST11']);
      await catalog.close();
    },
  );

  test(
    'Radar descarta busca antiga, distingue falha e retoma sem posição pessoal',
    () async {
      final repo = _MockQuotesRepo();
      final old = Completer<Result<MarketCatalogPageEntity>>();
      when(
        () => repo.fetchCatalog(
          read: any(named: 'read'),
          market: any(named: 'market'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          search: any(named: 'search'),
          cursor: any(named: 'cursor'),
        ),
      ).thenAnswer((call) async {
        if (call.namedArguments[#market] != 'fiis') {
          return Success(pageOf([item('PETR4')]));
        }
        final search = call.namedArguments[#search];
        if (search == 'old') return old.future;
        if (search == 'fail') return const Err(NetworkFailure());
        return Success(pageOf([item('LAST11')]));
      });
      final catalog = ExploreCatalogBloc(
        QueryExploreCatalog(repo),
        LoadExploreProfiles(repo),
      );
      catalog.add(const FundsRequested(search: 'old'));
      await pumpEventQueue();
      catalog.add(const FundsRequested(search: 'new'));
      await pumpEventQueue();
      old.complete(Success(pageOf([item('OLD11')])));
      await pumpEventQueue();
      expect(catalog.state.fiiItems.single.ticker, 'LAST11');
      catalog.add(const FundsRequested(search: 'fail'));
      await pumpEventQueue();
      expect(catalog.state.failedFiis, isTrue);
      expect(catalog.state.fiiItems, isEmpty);
      catalog.add(const FundsRequested(search: ''));
      await pumpEventQueue();
      expect(catalog.state.failedFiis, isFalse);
      expect(catalog.state.fiiItems.single.ticker, 'LAST11');
      await catalog.close();
    },
  );

  test('Radar percorre as 12 páginas mesmo com lacunas e repetições', () async {
    final repo = _MockQuotesRepo();
    final calls = <int>[];
    when(
      () => repo.fetchCatalog(
        read: any(named: 'read'),
        market: any(named: 'market'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((call) async {
      if (call.namedArguments[#market] != 'fiis') return Success(pageOf([]));
      final page = call.namedArguments[#page] as int;
      calls.add(page);
      return Success(
        MarketCatalogPageEntity(
          items: [
            if (page == 1 || page == 11) item('ABCD11'),
            if (page == 12) item('LAST11'),
          ],
          totalCount: 703,
          sectors: const [],
          brapiTokenConfigured: true,
          fetchedAt: now,
        ),
      );
    });
    final catalog = ExploreCatalogBloc(
      QueryExploreCatalog(repo),
      LoadExploreProfiles(repo),
    );
    catalog.add(const FundsRequested());
    await pumpEventQueue();
    expect(calls, List.generate(12, (i) => i + 1));
    expect(catalog.state.fiiItems.map((i) => i.ticker), ['ABCD11', 'LAST11']);
    await catalog.close();
  });

  for (final source in ['dump', 'reference', 'dadosdemercado_api']) {
    test('Comparação usa somente fundamentos confiáveis de $source', () async {
      final repo = _MockQuotesRepo();
      final financials = _MockFinancials();
      when(
        () => repo.fetchCatalog(
          read: any(named: 'read'),
          market: any(named: 'market'),
          limit: any(named: 'limit'),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => Success(pageOf([item('PETR4')])));
      when(() => repo.fetchAssetProfile('PETR4', read: any(named: 'read')))
          .thenAnswer((_) async => const Err(NetworkFailure()));
      when(() => financials.getCvmFinancials('PETR4', read: any(named: 'read')))
          .thenAnswer(
            (_) async => Success(
              CvmFinancialsEntity(
                ticker: 'PETR4',
                companyName: 'Teste',
                source: source,
                updatedAt: '',
                ratios: const CvmRatiosEntity(
                  roePct: 12,
                  roicPct: 10,
                  netMarginPct: 0,
                  cagrRevenue5yPct: 5,
                ),
                incomes: const [],
                balances: const [],
                cashFlows: const [],
                documents: const [],
              ),
            ),
          );
      final catalog = ExploreCatalogBloc(
        QueryExploreCatalog(repo),
        LoadExploreProfiles(repo),
      );
      await pumpEventQueue();
      final comparison =
          ExploreComparisonBloc(
              CompareSecurities(LoadExploreProfiles(repo), financials),
            )
            ..add(ComparisonCatalogChanged(catalog.state.allCatalogItems))
            ..add(const ComparisonToggled('PETR4'));
      addTearDown(comparison.close);
      await pumpEventQueue();
      final r = comparison.state.ratios['PETR4'];
      expect(comparison.state.comparing, isFalse);
      expect(r?.roePct, source == 'reference' ? null : 12);
      expect(r?.netMarginPct, source == 'reference' ? null : 0);
      expect(r?.roicPct, source == 'dadosdemercado_api' ? 10 : null);
      expect(r?.cagrRevenue5yPct, isNull);
      await catalog.close();
    });
  }

  Future<void> pumpExplore(
    WidgetTester tester,
    MarketQuotesRepository repo, {
    bool dark = false,
    double width = 1200,
    String? tab,
    String? ticker,
    PriceAlertsBloc? liveAlerts,
  }) async {
    if (getIt.isRegistered<ExploreCatalogBloc>()) {
      await getIt.unregister<ExploreCatalogBloc>();
    }
    if (getIt.isRegistered<ExploreComparisonBloc>()) {
      await getIt.unregister<ExploreComparisonBloc>();
    }
    final metrics = _MockFinancials();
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
        LoadExploreProfiles(repo),
      ),
    );

    final alerts = _MockPriceAlertsBloc();
    when(() => alerts.state).thenReturn(const PriceAlertsState());
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    when(() => alerts.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );

    tester.view.physicalSize = Size(width, width == 390 ? 844 : 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PriceAlertsBloc>(create: (_) => liveAlerts ?? alerts),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          home: Scaffold(
            body: ExplorePage(initialTab: tab, initialTicker: ticker),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'atalho do Comparador aguarda o catálogo e permite remover o ativo',
    (tester) async {
      final repo = _MockQuotesRepo();
      final pending = Completer<Result<MarketCatalogPageEntity>>();
      when(
        () => repo.fetchCatalog(
          read: any(named: 'read'),
          market: any(named: 'market'),
          limit: any(named: 'limit'),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) => pending.future);
      when(() => repo.fetchAssetProfile('PETR4', read: any(named: 'read')))
          .thenAnswer((_) async => Success(profile('PETR4', 22)));
      await pumpExplore(tester, repo, tab: 'comparador', ticker: ' petr4 ');
      await tester.pump();
      expect(find.text('PETR4'), findsWidgets);
      final bloc = tester
          .element(find.text('PETR4').first)
          .read<ExploreComparisonBloc>();
      expect(bloc.state.compareTickers, ['PETR4']);
      expect(bloc.state.compareSecurities, isEmpty);
      pending.complete(Success(pageOf([item('PETR4')])));
      await tester.pump();
      // O esqueleto que chegou a aparecer fica 400 ms.
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 450));
      final remove = find.byTooltip('Remover PETR4 da comparação');
      expect(remove, findsOneWidget);
      final selection = tester.element(remove).read<ExploreComparisonBloc>();
      expect(selection.state.compareSecurities.single.roePct, 22);
      await tester.tap(remove);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();
      expect(selection.state.compareTickers, isEmpty);
      expect(find.textContaining('Adicione de 1 a 4 ativos'), findsOneWidget);
    },
  );

  testWidgets('Comparador compara ativos sem rendimento ou ROE', (
    tester,
  ) async {
    final repo = _MockQuotesRepo();
    when(
      () => repo.fetchCatalog(
        read: any(named: 'read'),
        market: any(named: 'market'),
        search: any(named: 'search'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async => Success(pageOf([item('AAAA3'), item('BBBB3')])));
    // Um tem ROE e o outro não tem perfil. Nenhum tem rendimento.
    when(() => repo.fetchAssetProfile('AAAA3', read: any(named: 'read')))
        .thenAnswer((_) async => Success(profile('AAAA3', 22)));
    when(() => repo.fetchAssetProfile('BBBB3', read: any(named: 'read')))
        .thenAnswer((_) async => const Err(NetworkFailure()));
    await pumpExplore(tester, repo, tab: 'comparador', ticker: 'AAAA3');
    await tester.pumpAndSettle();
    expect(find.text('O gráfico precisa de dois ativos'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'bbb');
    await tester.pumpAndSettle();
    await tester.tap(find.text('BBBB3'));
    await tester.pumpAndSettle();
    final chart = tester.widget<CntFundamentalsBarChart>(
      find.byType(CntFundamentalsBarChart),
    );
    expect(chart.assets, ['AAAA3', 'BBBB3']);
    expect(chart.indicators.map((i) => i.values), [
      [null, null],
      [22, null],
    ]);
    // O campo volta vazio, pronto para o próximo.
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );

    // O que o catálogo carregado não tem leva a uma nova busca.
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Procurar em Buscar ativos'));
    await tester.pumpAndSettle();
    final catalog = tester
        .element(find.text('AAAA3').first)
        .read<ExploreCatalogBloc>();
    expect(catalog.state.query, 'zzzz');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Alerta mostra estado, preço atual e exclui com confirmação', (
    tester,
  ) async {
    final repo = _MockQuotesRepo();
    when(
      () => repo.fetchCatalog(
        read: any(named: 'read'),
        market: any(named: 'market'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async => Success(pageOf([item('PETR4')])));
    when(() => repo.fetchAssetProfile('PETR4', read: any(named: 'read')))
        .thenAnswer((_) async => Success(profile('PETR4', 22)));
    PriceAlertEntity alert(String ticker, double target) => PriceAlertEntity(
      id: ticker,
      ownerId: 'uid',
      ticker: ticker,
      ruleType: AlertRuleType.belowPrice,
      targetValue: target,
      note: '',
      active: true,
      createdAt: now,
      updatedAt: now,
    );
    final alerts = _MockPriceAlertsBloc();
    final list = [alert('PETR4', 21), alert('VALE3', 50)];
    when(() => alerts.state).thenReturn(
      PriceAlertsState(
        ownerId: 'uid',
        alerts: list,
        evaluated: const PriceAlertEvaluatorService().evaluate(
          alerts: list,
          livePrices: const {'PETR4': 20},
        ),
      ),
    );
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    when(() => alerts.close()).thenAnswer((_) async {});
    registerFallbackValue(const PriceAlertDeleted(''));
    await pumpExplore(tester, repo, tab: 'alertas', liveAlerts: alerts);
    await tester.pumpAndSettle();
    expect(find.text('Preço atingido'), findsOneWidget);
    expect(find.text('Sem cotação'), findsOneWidget);
    // A faixa só aparece com o mínimo e o máximo do catálogo.
    final bar = tester.widget<CntRangeBar>(find.byType(CntRangeBar));
    expect(
      (bar.min, bar.value, bar.max, bar.marks.single.value),
      (12, 20, 26, 21),
    );
    await tester.tap(find.byTooltip('Excluir alerta de VALE3'));
    await tester.pumpAndSettle();
    verifyNever(() => alerts.add(any()));
    await tester.tap(find.text('Excluir alerta'));
    await tester.pumpAndSettle();
    verify(() => alerts.add(const PriceAlertDeleted('VALE3'))).called(1);
  });

  testWidgets('Filtro digitado vale ao aplicar e a contagem acompanha', (
    tester,
  ) async {
    final repo = _MockQuotesRepo();
    when(
      () => repo.fetchCatalog(
        read: any(named: 'read'),
        market: any(named: 'market'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async => Success(pageOf([item('LOWW3'), item('HIGH3')])));
    when(() => repo.fetchAssetProfile(any(), read: any(named: 'read')))
        .thenAnswer((call) async {
          final ticker = call.positionalArguments.first as String;
          return Success(profile(ticker, ticker == 'HIGH3' ? 22 : 8));
        });
    await pumpExplore(tester, repo);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filtros'));
    await tester.pumpAndSettle();
    expect(find.text('2 ativos carregados atendem'), findsOneWidget);
    // ROE mínimo é o último dos quatro.
    await tester.enterText(find.byType(TextField).last, '15');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('1 ativo carregado atende'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '5');
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pumpAndSettle();
    final catalog = tester
        .element(find.text('HIGH3').first)
        .read<ExploreCatalogBloc>();
    expect(catalog.state.minRoe, 5);
  });

  testWidgets(
    'alerta mantém a edição na falha e só limpa com confirmação do próprio pedido',
    (tester) async {
      final repo = _MockQuotesRepo();
      when(
        () => repo.fetchCatalog(
          read: any(named: 'read'),
          market: any(named: 'market'),
          limit: any(named: 'limit'),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => Success(pageOf([])));
      final remote = _Alerts();
      final alerts = PriceAlertsBloc(
        remote,
        const PriceAlertEvaluatorService(),
      );
      await pumpExplore(
        tester,
        repo,
        tab: 'alertas',
        ticker: ' petr4 ',
        liveAlerts: alerts,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();
      final price = find.byType(TextField).last;
      await tester.enterText(price, '30,50');
      Future<void> save() async {
        await tester.tap(find.text('Criar alerta'));
        await tester.pump();
        expect(alerts.state.saving, isTrue);
        expect(remote.sent.last.ticker, 'PETR4');
        expect(remote.sent.last.targetValue, 30.5);
        expect(find.text('Alerta salvo.'), findsNothing);
      }

      await save();
      remote.pending.single.complete(const Err(NetworkFailure()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();
      expect(find.text('30,50'), findsOneWidget);
      expect(find.text('PETR4'), findsOneWidget);
      await save();
      expect(remote.sent.length, 2);
      remote.pending.last.complete(Success(remote.sent.last));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Alerta salvo.'), findsOneWidget);
      expect(find.text('30,50'), findsNothing);
      expect(find.text('PETR4'), findsNothing);
    },
  );

  for (final dark in [false, true]) {
    for (final width in [390.0, 1200.0]) {
      testWidgets(
        'Abas independentes e validação de alertas $width dark=$dark',
        (tester) async {
          final catalog = Completer<Result<MarketCatalogPageEntity>>();
          var funds = Completer<Result<MarketCatalogPageEntity>>();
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
            (call) => call.namedArguments[#market] == 'fiis'
                ? funds.future
                : catalog.future,
          );
          when(() => repo.fetchAssetProfile(any(), read: any(named: 'read')))
              .thenAnswer((_) async => const Err(NetworkFailure()));
          await pumpExplore(tester, repo, dark: dark, width: width);
          Future<void> tap(String label) async {
            final button = find.text(label).first;
            await tester.ensureVisible(button);
            await tester.pump();
            await tester.tap(button);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 350));
          }

          await tap(width < 768 ? 'Comparar' : 'Comparador');
          expect(find.byKey(const Key('cnt-list-skeleton')), findsOneWidget);
          await tap(width < 768 ? 'FIIs' : 'Fundos imobiliários');
          await tester.pump(const Duration(seconds: 6));
          expect(find.byKey(const Key('cnt-list-skeleton')), findsOneWidget);
          funds.complete(const Err(NetworkFailure()));
          await tester.pumpAndSettle();
          expect(find.text('Tentar de novo'), findsOneWidget);
          funds = Completer();
          await tap('Tentar de novo');
          funds.complete(Success(pageOf([item('ALFA11')])));
          await tester.pumpAndSettle();
          expect(find.text('ALFA11'), findsWidgets);
          await tap(width < 768 ? 'Comparar' : 'Comparador');
          expect(find.text('Carregando catálogo…'), findsOneWidget);
          catalog.complete(Success(pageOf([item('WEGE3')])));
          await tester.pumpAndSettle();
          expect(find.text('Código, nome ou setor'), findsOneWidget);
          expect(find.byKey(const Key('cnt-list-skeleton')), findsNothing);
          await tap(width < 768 ? 'Alertas' : 'Alertas de preço');
          await tap('Criar alerta');
          expect(find.text('Informe um código sem espaços.'), findsOneWidget);
          await tap(width < 768 ? 'Buscar' : 'Buscar ativos');
          expect(find.text('WEGE3'), findsWidgets);
          expect(tester.takeException(), isNull);
        },
      );
      testWidgets('Recuperação Explorar $width dark=$dark', (tester) async {
        var pending = Completer<Result<MarketCatalogPageEntity>>();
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
        ).thenAnswer((_) => pending.future);
        when(() => repo.fetchAssetProfile(any(), read: any(named: 'read')))
            .thenAnswer(
              (_) async => const Err(ServerFailure(message: 'sem perfil')),
            );

        await pumpExplore(tester, repo, dark: dark, width: width);
        final skeleton = find.byKey(const Key('cnt-list-skeleton'));
        final retry = find.text('Tentar de novo');
        final itemText = find.text('WEGE3');
        Future<void> resolve(Result<MarketCatalogPageEntity> result) async {
          pending.complete(result);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
        }

        Future<void> retryTap() async {
          pending = Completer();
          await tester.ensureVisible(retry);
          await tester.pumpAndSettle();
          await tester.tap(retry);
          await tester.pump();
          await tester.pump(const Duration(seconds: 6));
        }

        await tester.pump(const Duration(seconds: 6));
        expect(skeleton, findsOneWidget);
        await resolve(const Err(NetworkFailure()));
        expect(skeleton, findsNothing);
        expect(retry, findsOneWidget);
        await retryTap();
        expect(skeleton, findsOneWidget);
        await resolve(Success(pageOf([item('WEGE3')])));
        expect(itemText, findsWidgets);
        pending = Completer();
        final catalog = tester
            .element(itemText.first)
            .read<ExploreCatalogBloc>();
        catalog.add(const CatalogRequested());
        await tester.pump(const Duration(seconds: 6));
        expect(itemText, findsWidgets);
        expect(skeleton, findsNothing);
        await resolve(const Err(NetworkFailure()));
        expect(itemText, findsWidgets);
        expect(retry, findsOneWidget);
        await retryTap();
        await resolve(Success(pageOf([])));
        expect(skeleton, findsNothing);
        expect(retry, findsNothing);
        expect(itemText, findsNothing);
        expect(find.text("Nenhum ativo disponível"), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
  testWidgets('carga do Buscador não mostra empty de filtro', (tester) async {
    final pending = Completer<Result<MarketCatalogPageEntity>>();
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
    ).thenAnswer((_) => pending.future);
    when(
      () => repo.fetchAssetProfile(any(), read: any(named: 'read')),
    ).thenAnswer((_) async => const Err(ServerFailure(message: 'sem perfil')));

    await pumpExplore(tester, repo);
    await tester.pump();

    expect(find.text('Nenhum ativo atende a esses critérios'), findsNothing);
    expect(find.byKey(const Key('cnt-list-skeleton')), findsOneWidget);

    pending.complete(Success(pageOf([item('WEGE3')])));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.text('WEGE3'), findsWidgets);
  });

  testWidgets('ROE mínimo usa slider editorial e corta o screener', (
    tester,
  ) async {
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
    ).thenAnswer((_) async => Success(pageOf([item('LOWW3'), item('HIGH3')])));
    when(() => repo.fetchAssetProfile(any(), read: any(named: 'read')))
        .thenAnswer((invocation) async {
          final ticker = invocation.positionalArguments.first as String;
          return Success(profile(ticker, ticker == 'HIGH3' ? 22 : 8));
        });

    await pumpExplore(tester, repo);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text('LOWW3'), findsWidgets);
    expect(find.text('HIGH3'), findsWidgets);

    await tester.tap(find.text('Filtros'));
    await tester.pump();
    expect(find.textContaining('ROE mínimo'), findsOneWidget);
    expect(find.byType(CntSlider), findsWidgets);
    expect(find.byType(Slider), findsWidgets);

    final catalog = tester
        .element(find.byType(CntSlider).first)
        .read<ExploreCatalogBloc>();
    catalog.add(const CatalogRequested(minRoe: 15));
    await tester.pump();

    expect(find.text('HIGH3'), findsWidgets);
    expect(find.text('LOWW3'), findsNothing);
    expect(catalog.state.minRoe, 15);
  });

  test(
    'Perfil distingue ROE zero de ausência e preserva dados só na mesma busca',
    () async {
      final repo = _MockQuotesRepo();
      var fail = false;
      when(
        () => repo.fetchCatalog(
          read: any(named: 'read'),
          market: any(named: 'market'),
          search: any(named: 'search'),
          sector: any(named: 'sector'),
          limit: any(named: 'limit'),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async {
        if (fail) return const Err(ServerFailure(message: 'indisponível'));
        return Success(pageOf([item('TEST3')]));
      });
      when(() => repo.fetchAssetProfile(any(), read: any(named: 'read')))
          .thenAnswer((_) async => Success(profile('TEST3', 0)));
      final catalog = ExploreCatalogBloc(
        QueryExploreCatalog(repo),
        LoadExploreProfiles(repo),
      );
      addTearDown(catalog.close);
      await catalog.stream.firstWhere((state) => !state.isLoading);
      expect(
        catalog.state.filteredItems.single.metric(ScreenerMetric.roe),
        isNull,
      );
      catalog.add(VisibleProfilesRequested(catalog.state.filteredItems));
      await pumpEventQueue();
      final hydrated = catalog.state.filteredItems.single;
      expect(
        [
          hydrated.change,
          hydrated.low52,
          hydrated.high52,
          hydrated.lpa,
          hydrated.vpa,
          hydrated.marketCapBi,
        ],
        [-1.2, 12, 26, 2.5, 16.67, 80],
      );
      expect(catalog.state.filteredItems.single.metric(ScreenerMetric.roe), 0);
      expect(
        catalog.state.filteredItems.single.metric(ScreenerMetric.dy),
        isNull,
      );
      fail = true;
      catalog.add(const CatalogRequested());
      await pumpEventQueue();
      expect(catalog.state.errorMessage, isNotNull);
      expect(catalog.state.filteredItems.single.metric(ScreenerMetric.roe), 0);
      catalog.add(const CatalogRequested(query: 'OUTR3'));
      await pumpEventQueue();
      expect(catalog.state.filteredItems, isEmpty);
    },
  );
}

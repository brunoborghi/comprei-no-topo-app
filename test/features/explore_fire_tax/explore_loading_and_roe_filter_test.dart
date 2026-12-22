import 'dart:async';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/explore_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/explore_page.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/price_alerts_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      annualDps5y: const [],
      fundamentals: AssetFundamentalsEntity(pl: 8, pvp: 1.2, roePct: roe),
      events: const [],
      source: 'test',
      brapiEnhanced: false,
      fetchedAt: now,
    );
  }

  Future<void> pumpExplore(
    WidgetTester tester,
    MarketQuotesRepository repo,
  ) async {
    if (getIt.isRegistered<ExploreCubit>()) {
      await getIt.unregister<ExploreCubit>();
    }
    getIt.registerFactory<ExploreCubit>(() => ExploreCubit(repo));

    final alerts = _MockPriceAlertsBloc();
    when(() => alerts.state).thenReturn(const PriceAlertsState());
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    when(() => alerts.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
  }

  testWidgets('carga do Buscador não mostra empty de filtro', (tester) async {
    final pending = Completer<Result<MarketCatalogPageEntity>>();
    final repo = _MockQuotesRepo();
    when(
      () => repo.fetchCatalog(
        market: any(named: 'market'),
        search: any(named: 'search'),
        sector: any(named: 'sector'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) => pending.future);
    when(() => repo.fetchAssetProfile(any())).thenAnswer(
      (_) async => const Err(ServerFailure(message: 'sem perfil')),
    );

    await pumpExplore(tester, repo);
    await tester.pump();

    expect(find.text('Nenhum ativo atende a esses critérios.'), findsNothing);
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
        market: any(named: 'market'),
        search: any(named: 'search'),
        sector: any(named: 'sector'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => Success(pageOf([item('LOWW3'), item('HIGH3')])),
    );
    when(() => repo.fetchAssetProfile(any())).thenAnswer((invocation) async {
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

    final cubit = tester
        .element(find.byType(CntSlider).first)
        .read<ExploreCubit>();
    cubit.setFilters(minRoe: 15);
    await tester.pump();

    expect(find.text('HIGH3'), findsWidgets);
    expect(find.text('LOWW3'), findsNothing);
    expect(cubit.state.minRoe, 15);
  });
}

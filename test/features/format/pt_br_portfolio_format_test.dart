import 'package:comprei_no_topo_app/app/market_actions.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/macro_strip_store.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_reference_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/live_market_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _MockLiveRepo extends Mock implements LiveMarketRepository {}

class _MockQuotesRepo extends Mock implements MarketQuotesRepository {}

void main() {
  testWidgets('peso e OHLCV usam vírgula decimal', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await initializeDateFormatting('pt_BR');
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.utc(2026, 12, 18);
    final asset = PortfolioAssetEntity(
      id: 'asset_ITUB4',
      ownerId: 'uid',
      ticker: 'ITUB4',
      name: 'Itaú',
      assetClass: AssetClass.acoesBr,
      sector: 'Bancos',
      currency: CurrencyCode.brl,
      quantity: 10,
      avgPrice: 38.2,
      currentPrice: 40.75,
      fxRate: 1,
      balanceBrl: 407.5,
      investedBrl: 382,
      weightPct: 31.3,
      dy12m: 8.4,
      createdAt: now,
      updatedAt: now,
    );

    final portfolio = _MockPortfolioBloc();
    when(() => portfolio.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(assets: [asset]),
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    when(() => portfolio.close()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: portfolio),
          BlocProvider<PrivacyCubit>.value(
            value: PrivacyCubit(SharedDevicePreferences(prefs)),
          ),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: AssetsPage()),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text(AssetClass.acoesBr.label).last);
    await tester.pumpAndSettle();
    expect(find.textContaining('31,3%'), findsWidgets);
    expect(find.textContaining('31.3%'), findsNothing);
    expect(CntFormat.dateBr('2026-03-09'), '09/03/2026');

    final liveRepo = _MockLiveRepo();
    final quotesRepo = _MockQuotesRepo();
    when(
      () => liveRepo.fetchCandles(
        read: any(named: 'read'),
        symbol: any(named: 'symbol'),
        range: any(named: 'range'),
        interval: any(named: 'interval'),
      ),
    ).thenAnswer(
      (_) async => Success(
        CandleSeriesEntity(
          symbol: 'ITUB4',
          resolvedSymbol: 'ITUB4.SA',
          name: 'Itaú',
          exchange: 'B3',
          currency: 'BRL',
          range: '6mo',
          interval: '1d',
          isIntraday: false,
          fetchedAt: now,
          bars: [
            CandleBarEntity(
              time: now.millisecondsSinceEpoch ~/ 1000,
              open: 40.75,
              high: 41.1,
              low: 40.2,
              close: 40.75,
              volume: 1000,
            ),
          ],
        ),
      ),
    );
    when(() => quotesRepo.fetchQuotes(any(), read: any(named: 'read')))
        .thenAnswer(
          (_) async => Success(
            MarketQuotesBatchEntity(
              quotes: const {},
              liveCount: 0,
              requestedCount: 0,
              fetchedAt: now,
            ),
          ),
        );

    if (getIt.isRegistered<LiveMarketBloc>()) {
      await getIt.unregister<LiveMarketBloc>();
    }
    if (getIt.isRegistered<MarketSearchBloc>()) {
      await getIt.unregister<MarketSearchBloc>();
    }
    if (getIt.isRegistered<MarketReferenceBloc>()) {
      await getIt.unregister<MarketReferenceBloc>();
    }
    getIt.registerFactory<MarketReferenceBloc>(
      () => MarketReferenceBloc(LoadMarketCandles(liveRepo)),
    );
    if (getIt.isRegistered<MarketIndicesBloc>()) {
      await getIt.unregister<MarketIndicesBloc>();
    }
    getIt.registerFactory<MarketIndicesBloc>(
      () => MarketIndicesBloc(quotesRepo, MacroStripStore(prefs)),
    );
    getIt.registerFactory<LiveMarketBloc>(
      () => LiveMarketBloc(LoadMarketCandles(liveRepo)),
    );
    getIt.registerFactory<MarketSearchBloc>(() => MarketSearchBloc(quotesRepo));

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: portfolio),
          BlocProvider<PrivacyCubit>.value(
            value: PrivacyCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider<ThemeCubit>.value(
            value: ThemeCubit(SharedDevicePreferences(prefs)),
          ),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: AppMarketActions(child: LiveMarketPage())),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('40,75'), findsWidgets);
    expect(find.text('40.75'), findsNothing);
  });
}

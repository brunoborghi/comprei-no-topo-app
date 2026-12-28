import 'package:comprei_no_topo_app/app/market_actions.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_sparkline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _MockNewsFocusBloc extends Mock implements NewsFocusBloc {}

class _MockMarketSeriesBloc extends Mock implements MarketSeriesBloc {}

class _MockAiAnalystBloc extends Mock implements AiAnalystBloc {}

void main() {
  final now = DateTime.utc(2026, 12, 18);

  setUpAll(() {
    registerFallbackValue(const NewsFocusLoaded(portfolioTickers: []));
    registerFallbackValue(
      const AiMarketBriefingRequested(
        portfolioTickers: [],
        allocationSummary: {},
        headlines: [],
        focus: [],
      ),
    );
  });

  testWidgets(
    'KPI mobile sem ellipsis, sparkline à direita, manchete na borda e pager compacto',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
      final privacy = PrivacyCubit(prefs);
      addTearDown(privacy.close);

      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const summary = PortfolioSummaryEntity(
        totalBalanceBrl: 1234567.89,
        totalInvestedBrl: 1000000,
        totalProfitBrl: 234567.89,
        totalProfitPct: 23.4,
        weightedDy12mPct: 6,
        projectedAnnualDividendsBrl: 60000,
        top3ConcentrationPct: 40,
        allocations: [],
        topGainers: [],
        topLosers: [],
        topPositions: [],
      );

      await tester.pumpWidget(
        BlocProvider<PrivacyCubit>.value(
          value: privacy,
          child: MaterialApp(
            theme: CntTheme.light(),
            home: const Scaffold(
              body: ExecutiveKpiStrip(
                summary: summary,
                assetCount: 2,
                activeAlertsCount: 0,
                columns: 1,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final patrimonio = AppFormatters.brl(summary.totalBalanceBrl);
      expect(find.text(patrimonio), findsOneWidget);
      final kpiText = tester.widget<Text>(find.text(patrimonio));
      expect(kpiText.overflow, isNot(TextOverflow.ellipsis));
      expect(find.textContaining('…'), findsNothing);

      tester.view.physicalSize = const Size(1200, 900);
      final asset = PortfolioAssetEntity(
        id: 'asset_ITUB4',
        ownerId: 'uid',
        ticker: 'ITUB4',
        name: 'Itaú Unibanco',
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
        sparkline: const [38, 39, 40.2, 40.75],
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
            BlocProvider<PrivacyCubit>.value(value: privacy),
          ],
          child: MaterialApp(
            theme: CntTheme.light(),
            home: const Scaffold(body: AssetsPage()),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text(AssetClass.acoesBr.label));
      await tester.pumpAndSettle();
      final tickerRect = tester.getRect(find.text('ITUB4'));
      final sparkRect = tester.getRect(find.byType(CntSparkline));
      final balanceRect = tester.getRect(
        find
            .descendant(
              of: find.byType(ListView),
              matching: find.text(AppFormatters.brl(asset.balanceBrl)),
            )
            .last,
      );
      expect(sparkRect.left, greaterThan(tickerRect.right));
      expect(sparkRect.right, lessThanOrEqualTo(balanceRect.left + 12));
      expect(balanceRect.left - sparkRect.right, lessThan(16));
      expect(balanceRect.right, greaterThan(sparkRect.right));
      expect(balanceRect.right, greaterThan(tickerRect.right));
      final pageRect = tester.getRect(find.byType(AssetsPage));
      expect(pageRect.right - balanceRect.right, lessThan(pageRect.center.dx));

      final news = [
        NewsItemEntity(
          id: '1',
          title: 'Ibovespa',
          publisher: 'Valor',
          link: 'https://example.com/a',
          publishedAt: now,
          category: 'Macro',
          relatedTickers: const ['PETR4'],
          source: 'rss',
        ),
        NewsItemEntity(
          id: '2',
          title: 'Ibovespa fecha em alta com bancos e commodities no pregão',
          publisher: 'InfoMoney',
          link: 'https://example.com/b',
          publishedAt: now,
          category: 'Macro',
          relatedTickers: const ['ITUB4'],
          source: 'rss',
        ),
      ];
      final newsState = NewsFocusState(
        status: NewsFocusStatus.ready,
        allNews: news,
        visibleNews: news,
      );
      final newsBloc = _MockNewsFocusBloc();
      when(() => newsBloc.state).thenReturn(newsState);
      when(() => newsBloc.stream).thenAnswer((_) => Stream.value(newsState));
      when(() => newsBloc.close()).thenAnswer((_) async {});
      when(() => newsBloc.add(any())).thenReturn(null);

      final intelligence = _MockMarketSeriesBloc();
      when(() => intelligence.state).thenReturn(const MarketSeriesState());
      when(() => intelligence.stream).thenAnswer((_) => const Stream.empty());
      when(() => intelligence.close()).thenAnswer((_) async {});

      final ai = _MockAiAnalystBloc();
      when(() => ai.state).thenReturn(const AiAnalystState());
      when(() => ai.stream).thenAnswer((_) => const Stream.empty());
      when(() => ai.close()).thenAnswer((_) async {});
      when(() => ai.add(any())).thenReturn(null);

      if (getIt.isRegistered<NewsFocusBloc>()) {
        await getIt.unregister<NewsFocusBloc>();
      }
      if (getIt.isRegistered<MarketSeriesBloc>()) {
        await getIt.unregister<MarketSeriesBloc>();
      }
      if (getIt.isRegistered<AiAnalystBloc>()) {
        await getIt.unregister<AiAnalystBloc>();
      }
      getIt.registerFactory<NewsFocusBloc>(() => newsBloc);
      getIt.registerFactory<MarketSeriesBloc>(() => intelligence);
      getIt.registerLazySingleton<AiAnalystBloc>(() => ai);

      when(() => portfolio.state).thenReturn(
        const PortfolioState(
          status: PortfolioLoadStatus.ready,
          snapshot: PortfolioSnapshot(),
        ),
      );

      await tester.pumpWidget(
        AppPortfolioScope.value(
          value: portfolio,
          child: MaterialApp(
            theme: CntTheme.light(),
            home: const Scaffold(
              body: AppMarketActions(child: NewsFocusPage()),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));

      final shortTitle = tester.getTopLeft(find.text('Ibovespa'));
      final longTitle = tester.getTopLeft(
        find.text('Ibovespa fecha em alta com bancos e commodities no pregão'),
      );
      final vehicle = tester.getTopLeft(find.textContaining('Valor · '));
      final tickerChip = tester.getTopLeft(find.text('PETR4'));
      final openArticle = tester.getTopLeft(
        find.byTooltip('Ler na fonte').first,
      );
      // A primeira fica num card; as outras, na borda da página.
      expect(shortTitle.dx - longTitle.dx, closeTo(CntSpace.x5, 2));
      expect(vehicle.dx, closeTo(shortTitle.dx, 2));
      expect(tickerChip.dx, greaterThanOrEqualTo(shortTitle.dx - 1));
      expect(openArticle.dx, greaterThanOrEqualTo(shortTitle.dx - 1));
      expect(shortTitle.dx, lessThan(120));

      final pageSize = PageSizeCubit(prefs);
      addTearDown(pageSize.close);
      final items = List<String>.generate(110, (i) => 'Linha ${i + 1}');
      await tester.pumpWidget(
        BlocProvider<PageSizeCubit>.value(
          value: pageSize,
          child: MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body: CntPagedList<String>(
                items: items,
                itemBuilder: (context, item, index) => Text(item),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Página 1 de 11'), findsOneWidget);
      final pageTwo = tester.getSize(find.text('2'));
      final pageButton = tester.getSize(
        find
            .ancestor(of: find.text('2'), matching: find.byType(SizedBox))
            .first,
      );
      expect(pageButton.width, lessThan(80));
      expect(pageButton.width, greaterThanOrEqualTo(44));
      expect(pageButton.height, greaterThanOrEqualTo(44));
      final listWidth = tester.getSize(find.byType(CntPagedList<String>)).width;
      expect(pageButton.width, lessThan(listWidth / 2));
      expect(pageTwo.width, lessThan(pageButton.width));
    },
  );
}

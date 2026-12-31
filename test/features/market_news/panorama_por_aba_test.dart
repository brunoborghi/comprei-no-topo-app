import 'package:comprei_no_topo_app/app/market_actions.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/copy/platform_copy.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/panorama_split.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_remote_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Live extends Mock implements LiveMarketRepository {}

class _Series extends Mock implements MarketIntelligenceRepository {}

class _Portfolio extends Mock implements PortfolioBloc {}

class _Analyst extends Mock implements AiAnalystBloc {}

void main() {
  late List<(String, bool)> asked;
  late NewsFocusBloc news;
  late MarketSeriesBloc series;
  late _Live live;
  late _Series data;
  late CatalogRemoteSettings settings;

  setUpAll(() => registerFallbackValue(const NewsFeedQuery()));
  setUp(() {
    asked = [];
    settings = CatalogRemoteSettings(RemoteSettings.defaults);
    addTearDown(settings.close);
    void note(String name, Invocation call) =>
        asked.add((name, (call.namedArguments[#read] as MarketRead).fresh));
    live = _Live();
    data = _Series();
    when(() => live.fetchNewsFeed(any(), read: any(named: 'read')))
        .thenAnswer((call) async {
          note('news', call);
          return Success(FeedItems(const [], partial: false));
        });
    when(() => live.fetchFocusIndicators(read: any(named: 'read')))
        .thenAnswer((call) async {
          note('focus', call);
          return const Success(
            FocusBulletinEntity(indicators: [], source: '', updatedAt: ''),
          );
        });
    when(
      () => live.fetchMarketCalendar(
        tickers: any(named: 'tickers'),
        read: any(named: 'read'),
      ),
    ).thenAnswer((call) async {
      note('calendar', call);
      return const Success([]);
    });
    when(() => data.getTreasurySnapshot(read: any(named: 'read')))
        .thenAnswer((call) async {
          note('treasury', call);
          return const Success(
            TreasurySnapshotEntity(source: '', updatedAt: '', bonds: []),
          );
        });
    when(() => data.getMacroSnapshot(read: any(named: 'read')))
        .thenAnswer((call) async {
          note('macro', call);
          return const Err(NetworkFailure());
        });
    when(() => data.getInvestorFlow(any(), read: any(named: 'read')))
        .thenAnswer((call) async {
          note('flow', call);
          return const Err(NetworkFailure());
        });
    news = NewsFocusBloc(live);
    series = MarketSeriesBloc(data);
  });

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(getIt.reset);
    final portfolio = _Portfolio(), analyst = _Analyst();
    when(() => portfolio.state)
        .thenReturn(const PortfolioState(status: PortfolioLoadStatus.ready));
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    when(portfolio.close).thenAnswer((_) async {});
    when(() => analyst.state).thenReturn(const AiAnalystState());
    when(() => analyst.stream).thenAnswer((_) => const Stream.empty());
    when(analyst.close).thenAnswer((_) async {});
    getIt
      // Criados aqui para as leituras terminarem no relógio do teste.
      ..registerFactory<NewsFocusBloc>(() => NewsFocusBloc(live))
      ..registerFactory<MarketSeriesBloc>(() => MarketSeriesBloc(data))
      ..registerFactory<AiAnalystBloc>(() => analyst);
    await tester.pumpWidget(
      BlocProvider<SettingsCubit>.value(
        value: settings,
        child: AppPortfolioScope.value(
          value: portfolio,
          child: MaterialApp(
            theme: CntTheme.light(),
            home: const Scaffold(
              body: AppMarketActions(child: NewsFocusPage()),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('cada aba pede só o que mostra, na primeira vez que abre', (
    tester,
  ) async {
    await open(tester);
    await tester.pump(const Duration(seconds: 1));
    // O resumo do dia, em Notícias, usa as projeções do Focus.
    expect(asked, unorderedEquals([('news', false), ('focus', false)]));

    Future<void> select(String tab) async {
      asked.clear();
      await tester.tap(find.text(tab).first);
      await tester.pump(const Duration(seconds: 1));
    }

    await select('Tesouro e B3');
    expect(asked, unorderedEquals([('treasury', false), ('flow', false)]));
    await select('Economia');
    expect(asked, [('macro', false)]);
    await select('Calendário');
    expect(asked, [('calendar', false)]);
    for (final tab in ['Notícias', 'Tesouro e B3', 'Economia', 'Calendário']) {
      await select(tab);
      expect(asked, isEmpty, reason: tab);
    }
    // Puxar a página relê só a aba à vista, sem a guarda.
    Future<void> pull() async {
      asked.clear();
      ScreenRefresh.instance.request();
      await tester.pump(const Duration(seconds: 1));
    }

    await pull();
    expect(asked, [('calendar', true)]);
    await select('Tesouro e B3');
    await pull();
    expect(asked, unorderedEquals([('treasury', true), ('flow', true)]));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await pull();
    expect(asked, isEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    expect(asked, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('notícias desligadas: sem pedido, contagem nem Atualizar', (
    tester,
  ) async {
    settings.show(const RemoteSettings(newsEnabled: false));
    await open(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(asked, [('focus', false)]);
    expect(find.text(PlatformCopy.newsOff), findsOneWidget);
    expect(find.text('Atualizar'), findsNothing);
    expect(find.textContaining('Resultados:'), findsNothing);
    expect(find.byType(CntLeadLine), findsNothing);
    asked.clear();
    ScreenRefresh.instance.request();
    await tester.pump(const Duration(seconds: 1));
    expect(asked, [('focus', true)]);

    // O calendário não é notícia.
    await tester.tap(find.text('Calendário').first);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Atualizar'), findsOneWidget);
    await tester.tap(find.text('Notícias').first);
    await tester.pump(const Duration(seconds: 1));

    asked.clear();
    settings.show(RemoteSettings.defaults);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(asked, [('news', false)]);
    expect(find.text('Atualizar'), findsOneWidget);
    expect(find.textContaining('Resultados:'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('IA desligada: a lista ocupa a largura e o Focus não é pedido', (
    tester,
  ) async {
    settings.show(const RemoteSettings(aiEnabled: false));
    await open(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(asked, [('news', false)]);
    expect(find.byType(PanoramaSplit), findsNothing);
    expect(find.text('Resumo do dia'), findsNothing);
    settings.show(RemoteSettings.defaults);
    await tester.pump(const Duration(seconds: 1));
    expect(asked, [('news', false), ('focus', false)]);
    expect(find.byType(PanoramaSplit), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('a carteira só recarrega o que já foi aberto', () async {
    addTearDown(news.close);
    news
      ..add(const NewsFocusLoaded(portfolioTickers: ['A'], sections: {}))
      ..add(const NewsSectionOpened(NewsSection.feed));
    await pumpEventQueue();
    expect(asked, [('news', false)]);
    // Quem ainda não abriu continua à espera, e não vazio.
    expect(news.state.calendarPending, isTrue);
    news.add(const NewsFocusLoaded(portfolioTickers: ['B'], sections: {}));
    await pumpEventQueue();
    expect(asked, [('news', false), ('news', false)]);
    news.add(const NewsSectionOpened(NewsSection.calendar));
    await pumpEventQueue();
    expect(asked.last, ('calendar', false));
    news.add(const NewsFocusLoaded(portfolioTickers: ['C'], sections: {}));
    await pumpEventQueue();
    expect(asked.skip(3), [('calendar', false), ('news', false)]);
  });

  test('reabrir não repete; só atualizar pede de novo, sem a guarda', () async {
    addTearDown(news.close);
    addTearDown(series.close);
    news
      ..add(const NewsSectionOpened(NewsSection.focus))
      ..add(const NewsSectionOpened(NewsSection.focus));
    series
      ..add(const MarketSeriesRequested.opened(MarketSection.treasury))
      ..add(const MarketSeriesRequested.opened(MarketSection.treasury));
    await pumpEventQueue();
    expect(asked, unorderedEquals([('focus', false), ('treasury', false)]));
    asked.clear();
    news.add(const NewsSectionRequested(NewsSection.focus));
    series.add(const MarketSeriesRequested(MarketSection.treasury));
    await pumpEventQueue();
    expect(asked, unorderedEquals([('focus', true), ('treasury', true)]));
  });
}

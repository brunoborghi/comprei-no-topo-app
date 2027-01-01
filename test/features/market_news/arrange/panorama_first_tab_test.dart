import 'package:comprei_no_topo_app/app/market_actions.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/market_news_surfaces.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'arrange_screen.dart';

class _News extends Mock implements NewsFocusBloc {}

class _Series extends Mock implements MarketSeriesBloc {}

class _Analyst extends Mock implements AiAnalystBloc {}

class _Portfolio extends Mock implements PortfolioBloc {}

void main() {
  late GoRouter router;

  Future<ArrangedPage> open(
    WidgetTester tester,
    String location, {
    List<String>? tabs,
  }) async {
    tester.view
      ..physicalSize = const Size(1440, 1200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(getIt.reset);
    final news = _News(), series = _Series();
    final analyst = _Analyst(), portfolio = _Portfolio();
    when(() => news.state)
        .thenReturn(const NewsFocusState(status: NewsFocusStatus.ready));
    when(() => series.state).thenReturn(const MarketSeriesState());
    when(() => analyst.state).thenReturn(const AiAnalystState());
    when(() => portfolio.state)
        .thenReturn(const PortfolioState(status: PortfolioLoadStatus.ready));
    when(() => news.stream).thenAnswer((_) => const Stream.empty());
    when(() => series.stream).thenAnswer((_) => const Stream.empty());
    when(() => analyst.stream).thenAnswer((_) => const Stream.empty());
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    when(news.close).thenAnswer((_) async {});
    when(series.close).thenAnswer((_) async {});
    when(analyst.close).thenAnswer((_) async {});
    when(portfolio.close).thenAnswer((_) async {});
    getIt
      ..registerFactory<NewsFocusBloc>(() => news)
      ..registerFactory<MarketSeriesBloc>(() => series)
      ..registerLazySingleton<AiAnalystBloc>(() => analyst);
    final page = await ArrangedPage.create(
      large: {
        if (tabs != null)
          panoramaTabs.id: arrangedAs(
            panoramaTabs,
            CntLayoutForm.large,
            order: tabs,
          ),
      },
    );
    router = GoRouter(
      initialLocation: location,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => Scaffold(body: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.noticias.path,
                  builder: (_, state) => AppMarketActions(
                    child: NewsFocusPage(
                      initialSection: PanoramaSection.parse(
                        state.uri.queryParameters['tab'],
                      ),
                      initialTicker: state.uri.queryParameters['ticker'],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      page.around(
        AppPortfolioScope.value(
          value: portfolio,
          child: MaterialApp.router(
            theme: CntTheme.light(),
            routerConfig: router,
          ),
        ),
      ),
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
    return page;
  }

  String tab(WidgetTester tester) {
    final tabs = tester.widget<CntUnderlineTabs<PanoramaTab>>(
      find.byType(CntUnderlineTabs<PanoramaTab>).first,
    );
    return tabs.items.firstWhere((item) => item.id == tabs.selected).label;
  }

  String url() => '${router.routeInformationProvider.value.uri}';
  const mine = ['calendario', 'mercados', 'noticias', 'economia'];

  testWidgets('sem aba na URL abre a primeira da pessoa', (tester) async {
    await open(tester, '/noticias', tabs: mine);
    expect(tab(tester), 'Calendário');
  });

  testWidgets('sem arranjo, abre Notícias, e a URL não muda', (tester) async {
    await open(tester, '/noticias');
    expect(tab(tester), 'Notícias');
    await tapOn(tester, find.text('Economia'));
    expect(url(), '/noticias?tab=focus');
    await tapOn(tester, find.text('Notícias').first);
    expect(url(), '/noticias');
  });

  testWidgets('a aba da URL vence a ordem da pessoa', (tester) async {
    await open(tester, '/noticias?tab=focus', tabs: mine);
    expect(tab(tester), 'Economia');
  });

  testWidgets('o link de um ativo abre Notícias', (tester) async {
    await open(tester, '/noticias?ticker=VALE3', tabs: mine);
    expect(tab(tester), 'Notícias');
  });

  testWidgets('Notícias fora do começo vai à URL pelo nome', (tester) async {
    await open(tester, '/noticias', tabs: mine);
    await tapOn(tester, find.text('Notícias').first);
    expect(tab(tester), 'Notícias');
    expect(url(), '/noticias?tab=noticias');
    router.go('/noticias?tab=tesouro');
    await settle(tester);
    expect(tab(tester), 'Tesouro e B3');
    router.go('/noticias');
    await settle(tester);
    expect(tab(tester), 'Calendário');
  });

  testWidgets('mudar a ordem não troca a aba aberta', (tester) async {
    final page = await open(tester, '/noticias');
    await page.start(tester);
    await chooseIn(tester, 'Calendário', 'Mover para o início');
    await tapOn(tester, find.text('Concluir'));
    expect(tab(tester), 'Notícias');
  });
}

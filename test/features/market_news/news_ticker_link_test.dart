import 'package:comprei_no_topo_app/app/market_actions.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _News extends Mock implements NewsFocusBloc {}

class _Series extends Mock implements MarketSeriesBloc {}

class _Analyst extends Mock implements AiAnalystBloc {}

NewsItemEntity _headline(String ticker) => NewsItemEntity(
  id: ticker,
  title: 'Manchete de $ticker',
  publisher: 'Veículo fictício',
  link: 'https://example.com/$ticker',
  publishedAt: DateTime.utc(2026, 12, 30),
  category: 'Carteira',
  relatedTickers: [ticker],
  source: 'rss',
);

void main() {
  setUpAll(() {
    registerFallbackValue(const NewsFocusLoaded(portfolioTickers: []));
    registerFallbackValue(const MarketSeriesRequested.all());
  });
  tearDown(getIt.reset);

  testWidgets('o endereço com o ativo abre as notícias já filtradas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final items = [_headline('CNTA3'), _headline('CNTB3')];
    final state = NewsFocusState(
      status: NewsFocusStatus.ready,
      allNews: items,
      visibleNews: items,
    );
    final news = _News(), series = _Series(), analyst = _Analyst();
    final portfolio = _Portfolio();
    when(() => news.state).thenReturn(state);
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

    final router = GoRouter(
      routes: [
        // A moldura fica entre um endereço e outro, e a camada com ela.
        ShellRoute(
          builder: (_, _, child) => child,
          routes: [
            GoRoute(path: '/', builder: (_, _) => const Text('Início')),
            GoRoute(
              path: '/mercado',
              builder: (_, state) => Text('${state.uri}'),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    Future<void> open(String? ticker) async {
      await tester.pumpWidget(
        AppPortfolioScope.value(
          value: portfolio,
          child: MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body: AppMarketActions(
                child: NewsFocusPage(initialTicker: ticker),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 40));
      expect(tester.takeException(), isNull);
    }

    Finder of(String ticker) => find.text('Manchete de $ticker');

    await open(null);
    expect(of('CNTA3'), findsOneWidget);
    expect(of('CNTB3'), findsOneWidget);

    // A aba continua montada: o segundo link troca o ativo buscado.
    for (final (shown, hidden) in [('CNTA3', 'CNTB3'), ('CNTB3', 'CNTA3')]) {
      await open(shown);
      expect(of(shown), findsOneWidget);
      expect(of(hidden), findsNothing);
      expect(find.widgetWithText(TextField, shown), findsOneWidget);
    }

    // A busca global abre a página por cima da moldura: o link fecha tudo.
    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: portfolio,
        child: MaterialApp.router(
          theme: CntTheme.light(),
          routerConfig: router,
        ),
      ),
    );
    router.routerDelegate.navigatorKey.currentState!
        .push(
          MaterialPageRoute<void>(
            builder: (_) =>
                const Scaffold(body: AppMarketActions(child: NewsFocusPage())),
          ),
        )
        .ignore();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CntBadge, 'CNTA3').first);
    await tester.pumpAndSettle();
    expect(find.byType(NewsFocusPage), findsNothing);
    expect(find.text('/mercado?symbol=CNTA3').hitTestable(), findsOneWidget);
  });
}

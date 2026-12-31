import 'dart:async';

import 'package:comprei_no_topo_app/app/market_actions.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/dados_de_mercado_models.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/market_intelligence_models.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/macro_strip_store.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/dados_de_mercado_widgets.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/focus_charts.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_macro_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_portfolio_chips.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/cnt_app.dart';
import '../support/tap_tab.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _MockAiAnalystBloc extends Mock implements AiAnalystBloc {}

class _MockNewsFocusBloc extends Mock implements NewsFocusBloc {}

class _MockMarketSeriesBloc extends Mock implements MarketSeriesBloc {}

class _MockLiveMarketRepo extends Mock implements LiveMarketRepository {}

class _MockQuotesRepo extends Mock implements MarketQuotesRepository {}

FeedItems<NewsItemEntity> _feed(List<NewsItemEntity> items) =>
    FeedItems(items, partial: false);

void main() {
  setUpAll(() => registerFallbackValue(const NewsFeedQuery()));
  test('Boletim apresenta datas e estados das séries sem expor o contrato', () {
    expect(
      formatRateSource({
        'state': 'stale',
        'referenceDate': '2026-11-01',
        'source': 'sgs:433',
      }),
      'Desatualizado · 01/11/2026',
    );
    expect(formatRateSource({'state': 'observed'}), 'Observado');
    expect(
      formatRateSource({'state': 'new_internal_state'}),
      'Sem confirmação',
    );
  });

  final now = DateTime.utc(2026, 12, 18);
  test(
    'Feed disponível enquanto Focus e calendário continuam pendentes',
    () async {
      final repo = _MockLiveMarketRepo();
      final focus = Completer<Result<FocusBulletinEntity>>();
      final calendar = Completer<Result<List<MarketEventEntity>>>();
      when(() => repo.fetchFocusIndicators(read: any(named: 'read')))
          .thenAnswer((_) => focus.future);
      when(
        () => repo.fetchMarketCalendar(
          read: any(named: 'read'),
          tickers: any(named: 'tickers'),
          from: any(named: 'from'),
          to: any(named: 'to'),
          category: any(named: 'category'),
        ),
      ).thenAnswer((_) => calendar.future);
      final item = NewsItemModel.fromJson({
        'title': 'Notícia sem data',
        'publishedAt': 'inválida',
      }).entity;
      expect(item.publishedAt, isNull);
      when(() => repo.fetchNewsFeed(any(), read: any(named: 'read')))
          .thenAnswer((_) async => Success(_feed([item])));
      final bloc = NewsFocusBloc(repo);
      bloc.add(const NewsFocusLoaded(portfolioTickers: []));
      final ready = await bloc.stream.firstWhere(
        (s) => s.status == NewsFocusStatus.ready,
      );
      expect(ready.visibleNews.single, item);
      expect(ready.focusPending && ready.calendarPending, isTrue);
      focus.complete(const Err(ServerFailure(message: 'erro')));
      calendar.complete(const Success([]));
      final done = await bloc.stream.firstWhere(
        (s) => !s.focusPending && !s.calendarPending,
      );
      expect(done.focusFailed, isTrue);
      expect(done.calendarFailed, isFalse);
      expect(done.visibleNews.single, item);
      await bloc.close();
    },
  );
  test('late response cannot bring back cleared portfolio', () async {
    final repo = _MockLiveMarketRepo();
    final pending = Completer<Result<FeedItems<NewsItemEntity>>>();
    final started = Completer<void>();
    when(() => repo.fetchFocusIndicators(read: any(named: 'read')))
        .thenAnswer((_) async => const Err(ServerFailure(message: 'offline')));
    when(
      () => repo.fetchMarketCalendar(
        read: any(named: 'read'),
        tickers: any(named: 'tickers'),
        from: any(named: 'from'),
        to: any(named: 'to'),
        category: any(named: 'category'),
      ),
    ).thenAnswer((_) async => const Success([]));
    when(() => repo.fetchNewsFeed(any(), read: any(named: 'read')))
        .thenAnswer((call) async {
          if ((call.positionalArguments.first as NewsFeedQuery)
              .tickers
              .isNotEmpty) {
            started.complete();
            return pending.future;
          }
          return Success(_feed([]));
        });
    final bloc = NewsFocusBloc(repo);
    addTearDown(bloc.close);
    bloc.add(const NewsFocusLoaded(portfolioTickers: ['PETR4']));
    await started.future;
    final cleared = bloc.stream.firstWhere(
      (s) => s.portfolioTickers.isEmpty && s.status == NewsFocusStatus.ready,
    );
    bloc.add(const NewsFocusLoaded(portfolioTickers: []));
    await cleared;
    pending.complete(
      Success(
        _feed([
          NewsItemModel.fromJson({'title': 'Anterior'}).entity,
        ]),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.allNews, isEmpty);
    expect(bloc.state.portfolioTickers, isEmpty);
  });
  testWidgets('filter survives detail and return with direct link', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final rows = [
      for (final title in ['Resultado Alpha', 'Resultado Beta'])
        NewsItemModel.fromJson({
          'id': title,
          'title': title,
          'link': 'https://example.org/a',
        }).entity,
    ];
    await _pumpNewsPage(
      tester,
      NewsFocusState(
        status: NewsFocusStatus.ready,
        visibleNews: rows,
        allNews: rows,
      ),
    );
    final search = find.byType(EditableText).first;
    await tester.enterText(search, 'Alpha');
    await tester.pumpAndSettle();
    expect(find.text('Resultado Beta'), findsNothing);
    await tester.tap(find.text('Resultado Alpha'));
    await tester.pumpAndSettle();
    expect(find.text('Ler na fonte'), findsOneWidget);
    await tester.tap(find.byTooltip('Fechar detalhes'));
    await tester.pumpAndSettle();
    expect(find.text('Resultado Alpha'), findsOneWidget);
    expect(find.text('Resultado Beta'), findsNothing);
    await tester.enterText(search, '');
    await tester.pumpAndSettle();
    expect(find.text('Resultado Beta'), findsOneWidget);
  });
  for (final dark in [false, true]) {
    for (final width in [390.0, 1440.0]) {
      testWidgets('Detalhes sem datas válidas $width dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final news = NewsItemModel.fromJson({'title': 'Manchete sintética'})
            .entity;
        const event = MarketEventEntity(
          id: 'x',
          date: '2026-02-30',
          title: 'Evento sintético',
          category: 'Copom',
        );
        await _pumpNewsPage(
          tester,
          NewsFocusState(
            status: NewsFocusStatus.ready,
            visibleNews: [news],
            allNews: [news],
            allEvents: const [event],
            visibleEvents: const [event],
          ),
          dark: dark,
        );
        await tester.tap(find.text('Manchete sintética'));
        await tester.pumpAndSettle();
        expect(
          find.byType(BottomSheet),
          width < 768 ? findsOneWidget : findsNothing,
        );
        expect(find.text('Publicação sem data informada'), findsOneWidget);
        expect(find.text('Ler na fonte'), findsNothing);
        await tester.tap(find.byTooltip('Fechar detalhes'));
        await tester.pumpAndSettle();
        await tapTab(tester, find.text('Calendário'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Evento sintético'));
        await tester.pumpAndSettle();
        expect(find.text('Data a confirmar'), findsOneWidget);
        await tester.tap(find.byTooltip('Fechar detalhes'));
        await tester.pumpAndSettle();
        expect(find.text('Evento sintético'), findsOneWidget);
        await tapTab(tester, find.text('Notícias').first);
        await tester.pumpAndSettle();
        expect(find.text('Manchete sintética'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
  for (final dark in [false, true]) {
    for (final width in [390.0, 1200.0]) {
      for (final calendar in [false, true]) {
        testWidgets(
          'Recuperação de feed calendário=$calendar $width dark=$dark',
          (tester) async {
            tester.view.physicalSize = Size(width, 844);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final headline = NewsItemEntity(
              id: '1',
              title: 'Manchete preservada',
              publisher: 'B3',
              link: '',
              publishedAt: now,
              category: 'Macro',
              relatedTickers: const [],
              source: 'rss',
            );
            final repo = _MockLiveMarketRepo();
            var news = Completer<Result<FeedItems<NewsItemEntity>>>();
            var events = Completer<Result<List<MarketEventEntity>>>();
            when(() => repo.fetchNewsFeed(any(), read: any(named: 'read')))
                .thenAnswer((_) => news.future);
            when(() => repo.fetchFocusIndicators(read: any(named: 'read')))
                .thenAnswer(
                  (_) async => const Success(
                    FocusBulletinEntity(
                      indicators: [],
                      source: 'bcb',
                      updatedAt: '',
                    ),
                  ),
                );
            when(
              () => repo.fetchMarketCalendar(
                read: any(named: 'read'),
                tickers: any(named: 'tickers'),
                from: any(named: 'from'),
                to: any(named: 'to'),
                category: any(named: 'category'),
              ),
            ).thenAnswer((_) => events.future);

            final bloc = NewsFocusBloc(repo);
            await _pumpNewsPage(
              tester,
              const NewsFocusState(),
              newsBloc: bloc,
              dark: dark,
            );
            if (calendar) {
              await tapTab(tester, find.text('Calendário'));
              await tester.pump();
            }
            const event = MarketEventEntity(
              id: 'copom',
              date: '2026-12-08',
              title: 'Reunião do Copom',
              category: 'Copom',
            );
            // O da lista. O da frase de abertura também carrega.
            final skeleton = find.byWidgetPredicate(
              (w) => w is Column && w.key == const Key('cnt-list-skeleton'),
            );
            final content = find.text(
              calendar ? 'Reunião do Copom' : 'Manchete preservada',
            );
            final retry = find.text('Tentar de novo');
            Future<void> resolve({
              bool failed = false,
              bool empty = false,
            }) async {
              events.complete(
                failed && calendar
                    ? const Err(NetworkFailure())
                    : Success([if (!empty) event]),
              );
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 100));
              news.complete(
                failed && !calendar
                    ? const Err(NetworkFailure())
                    : Success(_feed([if (!empty) headline])),
              );
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 100));
              expect(bloc.state.calendarFailed, failed && calendar);
              expect(
                bloc.state.status == NewsFocusStatus.failure,
                failed && !calendar,
              );
            }

            Future<void> reload({bool tap = false}) async {
              events = Completer();
              news = Completer();
              if (tap) {
                await tester.ensureVisible(retry);
                await tester.pumpAndSettle();
                await tester.tap(retry);
              } else {
                bloc.add(const NewsFocusLoaded(portfolioTickers: []));
              }
              await tester.pump();
              await tester.pump(const Duration(seconds: 6));
            }

            await tester.pump(const Duration(seconds: 6));
            expect(skeleton, findsOneWidget);
            await resolve(failed: true);
            expect(skeleton, findsNothing);
            expect(retry, findsOneWidget);
            expect(find.text('Nenhum evento encontrado.'), findsNothing);
            await reload(tap: true);
            expect(skeleton, findsOneWidget);
            await resolve();
            expect(content, findsWidgets);
            await reload();
            expect(content, findsWidgets);
            expect(skeleton, findsNothing);
            await resolve(failed: true);
            expect(content, findsWidgets);
            expect(retry, findsOneWidget);
            await reload(tap: true);
            await resolve(empty: true);
            expect(retry, findsNothing);
            expect(content, findsNothing);
            expect(
              find.text(
                calendar
                    ? 'Nenhum evento encontrado.'
                    : 'Nenhuma notícia disponível no momento.',
              ),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  PortfolioAssetEntity asset({
    required String ticker,
    AssetClass assetClass = AssetClass.acoesBr,
    double price = 12,
    double daily = 1.2,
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
      currentPrice: price,
      fxRate: 1,
      balanceBrl: 120,
      investedBrl: 100,
      dailyChangePct: daily,
      createdAt: now,
      updatedAt: now,
    );
  }

  setUpAll(() {
    registerFallbackValue(const PortfolioLiveQuotesRequested());
    registerFallbackValue(
      const AiMarketBriefingRequested(
        portfolioTickers: [],
        allocationSummary: {},
        headlines: [],
        focus: [],
      ),
    );
    registerFallbackValue(const NewsFocusLoaded(portfolioTickers: []));
    registerFallbackValue(const NewsCalendarPortfolioOnlyToggled(true));
    registerFallbackValue(const NewsCalendarCategoryChanged(null));
  });

  testWidgets('FIIs escondem ações e cada FII mostra só ticker e variação', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final bloc = _MockPortfolioBloc();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(
          assets: [
            asset(ticker: 'PETR4', price: 38.4, daily: 1.5),
            asset(
              ticker: 'HGLG11',
              assetClass: AssetClass.fiis,
              price: 162.3,
              daily: -0.4,
            ),
          ],
        ),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});
    when(() => bloc.add(any())).thenReturn(null);

    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: bloc,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: LiveMarketPortfolioChips(
              selectedSymbol: 'PETR4',
              onSelectSymbol: (_) {},
              nowUtc: DateTime.utc(2026, 12, 18, 15),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('PETR4'), findsOneWidget);
    expect(find.textContaining('HGLG11'), findsOneWidget);

    await tester.tap(find.text('FIIs'));
    await tester.pump();

    expect(find.textContaining('PETR4'), findsNothing);
    expect(find.textContaining('HGLG11'), findsOneWidget);
    expect(find.textContaining(AppFormatters.brl(162.3)), findsNothing);
    expect(find.text('Variação do dia'), findsWidgets);
  });

  testWidgets('chip da carteira rotula fechamento com mercado fechado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final bloc = _MockPortfolioBloc();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(
          assets: [asset(ticker: 'PETR4', price: 38.4, daily: 1.5)],
        ),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});
    when(() => bloc.add(any())).thenReturn(null);

    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: bloc,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: LiveMarketPortfolioChips(
              selectedSymbol: 'PETR4',
              onSelectSymbol: (_) {},
              nowUtc: DateTime.utc(2026, 12, 19, 18),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('PETR4'), findsOneWidget);
    expect(find.textContaining('Mercado fechado'), findsOneWidget);
    expect(find.textContaining(AppFormatters.brl(38.4)), findsNothing);
  });

  test('Nasdaq substitui BTC e a faixa permanece ao reabrir', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await MacroStripStore(prefs)
        .write(const ['^BVSP', '^GSPC', 'USDBRL=X', 'IFIX.SA', '^IXIC']);

    final quotesRepo = _MockQuotesRepo();
    when(() => quotesRepo.fetchQuotes(any(), read: any(named: 'read')))
        .thenAnswer(
          (_) async => Success(
            MarketQuotesBatchEntity(
              quotes: const {},
              liveCount: 0,
              requestedCount: 5,
              fetchedAt: now,
            ),
          ),
        );
    final bloc = MarketIndicesBloc(quotesRepo, MacroStripStore(prefs))
      ..add(const MarketIndicesStarted());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(bloc.state.macroStripSymbols, contains('^IXIC'));
    expect(bloc.state.macroStripSymbols, isNot(contains('BTC-USD')));
    await bloc.close();

    final reopened = MarketIndicesBloc(quotesRepo, MacroStripStore(prefs))
      ..add(const MarketIndicesStarted());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(reopened.state.macroStripSymbols.last, '^IXIC');
    await reopened.close();
  });

  testWidgets('aplicar Nasdaq na faixa com o gráfico aberto atualiza o strip', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final quotesRepo = _MockQuotesRepo();
    when(() => quotesRepo.fetchQuotes(any(), read: any(named: 'read')))
        .thenAnswer((invocation) async {
          final tickers = invocation.positionalArguments.first as List<String>;
          return Success(
            MarketQuotesBatchEntity(
              quotes: {
                for (final ticker in tickers)
                  ticker: LiveQuoteEntity(
                    ticker: ticker,
                    price: 100,
                    changePct: 0.4,
                    currency: 'USD',
                    source: 'yahoo',
                    updatedAt: now,
                  ),
              },
              liveCount: tickers.length,
              requestedCount: tickers.length,
              fetchedAt: now,
            ),
          );
        });
    final bloc = MarketIndicesBloc(quotesRepo, MacroStripStore(prefs))
      ..add(const MarketIndicesStarted());
    await tester.pump();

    await tester.pumpWidget(
      BlocProvider<MarketIndicesBloc>.value(
        value: bloc,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(
            body: LiveMarketMacroStrip(
              isMobile: false,
              onSelectSymbol: _noopSymbol,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    expect(find.text('BTC'), findsWidgets);
    expect(find.text('Nasdaq'), findsNothing);

    await tester.tap(find.text('Personalizar faixa'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Nasdaq'));
    await tester.pump();
    await tester.tap(find.text('BTC').last);
    await tester.pump();
    await tester.tap(find.text('Aplicar'));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 40));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Nasdaq'), findsWidgets);
    expect(bloc.state.macroStripSymbols, contains('^IXIC'));
    expect(bloc.state.macroStripSymbols, isNot(contains('BTC-USD')));
    expect(bloc.state.indexQuotes.containsKey('^IXIC'), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('cotação nova anima só o strip', (tester) async {
    tester.view.physicalSize = const Size(1200, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var chartBuilds = 0;
    final chart = _ChartProbe(onBuild: () => chartBuilds++);
    final first = {
      '^BVSP': LiveQuoteEntity(
        ticker: '^BVSP',
        price: 131000,
        changePct: 0.4,
        currency: 'BRL',
        source: 'yahoo',
        updatedAt: now,
      ),
    };

    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: LiveMarketMacroStripPreview(
            quotes: first,
            chart: chart,
            loading: true,
          ),
        ),
      ),
    );
    expect(chartBuilds, 1);
    expect(find.text('131.000'), findsOneWidget);
    expect(find.byType(CntAreaSkeleton), findsNWidgets(4));

    final preview = tester.state<LiveMarketMacroStripPreviewState>(
      find.byType(LiveMarketMacroStripPreview),
    );
    preview.updateQuotes({
      '^BVSP': LiveQuoteEntity(
        ticker: '^BVSP',
        price: 132500,
        changePct: 1.1,
        currency: 'BRL',
        source: 'yahoo',
        updatedAt: now,
      ),
    });
    await tester.pump();

    expect(find.text('132.500'), findsOneWidget);
    expect(chartBuilds, 1);
  });

  testWidgets('segunda página de notícias no desktop mostra o próximo lote', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final news = [
      for (var i = 1; i <= 45; i++)
        NewsItemEntity(
          id: '$i',
          title: 'Manchete $i',
          publisher: 'B3',
          link: '',
          publishedAt: now,
          category: 'Macro',
          relatedTickers: const [],
          source: 'rss',
        ),
    ];

    await _pumpNewsPage(
      tester,
      NewsFocusState(
        status: NewsFocusStatus.ready,
        allNews: news,
        visibleNews: news,
      ),
    );

    expect(find.text('Notícias'), findsWidgets);
    expect(find.text('Manchete 1'), findsOneWidget);
    expect(find.text('Manchete 11'), findsNothing);
    expect(find.text('45 itens'), findsOneWidget);
    expect(find.textContaining('Resultados: 45'), findsOneWidget);
    expect(
      find.text('45'),
      findsNothing,
      reason: 'A contagem não deve deslocar as abas após o carregamento',
    );
    expect(find.text('Página 1 de 5'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Próxima página'));
    await tester.pump();
    await tester.tap(find.byTooltip('Próxima página'));
    await tester.pump();
    expect(find.text('Manchete 11'), findsOneWidget);
    expect(find.text('Manchete 1'), findsNothing);
  });

  for (final width in [320.0, 1200.0]) {
    testWidgets(
      'Focus alinha horizontes incompletos e permite trocar indicador $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        int? selected;
        await tester.pumpWidget(
          MaterialApp(
            theme: width < 400 ? CntTheme.dark() : CntTheme.light(),
            home: Scaffold(
              body: FocusIndicatorGrid(
                onSelect: (index) => selected = index,
                indicators: const [
                  FocusIndicatorEntity(
                    name: 'Selic',
                    unit: '%',
                    value2026: 11.5,
                    value2027: 10,
                    trend4Weeks: [],
                  ),
                  FocusIndicatorEntity(
                    name: 'IPCA',
                    unit: '%',
                    value2026: null,
                    value2027: 4.25,
                    trend4Weeks: [],
                  ),
                ],
              ),
            ),
          ),
        );
        expect(find.text('4,25%'), findsOneWidget);
        if (width >= 1200) {
          expect(find.text('—'), findsOneWidget);
          expect(
            tester.getTopRight(find.text('4,25%')).dx,
            closeTo(tester.getTopRight(find.text('10,00%')).dx, 1),
          );
        }
        await tester.tap(find.text('IPCA'));
        await tester.pump();
        expect(selected, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final width in [320.0, 1440.0]) {
    testWidgets('Focus vincula as áreas anuais e semanais em $width px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      String? year;
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) => FocusCharts(
                  selectedYear: year,
                  onYearChanged: (value) => setState(() => year = value),
                  indicator: const FocusIndicatorEntity(
                    name: 'PIB',
                    unit: '%',
                    value2026: null,
                    value2027: null,
                    trend4Weeks: [],
                    weekly: {
                      '2032': [(date: '2026-12-18', median: 0)],
                      '2030': [
                        (date: '2026-12-18', median: -0.2),
                        (date: '2026-12-04', median: -0.4),
                      ],
                      '2031': [],
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BarChart), findsNothing);
      expect(find.byType(LineChart), findsNWidgets(2));
      for (final chart in tester.widgetList<LineChart>(
        find.byType(LineChart),
      )) {
        expect(chart.data.lineBarsData.single.belowBarData.show, isTrue);
      }
      CntChartFrame frame(int index) =>
          tester.widget(find.byType(CntChartFrame).at(index));
      expect(frame(0).labels, ['2030', '2032']);
      expect(frame(0).series.single.at(0), -.2);
      expect(frame(1).labels.first, '04/12/2026');
      expect(frame(1).labels.last, '18/12/2026');
      expect(frame(1).series.single.at(1), isNull);
      expect(frame(1).reading(frame(1).series.single, 1), '—');
      await tester.tap(find.byTooltip('Próximo ponto').first);
      await tester.pumpAndSettle();
      expect(year, '2032');
      expect(frame(1).labels, ['18/12/2026']);
      expect(frame(1).series.single.at(0), 0);
      final history = find.byType(CntChartFrame).at(1);
      final state = tester.state(history);
      await tester.tap(
        find.descendant(
          of: find.byType(CntSegmentedTabs<String>),
          matching: find.text('2030'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(year, '2030');
      // A entrada não recomeça com o ano novo.
      expect(tester.state(history), same(state));
      expect(plotRevealed(tester, history), isTrue);
      await tester.pumpAndSettle();
      expect(frame(0).selected, 0);
      expect(frame(1).labels, hasLength(3));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Panorama preserva atalhos e separa Focus, juros, fluxo e manchetes',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      expect(PanoramaSection.noticias.path, '/noticias');
      expect(PanoramaSection.calendario.path, '/noticias?tab=calendario');
      for (final section in PanoramaSection.values) {
        expect(
          PanoramaSection.parse(Uri.parse(section.path).queryParameters['tab']),
          section,
        );
      }
      await _pumpNewsPage(
        tester,
        const NewsFocusState(status: NewsFocusStatus.ready),
        section: PanoramaSection.focus,
      );
      expect(find.text('Projeções do Boletim Focus'), findsOneWidget);
      expect(find.byType(BcbMacroAndEttjSection), findsNothing);
      expect(find.byType(AiMarketBriefingCard), findsNothing);
      await tapTab(tester, find.text('Indicadores e juros'));
      await tester.pump();
      expect(find.byType(BcbMacroAndEttjSection), findsOneWidget);
      expect(find.text('Projeções do Boletim Focus'), findsNothing);
      await tapTab(tester, find.text('Tesouro e B3'));
      await tester.pump();
      await tapTab(tester, find.text('Fluxo B3').first);
      await tester.pump();
      expect(
        tester
            .widget<TreasuryAndInvestorFlowTab>(
              find.byType(TreasuryAndInvestorFlowTab),
            )
            .section,
        TreasuryFlowSection.flow,
      );
      await tapTab(tester, find.text('Notícias').first);
      await tester.pump();
      expect(find.byType(AiMarketBriefingCard), findsOneWidget);
      await tapTab(tester, find.text('Economia'));
      await tester.pump();
      expect(find.byType(BcbMacroAndEttjSection), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Focus mostra Selic do snapshot e some 12,25', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpNewsPage(
      tester,
      const NewsFocusState(
        status: NewsFocusStatus.ready,
        focusSource: 'bcb_public',
        focusUpdatedAt: '2026-12-18T12:00:00Z',
        focusIndicators: [
          FocusIndicatorEntity(
            name: 'Selic',
            unit: '%',
            value2026: 11.5,
            value2027: 10.0,
            trend4Weeks: [],
          ),
        ],
      ),
    );

    await tapTab(tester, find.text('Economia'));
    await tester.pump();

    expect(find.textContaining('11,50'), findsWidgets);
    expect(find.textContaining('12,25'), findsNothing);
    expect(find.text('Atualizar'), findsWidgets);
  });

  testWidgets('Focus mostra os quatro horizontes do snapshot', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpNewsPage(
      tester,
      const NewsFocusState(
        status: NewsFocusStatus.ready,
        focusSource: 'bcb_public',
        focusUpdatedAt: '2026-12-18T12:00:00Z',
        focusIndicators: [
          FocusIndicatorEntity(
            name: 'Selic',
            unit: '%',
            value2026: 11.5,
            value2027: 10.0,
            value2028: 9.5,
            value2029: 9.0,
            trend4Weeks: [],
          ),
        ],
      ),
    );

    await tapTab(tester, find.text('Economia'));
    await tester.pump();

    expect(find.text('2026'), findsWidgets);
    expect(find.text('2027'), findsWidgets);
    expect(find.text('2028'), findsWidgets);
    expect(find.text('2029'), findsWidgets);
    expect(find.textContaining('9,50'), findsWidgets);
    expect(find.textContaining('9,00'), findsWidgets);
  });

  testWidgets(
    'primeira carga de notícias mostra skeleton e o refresh preserva a manchete',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final headline = NewsItemEntity(
        id: '1',
        title: 'Manchete preservada',
        publisher: 'B3',
        link: '',
        publishedAt: now,
        category: 'Macro',
        relatedTickers: const [],
        source: 'rss',
      );
      final repo = _MockLiveMarketRepo();
      final firstNews = Completer<Result<FeedItems<NewsItemEntity>>>();
      final refreshNews = Completer<Result<FeedItems<NewsItemEntity>>>();
      var newsCalls = 0;
      when(() => repo.fetchNewsFeed(any(), read: any(named: 'read')))
          .thenAnswer((_) {
            newsCalls += 1;
            return newsCalls == 1 ? firstNews.future : refreshNews.future;
          });
      when(() => repo.fetchFocusIndicators(read: any(named: 'read')))
          .thenAnswer(
            (_) async => const Success(
              FocusBulletinEntity(indicators: [], source: 'bcb', updatedAt: ''),
            ),
          );
      when(
        () => repo.fetchMarketCalendar(
          read: any(named: 'read'),
          tickers: any(named: 'tickers'),
          from: any(named: 'from'),
          to: any(named: 'to'),
          category: any(named: 'category'),
        ),
      ).thenAnswer((_) async => const Success(<MarketEventEntity>[]));

      final newsBloc = NewsFocusBloc(repo);
      await _pumpNewsPage(tester, const NewsFocusState(), newsBloc: newsBloc);
      await tester.pump();
      expect(find.byKey(const Key('cnt-list-skeleton')), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Manchete preservada'), findsNothing);

      firstNews.complete(Success(_feed([headline])));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(find.text('Manchete preservada'), findsOneWidget);

      await tester.tap(find.text('Atualizar').first);
      await tester.pump();
      expect(find.text('Manchete preservada'), findsOneWidget);
      expect(find.byKey(const Key('cnt-list-skeleton')), findsNothing);

      refreshNews.complete(Success(_feed([headline])));
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('abrir Fluxo não lista títulos do Tesouro', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final cubit = _MockMarketSeriesBloc();
    when(() => cubit.state).thenReturn(
      MarketSeriesState(
        treasury: const TreasurySnapshotEntity(
          source: 'bcb_public',
          updatedAt: '2026-12-18T12:00:00Z',
          bonds: [
            TreasuryBondEntity(
              id: 'selic-2029',
              name: 'Tesouro Selic 2029',
              category: 'Selic',
              maturityDate: '2029-03-01',
              annualRateLabel: 'Selic + 0,10%',
              annualRatePct: 0.1,
              unitPriceBrl: 14000,
              minInvestmentBrl: 140,
              liquidity: 'D+1',
              indexer: 'Selic',
            ),
          ],
        ),
        investorFlow: const InvestorFlowEntity(
          source: 'bcb_public',
          range: '30d',
          updatedAt: '2026-12-18T12:00:00Z',
          totalsMn: InvestorFlowTotalsEntity(
            foreignMn: 10,
            institutionalMn: 4,
            individualMn: -3,
            othersMn: 1,
          ),
          series: [],
        ),
      ),
    );
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => cubit.close()).thenAnswer((_) async {});

    await tester.pumpWidget(
      BlocProvider<MarketSeriesBloc>.value(
        value: cubit,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(
            body: TreasuryAndInvestorFlowTab(section: TreasuryFlowSection.flow),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Tesouro Selic 2029'), findsNothing);
    expect(find.textContaining('Fluxo de investidores na B3'), findsOneWidget);
    expect(find.text('Atualizar'), findsOneWidget);
    expect(find.text('30D'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    final initial = cubit.state;
    when(() => cubit.state).thenReturn(
      MarketSeriesState(
        treasury: TreasurySnapshotEntity(
          source: 'brapi',
          updatedAt: '2026-12-31T12:00:00Z',
          bonds: initial.treasury!.bonds,
        ),
      ),
    );
    await tester.pumpWidget(
      BlocProvider<MarketSeriesBloc>.value(
        value: cubit,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: TreasuryAndInvestorFlowTab()),
        ),
      ),
    );
    await tester.pump();
    // A reserva tem o mesmo tratamento da fonte oficial.
    expect(find.text('Registrar compra'), findsOneWidget);
    expect(find.textContaining('BRAPI · '), findsOneWidget);
    expect(find.textContaining('Dados ilustrativos'), findsNothing);
    await tester.tap(find.text('Tesouro Selic 2029'));
    await tester.pumpAndSettle();
    expect(find.text('Natureza do preço'), findsOneWidget);
    expect(find.text('01/03/2029'), findsWidgets);
  });

  test('Tesouro: motivo lido e série de referência descartada', () {
    Map<String, dynamic> body(String source, {String? reason}) => {
      'source': source,
      'updatedAt': '2026-12-31T12:00:00Z',
      'reason': ?reason,
      'bonds': source == 'unavailable'
          ? <Object>[]
          : [
              {
                'id': 'selic',
                'name': 'Tesouro Selic 2029',
                'category': 'Selic',
                'provenance': {'source': source, 'referenceDate': '2026-12-30'},
              },
            ],
    };
    final reserve = TreasurySnapshotModel.fromJson(body('brapi'));
    expect((reserve.source, reserve.reason), ('brapi', null));
    expect(reserve.bonds.single.provenance['referenceDate'], '2026-12-30');
    final off = TreasurySnapshotModel.fromJson(
      body('unavailable', reason: 'source_disabled'),
    );
    expect(off.bonds, isEmpty);
    expect(off.reason, 'source_disabled');
    // Uma API ainda não atualizada pode mandar a tabela fixa.
    expect(TreasurySnapshotModel.fromJson(body('reference')).bonds, isEmpty);
  });

  for (final (reason, message) in [
    (
      'source_unavailable',
      'As fontes do Tesouro Direto não responderam. Tente de novo em alguns minutos.',
    ),
    (
      'source_disabled',
      'A coleta do Tesouro Direto está desligada no momento.',
    ),
    (null, 'A fonte não trouxe títulos do Tesouro Direto.'),
  ]) {
    testWidgets('Tesouro vazio mostra o motivo: $reason', (tester) async {
      final bloc = _MockMarketSeriesBloc();
      when(() => bloc.state).thenReturn(
        MarketSeriesState(
          treasury: TreasurySnapshotEntity(
            source: 'unavailable',
            updatedAt: '2026-12-31T12:00:00Z',
            bonds: const [],
            reason: reason,
          ),
        ),
      );
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => bloc.close()).thenAnswer((_) async {});
      await tester.pumpWidget(
        BlocProvider<MarketSeriesBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: const Scaffold(
              body: SingleChildScrollView(child: TreasuryAndInvestorFlowTab()),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Sem títulos agora'), findsOneWidget);
      expect(find.text(message), findsOneWidget);
      // Desligada, repetir a consulta não traz títulos.
      expect(
        find.text('Tentar de novo'),
        reason == 'source_disabled' ? findsNothing : findsOneWidget,
      );
      expect(find.textContaining('ilustrativos'), findsNothing);
    });
  }

  testWidgets('calendário da carteira mantém WEGE3 e macro', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const events = [
      MarketEventEntity(
        id: 'copom',
        date: '2026-12-08',
        title: 'Reunião do Copom',
        category: 'Copom',
      ),
      MarketEventEntity(
        id: 'wege',
        date: '2026-12-15',
        title: 'Provento WEGE3',
        category: 'Datas-Com',
        ticker: 'WEGE3',
      ),
      MarketEventEntity(
        id: 'itub',
        date: '2026-12-16',
        title: 'Provento ITUB4',
        category: 'Datas-Com',
        ticker: 'ITUB4',
      ),
    ];

    var current = const NewsFocusState(
      status: NewsFocusStatus.ready,
      portfolioTickers: ['WEGE3'],
      allEvents: events,
      visibleEvents: events,
    );
    final states = StreamController<NewsFocusState>.broadcast();
    addTearDown(states.close);

    final newsBloc = _MockNewsFocusBloc();
    when(() => newsBloc.state).thenAnswer((_) => current);
    when(() => newsBloc.stream).thenAnswer((_) => states.stream);
    when(() => newsBloc.close()).thenAnswer((_) async {});
    when(() => newsBloc.add(any())).thenAnswer((invocation) {
      final event = invocation.positionalArguments.first;
      if (event is NewsCalendarPortfolioOnlyToggled) {
        final visible = event.onlyPortfolio
            ? events
                  .where(
                    (e) =>
                        e.ticker == null || e.ticker!.toUpperCase() == 'WEGE3',
                  )
                  .toList(growable: false)
            : events;
        current = NewsFocusState(
          status: NewsFocusStatus.ready,
          portfolioTickers: const ['WEGE3'],
          allEvents: events,
          visibleEvents: visible,
          calendarOnlyPortfolio: event.onlyPortfolio,
        );
        states.add(current);
      }
    });

    await _pumpNewsPage(
      tester,
      current,
      newsBloc: newsBloc,
      portfolioTickers: const ['WEGE3'],
    );

    await tapTab(tester, find.text('Calendário'));
    await tester.pump();
    expect(find.text('Provento ITUB4'), findsOneWidget);

    await tester.tap(find.text('Filtros'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Somente minha carteira'));
    await tester.pump();
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pumpAndSettle();

    expect(find.text('Provento WEGE3'), findsOneWidget);
    expect(find.text('Reunião do Copom'), findsOneWidget);
    expect(find.text('Provento ITUB4'), findsNothing);
  });

  testWidgets('calendário filtra Copom, Fed, balanços e datas-com', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const events = [
      MarketEventEntity(
        id: 'copom',
        date: '2026-12-08',
        title: 'Reunião do Copom',
        category: 'Copom',
      ),
      MarketEventEntity(
        id: 'fed',
        date: '2026-12-10',
        title: 'Reunião do FOMC',
        category: 'Fed',
      ),
      MarketEventEntity(
        id: 'balanco',
        date: '2026-12-12',
        title: 'Balanço WEGE3',
        category: 'Balanços',
        ticker: 'WEGE3',
      ),
      MarketEventEntity(
        id: 'datacom',
        date: '2026-12-15',
        title: 'Provento WEGE3',
        category: 'Datas-Com',
        ticker: 'WEGE3',
      ),
    ];

    var current = const NewsFocusState(
      status: NewsFocusStatus.ready,
      portfolioTickers: ['WEGE3'],
      allEvents: events,
      visibleEvents: events,
    );
    final states = StreamController<NewsFocusState>.broadcast();
    addTearDown(states.close);

    final newsBloc = _MockNewsFocusBloc();
    when(() => newsBloc.state).thenAnswer((_) => current);
    when(() => newsBloc.stream).thenAnswer((_) => states.stream);
    when(() => newsBloc.close()).thenAnswer((_) async {});
    when(() => newsBloc.add(any())).thenAnswer((invocation) {
      final event = invocation.positionalArguments.first;
      if (event is NewsCalendarCategoryChanged) {
        final visible = event.category == null
            ? events
            : events
                  .where((e) => e.category == event.category)
                  .toList(growable: false);
        current = NewsFocusState(
          status: NewsFocusStatus.ready,
          portfolioTickers: const ['WEGE3'],
          allEvents: events,
          visibleEvents: visible,
          selectedEventCategory: event.category,
        );
        states.add(current);
      }
    });

    await _pumpNewsPage(
      tester,
      current,
      newsBloc: newsBloc,
      portfolioTickers: const ['WEGE3'],
    );

    await tapTab(tester, find.text('Calendário'));
    await tester.pump();
    expect(find.text('Reunião do Copom'), findsOneWidget);
    expect(find.text('Reunião do FOMC'), findsOneWidget);
    expect(find.text('Balanço WEGE3'), findsOneWidget);
    expect(find.text('Provento WEGE3'), findsOneWidget);

    await tester.tap(find.text('Filtros'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fed').first);
    await tester.pump();
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('Reunião do FOMC'), findsOneWidget);
    expect(find.text('Reunião do Copom'), findsNothing);

    await tester.tap(find.text('Filtros'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Balanços').first);
    await tester.pump();
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('Balanço WEGE3'), findsOneWidget);
    expect(find.text('Reunião do FOMC'), findsNothing);

    await tester.tap(find.text('Filtros'));
    await tester.pumpAndSettle();
    expect(find.text('Datas-Com'), findsNothing);
    await tester.tap(find.text('Data-com').last);
    await tester.pump();
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('Provento WEGE3'), findsOneWidget);
    expect(find.text('Balanço WEGE3'), findsNothing);
    expect(find.text('Datas-Com'), findsNothing);

    await tester.tap(find.text('Filtros'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copom').first);
    await tester.pump();
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('Reunião do Copom'), findsOneWidget);
    expect(find.text('Provento WEGE3'), findsNothing);
  });
}

void _noopSymbol(String _) {}

class _ChartProbe extends StatelessWidget {
  const _ChartProbe({required this.onBuild});

  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild();
    return const SizedBox(key: Key('chart-probe'), height: 40);
  }
}

Future<void> _pumpNewsPage(
  WidgetTester tester,
  NewsFocusState state, {
  bool dark = false,
  NewsFocusBloc? newsBloc,
  PanoramaSection section = PanoramaSection.noticias,
  List<String> portfolioTickers = const [],
}) async {
  final portfolio = _MockPortfolioBloc();
  when(() => portfolio.state).thenReturn(
    PortfolioState(
      status: PortfolioLoadStatus.ready,
      isAuthenticated: true,
      ownerId: "fixture",
      snapshot: PortfolioSnapshot(
        assets: [
          for (final ticker in portfolioTickers)
            PortfolioAssetEntity(
              id: 'asset_$ticker',
              ownerId: 'guest',
              ticker: ticker,
              name: ticker,
              assetClass: AssetClass.acoesBr,
              sector: 'Teste',
              currency: CurrencyCode.brl,
              quantity: 10,
              avgPrice: 10,
              currentPrice: 12,
              fxRate: 1,
              balanceBrl: 120,
              investedBrl: 100,
              createdAt: DateTime.utc(2026, 12, 18),
              updatedAt: DateTime.utc(2026, 12, 18),
            ),
        ],
      ),
    ),
  );
  when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
  when(() => portfolio.close()).thenAnswer((_) async {});

  final mockNews = newsBloc ?? _MockNewsFocusBloc();
  if (newsBloc == null) {
    when(() => (mockNews as _MockNewsFocusBloc).state).thenReturn(state);
    when(() => mockNews.stream).thenAnswer((_) => Stream.value(state));
    when(() => mockNews.close()).thenAnswer((_) async {});
    when(() => mockNews.add(any())).thenReturn(null);
  }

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
  getIt.registerFactory<NewsFocusBloc>(() => mockNews);
  getIt.registerFactory<MarketSeriesBloc>(() => intelligence);
  getIt.registerLazySingleton<AiAnalystBloc>(() => ai);

  await tester.pumpWidget(
    AppPortfolioScope.value(
      value: portfolio,
      child: MaterialApp(
        theme: dark ? CntTheme.dark() : CntTheme.light(),
        home: Scaffold(
          body: AppMarketActions(child: NewsFocusPage(initialSection: section)),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 40));
}

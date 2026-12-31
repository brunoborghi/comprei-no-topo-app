import 'package:clock/clock.dart' as time_source;
import 'package:comprei_no_topo_app/app/market_actions.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/macro_strip_store.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/brazil_reference.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_reference_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/live_market_page.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/brazil_market_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_macro_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_actions.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MarketMock extends Mock implements MarketIndicesBloc {}

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _MockLiveRepo extends Mock implements LiveMarketRepository {}

class _MockQuotesRepo extends Mock implements MarketQuotesRepository {}

void main() {
  final now = DateTime.utc(2026, 12, 18);

  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });

  PortfolioAssetEntity listed({
    required String ticker,
    required double weightPct,
    AssetClass assetClass = AssetClass.acoesBr,
  }) {
    return PortfolioAssetEntity(
      id: 'asset_$ticker',
      ownerId: 'uid',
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
      weightPct: weightPct,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> registerMarket({Map<String, dynamic> clock = const {}}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final liveRepo = _MockLiveRepo();
    final quotesRepo = _MockQuotesRepo();
    when(
      () => liveRepo.fetchCandles(
        read: any(named: 'read'),
        symbol: any(named: 'symbol'),
        range: any(named: 'range'),
        interval: any(named: 'interval'),
      ),
    ).thenAnswer((invocation) async {
      final symbol = invocation.namedArguments[#symbol] as String;
      if (symbol == 'FALHA3') return const Err(NetworkFailure());
      return Success(
        CandleSeriesEntity(
          symbol: symbol,
          resolvedSymbol: symbol,
          name: symbol,
          exchange: 'B3',
          clock: clock,
          regularMarketPrice: clock.isEmpty ? null : 29.75,
          currency: 'BRL',
          range: invocation.namedArguments[#range] as String,
          interval: invocation.namedArguments[#interval] as String,
          isIntraday: false,
          fetchedAt: now,
          bars: [
            CandleBarEntity(
              time: now.millisecondsSinceEpoch ~/ 1000,
              open: 10,
              high: 11,
              low: 9,
              close: 10.5,
              volume: 1000,
            ),
          ],
        ),
      );
    });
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
  }

  Future<LiveMarketBloc> pumpMarket(
    WidgetTester tester, {
    required List<PortfolioAssetEntity> assets,
    required Size size,
    Map<String, LiveQuoteEntity> liveQuotes = const {},
    Key? pageKey,
    Widget Function(Widget)? wrap,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await SharedPreferences.getInstance();
    final portfolio = _MockPortfolioBloc();
    when(() => portfolio.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(assets: assets),
        liveQuotes: liveQuotes,
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    when(() => portfolio.close()).thenAnswer((_) async {});
    when(() => portfolio.add(any())).thenReturn(null);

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
          home: Scaffold(
            body:
                wrap?.call(LiveMarketPage(key: pageKey)) ??
                AppMarketActions(child: LiveMarketPage(key: pageKey)),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    return BlocProvider.of<LiveMarketBloc>(
      tester.element(find.byType(LiveMarketMacroStrip)),
    );
  }

  testWidgets('E07 · preço vencido fica identificado no cabeçalho real', (
    tester,
  ) async {
    await registerMarket(
      clock: const {
        'session': 'REGULAR',
        'operational': false,
        'source': 'yahoo',
        'tradedAt': '2026-12-14T16:00:00Z',
        'collectedAt': '2026-12-18T16:00:00Z',
      },
    );
    await pumpMarket(tester, assets: [], size: const Size(390, 844));
    expect(
      find.descendant(
        of: find.byKey(const Key('live-quote-validity')),
        matching: find.textContaining('Desatualizado desde'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BrazilMarketStrip),
        matching: find.textContaining('Desatualizado desde'),
      ),
      findsWidgets,
    );
    expect(find.textContaining('Cotação atualizada'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('E07 · desmontar Mercado encerra os três BLoCs da página', (
    tester,
  ) async {
    await registerMarket();
    final market = await pumpMarket(
      tester,
      assets: [],
      size: const Size(1200, 900),
    );
    final context = tester.element(find.byType(LiveMarketMacroStrip));
    final indices = context.read<MarketIndicesBloc>();
    final lookup = context.read<MarketSearchBloc>();
    lookup.add(const MarketSearchQueryChanged('PETR'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    expect(market.isClosed, isTrue);
    expect(indices.isClosed, isTrue);
    expect(lookup.isClosed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('E07 · preço antigo da carteira não encobre a série confirmada', (
    tester,
  ) async {
    final now = time_source.clock.now().toUtc();
    await registerMarket(
      clock: {
        'session': 'REGULAR',
        'operational': true,
        'source': 'yahoo',
        'tradedAt': now.toIso8601String(),
        'collectedAt': now.toIso8601String(),
      },
    );
    await pumpMarket(
      tester,
      assets: [listed(ticker: 'VALE3', weightPct: 100)],
      size: const Size(1200, 900),
      liveQuotes: {
        'VALE3': LiveQuoteEntity(
          ticker: 'VALE3',
          price: 91.23,
          currency: 'BRL',
          source: 'yahoo',
          updatedAt: now,
          clock: {
            'session': 'REGULAR',
            'operational': false,
            'tradedAt': now.subtract(const Duration(days: 2)).toIso8601String(),
            'collectedAt': now.toIso8601String(),
          },
        ),
      },
    );
    expect(find.textContaining('29,75'), findsWidgets);
    expect(find.textContaining('91,23'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('live-quote-validity')),
        matching: find.textContaining('Desatualizado desde'),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('actions preserve the owned position and the active ticker', (
    tester,
  ) async {
    await registerMarket();
    final asset = listed(ticker: 'VALE3', weightPct: 80);
    String? composed;
    PortfolioAssetEntity? opened;
    String? symbol;
    await pumpMarket(
      tester,
      assets: [asset],
      size: const Size(1200, 900),
      wrap: (child) => MarketActions(
        compose: (_, {required initialTicker, initialAssetClass}) async {
          composed = initialTicker;
        },
        openDetails: (_, {required ticker, position, price}) async {
          symbol = ticker;
          opened = position;
        },
        briefing: ({required headlines, required focusIndicators}) =>
            const SizedBox.shrink(),
        child: child,
      ),
    );
    await tester.tap(find.text('Raio-X'));
    await tester.pump();
    await tester.tap(find.text('Registrar'));
    await tester.pump();
    expect(symbol, 'VALE3');
    expect(opened, same(asset));
    expect(composed, 'VALE3');
    expect(tester.takeException(), isNull);
  });

  for (final width in [390.0, 1200.0]) {
    testWidgets('contador e restaurar escala ficam no Flutter em $width', (
      tester,
    ) async {
      await registerMarket();
      final market = await pumpMarket(
        tester,
        assets: [listed(ticker: 'VALE3', weightPct: 80)],
        size: Size(width, 900),
      );
      expect(find.text('Vela diária'), findsOneWidget);
      expect(find.byTooltip('Restaurar escala'), findsOneWidget);
      market.add(const LiveMarketStyleChanged(CntTvChartStyle.line));
      await tester.pump();
      await tester.pump();
      expect(find.text('Vela diária'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  test('símbolo inicial usa o maior peso listado ou o índice', () {
    expect(
      resolveLiveMarketStartSymbol(
        routeSymbol: null,
        assets: [
          listed(ticker: 'ITUB4', weightPct: 20),
          listed(ticker: 'VALE3', weightPct: 80),
        ],
      ),
      'VALE3',
    );
    expect(
      resolveLiveMarketStartSymbol(routeSymbol: null, assets: const []),
      '^BVSP',
    );
    expect(
      resolveLiveMarketStartSymbol(
        routeSymbol: 'PETR4',
        assets: [listed(ticker: 'VALE3', weightPct: 80)],
      ),
      'PETR4',
    );
  });

  for (final width in [390.0, 1200.0]) {
    for (final dark in [false, true]) {
      testWidgets('V08 distingue ausência de zero $width $dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final step in [-1, 0, 1, 2, 3]) {
          final bloc = _MarketMock();
          when(() => bloc.state).thenReturn(
            MarketIndicesState(
              indicesLoading: step == -1 || step == 3,
              macroStripSymbols: const ['^BVSP'],
              indexQuotes: {
                if (step > 0)
                  '^BVSP': LiveQuoteEntity(
                    ticker: '^BVSP',
                    price: 120000,
                    currency: 'BRL',
                    source: 'test',
                    updatedAt: DateTime(2025),
                    clock: const {
                      'session': 'REGULAR',
                      'tradedAt': '2025-01-01T00:00:00Z',
                      'collectedAt': '2025-01-03T00:00:00Z',
                      'operational': false,
                    },
                    changePct: step >= 2 ? 0 : null,
                  ),
              },
            ),
          );
          when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey(step),
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(
                body: BlocProvider<MarketIndicesBloc>.value(
                  value: bloc,
                  child: LiveMarketMacroStrip(
                    isMobile: width < 600,
                    onSelectSymbol: (_) {},
                  ),
                ),
              ),
            ),
          );
          expect(
            find.textContaining('%'),
            step >= 2 ? findsOneWidget : findsNothing,
          );
          expect(
            find.byKey(const Key('cnt-list-skeleton')),
            step == -1 ? findsOneWidget : findsNothing,
          );
          expect(
            find.text('Indisponível'),
            step == 0 ? findsOneWidget : findsNothing,
          );
          expect(
            find.text('Atualizar índices'),
            step == 0 ? findsOneWidget : findsNothing,
          );
          if (step > 0) {
            expect(find.textContaining('Desatualizado desde'), findsOneWidget);
          }
          if (step == 0) {
            await tester.tap(find.text('Atualizar índices'));
            verify(() => bloc.add(const LiveMarketIndicesRequested()))
                .called(1);
          }
        }
      });
    }
  }
  test('Brasil no exterior usa símbolos únicos aceitos pela API', () {
    final all = BrazilReference.groups.values.expand((group) => group);
    expect(all.length, BrazilReference.bySymbol.length);
    for (final item in all) {
      expect(item.symbol, matches(RegExp(r'^[\^A-Z0-9.=_-]{1,16}$')));
    }
    expect(BrazilReference.bySymbol['1325.T']!.format(123.4), 'JP¥ 123,40');
    expect(BrazilReference.bySymbol['^BR20']!.format(123.4), '123,40 pts');
  });

  testWidgets(
    'Brasil no exterior abre o índice em 5D e permite mudar o grupo',
    (tester) async {
      await registerMarket();
      final bloc = await pumpMarket(
        tester,
        assets: const [],
        size: const Size(1200, 900),
      );
      expect(find.text('Brasil no exterior'), findsOneWidget);
      expect(find.text('MSCI Brazil'), findsOneWidget);
      // O bloco fica abaixo do gráfico, e a escolha volta para ele.
      final reference = find.text('Dow Jones Titans 20');
      await tester.ensureVisible(reference);
      await tester.pumpAndSettle();
      await tester.tap(reference);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(bloc.state.symbol, '^BR20');
      expect(bloc.state.timeframe, CntTvTimeframe.d5);
      await tester.pumpAndSettle();
      final filter = find.byTooltip('Filtrar referências internacionais');
      expect(
        tester.getRect(find.byKey(const Key('live-market-candlestick'))).top,
        greaterThan(0),
      );
      await tester.ensureVisible(filter);
      await tester.pumpAndSettle();
      await tester.tap(filter);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Setores ·'));
      await tester.pumpAndSettle();
      expect(find.text('Financeiro'), findsOneWidget);
      expect(find.text('Consumo básico'), findsOneWidget);
      expect(find.text('Energia'), findsNothing);
      await tester.tap(find.byTooltip('Próxima página'));
      await tester.pump();
      expect(find.text('Energia'), findsOneWidget);
      expect(bloc.state.symbol, '^BR20');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Referência internacional traz o gráfico de volta no celular', (
    tester,
  ) async {
    await registerMarket();
    final bloc = await pumpMarket(
      tester,
      assets: const [],
      size: const Size(360, 780),
    );
    final card = find.text('MSCI Brazil');
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(bloc.state.symbol, '^907600-USD-STRD');
    expect(
      tester
          .getTopLeft(
            find.byKey(const ValueKey<String>('live-market-candlestick')),
          )
          .dy,
      inInclusiveRange(0, 280),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mercado abre no maior peso e no índice sem carteira', (
    tester,
  ) async {
    await registerMarket();
    final withWallet = await pumpMarket(
      tester,
      assets: [
        listed(ticker: 'ITUB4', weightPct: 25),
        listed(ticker: 'VALE3', weightPct: 75),
      ],
      size: const Size(1200, 900),
      pageKey: const ValueKey('wallet'),
    );
    expect(withWallet.state.symbol, 'VALE3');
    expect(find.textContaining('VALE3'), findsWidgets);

    await registerMarket();
    final empty = await pumpMarket(
      tester,
      assets: const [],
      size: const Size(1200, 900),
      pageKey: const ValueKey('empty'),
    );
    expect(empty.state.symbol, '^BVSP');
  });

  testWidgets('carteira lateral filtra por classe sem empurrar o gráfico', (
    tester,
  ) async {
    await registerMarket();
    final market = await pumpMarket(
      tester,
      assets: [
        listed(ticker: 'PETR4', weightPct: 80),
        listed(ticker: 'HGLG11', weightPct: 20, assetClass: AssetClass.fiis),
      ],
      size: const Size(1440, 960),
    );
    final rail = find.byKey(const Key('live-market-watchlist'));
    final chart = find.byKey(const Key('live-market-candlestick'));
    expect(tester.getRect(rail).left, greaterThan(tester.getRect(chart).right));
    await tester.tap(find.byTooltip('Filtrar carteira por classe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('FIIs'));
    await tester.pumpAndSettle();
    expect(market.state.symbol, 'HGLG11');
    expect(
      find.descendant(of: rail, matching: find.text('PETR4')),
      findsNothing,
    );
    expect(
      find.descendant(of: rail, matching: find.text('HGLG11')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('falha na troca de ticker oculta as velas do ativo anterior', (
    tester,
  ) async {
    await registerMarket();
    final market = await pumpMarket(
      tester,
      assets: [listed(ticker: 'PETR4', weightPct: 100)],
      size: const Size(390, 844),
    );
    expect(find.textContaining('Última vela'), findsOneWidget);
    market.add(const LiveMarketSymbolRequested(symbol: 'FALHA3'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(market.state.status, LiveMarketStatus.failure);
    expect(find.textContaining('Última vela'), findsNothing);
    expect(find.text('Tentar de novo'), findsOneWidget);
    expect(market.state.refreshFailed, isTrue);
    expect(find.textContaining('Atualiza a cada'), findsNothing);
    expect(find.textContaining('Sem atualização'), findsNothing);
    expect(find.textContaining('TradingView v5'), findsNothing);
    // A retry in progress must not look like a recovered connection.
    market.add(const LiveMarketSymbolRequested(symbol: 'FALHA3'));
    await tester.pump();
    expect(market.state.refreshFailed, isTrue);
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('candlestick mobile aparece sem rolagem longa', (tester) async {
    await registerMarket();
    await pumpMarket(
      tester,
      assets: [listed(ticker: 'VALE3', weightPct: 100)],
      size: const Size(390, 844),
    );

    final chart = tester.getRect(
      find.byKey(const ValueKey<String>('live-market-candlestick')),
    );
    expect(chart.top, lessThan(220));
    expect(chart.bottom, lessThanOrEqualTo(844));
    expect(chart.height, greaterThan(200));

    final style = tester.getRect(find.text('Velas'));
    final indicators = tester.getRect(find.text('Indicadores'));
    expect(indicators.center.dy, closeTo(style.center.dy, 1));
    expect(indicators.left, greaterThan(style.right));
    expect(style.top, greaterThan(chart.bottom));
    final search = tester.getRect(find.byType(TextField));
    expect(search.top, greaterThan(chart.top));
    final refresh = find.text('Atualiza a cada 60 s');
    await tester.ensureVisible(refresh);
    await tester.pump();
    await tester.tap(refresh);
    await tester.pump();
    expect(find.text('Pausado · Retomar'), findsOneWidget);
    await tester.tap(find.text('Pausado · Retomar'));
    await tester.pump();
    expect(refresh, findsOneWidget);
  });

  testWidgets('fora da B3, o intervalo do gráfico é do usuário', (
    tester,
  ) async {
    await registerMarket();
    await pumpMarket(
      tester,
      assets: [listed(ticker: 'AAPL', weightPct: 100)],
      size: const Size(1440, 900),
    );
    expect(find.text('Atualiza a cada 60 s'), findsOneWidget);
    await tester.tap(find.byTooltip('Opções do gráfico'));
    await tester.pumpAndSettle();
    for (final option in ['15 s', '30 s', '60 s']) {
      expect(find.text(option), findsOneWidget);
    }
    await tester.tap(find.text('30 s'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Fechar painel'));
    await tester.pumpAndSettle();
    expect(find.text('Atualiza a cada 30 s'), findsOneWidget);
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets('cabeçalho tem um horário e as opções guardam o resto $width', (
      tester,
    ) async {
      final now = time_source.clock.now().toUtc().toIso8601String();
      await registerMarket(
        clock: {
          'session': 'REGULAR',
          'operational': true,
          'source': 'brapi',
          'tradedAt': now,
          'collectedAt': now,
        },
      );
      final market = await pumpMarket(
        tester,
        assets: [listed(ticker: 'VALE3', weightPct: 100)],
        size: Size(width, 900),
      );
      expect(find.textContaining('Preço de '), findsOneWidget);
      expect(find.textContaining('brapi'), findsNothing);
      expect(find.textContaining('consultada em'), findsNothing);
      expect(find.text('15s'), findsNothing);
      expect(find.text('EMA 9'), findsNothing);
      await tester.tap(find.byTooltip('Opções do gráfico'));
      await tester.pumpAndSettle();
      // O intervalo da B3 é o da fonte: sem escolha.
      expect(find.text('Atualizar o preço a cada'), findsNothing);
      expect(find.text('Sobre esta cotação'), findsOneWidget);
      expect(find.text('brapi'), findsOneWidget);
      await tester.tap(find.byTooltip('Fechar painel'));
      await tester.pumpAndSettle();
      expect(find.text('Atualiza a cada 60 s'), findsOneWidget);

      final series = market.state.series;
      final indicators = find.text('Indicadores');
      await tester.ensureVisible(indicators);
      await tester.pumpAndSettle();
      await tester.tap(indicators);
      await tester.pumpAndSettle();
      final rsi = find.text('Força relativa (RSI)');
      await tester.ensureVisible(rsi);
      final before = market.state.indicators.rsi;
      await tester.tap(rsi);
      await tester.pumpAndSettle();
      expect(market.state.indicators.rsi, !before);
      expect(market.state.status, LiveMarketStatus.ready);
      expect(market.state.series, same(series));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a busca solta o ponteiro do gráfico e Enter abre o código', (
    tester,
  ) async {
    await registerMarket();
    final market = await pumpMarket(
      tester,
      assets: [listed(ticker: 'VALE3', weightPct: 100)],
      size: const Size(1440, 1200),
    );
    bool covered() => tester
        .widget<CntTradingViewChart>(find.byType(CntTradingViewChart))
        .disablePointerEvents;
    expect(covered(), isFalse);
    await tester.enterText(find.byType(TextField), 'petr4');
    await tester.pump();
    await tester.pump();
    expect(covered(), isTrue, reason: 'a lista aberta fica sobre o gráfico');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(market.state.symbol, 'PETR4');
    expect(covered(), isFalse);
    expect(tester.takeException(), isNull);
  });

  for (final (width, scale) in [(320.0, 2.0), (390.0, 1.0), (1024.0, 1.5)]) {
    testWidgets('Mercado cabe em $width com texto a $scale, e em tela cheia', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await registerMarket();
      await pumpMarket(
        tester,
        assets: [listed(ticker: 'VALE3', weightPct: 100)],
        size: Size(width, 1400),
      );
      expect(tester.takeException(), isNull);
      final expand = find.byTooltip('Tela cheia');
      await tester.ensureVisible(expand);
      await tester.pumpAndSettle();
      await tester.tap(expand);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Sair da tela cheia'), findsOneWidget);
      expect(find.byType(LiveMarketMacroStrip), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}

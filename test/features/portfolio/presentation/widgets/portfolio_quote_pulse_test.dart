import 'dart:async';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/core/contracts/screen_reload.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_quote_pulse.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockPortfolioRepository extends Mock implements PortfolioRepository {}

class _MockMarketQuotesRepository extends Mock
    implements MarketQuotesRepository {}

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

void main() {
  late _MockPortfolioRepository portfolioRepo;
  late _MockMarketQuotesRepository marketRepo;
  const valuationService = PortfolioValuationService();
  const curveEngine = CustomCurveEngine();
  final now = DateTime.utc(2026, 12, 18);
  var fetchCount = 0;
  var nextPrice = 40.0;
  var nextChange = 3.2;

  final sampleAsset = PortfolioAssetEntity(
    id: 'asset_ITUB4',
    ownerId: 'guest',
    ticker: 'ITUB4',
    name: 'Itaú Unibanco',
    assetClass: AssetClass.acoesBr,
    sector: 'Financeiro',
    currency: CurrencyCode.brl,
    quantity: 100,
    avgPrice: 30.0,
    currentPrice: 30.0,
    fxRate: 1.0,
    balanceBrl: 3000.0,
    investedBrl: 3000.0,
    dy12m: 7.0,
    createdAt: now,
    updatedAt: now,
  );
  final sampleSnapshot = PortfolioSnapshot(assets: [sampleAsset]);

  PortfolioBloc buildBloc() => PortfolioBloc(
    portfolioRepo,
    marketRepo,
    valuationService,
    RecordTransactionUseCase(portfolioRepo, valuationService, curveEngine),
    SaveClassTargetsUseCase(portfolioRepo),
    PortfolioCommandCoordinator(),
  );

  setUpAll(() {
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });

  setUp(() {
    fetchCount = 0;
    nextPrice = 40.0;
    nextChange = 3.2;
    portfolioRepo = _MockPortfolioRepository();
    marketRepo = _MockMarketQuotesRepository();
    when(() => marketRepo.fetchQuotes(any())).thenAnswer((_) async {
      fetchCount += 1;
      return Success(
        MarketQuotesBatchEntity(
          quotes: {
            'ITUB4': LiveQuoteEntity(
              clock: {
                'operational': true,
                'previousClose': nextPrice / (1 + nextChange / 100),
              },
              ticker: 'ITUB4',
              price: nextPrice,
              changePct: nextChange,
              currency: 'BRL',
              source: 'brapi',
              updatedAt: now,
            ),
          },
          liveCount: 1,
          requestedCount: 1,
          fetchedAt: now,
        ),
      );
    });
  });

  final large = PortfolioSnapshot(
    assets: [
      for (var i = 0; i < 130; i++)
        sampleAsset.copyWith(id: 'asset_$i', ticker: 'AAA$i'),
    ],
  );
  final slow = Completer<void>();
  final batches = <List<String>>[];
  blocTest<PortfolioBloc, PortfolioState>(
    'logout durante o primeiro lote cancela os demais e libera a sessão B',
    build: () {
      when(() => marketRepo.fetchQuotes(any())).thenAnswer((call) async {
        final batch = call.positionalArguments.first as List<String>;
        batches.add(batch);
        if (batches.length == 1) await slow.future;
        return Success(
          MarketQuotesBatchEntity(
            quotes: const {},
            liveCount: 0,
            requestedCount: batch.length,
            fetchedAt: now,
          ),
        );
      });
      when(
        () => portfolioRepo.watchPortfolio(ownerId: 'B', isAuthenticated: true),
      ).thenAnswer((_) => Stream.value(sampleSnapshot));
      return buildBloc();
    },
    seed: () => PortfolioState(
      ownerId: 'A',
      isAuthenticated: true,
      status: PortfolioLoadStatus.ready,
      snapshot: large,
      summary: valuationService.computeSummary(large),
    ),
    act: (bloc) async {
      bloc.add(const PortfolioLiveQuotesRequested());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const PortfolioLiveQuotesRequested());
      await Future<void>.delayed(Duration.zero);
      expect(batches, hasLength(1));
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'guest',
          isAuthenticated: false,
          clearOnly: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'B',
          isAuthenticated: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      slow.complete();
      await Future<void>.delayed(Duration.zero);
    },
    verify: (bloc) {
      expect(bloc.state.ownerId, 'B');
      expect(batches, hasLength(2));
      expect(batches.first, hasLength(100));
      expect(batches.last, contains('ITUB4'));
      expect(batches.last.where((e) => e.startsWith('AAA')), isEmpty);
    },
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'segundo tick de cotação reaplica preço e variação diária',
    build: buildBloc,
    seed: () => PortfolioState(
      status: PortfolioLoadStatus.ready,
      snapshot: sampleSnapshot,
      summary: valuationService.computeSummary(sampleSnapshot),
    ),
    act: (bloc) async {
      bloc.add(const PortfolioLiveQuotesRequested());
      await Future<void>.delayed(Duration.zero);
      nextPrice = 42.5;
      nextChange = 5.1;
      bloc.add(const PortfolioLiveQuotesRequested());
    },
    verify: (bloc) {
      expect(fetchCount, 2);
      expect(
        bloc.state.snapshot.assets.first.currentPrice,
        closeTo(42.5, 0.01),
      );
      expect(
        bloc.state.snapshot.assets.first.priceChangePct,
        closeTo(5.1, 0.01),
      );
    },
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'Fechamento anterior alimenta ranking sem reavaliar saldo e sem reter ausentes',
    build: buildBloc,
    seed: () => PortfolioState(
      status: PortfolioLoadStatus.ready,
      snapshot: PortfolioSnapshot(
        assets: [
          sampleAsset.copyWith(dailyChangePct: -7, priceChangePct: -7),
          sampleAsset.copyWith(
            id: 'missing',
            ticker: 'PETR4',
            dailyChangePct: 8,
            priceChangePct: 8,
          ),
          sampleAsset.copyWith(
            id: 'no-base',
            ticker: 'VALE3',
            dailyChangePct: 9,
            priceChangePct: 9,
          ),
        ],
      ),
      liveQuotes: {
        'PETR4': LiveQuoteEntity(
          ticker: 'PETR4',
          price: 108,
          currency: 'BRL',
          source: 'yahoo',
          updatedAt: now,
          changePct: 8,
          clock: const {'previousClose': 100},
        ),
      },
      summary: valuationService.computeSummary(sampleSnapshot),
    ),
    act: (bloc) {
      when(() => marketRepo.fetchQuotes(any())).thenAnswer(
        (_) async => Success(
          MarketQuotesBatchEntity(
            quotes: {
              'ITUB4': LiveQuoteEntity(
                ticker: 'ITUB4',
                price: 42,
                currency: 'BRL',
                source: 'yahoo',
                updatedAt: now,
                changePct: 5,
                clock: const {
                  'operational': false,
                  'session': 'CLOSED',
                  'previousClose': 40,
                },
              ),
              'VALE3': LiveQuoteEntity(
                ticker: 'VALE3',
                price: 10,
                currency: 'BRL',
                source: 'yahoo',
                updatedAt: now,
                changePct: 25,
                clock: const {'operational': false, 'previousClose': null},
              ),
            },
            requestedCount: 3,
            liveCount: 0,
            fetchedAt: now,
          ),
        ),
      );
      bloc.add(const PortfolioLiveQuotesRequested());
    },
    verify: (bloc) {
      expect(bloc.state.summary!.topGainers.single.ticker, 'ITUB4');
      expect(bloc.state.summary!.topGainers.single.dailyChangePct, 5);
      expect(bloc.state.summary!.topLosers, isEmpty);
      expect(bloc.state.snapshot.assets.first.balanceBrl, 3000);
      expect(bloc.state.snapshot.assets.last.dailyChangePct, isNull);
      expect(bloc.state.liveQuotes.containsKey('PETR4'), isFalse);
    },
  );

  final wallet = PortfolioSnapshot(
    assets: [
      sampleAsset,
      sampleAsset.copyWith(
        id: 'btc',
        ticker: 'BTC',
        assetClass: AssetClass.cripto,
      ),
    ],
  );
  final partial = <List<String>>[];
  blocTest<PortfolioBloc, PortfolioState>(
    'pedido de um mercado leva só os ativos dele e guarda as outras cotações',
    build: () {
      partial.clear();
      when(() => marketRepo.fetchQuotes(any())).thenAnswer((call) async {
        final batch = call.positionalArguments.first as List<String>;
        partial.add(batch);
        return Success(
          MarketQuotesBatchEntity(
            quotes: {
              for (final symbol in batch)
                symbol: LiveQuoteEntity(
                  ticker: symbol,
                  price: 10.0 * partial.length,
                  currency: 'BRL',
                  source: 'brapi',
                  updatedAt: now,
                  clock: const {'operational': true},
                ),
            },
            liveCount: batch.length,
            requestedCount: batch.length,
            fetchedAt: now,
          ),
        );
      });
      return buildBloc();
    },
    seed: () => PortfolioState(
      status: PortfolioLoadStatus.ready,
      snapshot: wallet,
      summary: valuationService.computeSummary(wallet),
    ),
    act: (bloc) async {
      bloc.add(const PortfolioLiveQuotesRequested());
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        const PortfolioLiveQuotesRequested(
          markets: {MarketKind.crypto},
          symbols: ['ETH-USD', '^IXIC'],
        ),
      );
    },
    verify: (bloc) {
      expect(partial, hasLength(2));
      expect(partial.first, containsAll(['ITUB4', 'BTC', '^BVSP', 'IFIX.SA']));
      expect(partial.last, ['BTC', 'ETH-USD']);
      expect(bloc.state.liveQuotes['ITUB4']?.price, 10);
      expect(bloc.state.liveQuotes['BTC']?.price, 20);
      expect(bloc.state.isLiveMarketConnected, isTrue);
    },
  );

  test('60 tickers saem em um pedido HTTP', () async {
    final uris = <Uri>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            uris.add(options.uri);
            handler.resolve(
              Response<Object>(
                requestOptions: options,
                statusCode: 200,
                data: const <String, dynamic>{'quotes': <String, dynamic>{}},
              ),
            );
          },
        ),
      );
    await MarketRemoteDataSourceImpl(dio)
        .fetchQuotes([for (var i = 0; i < 60; i++) 'TICK$i']);
    expect(uris, hasLength(1));
    expect(uris.single.queryParameters['tickers']?.split(','), hasLength(60));
  });

  testWidgets('a releitura da tela traz a carteira e, depois, as cotações', (
    tester,
  ) async {
    final events = <String>[];
    when(
      () => portfolioRepo.watchPortfolio(ownerId: 'A', isAuthenticated: true),
    ).thenAnswer((_) {
      events.add('carteira');
      return Stream.value(sampleSnapshot);
    });
    when(() => marketRepo.fetchQuotes(any())).thenAnswer((_) async {
      events.add('cotações');
      return Success(
        MarketQuotesBatchEntity(
          quotes: const {},
          liveCount: 0,
          requestedCount: 0,
          fetchedAt: now,
        ),
      );
    });
    final bloc = buildBloc()
      ..add(
        const PortfolioSubscriptionRequested(
          ownerId: 'A',
          isAuthenticated: true,
        ),
      );
    addTearDown(bloc.close);
    late ScreenReload reload;
    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: bloc,
        child: Builder(
          builder: (context) {
            reload = context.read<ScreenReload>();
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    events.clear();
    await reload.reload();
    await tester.pumpAndSettle();
    expect(events, ['carteira', 'cotações']);
    expect(bloc.state.ownerId, 'A');
  });

  testWidgets('pulse dispara cotação no intervalo e pausa em background', (
    tester,
  ) async {
    final bloc = _MockPortfolioBloc();
    final controller = StreamController<PortfolioState>.broadcast();
    addTearDown(controller.close);
    when(() => bloc.state).thenReturn(const PortfolioState());
    when(() => bloc.stream).thenAnswer((_) => controller.stream);
    when(() => bloc.close()).thenAnswer((_) async {});
    var quoteRequests = 0;
    when(() => bloc.add(any())).thenAnswer((invocation) {
      if (invocation.positionalArguments.first
          is PortfolioLiveQuotesRequested) {
        quoteRequests += 1;
      }
    });

    await tester.pumpWidget(
      MaterialApp(
        home: AppPortfolioScope.value(
          value: bloc,
          child: const PortfolioQuotePulse(child: SizedBox.shrink()),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 60));
    expect(quoteRequests, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(minutes: 3));
    expect(quoteRequests, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(quoteRequests, 2);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

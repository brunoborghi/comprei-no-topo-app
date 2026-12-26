import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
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
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_quote_pulse.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
      for (var i = 0; i < 30; i++)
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
      expect(batches.first, hasLength(25));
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
        home: BlocProvider<PortfolioBloc>.value(
          value: bloc,
          child: const PortfolioQuotePulse(
            interval: Duration(milliseconds: 40),
            child: SizedBox.shrink(),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 40));
    expect(quoteRequests, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(milliseconds: 120));
    expect(quoteRequests, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(quoteRequests, 2);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

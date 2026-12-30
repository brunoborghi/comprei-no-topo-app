import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPortfolioRepository extends Mock implements PortfolioRepository {}

class _MockMarketQuotesRepository extends Mock
    implements MarketQuotesRepository {}

void main() {
  late _MockPortfolioRepository portfolioRepo;
  late _MockMarketQuotesRepository marketRepo;
  const valuationService = PortfolioValuationService();
  const curveEngine = CustomCurveEngine();
  final now = DateTime.utc(2026, 12, 18);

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

  setUp(() {
    portfolioRepo = _MockPortfolioRepository();
    marketRepo = _MockMarketQuotesRepository();
    when(() => marketRepo.fetchQuotes(any())).thenAnswer(
      (_) async => Success(
        MarketQuotesBatchEntity(
          quotes: const {},
          liveCount: 0,
          requestedCount: 0,
          fetchedAt: now,
        ),
      ),
    );
  });

  PortfolioBloc buildPortfolioBloc() => PortfolioBloc(
    portfolioRepo,
    marketRepo,
    valuationService,
    RecordTransactionUseCase(portfolioRepo, valuationService, curveEngine),
    SaveClassTargetsUseCase(portfolioRepo),
    PortfolioCommandCoordinator(),
  );

  group('PortfolioBloc', () {
    Future<PortfolioBloc> opened(
      Stream<PortfolioSnapshot> Function() read,
    ) async {
      when(
        () => portfolioRepo.watchPortfolio(
          ownerId: any(named: 'ownerId'),
          isAuthenticated: true,
        ),
      ).thenAnswer((_) => read());
      final bloc = buildPortfolioBloc();
      addTearDown(bloc.close);
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'u',
          isAuthenticated: true,
        ),
      );
      await pumpEventQueue();
      return bloc;
    }

    test('guarda a hora da última leitura que deu certo', () async {
      var fails = false;
      final before = DateTime.now();
      final bloc = await opened(
        () => fails ? Stream.error('fora') : Stream.value(sampleSnapshot),
      );
      final readAt = bloc.state.lastReadAt!;
      expect(readAt.isBefore(before), isFalse);
      expect(readAt.isAfter(DateTime.now()), isFalse);

      // As cotações têm a hora delas.
      bloc.add(const PortfolioLiveQuotesRequested());
      await pumpEventQueue();
      expect(bloc.state.lastReadAt, readAt);

      fails = true;
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'u',
          isAuthenticated: true,
        ),
      );
      await pumpEventQueue();
      expect(bloc.state.readFailed, isTrue);
      expect(bloc.state.lastReadAt, readAt);

      // Outra conta não herda a hora.
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'outra',
          isAuthenticated: true,
        ),
      );
      await pumpEventQueue();
      expect(bloc.state.readFailed, isTrue);
      expect(bloc.state.lastReadAt, isNull);
    });

    test('a leitura que vem com a escrita também conta', () async {
      final bloc = await opened(() => Stream.value(sampleSnapshot));
      final readAt = bloc.state.lastReadAt!;
      when(
        () => portfolioRepo.reconcilePortfolio(
          ownerId: 'u',
          isAuthenticated: true,
        ),
      ).thenAnswer((_) async => Success(sampleSnapshot));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const PortfolioReconcileRequested());
      await pumpEventQueue();
      expect(bloc.state.lastReadAt!.isAfter(readAt), isTrue);
    });

    test('a mesma falha ao salvar produto avisa em cada tentativa', () async {
      final product = CustomProductEntity(
        id: 'custom-CDB',
        ownerId: 'u',
        code: 'CDB',
        name: 'CDB',
        category: 'CDB',
        institution: 'Banco',
        taxRegime: 'Isento',
        curveType: YieldCurveType.prefixado,
        rateValue: 10,
        createdAt: now,
        updatedAt: now,
      );
      final bloc = await opened(() => Stream.value(sampleSnapshot));
      when(
        () => portfolioRepo.upsertCustomProduct(
          ownerId: 'u',
          isAuthenticated: true,
          product: product,
        ),
      ).thenAnswer(
        (_) async => const Err(ServerFailure(message: 'Produto rejeitado.')),
      );
      var ended = 0;
      final sub = bloc.stream.listen((state) {
        if (state.errorMessage != null) ended++;
      });
      addTearDown(sub.cancel);
      for (final attempt in [1, 2]) {
        bloc.add(PortfolioCustomProductSaved(product));
        await pumpEventQueue();
        expect(ended, attempt);
      }
    });

    test('metas salvas avisam com o texto aprovado', () async {
      const goals = {AssetClass.acoesBr: 100.0};
      final bloc = await opened(() => Stream.value(sampleSnapshot));
      when(
        () => portfolioRepo.saveClassTargets(
          ownerId: 'u',
          isAuthenticated: true,
          targets: goals,
          targetRevision: 0,
        ),
      ).thenAnswer((_) async => const Success(goals));
      bloc.add(const PortfolioClassTargetsSaved(goals));
      await pumpEventQueue();
      expect(bloc.state.feedbackMessage, 'Metas salvas');
    });

    test(
      'grava alocação autenticada apenas após confirmação do repositório',
      () async {
        const goals = {AssetClass.acoesBr: 65.0, AssetClass.fiis: 35.0};
        when(
          () => portfolioRepo.saveClassTargets(
            ownerId: 'u',
            isAuthenticated: true,
            targets: goals,
            targetRevision: 0,
          ),
        ).thenAnswer((_) async => const Success(goals));
        when(
          () =>
              portfolioRepo.watchPortfolio(ownerId: 'u', isAuthenticated: true),
        ).thenAnswer((_) => Stream.value(sampleSnapshot));
        final bloc = buildPortfolioBloc();
        bloc.add(
          const PortfolioSubscriptionRequested(
            ownerId: 'u',
            isAuthenticated: true,
          ),
        );
        await bloc.stream.firstWhere(
          (s) => s.status == PortfolioLoadStatus.ready,
        );
        bloc.add(const PortfolioClassTargetsSaved(goals));
        final done = await bloc.stream.firstWhere(
          (s) => s.snapshot.classTargets[AssetClass.acoesBr] == 65,
        );
        expect(done.savingTargets, false);
        expect(done.targetsError, isNull);
        verify(
          () => portfolioRepo.saveClassTargets(
            ownerId: 'u',
            isAuthenticated: true,
            targets: goals,
            targetRevision: 0,
          ),
        ).called(1);
        await bloc.close();
      },
    );
    blocTest<PortfolioBloc, PortfolioState>(
      'subscribes to portfolio stream and computes summary KPIs',
      build: () {
        when(
          () => portfolioRepo.watchPortfolio(
            ownerId: 'guest',
            isAuthenticated: false,
          ),
        ).thenAnswer((_) => Stream.value(sampleSnapshot));
        return buildPortfolioBloc();
      },
      act: (bloc) => bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'guest',
          isAuthenticated: false,
        ),
      ),
      expect: () => [
        isA<PortfolioState>().having(
          (s) => s.status,
          'status',
          PortfolioLoadStatus.loading,
        ),
        isA<PortfolioState>()
            .having((s) => s.status, 'status', PortfolioLoadStatus.ready)
            .having(
              (s) => s.summary?.totalBalanceBrl,
              'totalBalanceBrl',
              closeTo(3000.0, 0.01),
            ),
        isA<PortfolioState>().having(
          (s) => s.status,
          'status',
          PortfolioLoadStatus.refreshing,
        ),
        isA<PortfolioState>()
            .having((s) => s.status, 'status', PortfolioLoadStatus.ready)
            .having(
              (s) => s.summary?.totalBalanceBrl,
              'totalBalanceBrl',
              closeTo(3000.0, 0.01),
            ),
      ],
    );

    for (final operational in [true, false]) {
      blocTest<PortfolioBloc, PortfolioState>(
        'revalues only operational quotes · operational=$operational',
        build: () {
          when(() => marketRepo.fetchQuotes(any())).thenAnswer(
            (_) async => Success(
              MarketQuotesBatchEntity(
                quotes: {
                  'ITUB4': LiveQuoteEntity(
                    ticker: 'ITUB4',
                    clock: {'operational': operational},
                    price: 40.0,
                    changePct: 3.2,
                    currency: 'BRL',
                    source: 'brapi',
                    updatedAt: now,
                  ),
                },
                liveCount: 1,
                requestedCount: 4,
                fetchedAt: now,
              ),
            ),
          );
          return buildPortfolioBloc();
        },
        seed: () => PortfolioState(
          status: PortfolioLoadStatus.ready,
          snapshot: sampleSnapshot,
          summary: valuationService.computeSummary(sampleSnapshot),
        ),
        act: (bloc) => bloc.add(const PortfolioLiveQuotesRequested()),
        expect: () => [
          isA<PortfolioState>().having(
            (s) => s.status,
            'status',
            PortfolioLoadStatus.refreshing,
          ),
          isA<PortfolioState>()
              .having((s) => s.status, 'status', PortfolioLoadStatus.ready)
              .having((s) => s.isLiveMarketConnected, 'live', operational)
              .having(
                (s) => s.summary?.totalBalanceBrl,
                'totalBalanceBrl',
                closeTo(operational ? 4000.0 : 3000.0, 0.01),
              ),
        ],
      );
    }

    blocTest<PortfolioBloc, PortfolioState>(
      'rejects class targets that do not sum to 100%',
      build: buildPortfolioBloc,
      act: (bloc) => bloc.add(
        const PortfolioClassTargetsSaved({
          AssetClass.acoesBr: 50.0,
          AssetClass.fiis: 20.0,
        }),
      ),
      expect: () => [
        isA<PortfolioState>().having((s) => s.savingTargets, 'saving', true),
        isA<PortfolioState>().having(
          (s) => s.errorMessage,
          'errorMessage',
          contains('100%'),
        ),
      ],
    );
  });

  group('MarketSearchBloc', () {
    blocTest<MarketSearchBloc, MarketSearchState>(
      'debounces query by 350ms and emits search results',
      build: () {
        when(() => marketRepo.searchSymbols('WEGE', read: any(named: 'read')))
            .thenAnswer(
              (_) async => const Success([
                MarketSearchItemEntity(
                  symbol: 'WEGE3.SA',
                  displayTicker: 'WEGE3',
                  name: 'WEG S.A.',
                  exchange: 'B3',
                  quoteType: 'EQUITY',
                ),
              ]),
            );
        return MarketSearchBloc(marketRepo);
      },
      act: (bloc) {
        bloc.add(const MarketSearchQueryChanged('WE'));
        bloc.add(const MarketSearchQueryChanged('WEGE'));
      },
      wait: const Duration(milliseconds: 420),
      expect: () => [
        isA<MarketSearchState>().having(
          (s) => s.status,
          'status',
          MarketSearchStatus.searching,
        ),
        isA<MarketSearchState>()
            .having((s) => s.status, 'status', MarketSearchStatus.ready)
            .having((s) => s.results.length, 'results.length', 1),
      ],
      verify: (_) {
        verify(() => marketRepo.searchSymbols('WEGE', read: any(named: 'read')))
            .called(1);
        verifyNever(
          () => marketRepo.searchSymbols('WE', read: any(named: 'read')),
        );
      },
    );
  });

  group('DividendsLedgerBloc', () {
    test('filters ledger by group and query', () async {
      final bloc = DividendsLedgerBloc.withoutMarket(
        const DividendLedgerService(DividendsAnalyticsService()),
      );
      addTearDown(bloc.close);

      bloc.add(
        DividendPortfolioChanged(
          PortfolioSnapshot(
            assets: [sampleAsset],
            transactions: [
              PortfolioTransactionEntity(
                id: 'tx_1',
                ownerId: 'guest',
                date: '2026-08-10',
                group: TransactionGroup.renda,
                type: TransactionType.jcp,
                ticker: 'ITUB4',
                assetClass: AssetClass.acoesBr,
                totalBrl: 200.0,
                feesBrl: 0.0,
                status: 'Confirmado',
                notes: 'JCP',
                createdAt: now,
                updatedAt: now,
              ),
              PortfolioTransactionEntity(
                id: 'tx_2',
                ownerId: 'guest',
                date: '2026-08-11',
                group: TransactionGroup.negociacao,
                type: TransactionType.compra,
                ticker: 'WEGE3',
                assetClass: AssetClass.acoesBr,
                totalBrl: 500.0,
                feesBrl: 1.0,
                status: 'Confirmado',
                notes: 'Compra',
                createdAt: now,
                updatedAt: now,
              ),
            ],
          ),
          ownerId: 'guest',
          authenticated: false,
          asOf: now,
        ),
      );
      await pumpEventQueue();

      expect(bloc.state.filteredTransactions.length, 2);

      bloc.add(const DividendGroupChanged(TransactionGroup.renda));
      await pumpEventQueue();
      expect(bloc.state.filteredTransactions.length, 1);
      expect(bloc.state.filteredTransactions.first.ticker, 'ITUB4');

      bloc.add(const DividendSearchChanged('inexistente'));
      await pumpEventQueue();
      expect(bloc.state.filteredTransactions, isEmpty);
    });
  });
}

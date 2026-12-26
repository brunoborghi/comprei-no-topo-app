import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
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
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

class _MockPortfolioRepository extends Mock implements PortfolioRepository {}

class _MockMarketQuotesRepository extends Mock
    implements MarketQuotesRepository {}

class _MockRecordTransactionUseCase extends Mock
    implements RecordTransactionUseCase {}

class _MockSaveClassTargetsUseCase extends Mock
    implements SaveClassTargetsUseCase {}

void main() {
  group('PortfolioApiDataSourceImpl consolidated summary & valuation', () {
    test('parses consolidatedSummary.monthlyHistory starting from 2020-04 and yieldCurve', () async {
      final dio = _MockDio();
      when(() => dio.get<Map<String, dynamic>>('/api/v1/portfolio')).thenAnswer(
        (call) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/api/v1/portfolio'),
          statusCode: 200,
          data: {
            'ownerId': 'uid-1',
            'assets': [
              {
                'id': 'RDB-NU-TURBOUV',
                'ownerId': 'uid-1',
                'ticker': 'RDB-NU-TURBOUV',
                'name': 'RDB Nubank 120% CDI',
                'assetClass': 'Renda Fixa',
                'sector': 'Renda Fixa',
                'currency': 'BRL',
                'quantity': 10000.0,
                'avgPrice': 1.0,
                'currentPrice': 1.14,
                'fxRate': 1.0,
                'balanceBrl': 11400.0,
                'investedBrl': 10000.0,
                'yieldCurve': {'curveType': 'pct_cdi', 'rateValue': 120.0},
              },
            ],
            'transactions': const <Map<String, dynamic>>[],
            'customProducts': const <Map<String, dynamic>>[],
            'classTargets': const <String, double>{},
            'consolidatedSummary': {
              'totalBalanceBrl': 11400.0,
              'totalInvestedBrl': 10000.0,
              'totalProfitBrl': 1400.0,
              'totalProfitPct': 14.0,
              'firstTransactionDate': '2020-04-01',
              'monthlyProfitability': [
                {'month': '2020-04', 'portfolioTwrPct': 0, 'cdiTwrPct': 0},
                {'month': '2020-05', 'portfolioTwrPct': null, 'cdiTwrPct': 2},
              ],
              'monthlyHistory': [
                {'month': '2020-05', 'wealthBrl': null, 'investedBrl': 0},
                {
                  'month': '2020-04',
                  'label': 'Abr/20',
                  'wealthBrl': 2000.0,
                  'investedBrl': 2000.0,
                },
                {
                  'month': '2026-12',
                  'label': 'Dez/26',
                  'wealthBrl': 11400.0,
                  'investedBrl': 10000.0,
                },
              ],
            },
          },
        ),
      );

      final ds = PortfolioApiDataSourceImpl(dio);
      final snap = await ds.fetchPortfolio();

      expect(snap.assets, hasLength(1));
      expect(snap.assets.first.yieldCurve?.curveType, YieldCurveType.pctCdi);
      expect(snap.assets.first.yieldCurve?.rateValue, 120.0);
      expect(snap.monthlyProfitability.single.portfolioTwrPct, 0);
      expect(snap.consolidatedHistory, hasLength(2));
      expect(snap.consolidatedHistory.first.month, '2020-04');
      expect(snap.consolidatedHistory.first.label, 'Abr/20');
      expect(snap.consolidatedHistory.last.month, '2026-12');
    });

    test('calls POST /api/v1/portfolio/reconcile and PUT /api/v1/portfolio/assets/{ticker}/valuation', () async {
      final dio = _MockDio();
      when(
        () => dio.post<Map<String, dynamic>>(
          '/api/v1/portfolio/reconcile',
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (call) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/api/v1/portfolio/reconcile'),
          statusCode: 200,
          data: {
            'consolidatedAssetsCount': 39,
            'receipt': {
              'operationId': (call.namedArguments[#options] as Options)
                  .headers!['Idempotency-Key'],
              'status': 'confirmed',
              'action': 'reconcile',
              'revision': 4,
              'transactionId': 'reconcile',
            },
          },
        ),
      );
      when(
        () => dio.put<Map<String, dynamic>>(
          '/api/v1/portfolio/assets/PREV-IFM-B3/valuation',
          options: any(named: 'options'),
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (call) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(
            path: '/api/v1/portfolio/assets/PREV-IFM-B3/valuation',
          ),
          statusCode: 200,
          data: {
            'updated': true,
            'receipt': {
              'operationId': (call.namedArguments[#options] as Options)
                  .headers!['Idempotency-Key'],
              'status': 'confirmed',
              'action': 'valuation',
              'revision': 5,
              'transactionId': 'PREV-IFM-B3',
            },
          },
        ),
      );

      final ds = PortfolioApiDataSourceImpl(dio);
      SharedPreferences.setMockInitialValues({});
      var revision = 3;
      when(
        () => dio.get<Map<String, dynamic>>(
          '/api/v1/portfolio',
          queryParameters: const {'includeIncomeEvidence': true},
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ''),
          data: {
            'ownerId': 'fixture',
            'assets': [],
            'transactions': [],
            'coverage': {
              'complete': true,
              'rejected': 0,
              'status': 'current',
              'revision': revision,
              'projectionRevision': revision,
              'assetCount': 0,
              'transactionCount': 0,
            },
          },
        ),
      );
      await ds.fetchPortfolio(ownerId: 'fixture');
      await ds.reconcilePortfolio(ownerId: 'fixture');
      revision++;
      await ds.fetchPortfolio(ownerId: 'fixture');
      await ds.updateAssetValuation(
        ownerId: 'fixture',
        ticker: 'prev-ifm-b3',
        manualBalanceBrl: 82058.66,
      );

      verify(
        () => dio.post<Map<String, dynamic>>(
          '/api/v1/portfolio/reconcile',
          options: any(named: 'options'),
        ),
      ).called(1);
      verify(
        () => dio.put<Map<String, dynamic>>(
          '/api/v1/portfolio/assets/PREV-IFM-B3/valuation',
          options: any(
            named: 'options',
            that: isA<Options>().having(
              (o) => o.extra?['expectedOwnerId'],
              'titular',
              'fixture',
            ),
          ),
          data: {'manualBalanceBrl': 82058.66},
        ),
      ).called(1);
    });
  });

  group('PortfolioBloc reconcile & asset valuation', () {
    test(
      'PortfolioReconcileRequested updates snapshot with 2020+ history',
      () async {
        final repo = _MockPortfolioRepository();
        final quotes = _MockMarketQuotesRepository();
        final recordUc = _MockRecordTransactionUseCase();
        final targetsUc = _MockSaveClassTargetsUseCase();

        const reconciledSnapshot = PortfolioSnapshot(
          consolidatedHistory: [
            MonthlyWealthPointEntity(
              month: '2020-04',
              label: 'Abr/20',
              wealthBrl: 4000,
              investedBrl: 4000,
            ),
            MonthlyWealthPointEntity(
              month: '2026-12',
              label: 'Dez/26',
              wealthBrl: 840000,
              investedBrl: 650000,
            ),
          ],
        );

        when(
          () => repo.reconcilePortfolio(
            ownerId: any(named: 'ownerId'),
            isAuthenticated: any(named: 'isAuthenticated'),
          ),
        ).thenAnswer((_) async => const Success(reconciledSnapshot));

        final bloc = PortfolioBloc(
          repo,
          quotes,
          const PortfolioValuationService(),
          recordUc,
          targetsUc,
          PortfolioCommandCoordinator(),
        );

        bloc.add(const PortfolioReconcileRequested());

        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<PortfolioState>()
                .having((s) => s.status, 'status', PortfolioLoadStatus.ready)
                .having(
                  (s) => s.snapshot.consolidatedHistory.first.month,
                  'firstMonth',
                  '2020-04',
                ),
          ),
        );

        await bloc.close();
      },
    );
  });
}

import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/management_cost.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Dio extends Mock implements Dio {}

void main() {
  Map<String, dynamic> report({
    String? gap,
    String? evidence = '2025-01-10|2025-01-10|6.00',
    String month = '2025-02',
  }) => {
    'through': '2025-02-28',
    'instruments': [
      {
        'scope': 'instrument',
        'key': 'ABC',
        'points': [
          {
            'input': {
              'month': '2025-01',
              'capital': 600,
              'fxEvidence': evidence,
              'estimate': 'ptax',
            },
          },
          {
            'input': {
              'month': month,
              'capital': 300,
              'estimate': 'ptax',
              'gap': gap,
            },
          },
        ],
      },
    ],
  };

  test(
    'Uses remaining cost, independently of income coverage, only with evidence',
    () {
      expect(
        managementCosts(decodeReturnReport(report(gap: 'income_coverage'))),
        {'ABC': 300},
      );
      expect(
        managementCosts(decodeReturnReport(report(evidence: null))),
        isEmpty,
      );
      expect(
        managementCosts(decodeReturnReport(report(gap: 'unsupported_book'))),
        isEmpty,
      );
      expect(
        managementCosts(decodeReturnReport(report(gap: 'conversion_basis'))),
        isEmpty,
      );
      expect(
        managementCosts(decodeReturnReport(report(month: '2025-01'))),
        isEmpty,
      );
      final duplicate = report();
      final rows = duplicate['instruments'] as List;
      rows.add(rows.single);
      expect(managementCosts(decodeReturnReport(duplicate)), isEmpty);
    },
  );

  test('Projects missing cost without modifying source data or replacing confirmed cost', () async {
    final dio = _Dio();
    const path = '/api/v1/portfolio';
    final asset = <String, dynamic>{
      'ticker': 'ABC',
      'currency': 'USD',
      'assetClass': 'Stocks EUA',
      'balanceBrl': 330,
      'investedBrl': 0,
      'quantity': 5,
      'fxRate': 7,
      'pricing': {
        'valueBrl': 330,
        'reason': 'missing_cost_fx',
        'costBrl': null,
      },
    };
    when(() => dio.get<Map<String, dynamic>>(path)).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: path),
        data: <String, dynamic>{
          'ownerId': 'fixture',
          'transactions': <Object?>[],
          'assets': [asset],
          'coverage': {
            'status': 'current',
            'complete': true,
            'revision': 1,
            'projectionRevision': 1,
            'rejected': 0,
            'assetCount': 1,
            'transactionCount': 0,
          },
          'consolidatedSummary': {'returns': report()},
        },
      ),
    );
    when(
      () => dio.get<Map<String, dynamic>>(
        '/api/v1/portfolio/income-evidence',
        options: any(named: 'options'),
      ),
    ).thenAnswer(
      (_) async => Response<Map<String, dynamic>>(
        requestOptions: RequestOptions(path: path),
      ),
    );
    final client = PortfolioApiDataSourceImpl(dio);
    final data = await client.fetchPortfolio();
    final summary = const PortfolioValuationService().computeSummary(data);
    expect(data.assets.single.pricingLabel, contains('dólar oficial'));
    expect(data.assets.single.hasPricingGap, isFalse);
    expect(summary.totalProfitBrl, 30);
    expect(summary.totalProfitPct, 10);
    expect(summary.costBasis?.ptaxCount, 1);
    expect(asset['pricing']['costBrl'], isNull);
    asset['investedBrl'] = 290;
    asset['pricing'] = {'valueBrl': 330, 'costBrl': 290};
    final confirmed = (await client.fetchPortfolio()).assets.single;
    expect(confirmed.investedBrl, 290);
    expect(confirmed.estimatedCost, isFalse);
    // The API now converts the cost itself and says so.
    asset['pricing'] = {
      'valueBrl': 330,
      'costBrl': 290,
      'costEstimate': 'ptax',
    };
    final converted = (await client.fetchPortfolio()).assets.single;
    expect(converted.investedBrl, 290);
    expect(converted.estimatedCost, isTrue);
    expect(converted.pricingLabel, contains('dólar oficial'));
  });
}

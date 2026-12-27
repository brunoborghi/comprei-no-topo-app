import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_operations.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Uma revisão inferior do livro ou das metas não substitui a da conta A',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final operations = PortfolioOperations(dio);
      Future<String?> settle(String owner, int revision, int target) =>
          operations.settle(
            owner,
            null,
            revision,
            {},
            products: {},
            tickers: {},
            targetRevision: target,
          );
      await settle('A', 12, 7);
      await settle('B', 1, 0);
      await expectLater(settle('A', 11, 8), throwsStateError);
      await expectLater(settle('A', 13, 6), throwsStateError);
      expect(operations.readStamp('A'), (12, 7, null, 0));
      expect(operations.readStamp('B'), (1, 0, null, 0));
    },
  );

  test('Risco distingue amostra insuficiente, zero e estimativa', () {
    expect(
      PortfolioRiskMetrics.read(const RiskMetric(n: 11, value: 0)),
      isNull,
    );
    expect(PortfolioRiskMetrics.read(const RiskMetric(n: 12, value: 0)), 0.0);
    expect(
      PortfolioRiskMetrics.read(const RiskMetric(n: 12, value: double.nan)),
      isNull,
    );
    expect(
      PortfolioRiskMetrics.portfolioCaption(
        decodeRiskReport({
          'portfolio': {
            'sharpe': {'n': 12, 'value': 0, 'estimate': 'daily_twr_with_rdb'},
          },
        }),
        'sharpe',
      ),
      contains('Estimado'),
    );
  });
}

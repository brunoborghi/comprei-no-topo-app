import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/management_volatility.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> report({int? gap, bool provisional = false}) => {
    'revision': 'a',
    'through': '2025-12-31',
    'dailyTwr': {
      'managementOnly': true,
      'method': 'daily_twr',
      'scope': 'portfolio_including_rdb',
      'months': [
        for (var i = 1; i <= 12; i++)
          if (i != gap)
            {
              'month': '2025-${i.toString().padLeft(2, '0')}',
              'quality': 'estimated',
              'returnPct': i,
              'provisional': provisional && i == 12,
            },
      ],
    },
  };

  test('annualizes consecutive TWR months in percentage points', () {
    final result = estimateVolatility(decodeReturnReport(report()))!;
    expect(result.months, 12);
    expect(result.pct, closeTo(12.489996, .00001));
  });

  test('never fills gaps or counts the open month', () {
    expect(estimateVolatility(null), isNull);
    expect(estimateVolatility(decodeReturnReport(report(gap: 4))), isNull);
    expect(
      estimateVolatility(decodeReturnReport(report(provisional: true))),
      isNull,
    );
  });
}

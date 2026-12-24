import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/investor_flow_insights.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('série de dois períodos calcula saldo, sequência e delta', () {
    const series = [
      InvestorFlowPointEntity(
        date: '2026-12-01',
        foreignMn: 10,
        institutionalMn: -4,
        individualMn: 2,
        othersMn: 0,
      ),
      InvestorFlowPointEntity(
        date: '2026-12-02',
        foreignMn: 6,
        institutionalMn: -2,
        individualMn: 1,
        othersMn: 0,
      ),
      InvestorFlowPointEntity(
        date: '2026-12-03',
        foreignMn: 8,
        institutionalMn: 3,
        individualMn: -5,
        othersMn: 0,
      ),
      InvestorFlowPointEntity(
        date: '2026-12-04',
        foreignMn: 4,
        institutionalMn: 1,
        individualMn: -2,
        othersMn: 0,
      ),
    ];

    final total = InvestorFlowInsights.fromSeries(
      series,
      fullPeriod: true,
    ).first;
    expect(total.netMn, 28);
    expect(total.deltaVsPreviousMn, isNull);
    expect(total.streakDays, 4);
    final insights = InvestorFlowInsights.fromSeries(series);
    final foreign = insights.firstWhere(
      (item) => item.profile == 'Estrangeiro',
    );
    final institutional = insights.firstWhere(
      (item) => item.profile == 'Institucional',
    );
    final individual = insights.firstWhere(
      (item) => item.profile == 'Pessoa Física',
    );

    expect(foreign.netMn, 12);
    expect(foreign.streakDays, 2);
    expect(foreign.streakInflow, isTrue);
    expect(foreign.deltaVsPreviousMn, -4);

    expect(institutional.netMn, 4);
    expect(institutional.streakDays, 2);
    expect(institutional.streakInflow, isTrue);
    expect(institutional.deltaVsPreviousMn, 10);

    expect(individual.netMn, -7);
    expect(individual.streakDays, 2);
    expect(individual.streakInflow, isFalse);
    expect(individual.deltaVsPreviousMn, -10);
  });
}

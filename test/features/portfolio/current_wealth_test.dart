import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('O mês parcial é o ponto mais recente do patrimônio', (
    tester,
  ) async {
    final history = List.generate(82, (i) {
      final month = DateTime(2020, 3 + i).toIso8601String().substring(0, 7);
      return MonthlyWealthPointEntity(
        month: month,
        label: month,
        wealthBrl: 1000.0 + i,
        investedBrl: 900.0,
      );
    });
    final report = {
      'through': '2026-12-24',
      'dailyTwr': {
        'months': [
          {'month': '2026-12', 'provisional': true},
        ],
      },
      'portfolio': {
        'points': [
          {
            'input': {'month': '2026-12', 'balance': null, 'capital': 900},
          },
        ],
      },
    };
    const live = (month: '2026-12', balance: 975.50, invested: 890.0);
    final points = OverviewHistory.balances(history, report, 12, current: live);
    expect(points.length, 12);
    expect(points.last.label, '2026-12');
    expect(points.last.wealth, 975.50);
    expect(points.last.invested, 890);
    expect(points[10].wealth, 1080);
    expect(OverviewHistory.balances(history, report, 12).last.wealth, 1081);
    expect(
      OverviewHistory.balances(
        history,
        report,
        12,
        current: (month: '2027-01', balance: 800.0, invested: 500.0),
      ).last.wealth,
      1081,
    );
    expect(
      OverviewHistory.balances(
        history,
        {
          ...report,
          'dailyTwr': {
            'months': [
              {'month': '2026-12', 'provisional': false},
            ],
          },
        },
        12,
        current: live,
      ).last.wealth,
      1081,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: CntWealthEvolutionChart(data: points, isMasked: false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('2026-12'), findsWidgets);
  });
}

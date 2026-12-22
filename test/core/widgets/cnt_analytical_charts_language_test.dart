import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: CntTheme.light(),
      home: Scaffold(body: child),
    );
  }

  testWidgets(
    'Retorno % preenche a série principal e monta tooltip editorial',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          const CntBenchmarkReturnChart(
            data: [
              BenchmarkReturnPoint(
                label: 'Jan/26',
                personalPct: 1.2,
                cdiPct: 0.8,
                ipcaPct: 0.4,
                ibovPct: 1.0,
                ifixPct: 0.6,
                sp500Pct: 1.5,
              ),
              BenchmarkReturnPoint(
                label: 'Fev/26',
                personalPct: 2.4,
                cdiPct: 1.6,
                ipcaPct: 0.9,
                ibovPct: 1.8,
                ifixPct: 1.1,
                sp500Pct: 2.2,
              ),
            ],
            activeBenchmarks: {BenchmarkSeriesKey.cdi},
          ),
        ),
      );

      final chart = tester.widget<LineChart>(find.byType(LineChart));
      expect(chart.data.lineBarsData.first.belowBarData.show, isTrue);
      expect(chart.data.lineBarsData.first.belowBarData.gradient, isNotNull);

      final spots = [
        LineBarSpot(
          chart.data.lineBarsData.first,
          0,
          chart.data.lineBarsData.first.spots.first,
        ),
      ];
      final tooltip = chart.data.lineTouchData.touchTooltipData.getTooltipItems(
        spots,
      );
      expect(tooltip, isNotEmpty);
      expect(tooltip.first!.text, contains('Jan/26'));
      expect(tooltip.first!.text, contains('Sua carteira'));
      expect(tooltip.first!.textAlign, TextAlign.left);
    },
  );

  testWidgets('Focus preenche a série 2026 e mostra a coluna no tooltip', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const CntFocusHistoryChart(
          data: [
            FocusHistoryPoint(label: 'S1', value2026: 12.5, value2027: 10.5),
            FocusHistoryPoint(label: 'S2', value2026: 12.4, value2027: 10.4),
          ],
          unitSuffix: '%',
        ),
      ),
    );

    final chart = tester.widget<LineChart>(find.byType(LineChart));
    expect(chart.data.lineBarsData.first.belowBarData.show, isTrue);

    final spots = [
      LineBarSpot(
        chart.data.lineBarsData.first,
        0,
        chart.data.lineBarsData.first.spots.first,
      ),
    ];
    final tooltip = chart.data.lineTouchData.touchTooltipData.getTooltipItems(
      spots,
    );
    expect(tooltip.first!.text, contains('S1'));
    expect(tooltip.first!.text, contains('2026'));
    expect(tooltip.first!.textAlign, TextAlign.left);
  });

  testWidgets(
    'gráfico de barras de proventos usa tooltip alinhado à esquerda',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          const CntStackedDividendsChart(
            data: [
              MonthlyDividendBarPoint(
                monthLabel: 'Jan/26',
                received: 120,
                announced: 30,
                estimated: 0,
              ),
            ],
            isMasked: false,
          ),
        ),
      );

      final chart = tester.widget<BarChart>(find.byType(BarChart));
      final group = chart.data.barGroups.first;
      final item = chart.data.barTouchData.touchTooltipData.getTooltipItem(
        group,
        0,
        group.barRods.first,
        0,
      );
      expect(item, isNotNull);
      expect(item!.text, contains('Jan/26'));
      expect(item.text, contains('Recebido'));
      expect(item.textAlign, TextAlign.left);
    },
  );

  testWidgets('sparkline positiva e negativa pintam preenchimento', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const Row(
          children: [
            CntMicroSparkline(values: [1, 2, 3], positive: true),
            CntMicroSparkline(values: [3, 2, 1], positive: false),
          ],
        ),
      ),
    );

    final paints = tester.widgetList<CustomPaint>(find.byType(CustomPaint));
    final painters = paints
        .map((paint) => paint.painter)
        .whereType<CntMicroSparklinePainter>()
        .toList();
    expect(painters, hasLength(2));
    expect(painters.first.color, isNot(painters.last.color));
  });

  test('sparkline sem histórico acompanha o sinal da rentabilidade', () {
    final up = CntMicroSparklinePainter(
      values: const [],
      color: const Color(0xFF34D399),
      positive: true,
    );
    final down = CntMicroSparklinePainter(
      values: const [],
      color: const Color(0xFFFB7185),
      positive: false,
    );
    expect(up.displayValues.last, greaterThan(up.displayValues.first));
    expect(down.displayValues.last, lessThan(down.displayValues.first));
  });

  test('sparkline vermelha com série em alta é espelhada para baixo', () {
    final painter = CntMicroSparklinePainter(
      values: const [10, 11, 12, 13],
      color: const Color(0xFFFB7185),
      positive: false,
    );
    expect(painter.displayValues.last, lessThan(painter.displayValues.first));
  });
}

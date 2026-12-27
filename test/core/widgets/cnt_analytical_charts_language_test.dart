import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> inspect(
    WidgetTester tester,
    Finder plot,
    List<String> rows,
  ) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer();
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getTopLeft(plot) + const Offset(5, 45));
    await tester.pump();
    final tooltip = find.byKey(const ValueKey('cnt-chart-tooltip'));
    expect(tooltip, findsOneWidget);
    final content = tester.widget<Container>(tooltip).child! as Column;
    expect(content.crossAxisAlignment, CrossAxisAlignment.start);
    for (final row in rows) {
      expect(
        find.descendant(of: tooltip, matching: find.text(row)),
        findsOneWidget,
      );
    }
  }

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

      await inspect(tester, find.byType(LineChart), [
        'Jan/26',
        'Sua carteira',
        '+1,20%',
        'CDI',
        '+0,80%',
      ]);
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

    await inspect(tester, find.byType(LineChart), [
      'S1',
      '2026',
      '12,50%',
      '2027',
      '10,50%',
    ]);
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
                estimated: 10,
              ),
            ],
            isMasked: false,
          ),
        ),
      );

      await inspect(tester, find.byType(BarChart), [
        'Jan/26',
        'Recebido',
        'Anunciado',
        'Estimado',
      ]);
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

  test('sparkline sem histórico não fabrica cotações', () {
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
    expect(up.displayValues, isEmpty);
    expect(down.displayValues, isEmpty);
  });

  test(
    'sparkline preserva a série mesmo quando a rentabilidade é negativa',
    () {
      final painter = CntMicroSparklinePainter(
        values: const [10, 11, 12, 13],
        color: const Color(0xFFFB7185),
        positive: false,
      );
      expect(painter.displayValues, [10, 11, 12, 13]);
    },
  );
}

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_sparkline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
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
        'A receber',
        'Estimado',
      ]);
    },
  );

  testWidgets('o que falta receber se chama "A receber" (V-01)', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const SingleChildScrollView(
          child: Column(
            children: [
              CntStackedDividendsChart(
                height: 200,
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
              CntAnnualDividendsChart(
                height: 200,
                data: [
                  AnnualDividendBarPoint(
                    yearLabel: '2026',
                    acoesBr: 120,
                    fiis: 0,
                    stocksEua: 0,
                    expected: 30,
                    partial: true,
                  ),
                ],
                isMasked: false,
              ),
            ],
          ),
        ),
      ),
    );
    List<String> names(Type chart) => [
      for (final series
          in tester
              .widget<CntChartFrame>(
                find.descendant(
                  of: find.byType(chart),
                  matching: find.byType(CntChartFrame),
                ),
              )
              .series)
        series.label,
    ];
    expect(names(CntStackedDividendsChart), ['Recebido', 'A receber']);
    expect(names(CntAnnualDividendsChart), ['Recebido', 'A receber']);
  });

  testWidgets('sparkline positiva e negativa pintam preenchimento', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const Row(
          children: [
            CntSparkline(values: [1, 2, 3]),
            CntSparkline(values: [3, 2, 1]),
          ],
        ),
      ),
    );

    final paints = tester.widgetList<CustomPaint>(find.byType(CustomPaint));
    final painters = paints
        .map((paint) => paint.painter)
        .whereType<CntSparklinePainter>()
        .toList();
    expect(painters, hasLength(2));
    expect(painters.first.color, isNot(painters.last.color));
  });

  testWidgets('sparkline sem histórico não fabrica cotações', (tester) async {
    for (final values in const <List<double>>[
      [],
      [1, 2],
      [1, double.nan, 3],
    ]) {
      await tester.pumpWidget(wrap(CntSparkline(values: values)));
      final painter = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<CntSparklinePainter>()
          .single;
      expect(painter.values, isEmpty);
      expect(find.bySemanticsLabel('Histórico insuficiente'), findsOneWidget);
    }
  });

  testWidgets('sparkline lê a direção pelo sinal da própria série', (
    tester,
  ) async {
    for (final (values, text) in const [
      (<double>[100, 90, 104.2], 'Alta de 4,2% em 30 dias'),
      (<double>[100, 110, 95], 'Queda de 5,0% em 30 dias'),
      (<double>[3, 4, 3], 'Estável em 30 dias'),
    ]) {
      await tester.pumpWidget(
        wrap(CntSparkline(values: values, period: 'em 30 dias')),
      );
      expect(find.bySemanticsLabel(text), findsOneWidget);
    }
  });
}

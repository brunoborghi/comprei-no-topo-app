import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget canvas(Widget child) => MaterialApp(
    theme: CntTheme.dark(),
    home: Scaffold(
      body: SingleChildScrollView(child: SizedBox(width: 340, child: child)),
    ),
  );
  testWidgets('Ampliação mantém escala vertical, posição e valor exato', (
    tester,
  ) async {
    await tester.pumpWidget(
      canvas(
        CntWealthEvolutionChart(
          data: [
            for (var i = 0; i < 12; i++)
              WealthPoint(
                label: 'M$i',
                wealth: 1000 + i * 35.0,
                invested: 900 + i * 15.0,
              ),
          ],
          isMasked: false,
        ),
      ),
    );
    LineChartData chart() =>
        tester.widget<LineChart>(find.byType(LineChart)).data;
    final max = chart().maxY;
    await tester.tap(find.byTooltip('Ampliar seis pontos'));
    await tester.pumpAndSettle();
    expect(chart().lineBarsData.first.spots.length, 6);
    expect(chart().lineBarsData.first.spots.first.y, 1210);
    expect(chart().maxY, max);
    for (var i = 0; i < 11; i++) {
      await tester.tap(find.byTooltip('Ponto anterior'));
      await tester.pumpAndSettle();
    }
    expect(chart().lineBarsData.first.spots.first.y, 1000);
    await tester.tap(find.byTooltip('Restaurar escala'));
    await tester.pumpAndSettle();
    expect(chart().lineBarsData.first.spots.length, 12);
    expect(find.text('M0'), findsWidgets);
  });
  testWidgets('Zero e ausência de histórico não inventam participação', (
    tester,
  ) async {
    await tester.pumpWidget(
      canvas(
        const CntAllocationDonutChart(
          totalBrl: 0,
          slices: [
            AllocationSlice(
              label: 'Zero',
              valueBrl: 0,
              percentage: 0,
              color: Colors.blue,
            ),
          ],
        ),
      ),
    );
    expect(find.byType(PieChart), findsNothing);
    expect(find.text('100%'), findsNothing);
    expect(find.text('Sem dados para este período'), findsOneWidget);
  });
  testWidgets('Focus não une séries através de uma lacuna', (tester) async {
    await tester.pumpWidget(
      canvas(
        CntFocusHistoryChart(
          unitSuffix: '%',
          data: [
            for (int i = 0; i < 3; i++)
              FocusHistoryPoint(
                label: 'S$i',
                value2026: 4,
                value2027: 3.9,
                value2028: i == 1 ? null : 3.8,
                value2029: 3.6,
              ),
          ],
        ),
      ),
    );
    final chart = tester.widget<LineChart>(find.byType(LineChart)).data;
    expect(chart.lineBarsData[2].spots[1].isNull(), isTrue);
    await tester.tap(find.byTooltip('Ponto anterior'));
    await tester.pumpAndSettle();
    expect(find.text('N/D'), findsOneWidget);
    expect(find.bySemanticsLabel('2029, 3,60%'), findsOneWidget);
  });
  testWidgets(
    'Comparação usa rótulos da consulta e preserva privacidade no tooltip',
    (tester) async {
      await tester.pumpWidget(
        canvas(
          const CntMonthlyComparisonBarChart(
            previousLabel: '2021',
            currentLabel: '2024',
            isMasked: true,
            data: [
              MonthlyDividendBarPoint(
                monthLabel: 'Jan',
                received: 456,
                announced: 0,
                estimated: 0,
                prevYear: 123,
              ),
            ],
          ),
        ),
      );
      final chart = tester.widget<BarChart>(find.byType(BarChart)).data;
      final group = chart.barGroups.first;
      final text = chart.barTouchData.touchTooltipData
          .getTooltipItem(group, 0, group.barRods.first, 0)!
          .text;
      expect(text, contains('2021'));
      expect(text, contains('2024'));
      expect(text, isNot(contains('456')));
      await tester.tap(find.byTooltip('Ver dados do gráfico'));
      await tester.pumpAndSettle();
      expect(find.textContaining('123'), findsNothing);
      expect(find.textContaining('456'), findsNothing);
    },
  );
  test('Largura de barras e intervalos seguem a área interna', () {
    final frame = CntPlotLayout(320, 1, 12, 11, (_) {}, 0);
    expect(
      (frame.rod(20, groups: 2) * 2 + frame.gap) * 12,
      lessThan(frame.plot),
    );
    expect(
      List.generate(12, (i) => i).where((i) => frame.showLabel(i)),
      containsAll([0, 11]),
    );
    expect(
      List.generate(12, (i) => i).where((i) => frame.showLabel(i)).length,
      greaterThan(2),
    );
  });
}

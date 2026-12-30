import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/chart_gallery.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _canvas(Widget graph, {double width = 740}) => MaterialApp(
  theme: CntTheme.dark(),
  home: Scaffold(
    body: SingleChildScrollView(
      child: SizedBox(width: width, child: graph),
    ),
  ),
);

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer();
  addTearDown(mouse.removePointer);
  return mouse;
}

/// O valor da leitura do gráfico, que é um [CntAmount].
Finder _amount(double value) => find.byWidgetPredicate(
  (widget) => widget is CntAmount && widget.value == value,
);

void main() {
  final lines = find.byType(LineChart);
  final bars = find.byType(BarChart);
  final tooltip = find.byKey(const ValueKey('cnt-chart-tooltip'));

  testWidgets('O gráfico volta a aparecer depois de passar por largura zero', (
    tester,
  ) async {
    final chart = CntChartFrame(
      height: 200,
      kind: CntPlotKind.columns,
      labels: const ['Jan', 'Fev'],
      series: [CntSeries('Recebido', Colors.teal, (i) => i + 1.0)],
      format: AppFormatters.brl,
    );
    await tester.pumpWidget(_canvas(chart, width: 0));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(_canvas(chart, width: 360));
    expect(bars, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'As abas mantêm a linha de base e as margens ao trocar de série',
    (tester) async {
      var returns = false;
      await tester.pumpWidget(
        _canvas(
          StatefulBuilder(
            builder: (_, refresh) => CntChartTabs<bool>(
              heading: true,
              selected: returns,
              items: const [
                (id: false, label: 'Evolução do patrimônio'),
                (id: true, label: 'Rentabilidade'),
              ],
              onChanged: (value) => refresh(() => returns = value),
            ),
          ),
        ),
      );
      final tabs = find.byType(CntPressable);
      final first = tester.getRect(tabs.first);
      final second = tester.getRect(tabs.last);
      expect(first.centerRight, second.centerLeft);
      final target = find.text('Rentabilidade');
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(target));
      await tester.pumpAndSettle();
      final label = tester.getRect(target);
      expect(label.left - second.left, greaterThanOrEqualTo(8));
      expect(second.right - label.right, greaterThanOrEqualTo(8));
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(returns, isTrue);
      expect(tester.getRect(tabs.first), first);
      expect(tester.getRect(tabs.last), second);
    },
  );

  testWidgets('Curvas respeitam os pontos, as inversões e as lacunas', (
    tester,
  ) async {
    const changes = <double?>[1, 3, 2, 1.99, null, 2, 4];
    await tester.pumpWidget(
      _canvas(
        CntSummitChart(
          data: [
            for (final (i, v) in changes.indexed)
              WealthPoint(label: 'M$i', wealth: v, invested: 1),
          ],
          isMasked: false,
        ),
      ),
    );
    final series = tester.widget<LineChart>(lines).data.lineBarsData;
    final main = series.first;
    expect(main.isCurved, isTrue);
    expect(main.preventCurveOverShooting, isTrue);
    expect(main.curveSmoothness, lessThanOrEqualTo(.01));
    expect(main.spots.map((p) => p.isNull() ? null : p.y), changes);
    expect(series.last.isCurved, isFalse);
    expect(main.barWidth, greaterThan(series.last.barWidth));
    expect(
      tester.getTopLeft(find.byTooltip('Ver dados do gráfico')).dy,
      greaterThan(tester.getBottomLeft(lines).dy),
    );
  });

  test(
    'O eixo exibe os 12 meses quando cabem e mantém as duas pontas no celular',
    () {
      const wide = CntPlotLayout(940, 1, 12, 0, CntPlotKind.line);
      const phone = CntPlotLayout(300, 1, 12, 0, CntPlotKind.line);
      expect(wide.ticks(22), hasLength(12));
      final ticks = phone.ticks(22).toList();
      expect(ticks.first, 0);
      expect(ticks.last, 11);
      expect(ticks.length, lessThan(12));
    },
  );

  testWidgets(
    'Alocação ignora classe vazia e mantém a seleção ao sair do anel',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
      int? selected;
      await tester.pumpWidget(
        _canvas(
          BlocProvider(
            create: (_) => PrivacyCubit(prefs),
            child: StatefulBuilder(
              builder: (context, refresh) => CntAllocationDonutChart(
                selectedIndex: selected,
                onSliceTapped: (i) => refresh(() => selected = i),
                size: 200,
                totalBrl: 500,
                slices: const [
                  AllocationSlice(
                    label: 'Zero',
                    valueBrl: 0,
                    percentage: 0,
                    color: Colors.grey,
                  ),
                  AllocationSlice(
                    label: 'Ações',
                    valueBrl: 250,
                    percentage: 50,
                    color: Colors.blue,
                  ),
                  AllocationSlice(
                    label: 'FIIs',
                    valueBrl: 250,
                    percentage: 50,
                    color: Colors.green,
                  ),
                ],
              ),
            ),
          ),
          width: 200,
        ),
      );
      final center = tester.getCenter(find.byType(PieChart));
      final mouse = await _mouse(tester);
      await mouse.moveTo(center + const Offset(80, 0));
      await tester.pumpAndSettle();
      expect(find.text('Ações'), findsOneWidget);
      expect(selected, isNull);
      await mouse.down(center + const Offset(80, 0));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(selected, 1);
      await mouse.moveTo(center - const Offset(80, 0));
      await tester.pumpAndSettle();
      expect(find.text('FIIs'), findsOneWidget);
      await mouse.moveTo(const Offset(230, 0));
      await tester.pumpAndSettle();
      expect(find.text('Ações'), findsOneWidget);
    },
  );

  testWidgets('O gráfico não captura a rolagem vertical da página', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            controller: controller,
            child: Column(
              children: [
                CntSummitChart(
                  isMasked: false,
                  data: List.generate(
                    12,
                    (i) => WealthPoint(
                      label: 'M$i',
                      invested: 50,
                      wealth: i * 25.0,
                    ),
                  ),
                ),
                const SizedBox(height: 1000),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.drag(
      find.byKey(const ValueKey('cnt-plot')),
      const Offset(0, -140),
    );
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(80));
    // Scrolling past the chart is not a choice of point.
    expect(_amount(275), findsOneWidget);
  });

  testWidgets(
    'Uma lacuna não herda a leitura vizinha. Sair restaura o ponto fixado.',
    (tester) async {
      await tester.pumpWidget(
        _canvas(
          const CntSummitChart(
            isMasked: false,
            data: [
              WealthPoint(label: 'Jan', wealth: 310, invested: 300),
              WealthPoint(label: 'Fev', wealth: null, invested: 400),
              WealthPoint(label: 'Mar', wealth: 540, invested: 500),
            ],
          ),
        ),
      );
      final area = tester.getRect(lines);
      await tester.tapAt(area.centerLeft + const Offset(1, 0));
      await tester.pumpAndSettle();
      final mouse = await _mouse(tester);
      await mouse.moveTo(area.center);
      await tester.pump();
      expect(
        find.descendant(of: tooltip, matching: find.text('Fev')),
        findsOneWidget,
      );
      expect(find.text('Indisponível'), findsNWidgets(2));
      expect(find.text(AppFormatters.brl(400)), findsNWidgets(2));
      expect(find.textContaining('310,00'), findsNothing);
      // O rótulo no fim da linha tem o último valor. A leitura e o tooltip, não.
      expect(find.text(AppFormatters.brl(540)), findsNothing);
      expect(find.text('R\$\u2009540,00'), findsNothing);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(tooltip, findsNothing);
      // A leitura em destaque usa o espaço fino do `CntAmount`.
      expect(find.text('R\$\u2009310,00'), findsOneWidget);
    },
  );

  testWidgets(
    '5 mil observações, seis séries e 40 movimentos sem remontar o gráfico',
    (tester) async {
      await tester.pumpWidget(
        _canvas(
          CntBenchmarkReturnChart(
            activeBenchmarks: BenchmarkSeriesKey.values.toSet(),
            data: List.generate(
              5000,
              (i) => BenchmarkReturnPoint(
                label: 'Dia $i',
                personalPct: i * .05,
                cdiPct: i * .01,
                ipcaPct: i * .002,
                ibovPct: i % 7 - 3.0,
                ifixPct: i * .001,
                sp500Pct: i == 0 ? double.nan : -i * .01,
              ),
            ),
          ),
        ),
      );
      final chart = tester.widget<LineChart>(lines);
      expect(chart.data.lineBarsData, hasLength(6));
      expect(chart.data.lineBarsData.last.spots.first.isNull(), isTrue);
      final area = tester.getRect(lines);
      final mouse = await _mouse(tester);
      for (int j = 0; j < 40; j++) {
        await mouse.moveTo(area.centerLeft + Offset(area.width * j / 40, 0));
        await tester.pump();
        expect(tester.widget<LineChart>(lines), same(chart));
        expect(find.text('Dia ${(4999 * j / 40).round()}'), findsWidgets);
      }
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      await tester.tap(find.byTooltip('Destacar CDI'));
      await tester.pumpAndSettle();
      final selected = tester.widget<LineChart>(lines).data;
      expect(selected.maxY, chart.data.maxY);
      expect(selected.lineBarsData.first.color!.a, lessThan(.5));
      expect(selected.lineBarsData[1].color!.a, 1);
      await tester.tap(find.byTooltip('Mostrar todas as séries'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<LineChart>(lines).data.lineBarsData.first.color!.a,
        1,
      );
    },
  );

  testWidgets(
    'Arraste horizontal e teclado respeitam a janela. Apenas o toque na barra ativa o filtro.',
    (tester) async {
      final tapped = <int?>[];
      await tester.pumpWidget(
        _canvas(
          CntStackedDividendsChart(
            data: List.generate(
              12,
              (i) => MonthlyDividendBarPoint(
                monthLabel: 'M$i',
                received: 90.0 + i,
                announced: 20,
                estimated: 10,
              ),
            ),
            isMasked: false,
            onMonthTapped: tapped.add,
          ),
          width: 340,
        ),
      );
      await tester.tap(find.byTooltip('Ampliar seis pontos'));
      await tester.pumpAndSettle();
      final r = tester.getRect(bars);
      final drag = await tester.startGesture(
        r.centerRight - const Offset(1, 0),
      );
      await drag.moveBy(const Offset(-42, 0));
      await drag.moveTo(r.centerLeft + Offset(r.width / 12, 0));
      await drag.up();
      await tester.pumpAndSettle();
      expect(tapped, isEmpty);
      expect(find.text(AppFormatters.brl(96)), findsOneWidget);
      expect(find.text('Janela de 6 pontos · M6 – M11'), findsOneWidget);
      await tester.tapAt(r.centerLeft + Offset(r.width * 2.5 / 6, 0));
      await tester.pumpAndSettle();
      expect(tapped, [8]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text(AppFormatters.brl(97)), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(find.text('Janela de 6 pontos · M0 – M5'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(find.text(AppFormatters.brl(101)), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(tapped, [8, 11]);
    },
  );

  testWidgets(
    'O zoom preserva os extremos negativos das barras e a escala da projeção',
    (tester) async {
      await tester.pumpWidget(
        _canvas(
          CntFundamentalsBarChart(
            primaryLabel: 'DY',
            secondaryLabel: 'ROE',
            data: List.generate(
              12,
              (i) => FundamentalBarItem(
                label: 'A$i',
                primaryValue: i == 0 ? -18.0 : 3,
                secondaryValue: i.isEven ? 4 : null,
              ),
            ),
          ),
        ),
      );
      final full = tester.widget<BarChart>(bars).data;
      expect(full.minY, lessThan(-18));
      expect(
        full.barGroups.first.barRods.first.borderRadius!.bottomLeft.x,
        greaterThan(0),
      );
      expect(find.text(CntFormat.missing), findsOneWidget);
      await tester.tap(find.byTooltip('Ampliar seis pontos'));
      await tester.pumpAndSettle();
      expect(tester.widget<BarChart>(bars).data.minY, full.minY);

      await tester.pumpWidget(
        _canvas(
          CntFireProjectionChart(
            isMasked: false,
            showScenarios: true,
            fireTargetBrl: 200,
            data: List.generate(
              12,
              (i) => FireChartPoint(
                yearLabel: 'Ano $i',
                baseBrl: i * 300,
                conservativeBrl: 200.0 * i,
                optimisticBrl: 400.0 * i,
              ),
            ),
          ),
        ),
      );
      final max = tester.widget<LineChart>(lines).data.maxY;
      await tester.tap(find.byTooltip('Ampliar seis pontos'));
      await tester.pumpAndSettle();
      for (int i = 0; i < 10; i++) {
        await tester.tap(find.byTooltip('Ponto anterior'));
        await tester.pumpAndSettle();
      }
      expect(tester.widget<LineChart>(lines).data.maxY, max);
    },
  );

  testWidgets(
    'Série unitária, valores ausentes, constantes, pequenos e bilionários',
    (tester) async {
      for (final value in [0.0, .007, -3.1, 9876543210.12]) {
        await tester.pumpWidget(
          _canvas(
            CntSummitChart(
              isMasked: false,
              data: [
                WealthPoint(label: 'Único', wealth: null, invested: value),
              ],
            ),
            width: 280,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('cnt-plot')));
        await tester.pumpAndSettle();
        final chart = tester.widget<LineChart>(lines).data;
        expect(chart.minX, -chart.maxX);
        expect(chart.minY, lessThan(chart.maxY));
        expect(find.text(AppFormatters.brl(value)), findsOneWidget);
        expect(find.text('Indisponível'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('O catálogo de dez anos permite consultar os meses sem saldo', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: BlocProvider(
          create: (_) => PrivacyCubit(prefs),
          child: const ChartGallery(example: ChartCase.wealth),
        ),
      ),
    );
    await tester.tap(find.text('10 anos'));
    await tester.pumpAndSettle();
    final values = tester
        .widget<LineChart>(lines)
        .data
        .lineBarsData
        .first
        .spots;
    expect(values, hasLength(120));
    expect(values.where((spot) => spot.isNull()), hasLength(4));
    final area = tester.getRect(lines);
    await tester.tapAt(area.centerLeft + Offset(area.width * 67 / 119, 0));
    await tester.pumpAndSettle();
    expect(find.text('Ago/2022'), findsWidgets);
    expect(find.text('Indisponível'), findsOneWidget);
  });

  test(
    'Cada ponto volta ao índice original, mesmo com 1 ou 5 mil observações',
    () {
      for (final kind in CntPlotKind.values) {
        for (final count in [1, 6, 12, 5000]) {
          final layout = CntPlotLayout(290, 2, count, 0, kind);
          for (int i = 0; i < count; i++) {
            expect(layout.hit(layout.x(i)), i);
          }
        }
      }
    },
  );
}

import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// O que cada gráfico diz além das séries: topo, chegada, média, diferença.
void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget chart, {
    double width = 600,
    bool readings = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: CntReadings(shown: readings, child: chart),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  CntSummitChart wealth(
    List<double?> values, {
    bool masked = false,
    double invested = 100000,
  }) => CntSummitChart(
    isMasked: masked,
    data: [
      for (final (i, v) in values.indexed)
        WealthPoint(
          label: '${['Jan', 'Fev', 'Mar', 'Abr', 'Mai'][i]}/2026',
          wealth: v,
          invested: invested,
        ),
    ],
  );

  testWidgets('A legenda das barras cabe inteira em 390 px', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const width = 326.0;
    await pump(
      tester,
      CntMonthlyComparisonBarChart(
        previousLabel: 'Proventos de 2025',
        currentLabel: 'Proventos de 2026',
        isMasked: false,
        data: const [
          MonthlyDividendBarPoint(
            monthLabel: 'Jan',
            received: 12345.67,
            prevYear: 10234.56,
            announced: 0,
            estimated: 0,
          ),
          MonthlyDividendBarPoint(
            monthLabel: 'Fev',
            received: 22345.67,
            prevYear: 20234.56,
            announced: 0,
            estimated: 0,
          ),
        ],
      ),
      width: width,
    );
    final legend = find.byType(CntLegend);
    expect(tester.getRect(legend).right, lessThanOrEqualTo(width));
    expect(
      find.ancestor(
        of: legend,
        matching: find.byWidgetPredicate(
          (w) =>
              w is SingleChildScrollView &&
              w.scrollDirection == Axis.horizontal,
        ),
      ),
      findsNothing,
    );
    for (final text in ['2025', '20.234,56']) {
      final found = find.descendant(
        of: legend,
        matching: find.textContaining(text, findRichText: true),
      );
      expect(found, findsWidgets, reason: text);
      expect(tester.getRect(found.first).right, lessThanOrEqualTo(width));
    }
  });

  group('Patrimônio', () {
    testWidgets('mostra o topo e a distância até ele', (tester) async {
      await pump(tester, wealth([150000, 200000, 180000, 190000]));
      expect(find.textContaining('TOPO'), findsOneWidget);
      expect(find.textContaining('fev 26'), findsOneWidget);
      expect(find.textContaining('5,0% abaixo do topo'), findsOneWidget);
      expect(find.textContaining('acima do investido'), findsOneWidget);
    });

    testWidgets('o máximo no último ponto é um novo topo', (tester) async {
      await pump(tester, wealth([150000, 180000, 200000]));
      expect(find.textContaining('NOVO TOPO'), findsOneWidget);
      expect(find.textContaining('abaixo do topo'), findsNothing);
    });

    testWidgets('série plana ou curta não tem topo', (tester) async {
      await pump(tester, wealth([150000, 150000, 150000]));
      expect(find.textContaining('TOPO'), findsNothing);
      await pump(tester, wealth([150000, 160000]));
      expect(find.textContaining('TOPO'), findsNothing);
    });

    testWidgets('a lacuna não vira queda até o topo', (tester) async {
      await pump(tester, wealth([150000, 200000, 180000, 190000, null]));
      expect(find.textContaining('TOPO'), findsOneWidget);
      // A frase fala do último saldo conhecido. A leitura do mês sem saldo não
      // compara nada.
      expect(find.textContaining('abaixo do topo'), findsOneWidget);
      expect(find.text('5,0% abaixo do topo de R\$ 200 mil.'), findsOneWidget);
    });

    testWidgets('valores ocultos não mostram dinheiro no topo nem na frase', (
      tester,
    ) async {
      await pump(tester, wealth([150000, 200000, 190000], masked: true));
      expect(find.textContaining('TOPO'), findsOneWidget);
      expect(find.textContaining('mil'), findsNothing);
      expect(
        find.textContaining('Patrimônio acima do investido'),
        findsOneWidget,
      );
    });
  });

  testWidgets('A rentabilidade se compara com o primeiro índice escolhido', (
    tester,
  ) async {
    const data = [
      BenchmarkReturnPoint(
        label: 'Jan/2026',
        personalPct: 0,
        cdiPct: 0,
        ipcaPct: 0,
        ibovPct: 0,
        ifixPct: 0,
        sp500Pct: 0,
      ),
      BenchmarkReturnPoint(
        label: 'Fev/2026',
        personalPct: 7,
        cdiPct: 5.83,
        ipcaPct: 1,
        ibovPct: 9,
        ifixPct: 0,
        sp500Pct: 0,
      ),
    ];
    for (final (keys, answer, text) in [
      (
        {BenchmarkSeriesKey.cdi, BenchmarkSeriesKey.ibov},
        '7,0% em 2 meses, 1,2 p.p. acima do CDI.',
        '1,17 p.p. acima do CDI',
      ),
      (
        {BenchmarkSeriesKey.ibov, BenchmarkSeriesKey.cdi},
        '7,0% em 2 meses, 2,0 p.p. abaixo do IBOV.',
        '2,00 p.p. abaixo do',
      ),
    ]) {
      await pump(
        tester,
        CntBenchmarkReturnChart(
          key: ValueKey(answer),
          data: data,
          activeBenchmarks: keys,
        ),
      );
      // Em repouso, a resposta. Com um ponto escolhido, a distância dele.
      expect(find.text(answer), findsOneWidget);
      expect(find.textContaining(text), findsNothing);
      final plot = find.byKey(const ValueKey('cnt-plot'));
      await tester.tapAt(tester.getTopRight(plot) + const Offset(-70, 40));
      await tester.pumpAndSettle();
      expect(find.text(answer), findsNothing);
      expect(find.textContaining(text), findsOneWidget);
    }
  });

  group('Rosca', () {
    AllocationSlice slice(String label, double share) => AllocationSlice(
      label: label,
      valueBrl: share * 10,
      percentage: share,
      color: Colors.blue,
    );
    const order = ['Ações BR', 'FIIs', 'Cripto', 'ETFs'];

    test('soma em Outros as fatias abaixo de 1,5%', () {
      final parts = AllocationPart.of(
        [
          slice('Cripto', 1),
          slice('FIIs', 40),
          slice('Ações BR', 58),
          slice('ETFs', 1),
          slice('Tesouro', 0),
        ],
        order,
        Colors.grey,
      );
      expect(
        [for (final p in parts) p.slice.label],
        ['Ações BR', 'FIIs', 'Outros'],
      );
      expect(parts.last.slice.percentage, 2);
      expect(parts.last.slice.valueBrl, 20);
      expect(parts.last.sources, [0, 3]);
      expect(parts.last.detail, 'Cripto 1% · ETFs 1%');
    });

    test('uma só fatia pequena fica com o nome dela', () {
      final parts = AllocationPart.of(
        [slice('FIIs', 99), slice('Cripto', 1)],
        order,
        Colors.grey,
      );
      expect(parts.last.slice.label, 'Cripto');
    });

    testWidgets('a lista destaca a classe e avisa a posição recebida', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
      final picked = <int?>[];
      await pump(
        tester,
        BlocProvider(
          create: (_) => PrivacyCubit(prefs),
          child: CntAllocationDonutChart(
            showList: true,
            totalBrl: 1000,
            onSliceTapped: picked.add,
            slices: [slice('FIIs', 40), slice('Ações BR', 60)],
          ),
        ),
      );
      expect(find.text('Total'), findsOneWidget);
      await tester.tap(find.text('FIIs'));
      await tester.pumpAndSettle();
      expect(picked, [0]);
    });
  });

  test('O ano em andamento não entra no crescimento', () {
    AnnualDividendBarPoint year(double v, {bool partial = false}) =>
        AnnualDividendBarPoint(
          yearLabel: '',
          acoesBr: v,
          fiis: 0,
          stocksEua: 0,
          expected: partial ? 50 : 0,
          partial: partial,
        );
    expect(year(150).growthOver(year(100)), 50);
    expect(year(150, partial: true).growthOver(year(100)), isNull);
    expect(year(150).growthOver(year(0)), isNull);
  });

  testWidgets('Indicador sem dado não vira zero', (tester) async {
    await pump(
      tester,
      const CntFundamentalsBarChart.compare(
        valueSuffix: '%',
        assets: ['ALFA3', 'BETA4'],
        indicators: [
          (label: 'DY', values: [4, 5]),
          (label: 'ROE', values: [12, null]),
        ],
      ),
    );
    expect(find.text('BETA4'), findsOneWidget);
    expect(find.text(CntFormat.missing), findsOneWidget);
    expect(find.text('0,00%'), findsNothing);
  });

  group('Projeção', () {
    CntFireProjectionChart fire(
      double target, {
      int? age,
      bool masked = false,
    }) => CntFireProjectionChart(
      isMasked: masked,
      showScenarios: true,
      fireTargetBrl: target,
      currentAge: age,
      data: [
        for (var i = 0; i < 6; i++)
          FireChartPoint(
            yearLabel: '${2026 + i}',
            baseBrl: 100.0 + i * 100,
            conservativeBrl: 100.0 + i * 80,
            optimisticBrl: 100.0 + i * 120,
          ),
      ],
    );

    testWidgets('marca o ano da chegada e a idade', (tester) async {
      await pump(tester, fire(350, age: 40));
      expect(find.text('Hoje'), findsOneWidget);
      expect(find.text('2029 · aos 43 anos'), findsOneWidget);
    });

    testWidgets('com valores ocultos, nem o ano da chegada nem a meta', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final target in [350.0, 9000.0, 50.0]) {
        await pump(tester, fire(target, age: 40, masked: true));
        expect(find.text('Hoje'), findsOneWidget);
        for (final told in ['aos 43', 'Depois de', 'alcançada', 'Meta']) {
          expect(find.textContaining(told), findsNothing, reason: told);
        }
        expect(
          find.bySemanticsLabel(RegExp('chega lá|já chegou|A meta')),
          findsNothing,
        );
        final frame = tester.widget<CntChartFrame>(find.byType(CntChartFrame));
        expect(frame.series.map((line) => line.label), [
          'Base',
          'Otimista',
          'Conservador',
        ]);
      }
      handle.dispose();
    });

    testWidgets('diz quando não chega no horizonte e quando já chegou', (
      tester,
    ) async {
      await pump(tester, fire(9000));
      expect(find.text('Depois de 2031'), findsOneWidget);
      await pump(tester, fire(50));
      expect(find.text('Meta já alcançada'), findsOneWidget);
    });
  });

  group('Textos e contas', () {
    test('onde a série alcança o nível', () {
      ({int index, double at})? cross(List<double?> v, double target) =>
          chartCrossing(v.length, (i) => v[i], target);
      expect(cross([0, 10, 20], 15), (index: 2, at: 1.5));
      expect(cross([20, 30], 15), (index: 0, at: 0.0));
      expect(cross([0, 10], 15), isNull);
      expect(cross([0, null, 20], 10), (index: 2, at: 2.0));
    });

    test('diferença em pontos percentuais', () {
      expect(pointsApart(24.1, 18.3, 'do CDI'), '5,80 p.p. acima do CDI');
      expect(pointsApart(1, 1.001, 'do CDI'), 'Igual ao CDI');
      expect(pointsApart(1, double.nan, 'do CDI'), isNull);
      expect(pointsApart(null, 1, 'do CDI'), isNull);
    });

    test('prazo, período curto e soma corrente', () {
      expect(tenorLabel('12m'), '1A');
      expect(tenorLabel('6m'), '6M');
      expect(tenorLabel('5A'), '5A');
      expect(shortPeriod('S1'), 'S1');
      expect(runningTotal([1, double.nan, -3]), [1, 1, -2]);
    });
  });
}

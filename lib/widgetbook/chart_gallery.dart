import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_sparkline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum ChartCase {
  wealth('Patrimônio', 'Patrimônio e valor investido em reais'),
  returns('Retorno', 'Retorno acumulado e referências em %'),
  allocation('Alocação', 'Composição por classe de ativo'),
  monthly('Renda mensal', 'Recebimentos, anúncios e estimativas em reais'),
  annual('Renda anual', 'Proventos por classe em reais'),
  comparison('Comparativo mensal', 'Recebimentos em reais por ano'),
  fundamentals(
    'Fundamentos',
    'DY e ROE em % · Valores negativos e indisponíveis',
  ),
  focus(
    'Focus',
    'Mediana semanal do IPCA em % · A série de 2028 tem uma lacuna',
  ),
  fire('Projeção FIRE', 'Cenários em reais de hoje · Meta de R\$ 800 mil'),
  rates('Curva de juros', 'Taxas por vencimento em meses · % ao ano'),
  flow('Fluxo de investidores', 'Saldo líquido por grupo em milhões de reais'),
  micro('Minigráficos', 'Histórico curto, constante e indisponível');

  const ChartCase(this.title, this.subtitle);
  final String title, subtitle;
}

/// Os nove conjuntos de dados de teste de um gráfico.
enum ChartSample {
  normal('Normal'),
  onePoint('Um ponto'),
  gap('Com lacuna'),
  flat('Plano'),
  negative('Com negativo'),
  long('250 pontos'),
  masked('Valores ocultos'),
  empty('Vazio'),
  loading('Carregando');

  const ChartSample(this.label);
  final String label;

  /// Os que fazem sentido para [chart]. Mês sem provento é zero, e não lacuna.
  /// Barras por mês ou por ano não chegam a 250. Porcentagens públicas não se
  /// ocultam.
  static List<ChartSample> of(ChartCase chart) {
    final without = switch (chart) {
      ChartCase.wealth => const <ChartSample>{},
      ChartCase.returns || ChartCase.focus || ChartCase.flow => const {masked},
      ChartCase.allocation => const {gap, flat, negative, long},
      ChartCase.monthly ||
      ChartCase.annual ||
      ChartCase.comparison => const {gap, negative, long},
      ChartCase.fundamentals || ChartCase.rates => const {long, masked},
      ChartCase.fire => const {gap, negative, long},
      ChartCase.micro => const {masked, loading},
    };
    return [
      for (final sample in values)
        if (!without.contains(sample)) sample,
    ];
  }
}

const _trend = [
  0.0, 2.2, 1.3, -1.5, 2.8, 4.1, 3.6, 7.4, 9.3, 8.1, 10.9, 7.0, //
];

/// O gráfico de [chart] com os dados de [sample]. O catálogo, as histórias e as
/// imagens de referência usam os mesmos.
Widget chartSample(
  BuildContext context,
  ChartCase chart,
  ChartSample sample, {
  double? height,
}) {
  final c = context.cnt;
  final masked = sample == ChartSample.masked;
  final loading = sample == ChartSample.loading;
  final negative = sample == ChartSample.negative;
  final flat = sample == ChartSample.flat;
  final count = switch (sample) {
    ChartSample.empty || ChartSample.loading => 0,
    ChartSample.onePoint => 1,
    ChartSample.long => 250,
    _ => 12,
  };
  bool gap(int i) => sample == ChartSample.gap && (i == 4 || i == 5);
  // Porcentagem acumulada.
  double at(int i) => flat
      ? 0
      : sample == ChartSample.long
      ? i * .06 + math.sin(i * .09) * 4 + math.sin(i * .41) * 1.4
      : negative
      ? -_trend[i] * 1.3 + (i == 1 ? 5 : 0)
      : _trend[i];
  String month(int i) => sample == ChartSample.long
      ? () {
          final day = DateTime(2025, 1, 2 + i);
          String two(int n) => '$n'.padLeft(2, '0');
          return '${two(day.day)}/${two(day.month)}/${day.year}';
        }()
      : '${_ChartGalleryState.months[i]}/2025';
  // Os gráficos por ano, prazo ou indicador têm menos pontos que os por mês.
  Iterable<int> upTo(int n) => Iterable.generate(math.min(count, n));
  List<MonthlyDividendBarPoint> dividends({bool expected = false}) => [
    for (final i in upTo(12))
      MonthlyDividendBarPoint(
        monthLabel: _ChartGalleryState.months[i],
        received: flat
            ? 180
            : expected && i >= 9
            ? 0
            : 108 + i * 32 + _trend[i] * 18,
        announced: expected && i >= 9 && !flat ? 180 : 0,
        estimated: expected && i >= 10 && !flat ? 210 : 0,
        prevYear: flat ? 180 : 72 + i * 33,
      ),
  ];
  return switch (chart) {
    ChartCase.wealth => CntSummitChart(
      height: height,
      loading: loading,
      isMasked: masked,
      data: [
        for (var i = 0; i < count; i++)
          WealthPoint(
            label: month(i),
            invested: 160000 + (flat ? 0 : i * (count > 12 ? 200 : 2400)),
            wealth: gap(i)
                ? null
                : (160000 + (flat ? 0 : i * (count > 12 ? 200 : 2400))) *
                      (1 + at(i) / 100),
          ),
      ],
    ),
    ChartCase.returns => CntBenchmarkReturnChart(
      height: height,
      loading: loading,
      activeBenchmarks: const {BenchmarkSeriesKey.cdi, BenchmarkSeriesKey.ibov},
      data: [
        for (var i = 0; i < count; i++)
          BenchmarkReturnPoint(
            label: month(i),
            personalPct: gap(i) ? double.nan : at(i),
            cdiPct: flat ? 0 : i * (count > 12 ? .045 : .53),
            ipcaPct: i * .32,
            ibovPct: gap(i) ? double.nan : at(i) * .58 - (flat ? 0 : i * .05),
            ifixPct: i * .55,
            sp500Pct: at(i) * .65 - i * .5,
          ),
      ],
    ),
    ChartCase.allocation => () {
      final slices = [
        if (count == 1)
          ('Ações BR', 100.0)
        else if (count > 0)
          for (final slice in [
            ('Ações BR', 42.0),
            ('FIIs', 25.0),
            ('Stocks EUA', 19.0),
            ('Renda Fixa', 11.8),
            ('Cripto', 1.3),
            ('ETFs', .9),
          ])
            slice,
      ];
      return CntAllocationDonutChart(
        showList: true,
        loading: loading,
        isMasked: masked ? true : null,
        totalBrl: 184320,
        onSliceTapped: (_) {},
        slices: [
          for (final (label, share) in slices)
            AllocationSlice(
              label: label,
              percentage: share,
              valueBrl: 1843.2 * share,
              color: c.assetClassColor(label),
            ),
        ],
      );
    }(),
    ChartCase.monthly => CntStackedDividendsChart(
      height: height,
      loading: loading,
      isMasked: masked,
      data: dividends(expected: true),
      totalLabel: 'Total do ano',
      averageBrl: count == 12 ? (flat ? 180 : 262) : null,
      currentMonthIndex: count == 12 ? 8 : null,
      tapLabel: (i) => 'Abrir extrato de ${_ChartGalleryState.months[i]}',
      onMonthTapped: (_) {},
    ),
    ChartCase.annual => CntAnnualDividendsChart(
      height: height,
      loading: loading,
      isMasked: masked,
      data: [
        for (final i in upTo(5))
          AnnualDividendBarPoint(
            yearLabel: '${2021 + i}',
            acoesBr: flat ? 900 : 820 + i * 410,
            fiis: flat ? 400 : 370 + i * i * 95,
            stocksEua: flat ? 200 : 150 + i * 98,
            expected: i == 4 && !flat ? 1240 : 0,
            partial: i == 4 && !flat,
          ),
      ],
    ),
    ChartCase.comparison => CntMonthlyComparisonBarChart(
      height: height,
      loading: loading,
      isMasked: masked,
      previousLabel: '2024',
      currentLabel: '2025',
      data: dividends(),
    ),
    ChartCase.fundamentals => CntFundamentalsBarChart.compare(
      height: height,
      loading: loading,
      valueSuffix: '%',
      assets: const ['ALFA3', 'BETA4', 'GAMA3'],
      indicators: [
        for (final i in upTo(4))
          (
            label: ['DY', 'ROE', 'Margem líquida', 'Crescimento'][i],
            values: flat
                ? [8, 8, 8]
                : <List<double?>>[
                    [6.4, 4.8, 8.1],
                    [14.2, sample == ChartSample.gap ? null : 18.6, 11.3],
                    [9.7, 12.5, negative ? -3.4 : 7.2],
                    [
                      sample == ChartSample.gap ? null : 5.1,
                      negative ? -8.8 : 3.9,
                      10.4,
                    ],
                  ][i],
          ),
      ],
    ),
    ChartCase.focus => CntFocusHistoryChart(
      height: height ?? CntFocusHistoryChart.defaultHeight,
      loading: loading,
      unitSuffix: '%',
      data: [
        for (var i = 0; i < count; i++)
          FocusHistoryPoint(
            label: count > 12 ? month(i) : 'S${i + 1}',
            value2026: gap(i)
                ? double.nan
                : negative
                ? .6 - i * .12
                : 4.9 - at(i) * .05,
            value2027: negative ? .9 - i * .06 : 4.4 - at(i) * .03,
            value2028: i == 8 && sample == ChartSample.gap
                ? null
                : negative
                ? 1.2
                : flat
                ? 4
                : 4.05 - i * (count > 12 ? .001 : .02),
          ),
      ],
    ),
    ChartCase.fire => CntFireProjectionChart(
      height: height,
      loading: loading,
      isMasked: masked,
      fireTargetBrl: 800000,
      showScenarios: true,
      currentAge: 37,
      data: [
        for (var i = 0; i <= (count == 12 ? 20 : count - 1); i++)
          FireChartPoint(
            yearLabel: '${2026 + i}',
            baseBrl: 125000 + (flat ? 0 : 14000.0 * i + 1280 * i * i),
            conservativeBrl: 125000 + (flat ? 0 : 12000.0 * i + 920 * i * i),
            optimisticBrl: 125000 + (flat ? 0 : 16000.0 * i + 1760 * i * i),
          ),
      ],
    ),
    ChartCase.rates => () {
      final terms = [3, 6, 12, 24, 36, 60, 84, 120];
      double pre(int i) => flat
          ? 12
          : negative
          ? .4 - i * .15
          : 13.6 - i * .32 + (i > 4 ? (i - 4) * .4 : 0);
      return CntYieldCurveChart(
        height: height,
        loading: loading,
        data: [
          for (final i in upTo(8))
            (
              label: '${terms[i]}m',
              pre: gap(i) ? double.nan : pre(i),
              real: 6.9 - i * .1,
              implied: 5.1 + i * .06,
            ),
        ],
        weekAgo: [for (final i in upTo(8)) pre(i) + (flat ? 0 : .18)],
        monthAgo: [for (final i in upTo(8)) pre(i) + (flat ? 0 : .42 - i * .1)],
      );
    }(),
    ChartCase.flow => CntInvestorFlowChart(
      height: height,
      loading: loading,
      showAccumulated: count == 12,
      data: [
        for (var i = 0; i < count; i++)
          (
            date: month(i),
            foreign: gap(i)
                ? double.nan
                : flat
                ? 120
                : count > 12
                ? math.sin(i * .2) * 480
                : negative
                ? -180 - _trend[i] * 40
                : (_trend[i] - 5) * 104,
            institutional: flat ? 120 : (_trend[11 - i % 12] - 4) * -51,
            individual: flat ? 120 : (i % 4 - 1) * 87,
          ),
      ],
    ),
    ChartCase.micro => CntSparkline(
      size: CntSparklineSize.card,
      period: 'em 30 dias',
      values: [
        for (var i = 0; i < count; i++) gap(i) ? double.nan : 100 + at(i),
      ],
    ),
  };
}

class ChartGallery extends StatefulWidget {
  const ChartGallery({super.key, required this.example});
  final ChartCase example;
  @override
  State<ChartGallery> createState() => _ChartGalleryState();
}

class _ChartGalleryState extends State<ChartGallery> {
  static const _nameWidth = 132.0;
  static const months = [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];
  static const change = [
    0.0,
    2.2,
    1.3,
    -1.5,
    2.8,
    4.1,
    3.6,
    7.4,
    9.3,
    8.1,
    10.9,
    13.5,
  ];
  final benchmarks = {BenchmarkSeriesKey.cdi, BenchmarkSeriesKey.ibov};
  int? selected;
  bool scenarios = true;
  ChartSample? sample;
  int period = 12;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final item = widget.example;
    final masked = context.select((PrivacyCubit c) => c.state);
    final personal = ![
      ChartCase.returns,
      ChartCase.fundamentals,
      ChartCase.focus,
      ChartCase.rates,
      ChartCase.flow,
      ChartCase.micro,
    ].contains(item);
    final decade = period == 120;
    final indices = List.generate(period, (i) => decade ? i : 12 - period + i);
    String date(int i) =>
        decade ? '${months[i % 12]}/${2017 + i ~/ 12}' : months[i];
    double trend(int i) => decade
        ? i * 1.06 +
              math.sin(i * .33) * 9 +
              math.sin(i * 1.62) * 3 -
              (i >= 38 && i < 45 ? 25 : 0)
        : change[i];
    final monthly = [
      if (item == ChartCase.monthly || item == ChartCase.comparison)
        for (final i in indices)
          MonthlyDividendBarPoint(
            monthLabel: months[i],
            received: (i + 1) * 32.0 + change[i] * 18 + 76,
            announced: item == ChartCase.monthly && i >= 9 ? 95.0 : 0,
            estimated: item == ChartCase.monthly && i >= 10 ? 110.0 : 0,
            prevYear: 72 + i * 33.0,
          ),
    ];
    final width = MediaQuery.sizeOf(context).width;
    final height = width >= 768 ? 302.0 : 246.0;
    final graph = sample != null
        ? chartSample(context, item, sample!, height: height)
        : switch (item) {
            ChartCase.wealth => CntSummitChart(
              height: height,
              isMasked: masked,
              data: [
                for (final i in indices)
                  WealthPoint(
                    label: date(i),
                    invested: 240000 + i * 7200.0,
                    wealth: decade && i >= 66 && i <= 69
                        ? null
                        : (240000 + i * 7200) * (1 + trend(i) / 100),
                  ),
              ],
            ),
            ChartCase.returns => CntBenchmarkReturnChart(
              height: height,
              activeBenchmarks: benchmarks,
              data: [
                for (final i in indices)
                  BenchmarkReturnPoint(
                    label: date(i),
                    personalPct: trend(i),
                    cdiPct: i * .93,
                    ipcaPct: i * .32,
                    ibovPct: trend(i) * .78 + i * .13,
                    ifixPct: i * .55,
                    sp500Pct: trend(i) * .65 - i * .5,
                  ),
              ],
            ),
            ChartCase.monthly => CntStackedDividendsChart(
              height: height,
              data: monthly,
              isMasked: masked,
              totalLabel: 'Total do ano',
              selectedMonthIndex: selected,
              onMonthTapped: (i) => setState(() => selected = i),
            ),
            ChartCase.annual => CntAnnualDividendsChart(
              height: height,
              isMasked: masked,
              data: [
                for (int i = 0; i < 6; i++)
                  AnnualDividendBarPoint(
                    yearLabel: '${2021 + i}',
                    acoesBr: 820 + i * 410.0,
                    fiis: 370 + i * i * 95.0,
                    stocksEua: 150 + i * 98.0,
                  ),
              ],
            ),
            ChartCase.comparison => CntMonthlyComparisonBarChart(
              height: height,
              data: monthly,
              isMasked: masked,
              previousLabel: '2024',
              currentLabel: '2025',
            ),
            ChartCase.fundamentals => CntFundamentalsBarChart(
              height: height,
              primaryLabel: 'DY',
              secondaryLabel: 'ROE',
              valueSuffix: '%',
              data: [
                for (int i = 0; i < 5; i++)
                  FundamentalBarItem(
                    label: ['ALFA3', 'RIO4', 'SOL3', 'BRAV4', 'LUA3'][i],
                    primaryValue: [4.3, 6.8, 2.8, 0.0, 5.2][i],
                    secondaryValue: [12.5, 17.2, -4.7, null, 7.8][i],
                  ),
              ],
            ),
            ChartCase.focus => CntFocusHistoryChart(
              height: height,
              unitSuffix: '%',
              data: [
                for (final i in indices)
                  FocusHistoryPoint(
                    label: 'S${i + 1}',
                    value2026: 4.9 - change[i] * .05,
                    value2027: 4.4 - change[i] * .04,
                    value2028: i == 8 ? null : 4.05 - i * .025,
                    value2029: 3.65 - i * .01,
                  ),
              ],
            ),
            ChartCase.fire => CntFireProjectionChart(
              height: height,
              isMasked: masked,
              fireTargetBrl: 800000,
              showScenarios: scenarios,
              data: [
                for (int i = 0; i <= 20; i++)
                  FireChartPoint(
                    yearLabel: '${2026 + i}',
                    baseBrl: 125000 + 14000 * i + 1280.0 * i * i,
                    conservativeBrl: 125000 + 12000 * i + 920.0 * i * i,
                    optimisticBrl: 125000 + 16000 * i + 1760.0 * i * i,
                  ),
              ],
            ),
            ChartCase.allocation => allocation(context),
            ChartCase.rates => CntYieldCurveChart(
              data: [
                for (final i in [1, 3, 6, 12, 18, 24, 36, 48, 60, 120])
                  (
                    label: '${i}m',
                    pre: 11.4 + i * .008,
                    real: 6.9 - i * .006,
                    implied:
                        100 *
                        ((1 + (11.4 + i * .008) / 100) /
                                (1 + (6.9 - i * .006) / 100) -
                            1),
                  ),
              ],
            ),
            ChartCase.flow => CntInvestorFlowChart(
              data: [
                for (int i = 0; i < 12; i++)
                  (
                    date: months[i],
                    foreign: (change[i] - 6) * 104.0,
                    institutional: change[11 - i] * 51 - 132.0,
                    individual: (i % 4 - 1) * 87.0,
                  ),
              ],
            ),
            ChartCase.micro => Column(
              children: [
                for (final (name, points) in <(String, List<double>)>[
                  ('Alta', change),
                  ('Queda', change.reversed.toList()),
                  ('Estável', [3, 3, 3]),
                  ('5 pregões', [22.2, 23, 21.9, 22.3, 23.4]),
                  ('Sem histórico', []),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Wrap(
                      spacing: 20,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: _nameWidth,
                          child: Text(name, style: t.body),
                        ),
                        CntSparkline(
                          values: points,
                          size: CntSparklineSize.card,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          };
    return Scaffold(
      backgroundColor: c.canvas,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: width < 768 ? 12 : 24,
          vertical: CntSpace.x3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Dados fictícios', style: t.label),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (personal)
                      IconButton(
                        tooltip: masked ? 'Mostrar valores' : 'Ocultar valores',
                        icon: Icon(
                          masked ? LucideIcons.eye : LucideIcons.eyeOff,
                          size: CntSize.iconMd,
                        ),
                        onPressed: () =>
                            context.read<PrivacyCubit>().setMasked(!masked),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            CntSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 16,
                    runSpacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: t.pageTitle),
                          const SizedBox(height: 4),
                          Text(
                            item == ChartCase.fire && masked
                                ? 'Cenários em reais de hoje'
                                : item.subtitle,
                            style: t.label,
                          ),
                        ],
                      ),
                      if ([
                            ChartCase.wealth,
                            ChartCase.monthly,
                            ChartCase.comparison,
                            ChartCase.returns,
                          ].contains(item) &&
                          sample == null)
                        CntChartTabs<int>(
                          items: [
                            (id: 6, label: '6 meses'),
                            (id: 12, label: '12 meses'),
                            if (item == ChartCase.wealth ||
                                item == ChartCase.returns)
                              (id: 120, label: '10 anos'),
                          ],
                          selected: period,
                          onChanged: (p) => setState(() {
                            period = p;
                            selected = null;
                          }),
                        ),
                      if (item == ChartCase.fire && sample == null)
                        CntFilterChip(
                          label: 'Comparar cenários',
                          selected: scenarios,
                          onTap: () => setState(() => scenarios = !scenarios),
                        ),
                    ],
                  ),
                  SizedBox(height: width >= 768 ? CntSpace.x8 : CntSpace.x6),
                  graph,
                  if (item == ChartCase.returns && sample == null) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: width >= 768 ? 14 : 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (width >= 768) Text('Comparar com', style: t.label),
                        for (final b in BenchmarkSeriesKey.values)
                          CntChartReference(
                            label: b.label,
                            color: b.colorFor(c),
                            dash: b.dash,
                            selected: benchmarks.contains(b),
                            onTap: () => setState(() {
                              if (!benchmarks.remove(b)) benchmarks.add(b);
                            }),
                          ),
                      ],
                    ),
                  ],
                  if (decade && sample == null && item == ChartCase.wealth) ...[
                    const SizedBox(height: 8),
                    Text(
                      '120 meses · Sem saldo de jul a out de 2022.',
                      style: t.label,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Dados de teste', style: t.label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in ChartSample.of(item))
                  CntFilterChip(
                    label: option.label,
                    selected: (sample ?? ChartSample.normal) == option,
                    onTap: () => setState(() {
                      sample = option == ChartSample.normal ? null : option;
                      selected = null;
                    }),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget allocation(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final parts = [
      for (final (label, p) in [
        ('Ações BR', 42.0),
        ('FIIs', 28.0),
        ('Stocks EUA', 19.0),
        ('Renda Fixa', 11.0),
      ])
        AllocationSlice(
          label: label,
          percentage: p,
          valueBrl: p * 3200,
          color: c.assetClassColor(label),
        ),
    ];
    void pick(int? i) => setState(() => selected = i);
    final ring = CntAllocationDonutChart(
      totalBrl: 320000,
      slices: parts,
      selectedIndex: selected,
      onSliceTapped: pick,
      size: MediaQuery.sizeOf(context).width >= 768 ? 268 : 216,
    );
    final list = Column(
      children: [
        for (int i = 0; i < parts.length; i++)
          CntPressable(
            onTap: () => pick(selected == i ? null : i),
            selected: selected == i,
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: CntSpace.x4,
                horizontal: CntSpace.x2,
              ),
              decoration: BoxDecoration(
                color: selected == i ? c.primarySoft : null,
                borderRadius: CntRadius.controls,
              ),
              child: Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: parts[i].color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: CntSpace.x3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(parts[i].label, style: t.body),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          borderRadius: CntRadius.controls,
                          minHeight: 4,
                          backgroundColor: c.borderSubtle,
                          color: parts[i].color,
                          value: parts[i].percentage / 100,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Text(
                    '${parts[i].percentage.toInt()}%',
                    style: t.bodyStrong.copyWith(
                      fontFeatures: CntTheme.tabular,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (_, box) => box.maxWidth >= 600
          ? Row(
              children: [
                ring,
                const SizedBox(width: 40),
                Expanded(child: list),
              ],
            )
          : Column(children: [ring, list]),
    );
  }
}

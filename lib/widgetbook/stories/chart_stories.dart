import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

const _months = [
  'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', //
  'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
];
const _trend = [
  0.0, 2.2, 1.3, -1.5, 2.8, 4.1, 3.6, 7.4, 9.3, 8.1, 10.9, 13.5, //
];

/// Normal, um ponto e vazio. Os demais conjuntos de `padroes.md` 7 entram com
/// os gráficos novos, na 5.18.
List<StoryCell> _states<T>(List<T> data, Widget Function(List<T>) chart) => [
  ('Normal', chart(data)),
  ('Um ponto', chart(data.take(1).toList())),
  ('Vazio', chart(const [])),
];

final _wealth = [
  for (final (i, change) in _trend.indexed)
    WealthPoint(
      label: _months[i],
      invested: 240000 + i * 7200,
      wealth: i == 4 ? null : (240000 + i * 7200) * (1 + change / 100),
    ),
];
final _dividends = [
  for (final (i, change) in _trend.indexed)
    MonthlyDividendBarPoint(
      monthLabel: _months[i],
      received: i < 9 ? 108 + i * 32 + change * 18 : 0,
      announced: i >= 9 ? 180 : 0,
      estimated: i >= 10 ? 210 : 0,
      prevYear: 72 + i * 33,
    ),
];
final _annual = [
  for (var i = 0; i < 4; i++)
    AnnualDividendBarPoint(
      yearLabel: '${2022 + i}',
      acoesBr: 820 + i * 410,
      fiis: 370 + i * i * 95,
      stocksEua: 150 + i * 98,
    ),
];
final _fire = [
  for (var i = 0; i <= 20; i++)
    FireChartPoint(
      yearLabel: '${2026 + i}',
      baseBrl: 125000 + 14000.0 * i + 1280 * i * i,
      conservativeBrl: 125000 + 12000.0 * i + 920 * i * i,
      optimisticBrl: 125000 + 16000.0 * i + 1760 * i * i,
    ),
];

final chartStories = <CatalogStory>[
  CatalogStory(
    'CntChartFrame',
    StoryFamily.charts,
    'Base dos gráficos de linha e de coluna: leitura, eixo, cursor e tabela.\n'
        'As telas usam os gráficos prontos, não esta moldura.',
    (context) {
      final c = context.cnt;
      Widget frame(
        CntPlotKind kind, {
        int points = 12,
        bool loading = false,
        int? partialFrom,
        int? selected,
        Widget? freshness,
      }) => CntChartFrame(
        height: 220,
        title: 'Rentabilidade da carteira',
        kind: kind,
        loading: loading,
        partialFrom: partialFrom,
        selected: selected,
        freshness: freshness,
        change: CntReadingChange.gain,
        labels: _months.take(points).toList(),
        axisSuffix: '%',
        format: (value) => '${value.toStringAsFixed(1)}%',
        zeroBaseline: kind != CntPlotKind.line,
        series: [
          CntSeries('Carteira', c.primary, (i) => _trend[i]),
          CntSeries(
            'CDI',
            c.benchmarkColor('cdi'),
            (i) => i * .93,
            dash: BenchmarkSeriesKey.cdi.dash,
            hatched: kind != CntPlotKind.line,
          ),
        ],
      );
      return [
        ('Linha', frame(CntPlotKind.line)),
        ('Colunas, com negativo e previsto', frame(CntPlotKind.columns)),
        ('Ponto escolhido', frame(CntPlotKind.line, selected: 7)),
        (
          'Fim parcial e dado atrasado',
          frame(
            CntPlotKind.line,
            partialFrom: 10,
            freshness: const CntFreshness.stale('24/07, 11h32'),
          ),
        ),
        ('Um ponto', frame(CntPlotKind.line, points: 1)),
        ('Sem dados', frame(CntPlotKind.line, points: 0)),
        ('Carregando linha', frame(CntPlotKind.line, loading: true)),
        ('Carregando colunas', frame(CntPlotKind.columns, loading: true)),
      ];
    },
  ),
  CatalogStory(
    'CntWealthEvolutionChart',
    StoryFamily.charts,
    'Patrimônio e valor investido ao longo do tempo.\n'
        'Mês sem saldo fica como lacuna, nunca como zero.',
    (_) => [
      ..._states(
        _wealth,
        (data) => CntWealthEvolutionChart(data: data, isMasked: false),
      ),
      (
        'Valores ocultos',
        CntWealthEvolutionChart(data: _wealth, isMasked: true),
      ),
    ],
  ),
  CatalogStory(
    'CntBenchmarkReturnChart',
    StoryFamily.charts,
    'Retorno acumulado da carteira contra índices.\n'
        'A carteira é a linha cheia. Os índices usam traço.',
    (_) => _states(
      [
        for (final (i, value) in _trend.indexed)
          BenchmarkReturnPoint(
            label: _months[i],
            personalPct: value,
            cdiPct: i * .93,
            ipcaPct: i * .32,
            ibovPct: value * .78 + i * .13,
            ifixPct: i * .55,
            sp500Pct: value * .65 - i * .5,
          ),
      ],
      (data) => CntBenchmarkReturnChart(
        data: data,
        activeBenchmarks: const {
          BenchmarkSeriesKey.cdi,
          BenchmarkSeriesKey.ibov,
        },
      ),
    ),
  ),
  CatalogStory(
    'CntAllocationDonutChart',
    StoryFamily.charts,
    'Composição por classe, com a cor fixa de cada uma.\n'
        'Sempre com a lista ao lado: o anel não traz os nomes.',
    (context) {
      final slices = [
        for (final (label, share) in [
          ('Ações BR', 42.0),
          ('FIIs', 28.0),
          ('Stocks EUA', 19.0),
          ('Renda Fixa', 11.0),
        ])
          AllocationSlice(
            label: label,
            percentage: share,
            valueBrl: share * 3200,
            color: context.cnt.assetClassColor(label),
          ),
      ];
      Widget ring(List<AllocationSlice> data, [int? selected]) =>
          CntAllocationDonutChart(
            slices: data,
            totalBrl: 320000,
            selectedIndex: selected,
            onSliceTapped: storyNoop,
          );
      return [
        ('Normal', ring(slices)),
        ('Classe escolhida', ring(slices, 1)),
        ('Vazio', ring(const [])),
      ];
    },
  ),
  CatalogStory(
    'CntStackedDividendsChart',
    StoryFamily.charts,
    'Proventos do ano por mês: recebido, anunciado e estimado.\n'
        'O toque num mês filtra a lista abaixo.',
    (_) {
      Widget chart(
        List<MonthlyDividendBarPoint> data, {
        bool masked = false,
        int? month,
      }) => CntStackedDividendsChart(
        data: data,
        isMasked: masked,
        totalLabel: 'Total do ano',
        selectedMonthIndex: month,
        onMonthTapped: storyNoop,
      );
      return [
        ..._states(_dividends, chart),
        ('Mês escolhido', chart(_dividends, month: 7)),
        ('Valores ocultos', chart(_dividends, masked: true)),
      ];
    },
  ),
  CatalogStory(
    'CntAnnualDividendsChart',
    StoryFamily.charts,
    'Proventos por ano, divididos por classe.\n'
        'Compara anos completos. O ano corrente é parcial.',
    (_) => [
      ..._states(
        _annual,
        (data) => CntAnnualDividendsChart(data: data, isMasked: false),
      ),
      (
        'Valores ocultos',
        CntAnnualDividendsChart(data: _annual, isMasked: true),
      ),
    ],
  ),
  CatalogStory(
    'CntMonthlyComparisonBarChart',
    StoryFamily.charts,
    'O mesmo mês em dois anos, lado a lado.\n'
        'O ano atual tem a cor da marca, o anterior é neutro.',
    (_) {
      Widget chart(List<MonthlyDividendBarPoint> data, [bool masked = false]) =>
          CntMonthlyComparisonBarChart(
            data: data,
            isMasked: masked,
            previousLabel: '2024',
            currentLabel: '2025',
          );
      return [
        ..._states(_dividends, chart),
        ('Valores ocultos', chart(_dividends, true)),
      ];
    },
  ),
  CatalogStory(
    'CntFundamentalsBarChart',
    StoryFamily.charts,
    'Um ou dois indicadores de empresa por período.\n'
        'Prejuízo desce do zero e dado ausente não vira zero.',
    (_) => _states(
      [
        for (final (year, dy, roe) in [
          ('2021', 4.3, 12.5),
          ('2022', 6.8, 17.2),
          ('2023', 2.8, -4.7),
          ('2024', 0.0, null),
          ('2025', 5.2, 7.8),
        ])
          FundamentalBarItem(
            label: year,
            primaryValue: dy,
            secondaryValue: roe,
          ),
      ],
      (data) => CntFundamentalsBarChart(
        data: data,
        primaryLabel: 'DY',
        secondaryLabel: 'ROE',
        valueSuffix: '%',
      ),
    ),
  ),
  CatalogStory(
    'CntFocusHistoryChart',
    StoryFamily.charts,
    'Como a mediana do Focus mudou, semana a semana, por ano previsto.\n'
        'Semana sem projeção fica como lacuna.',
    (_) => _states([
      for (final (i, value) in _trend.indexed)
        FocusHistoryPoint(
          label: 'S${i + 1}',
          value2026: 4.9 - value * .05,
          value2027: 4.4 - value * .04,
          value2028: i == 8 ? null : 4.05 - i * .025,
          value2029: 3.65 - i * .01,
        ),
    ], (data) => CntFocusHistoryChart(data: data, unitSuffix: '%')),
  ),
  CatalogStory(
    'CntFireProjectionChart',
    StoryFamily.charts,
    'Projeção do patrimônio até a independência, em reais de hoje.\n'
        'A meta é a linha tracejada. É simulação, não promessa.',
    (_) {
      Widget chart(
        List<FireChartPoint> data, {
        bool scenarios = true,
        bool masked = false,
      }) => CntFireProjectionChart(
        data: data,
        fireTargetBrl: 800000,
        showScenarios: scenarios,
        isMasked: masked,
      );
      return [
        ..._states(_fire, chart),
        ('Só o cenário base', chart(_fire, scenarios: false)),
        ('Valores ocultos', chart(_fire, masked: true)),
      ];
    },
  ),
  CatalogStory(
    'CntYieldCurveChart',
    StoryFamily.charts,
    'Taxas de juros por prazo: prefixada, real e inflação implícita.\n'
        'O eixo é o prazo, não o tempo passado.',
    (_) => _states<CntYieldPoint>([
      for (final months in [3, 6, 12, 24, 36, 60, 120])
        (
          label: '${months}m',
          pre: 11.4 + months * .008,
          real: 6.9 - months * .006,
          implied: 4.2 + months * .013,
        ),
    ], (data) => CntYieldCurveChart(data: data)),
  ),
  CatalogStory(
    'CntInvestorFlowChart',
    StoryFamily.charts,
    'Compras menos vendas por tipo de investidor, em milhões de reais.\n'
        'Saída fica abaixo do zero.',
    (_) => _states<CntFlowPoint>([
      for (final (i, value) in _trend.indexed)
        (
          date: _months[i],
          foreign: (value - 6) * 104,
          institutional: _trend[11 - i] * 51 - 132,
          individual: (i % 4 - 1) * 87,
        ),
    ], (data) => CntInvestorFlowChart(data: data)),
  ),
  CatalogStory(
    'CntMicroSparkline',
    StoryFamily.charts,
    'Forma recente do preço numa linha de tabela.\n'
        'Sem eixo e sem leitura: o número fica ao lado.',
    (_) => [
      (
        'Alta, queda, estável e sem histórico',
        storyRow([
          for (final (values, positive) in <(List<double>, bool)>[
            (_trend, true),
            (_trend.reversed.toList(), false),
            ([3, 3, 3], true),
            ([], true),
          ])
            CntMicroSparkline(
              values: values,
              positive: positive,
              width: 112,
              height: CntSpace.x8,
            ),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntChartTabs',
    StoryFamily.charts,
    'Período do gráfico, no trilho. A versão maior troca o assunto.\n'
        'Fica acima do desenho, do lado direito quando couber.',
    (_) => [
      for (final heading in [false, true])
        (
          heading ? 'Assunto' : 'Período',
          storyNatural(
            StoryValue(
              1,
              (value, set) => CntChartTabs<int>(
                heading: heading,
                items: heading
                    ? const [
                        (id: 1, label: 'Patrimônio'),
                        (id: 2, label: 'Retorno'),
                      ]
                    : const [
                        (id: 0, label: '6 meses'),
                        (id: 1, label: '12 meses'),
                        (id: 2, label: '10 anos'),
                      ],
                selected: value,
                onChanged: set,
              ),
            ),
          ),
        ),
    ],
  ),
  CatalogStory(
    'CntChartReference',
    StoryFamily.charts,
    'Liga ou desliga um índice no gráfico e serve de legenda.\n'
        'Desligado continua visível, sem a cor.',
    (context) => [
      (
        'Ligado com valor, ligado e desligado',
        storyRow([
          for (final (key, value, selected) in [
            (BenchmarkSeriesKey.cdi, '+10,2%', true),
            (BenchmarkSeriesKey.ibov, null, true),
            (BenchmarkSeriesKey.ifix, null, false),
          ])
            CntChartReference(
              label: key.label,
              value: value,
              color: key.colorFor(context.cnt),
              dash: key.dash,
              selected: selected,
              onTap: storyNoop,
            ),
        ]),
      ),
    ],
  ),
];

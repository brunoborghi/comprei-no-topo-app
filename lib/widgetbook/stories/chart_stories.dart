import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_sparkline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/widgetbook/chart_gallery.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

const _months = [
  'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', //
  'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
];
const _trend = [
  0.0, 2.2, 1.3, -1.5, 2.8, 4.1, 3.6, 7.4, 9.3, 8.1, 10.9, 13.5, //
];

/// Os conjuntos de dados de teste que cabem ao gráfico.
List<StoryCell> _samples(BuildContext context, ChartCase chart) => [
  for (final sample in ChartSample.of(chart))
    (sample.label, chartSample(context, chart, sample)),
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
        format: (value) => CntFormat.percent(value, decimals: 1),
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
    'Patrimônio e valor investido ao longo do tempo, com o nível do topo.\n'
        'Mês sem saldo fica como lacuna, nunca como zero.',
    (context) => [
      ..._samples(context, ChartCase.wealth),
      (
        'No topo, com aportes',
        CntWealthEvolutionChart(
          isMasked: false,
          showContributions: true,
          data: [
            for (var i = 0; i < 12; i++)
              WealthPoint(
                label: '${_months[i]}/2025',
                invested: 150000 + (i ~/ 3) * 6000,
                wealth: 150000 + i * 3100 + (i ~/ 3) * 1500,
                contribution: i % 3 == 0 && i > 0 ? 6000 : null,
              ),
          ],
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntBenchmarkReturnChart',
    StoryFamily.charts,
    'Retorno acumulado da carteira contra índices.\n'
        'A leitura diz a diferença para o primeiro índice escolhido.',
    (context) => _samples(context, ChartCase.returns),
  ),
  CatalogStory(
    'CntAllocationDonutChart',
    StoryFamily.charts,
    'Composição por classe, com a cor fixa de cada uma.\n'
        'Sempre com a lista: a do gráfico ou a da própria tela.',
    (context) {
      final slices = [
        for (final (label, share, target) in [
          ('Ações BR', 42.0, 35.0),
          ('FIIs', 28.0, 30.0),
          ('Stocks EUA', 19.0, 25.0),
          ('Renda Fixa', 11.0, 10.0),
        ])
          AllocationSlice(
            label: label,
            percentage: share,
            targetPct: target,
            valueBrl: share * 3200,
            color: context.cnt.assetClassColor(label),
          ),
      ];
      return [
        ..._samples(context, ChartCase.allocation),
        (
          'Classe escolhida, com metas e sem lista',
          CntAllocationDonutChart(
            slices: slices,
            totalBrl: 320000,
            selectedIndex: 1,
            onSliceTapped: storyNoop,
          ),
        ),
      ];
    },
  ),
  CatalogStory(
    'CntStackedDividendsChart',
    StoryFamily.charts,
    'Proventos do ano por mês: o recebido cheio e o previsto hachurado.\n'
        'O toque num mês abre o extrato dele.',
    (context) => [
      ..._samples(context, ChartCase.monthly),
      (
        'Por classe, com um mês escolhido',
        CntStackedDividendsChart(
          isMasked: false,
          totalLabel: 'Total do ano',
          selectedMonthIndex: 7,
          onMonthTapped: storyNoop,
          data: [
            for (final (i, name) in _months.indexed)
              MonthlyDividendBarPoint(
                monthLabel: name,
                received: i < 9 ? 220 + i * 30 : 0,
                announced: i < 9 ? 0 : 260,
                estimated: 0,
                receivedByClass: i < 9
                    ? {'Ações BR': 100 + i * 20, 'FIIs': 120 + i * 10}
                    : const {},
                expectedByClass: i < 9
                    ? const {}
                    : const {'Ações BR': 110, 'FIIs': 150},
              ),
          ],
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntAnnualDividendsChart',
    StoryFamily.charts,
    'Proventos por ano, com o crescimento sobre o anterior.\n'
        'O ano corrente é parcial e não entra na comparação.',
    (context) => _samples(context, ChartCase.annual),
  ),
  CatalogStory(
    'CntMonthlyComparisonBarChart',
    StoryFamily.charts,
    'O mesmo mês em dois anos, lado a lado.\n'
        'O ano de comparação tem a mesma cor, vazada.',
    (context) => _samples(context, ChartCase.comparison),
  ),
  CatalogStory(
    'CntFundamentalsBarChart',
    StoryFamily.charts,
    'Indicadores lado a lado, com uma cor por ativo, ou uma série por ano.\n'
        'Prejuízo desce do zero e dado ausente não vira zero.',
    (context) => [
      ..._samples(context, ChartCase.fundamentals),
      (
        'Série por ano',
        CntFundamentalsBarChart(
          primaryLabel: 'Receita',
          secondaryLabel: 'Lucro',
          valueSuffix: ' bi',
          data: [
            for (final (year, revenue, profit) in [
              ('2021', 14.3, 2.5),
              ('2022', 16.8, 3.2),
              ('2023', 15.1, -1.7),
              ('2024', 18.0, null),
              ('2025', 21.2, 4.8),
            ])
              FundamentalBarItem(
                label: year,
                primaryValue: revenue,
                secondaryValue: profit,
              ),
          ],
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntFocusHistoryChart',
    StoryFamily.charts,
    'Como a mediana do Focus mudou, semana a semana, por ano previsto.\n'
        'Semana sem projeção fica como lacuna.',
    (context) => [
      ..._samples(context, ChartCase.focus),
      (
        'IPCA, com a meta',
        CntFocusHistoryChart(
          unitSuffix: '%',
          target: (low: 1.5, high: 4.5),
          data: [
            for (var i = 0; i < 12; i++)
              FocusHistoryPoint(
                label: 'S${i + 1}',
                value2026: 4.9 - i * .06,
                value2027: 4.1 - i * .02,
              ),
          ],
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntFireProjectionChart',
    StoryFamily.charts,
    'Projeção do patrimônio até a independência, em reais de hoje.\n'
        'A faixa vai do cenário conservador ao otimista. É simulação.',
    (context) => _samples(context, ChartCase.fire),
  ),
  CatalogStory(
    'CntYieldCurveChart',
    StoryFamily.charts,
    'Taxa por prazo, hoje e antes. O eixo é o prazo, não o tempo passado.\n'
        'Sem histórico, mostra prefixado, juro real e inflação implícita.',
    (context) => [
      ..._samples(context, ChartCase.rates),
      (
        'Sem histórico',
        CntYieldCurveChart(
          data: [
            for (final months in [3, 6, 12, 24, 36, 60, 120])
              (
                label: '${months}m',
                pre: 11.4 + months * .008,
                real: 6.9 - months * .006,
                implied: 4.2 + months * .013,
              ),
          ],
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntInvestorFlowChart',
    StoryFamily.charts,
    'Compras menos vendas por tipo de investidor, em milhões de reais.\n'
        'Saída fica abaixo do zero. A cor diz quem, e não se é bom.',
    (context) => _samples(context, ChartCase.flow),
  ),
  CatalogStory(
    'CntSparkline',
    StoryFamily.charts,
    'Forma recente do preço, sem eixo: o número fica ao lado.\n'
        'Menos de três pontos é um traço reto.',
    (context) => [
      for (final (label, cell) in _samples(context, ChartCase.micro))
        (label, storyNatural(cell)),
      (
        'Tabela, cartão e cabeçalho, com referência e neutra',
        storyRow([
          for (final size in CntSparklineSize.values)
            CntSparkline(
              values: const [10, 12, 9, 8, 11, 13, 12, 15],
              size: size,
              showReference: true,
            ),
          const CntSparkline(
            values: [10, 12, 9, 8, 11, 13],
            size: CntSparklineSize.card,
            neutral: true,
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

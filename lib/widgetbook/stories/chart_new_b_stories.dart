import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_correlation_matrix.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_heat_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_treemap.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_waterfall.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

const _classes = ['Ações BR', 'FIIs', 'Stocks EUA', 'Cripto', 'Renda Fixa'];
const _correlation = <List<double?>>[
  [1, .72, .41, .28, -.12],
  [.72, 1, .22, .09, .35],
  [.41, .22, 1, .63, -.38],
  [.28, .09, .63, 1, null],
  [-.12, .35, -.38, null, 1],
];

const _months = [
  'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', //
  'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
];

/// Recebido até setembro. Outubro, o mês atual, tem uma parte prevista.
final _income = [
  for (final (label, detail, every, base) in [
    ('MXRF11', 'FIIs', 1, 98.4),
    ('HGLG11', 'FIIs', 1, 212.0),
    ('ITSA4', 'Ações BR', 3, 164.5),
    ('PETR4', 'Ações BR', 3, 1240.0),
    ('KO', 'Stocks EUA', 4, .62),
  ])
    CntHeatRow(
      label: label,
      detail: detail,
      values: [
        for (var month = 0; month < 12; month++)
          if (label == 'KO' && month == 0)
            null
          else if (month % every != 0)
            const CntHeatValue(0)
          else if (month > 9)
            CntHeatValue.expected(base * (1 + month * .03))
          else
            CntHeatValue(
              base * (1 + month * .03),
              expected: label == 'HGLG11' && month == 9 ? 40 : 0,
            ),
      ],
    ),
];

const _wealth = [
  CntWaterfallStep('Investido', 158300),
  CntWaterfallStep('Valorização', 21450),
  CntWaterfallStep('Proventos reinvestidos', 9800),
  CntWaterfallStep('Resgates', -5337),
  CntWaterfallStep.total('Patrimônio'),
];
const _tax = [
  CntWaterfallStep('Lucro', 4200),
  CntWaterfallStep('Prejuízo compensado', -5150),
  CntWaterfallStep('Isento', 0),
  CntWaterfallStep.total('Base'),
];

const _positions = [
  CntTreemapItem(
    label: 'PETR4',
    assetClass: 'Ações BR',
    value: 38200,
    change: 1.4,
  ),
  CntTreemapItem(
    label: 'ITSA4',
    assetClass: 'Ações BR',
    value: 24100,
    change: -.6,
  ),
  CntTreemapItem(
    label: 'WEGE3',
    assetClass: 'Ações BR',
    value: 17800,
    change: -3.2,
  ),
  CntTreemapItem(
    label: 'VALE3',
    assetClass: 'Ações BR',
    value: 9400,
    change: .1,
  ),
  CntTreemapItem(
    label: 'OIBR3',
    assetClass: 'Ações BR',
    value: 160,
    change: -9,
  ),
  CntTreemapItem(
    label: 'MGLU3',
    assetClass: 'Ações BR',
    value: 90,
    change: 4.8,
  ),
  CntTreemapItem(label: 'HGLG11', assetClass: 'FIIs', value: 21500, change: .3),
  CntTreemapItem(
    label: 'MXRF11',
    assetClass: 'FIIs',
    value: 14700,
    change: -.2,
  ),
  CntTreemapItem(label: 'KNRI11', assetClass: 'FIIs', value: 6200, change: 2.1),
  CntTreemapItem(
    label: 'AAPL',
    assetClass: 'Stocks EUA',
    value: 18600,
    change: 2.7,
  ),
  CntTreemapItem(
    label: 'KO',
    assetClass: 'Stocks EUA',
    value: 7300,
    change: -1.1,
  ),
  CntTreemapItem(
    label: 'Tesouro IPCA+ 2035',
    assetClass: 'Renda Fixa',
    value: 23900,
  ),
  CntTreemapItem(label: 'BTC', assetClass: 'Cripto', value: 2300, change: -4.6),
];

/// Matriz de correlação, mapa de calor, cascata e mapa de posições.
final chartNewBStories = <CatalogStory>[
  CatalogStory(
    'CntCorrelationMatrix',
    StoryFamily.charts,
    'O que anda junto na carteira, par a par. A leitura traduz o número.\n'
        'No celular, use a lista. Violeta é junto, turquesa é oposto.',
    (_) {
      Widget matrix({
        int classes = 5,
        CntCorrelationLayout layout = CntCorrelationLayout.grid,
        bool loading = false,
      }) => CntCorrelationMatrix(
        labels: _classes.take(classes).toList(),
        matrix: _correlation,
        layout: layout,
        loading: loading,
        pairNote: (a, b) =>
            _correlation[a][b] == null ? null : '24 meses comparados',
      );
      return [
        ('Normal, com um par sem dado', matrix()),
        (
          'Com a leitura dos gráficos ligada',
          CntReadings(shown: true, child: matrix()),
        ),
        ('Lista', matrix(layout: CntCorrelationLayout.list)),
        (
          'Lista no celular',
          StoryPhone(matrix(classes: 4, layout: CntCorrelationLayout.list)),
        ),
        ('Grade no celular', StoryPhone(matrix())),
        ('Um par', matrix(classes: 2)),
        ('Uma classe só', matrix(classes: 1)),
        ('Carregando', matrix(loading: true)),
      ];
    },
  ),
  CatalogStory(
    'CntHeatGrid',
    StoryFamily.charts,
    'Intensidade em duas dimensões, como proventos por ativo e mês.\n'
        'O que falta receber tem hachura. Os totais somam só o realizado.',
    (_) {
      Widget grid({
        int rows = 5,
        bool perRow = false,
        bool masked = false,
        bool loading = false,
      }) => CntHeatGrid(
        title: 'Proventos por ativo',
        columns: _months,
        rows: _income.take(rows).toList(),
        totalLabel: 'Recebido',
        currentColumn: 9,
        perRow: perRow,
        masked: masked,
        loading: loading,
        freshness: const CntFreshness.delayed('Há 3 min'),
        onOpen: storyNoop,
        openHint: 'Abrir extrato',
      );
      return [
        ('Escala geral', grid()),
        ('Escala por linha', grid(perRow: true)),
        ('No celular', StoryPhone(grid(rows: 3))),
        ('Um ativo', grid(rows: 1)),
        ('Valores ocultos', grid(rows: 3, masked: true)),
        ('Vazio', grid(rows: 0)),
        ('Carregando', grid(loading: true)),
      ];
    },
  ),
  CatalogStory(
    'CntWaterfall',
    StoryFamily.charts,
    'De que é feito um número: o que soma, o que subtrai e o total.\n'
        'O total é calculado. Em área estreita, vira lista.\n'
        'As barras crescem do zero uma vez, ao montar. Os textos não se movem.',
    (_) {
      Widget steps(
        List<CntWaterfallStep> steps, {
        bool masked = false,
        bool loading = false,
      }) => CntWaterfall(
        title: 'Composição do patrimônio',
        steps: steps,
        masked: masked,
        loading: loading,
      );
      return [
        ('Normal', steps(_wealth)),
        ('Abaixo de zero e parcela zerada', steps(_tax)),
        ('No celular', StoryPhone(steps(_wealth))),
        ('Um passo', steps(_wealth.take(1).toList())),
        ('Valores ocultos', steps(_wealth, masked: true)),
        ('Vazio', steps(const [])),
        ('Carregando', steps(const [], loading: true)),
      ];
    },
  ),
  CatalogStory(
    'CntTreemap',
    StoryFamily.charts,
    'O que pesa na carteira e como cada posição foi no período.\n'
        'A área é o peso. As menores são somadas em "Outros" da classe.\n'
        'O mapa se revela da esquerda para a direita uma vez, ao montar.',
    (_) {
      Widget map({
        List<CntTreemapItem> items = _positions,
        CntTreemapMode mode = CntTreemapMode.change,
        bool masked = false,
        bool loading = false,
      }) => CntTreemap(
        items: items,
        initialMode: mode,
        masked: masked,
        loading: loading,
        onOpen: storyNoop,
      );
      return [
        ('Variação do dia', map()),
        ('Por classe', map(mode: CntTreemapMode.assetClass)),
        ('No celular', StoryPhone(map())),
        ('Uma posição', map(items: _positions.take(1).toList())),
        ('Valores ocultos', map(masked: true)),
        ('Vazio', map(items: const [])),
        ('Carregando', map(loading: true)),
      ];
    },
  ),
];

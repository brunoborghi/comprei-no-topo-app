import 'package:comprei_no_topo_app/core/widgets/cnt_contribution.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_distribution.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lens_switch.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_period_returns.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_returns_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_risk_return_scatter.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

/// De agosto de 2024 a outubro de 2026. O último está em andamento.
const _returns = <double?>[
  1.4, -.9, .6, 1.1, 2.3, //
  1.8, -.4, 2.1, .9, -1.6, 2.8, 1.1, .3, -2.2, 1.9, 2.4, .8, //
  .6, 1.4, -3.1, 2.2, 1.7, .4, 2.9, -.8, 1.2, .7,
];

/// [estimated] são os índices dos meses que a fonte só estima.
List<CntMonthReturn> _months({
  int skip = 0,
  int? hole,
  bool cdi = true,
  Set<int> estimated = const {},
}) => [
  for (final (i, pct) in _returns.indexed)
    if (i >= skip)
      CntMonthReturn(
        year: 2024 + (i + 7) ~/ 12,
        month: (i + 7) % 12 + 1,
        pct: i == hole ? null : pct,
        cdiPct: cdi ? .9 + (i % 3) * .06 : null,
        open: i == _returns.length - 1,
        estimate: estimated.contains(i)
            ? 'Proventos pendentes de revisão'
            : null,
      ),
];

/// O pior mês, dois do ano passado e o mês em andamento.
const _estimated = {13, 15, 19, 26};

const _windows = [
  CntPeriodReturn(1, pct: 1.2, cdiPct: .97, ibovPct: -.6),
  CntPeriodReturn(3, pct: 3.3, cdiPct: 2.94, ibovPct: 4.1),
  CntPeriodReturn(6, pct: 7.8, cdiPct: 5.96, ibovPct: 5.2),
  CntPeriodReturn(12, pct: 9.7, cdiPct: 12.3, ibovPct: 8.9),
  CntPeriodReturn.sinceFirst(pct: 24.1, cdiPct: 18.3, ibovPct: 14.2),
];

const _classes = [
  CntRiskPoint(
    label: 'Ações BR',
    volatilityPct: 22,
    returnPct: 28,
    weightPct: 42,
    months: 26,
  ),
  CntRiskPoint(
    label: 'FIIs',
    volatilityPct: 9,
    returnPct: 11,
    weightPct: 24,
    months: 26,
  ),
  CntRiskPoint(
    label: 'Stocks EUA',
    volatilityPct: 31,
    returnPct: 21,
    weightPct: 18,
    months: 20,
  ),
  CntRiskPoint(
    label: 'Cripto',
    volatilityPct: 38,
    returnPct: -6,
    weightPct: 6,
    months: 14,
  ),
  CntRiskPoint(
    label: 'ETFs',
    volatilityPct: 17,
    returnPct: 9,
    weightPct: 10,
    months: 5,
  ),
];
const _assets = [
  CntRiskPoint(
    label: 'ITSA4',
    volatilityPct: 20,
    returnPct: 24,
    weightPct: 17,
    months: 26,
  ),
  CntRiskPoint(
    label: 'HGLG11',
    volatilityPct: 8,
    returnPct: 10,
    weightPct: 12,
    months: 26,
  ),
];
const _portfolio = CntRiskReference(
  'Carteira',
  volatilityPct: 14.2,
  returnPct: 24.1,
);
const _benchmarks = [
  CntRiskReference('CDI', volatilityPct: .4, returnPct: 12.3),
  CntRiskReference('Ibovespa', volatilityPct: 19.8, returnPct: 14.2),
];

const _gains = [
  CntContributionPart('Ações BR', 11920.4),
  CntContributionPart('FIIs', 6480),
  CntContributionPart('Stocks EUA', 5210.55),
  CntContributionPart('Renda Fixa', 2302.61),
];
const _mixed = [
  CntContributionPart('ITSA4', 4210),
  CntContributionPart('PETR4', 3890.2),
  CntContributionPart('AAPL', 2604.9),
  CntContributionPart('HGLG11', 1820),
  CntContributionPart('KNRI11', 940.3),
  CntContributionPart('MXRF11', 210),
  CntContributionPart('KO', 95.4),
  CntContributionPart('VALE3', -320),
  CntContributionPart('MGLU3', -1450.75),
  CntContributionPart('BTC', -2380),
  CntContributionPart('OIBR3', null),
];

/// A lente e os gráficos de retorno, risco e contribuição.
final lensAStories = <CatalogStory>[
  CatalogStory(
    'CntLensSwitch',
    StoryFamily.navigation,
    'Preço ou Negócio: a ordem dos blocos, das abas e das colunas.\n'
        'Nenhum dado some na troca. Vale para todas as telas e fica no aparelho.',
    (_) => [
      ('No cabeçalho', storyNatural(const CntLensSwitch())),
      ('Em Conta', const StoryPhone(CntLensSwitch(expand: true))),
    ],
    covers: ['CntLensFade'],
  ),
  CatalogStory(
    'CntReturnsTable',
    StoryFamily.charts,
    'Em que meses ganhei e perdi. A cor satura em 3%, para cima e para baixo.\n'
        'O mês em andamento é tracejado e não entra no total do ano.\n'
        'O ponto no canto marca o mês estimado e o ano que inclui um deles.',
    (_) => [
      (
        'Normal',
        CntReturnsTable(
          months: _months(),
          freshness: const CntFreshness.delayed('Há 3 min'),
        ),
      ),
      ('No celular', StoryPhone(CntReturnsTable(months: _months()))),
      (
        'Um mês sem dado, sem CDI',
        CntReturnsTable(months: _months(hole: 20, cdi: false)),
      ),
      (
        'Com meses estimados',
        CntReturnsTable(months: _months(hole: 20, estimated: _estimated)),
      ),
      (
        'Com meses estimados, no celular',
        StoryPhone(CntReturnsTable(months: _months(estimated: _estimated))),
      ),
      ('Um mês', CntReturnsTable(months: _months(skip: 25))),
      ('Sem mês fechado', CntReturnsTable(months: _months(skip: 26))),
      ('Carregando', const CntReturnsTable(months: [], loading: true)),
    ],
  ),
  CatalogStory(
    'CntPeriodReturns',
    StoryFamily.data,
    'O ativo contra o CDI e a bolsa em cada janela.\n'
        'A maior diferença ocupa meia barra, na mesma escala em todas as linhas.',
    (_) => [
      ('Normal', const CntPeriodReturns(name: 'ITSA4', rows: _windows)),
      (
        'No celular',
        const StoryPhone(CntPeriodReturns(name: 'ITSA4', rows: _windows)),
      ),
      (
        'Histórico curto',
        CntPeriodReturns(
          name: 'ITSA4',
          rows: [
            ..._windows.take(2),
            const CntPeriodReturn(6, note: 'Faltam 2 meses fechados'),
            const CntPeriodReturn(12, note: 'Faltam 8 meses fechados'),
          ],
        ),
      ),
      (
        'Sem o CDI',
        const CntPeriodReturns(
          name: 'ITSA4',
          rows: [
            CntPeriodReturn(1, pct: 1.2, ibovPct: -.6),
            CntPeriodReturn(3, pct: 3.3, ibovPct: 4.1),
          ],
        ),
      ),
      (
        'Carregando',
        const CntPeriodReturns(name: 'ITSA4', rows: [], loading: true),
      ),
    ],
  ),
  CatalogStory(
    'CntRiskReturnScatter',
    StoryFamily.charts,
    'O risco que corro está sendo pago? O círculo cresce com o peso.\n'
        'Acima da linha tracejada, o risco foi mais bem pago que o da carteira.',
    (_) {
      Widget scatter({
        int classes = 5,
        List<CntRiskPoint> assets = const [],
        bool loading = false,
      }) => CntRiskReturnScatter(
        classes: _classes.take(classes).toList(),
        assets: assets,
        portfolio: _portfolio,
        benchmarks: _benchmarks,
        loading: loading,
      );
      return [
        ('Por classe, com uma de fora', scatter(assets: _assets)),
        ('No celular', StoryPhone(scatter())),
        (
          'Histórico curto',
          const CntRiskReturnScatter(
            classes: [
              CntRiskPoint(
                label: 'Ações BR',
                volatilityPct: 22,
                returnPct: 28,
                weightPct: 80,
                months: 9,
              ),
              CntRiskPoint(
                label: 'FIIs',
                volatilityPct: null,
                returnPct: null,
                weightPct: 20,
                months: 7,
              ),
            ],
            portfolio: _portfolio,
          ),
        ),
        ('Carregando', scatter(loading: true)),
      ];
    },
  ),
  CatalogStory(
    'CntContribution',
    StoryFamily.charts,
    'De onde veio o resultado. Ganho para a direita, perda para a esquerda.\n'
        'Acima de oito linhas, as menores somam em "Outros", que abre a tabela.',
    (_) => [
      ('Só ganhos', const CntContribution(parts: _gains)),
      (
        'Ganhos e perdas, por ativo',
        const CntContribution(
          parts: _mixed,
          heading: 'Ativo',
          onOpen: storyNoop,
        ),
      ),
      ('No celular', const StoryPhone(CntContribution(parts: _mixed))),
      ('Sem resultado', const CntContribution(parts: [])),
      ('Carregando', const CntContribution(parts: [], loading: true)),
    ],
  ),
  CatalogStory(
    'CntDistribution',
    StoryFamily.charts,
    'Quantos meses caíram em cada faixa de retorno.\n'
        'Nove faixas iguais, com a do meio centrada no zero.',
    (_) => [
      ('Normal', CntDistribution(months: _months())),
      ('No celular', StoryPhone(CntDistribution(months: _months()))),
      (
        'Com meses estimados',
        CntDistribution(months: _months(estimated: _estimated)),
      ),
      ('Histórico curto', CntDistribution(months: _months(skip: 18))),
      ('Carregando', const CntDistribution(months: [], loading: true)),
    ],
  ),
];

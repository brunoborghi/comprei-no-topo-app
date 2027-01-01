import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/arranged_screen.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';

import 'widgets/overview_lens_blocks.dart';

/// Os blocos da Visão geral que não mudam de lugar com a visão, por id.
abstract final class OverviewFixed {
  static const chart = 'chart', priorities = 'priorities', market = 'market';
}

const _pairable = {CntSpan.half, CntSpan.twoThirds, CntSpan.full};

/// Um gráfico divide a linha a partir da largura em que chega à altura cheia, e
/// uma faixa de indicadores, da que mostra os nomes inteiros. [cardPadding] muda
/// com a densidade.
List<BlockSpec> _overviewSpecs(CntLens lens, double cardPadding) {
  // Estes abrem a visão ou ficam sozinhos na linha.
  final alone = switch (lens) {
    CntLens.price => {OverviewBlock.returns, OverviewBlock.monthlyIncome},
    CntLens.business => {OverviewBlock.monthlyIncome},
  };
  return [
    BlockSpec(
      id: OverviewFixed.chart,
      title: 'Evolução do patrimônio',
      spans: _pairable,
      minWidth: CntChartTheme.wideWidth + 2 * cardPadding,
    ),
    const BlockSpec(
      id: OverviewFixed.priorities,
      title: 'Proventos, independência e alertas',
      region: BlockRegion.side,
      sideable: true,
    ),
    for (final block in OverviewBlock.values)
      BlockSpec(
        id: block.id,
        title: block.title,
        span: (block.isChart || block.isStrip) && !alone.contains(block)
            ? CntSpan.half
            : CntSpan.full,
        spans: block.isChart || block.isStrip
            ? _pairable
            : const {CntSpan.full},
        minWidth: block.isStrip
            ? OverviewBlock.stripWidth(lens)
            : block.isChart
            ? CntChartTheme.wideWidth + 2 * cardPadding
            : 0,
      ),
    const BlockSpec(
      id: OverviewFixed.market,
      title: 'Mercado e notícias',
      region: BlockRegion.side,
      sideable: true,
    ),
  ];
}

/// A faixa de indicadores da Visão geral. O patrimônio é fixo.
final overviewKpis = CntArrangeSurface(
  id: '${AppDestination.visaoGeral.id}.kpis',
  title: AppDestination.visaoGeral.label,
  byLens: true,
  specs: [
    for (final ids in _kpis.values)
      for (final MapEntry(:key, :value) in ids.entries) _kpi(key, value),
  ],
  specsBy: (lens, _) => [
    for (final MapEntry(:key, :value) in _kpis[lens]!.entries) _kpi(key, value),
  ],
  defaults: (lens, _) => _kpis[lens]!.keys.toList(),
);

BlockSpec _kpi(String id, CntTerm term) =>
    BlockSpec(id: id, title: term.label, hideable: false);

const _kpis = {
  CntLens.price: {
    'return': CntTerm.rentabilidade,
    'volatility': CntTerm.oscilacao,
    'peak': CntTerm.maiorPatrimonio,
    'from-peak': CntTerm.distanciaDoPico,
  },
  CntLens.business: {
    'invested': CntTerm.valorInvestido,
    'result': CntTerm.resultadoSobreCusto,
    'income': CntTerm.proventosEstimados,
    'yield-on-cost': CntTerm.rendimentoSobreCusto,
  },
};

/// A Visão geral. O gráfico do patrimônio e o primeiro bloco da visão ficam ao
/// lado da coluna lateral.
CntArrangeSurface overviewSurface(double cardPadding) => CntArrangeSurface(
  id: AppDestination.visaoGeral.id,
  title: AppDestination.visaoGeral.label,
  byLens: true,
  beside: 2,
  specs: _overviewSpecs(CntLens.business, cardPadding),
  specsBy: (lens, _) => _overviewSpecs(lens!, cardPadding),
  defaults: (lens, _) => [
    OverviewFixed.chart,
    OverviewFixed.priorities,
    for (final block in OverviewBlock.order(lens!)) block.id,
    OverviewFixed.market,
  ],
  parts: [overviewKpis],
);

final portfolioScreens = <ArrangedScreen>[
  ArrangedScreen(
    surface: overviewSurface(const CntDensity().cardPadding),
    path: AppDestination.visaoGeral.path,
    absent: (settings) => {
      if (!settings.riskEnabled) ...[
        OverviewBlock.riskReturn.id,
        OverviewBlock.health.id,
      ],
    },
  ),
];

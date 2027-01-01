import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/arranged_screen.dart';

/// Os blocos desta área, por id. Eles vão para a conta: não mudam.
abstract final class ExploreBlock {
  static const assets = 'assets',
      indicators = 'indicators',
      fundamentals = 'dy-roe',
      create = 'create',
      alerts = 'alerts';
}

abstract final class FireBlock {
  static const paths = 'paths',
      simulation = 'simulation',
      outcome = 'outcome',
      magicNumber = 'magic-number';
}

abstract final class FireKpi {
  static const target = 'target',
      optimistic = 'optimistic',
      income = 'final-income';
}

abstract final class TaxBlock {
  static const period = 'period',
      paths = 'paths',
      steps = 'steps',
      resources = 'resources';
}

/// Um bloco sozinho na linha ocupa a linha toda. Por isso cada tela só oferece
/// larguras que têm par nela: um terço pede outro bloco de dois terços.
const _textSpans = {
  CntSpan.third,
  CntSpan.half,
  CntSpan.twoThirds,
  CntSpan.full,
};
const _chartSpans = {CntSpan.half, CntSpan.twoThirds, CntSpan.full};

/// O conteúdo já se acomoda na largura de um celular. Abaixo dela, título e ação
/// não dividem a linha.
const _textMin = 360.0;

/// A partir daqui o gráfico mostra o eixo e os rótulos sem apertar.
const _chartMin = 480.0;

CntArrangeSurface _surface(
  String id,
  String title,
  List<BlockSpec> specs, {
  List<CntArrangeSurface> parts = const [],
}) => CntArrangeSurface(
  id: id,
  title: title,
  specs: specs,
  defaults: (_, _) => [for (final spec in specs) spec.id],
  parts: parts,
);

/// As abas de Explorar, pelo nome que têm na URL.
const exploreTabs = {
  'buscador': 'Buscar ativos',
  'fiis': 'Fundos imobiliários',
  'comparador': 'Comparador',
  'alertas': 'Alertas de preço',
};

final exploreTabOrder = _surface(
  '${AppDestination.explorar.id}.abas',
  AppDestination.explorar.label,
  [
    for (final MapEntry(:key, :value) in exploreTabs.entries)
      BlockSpec(id: key, title: value, hideable: false),
  ],
);

/// Uma superfície por aba. As duas listas não têm blocos: a busca, os filtros e
/// a lista são uma coisa só, e ali só se organizam as abas.
final exploreSurfaces = {
  for (final MapEntry(key: tab, value: label) in exploreTabs.entries)
    tab: _surface(
      '${AppDestination.explorar.id}.$tab',
      '${AppDestination.explorar.label} · $label',
      _exploreBlocks[tab] ?? const [],
      parts: [exploreTabOrder],
    ),
};

const _exploreBlocks = {
  'comparador': [
    // Sem a escolha dos ativos, não há o que comparar.
    BlockSpec(
      id: ExploreBlock.assets,
      title: 'Comparar até 4 ativos',
      hideable: false,
      // Nenhum outro bloco da aba cabe em um terço.
      spans: {CntSpan.third, CntSpan.half, CntSpan.full},
      minWidth: _textMin,
    ),
    BlockSpec(id: ExploreBlock.indicators, title: 'Indicadores'),
    BlockSpec(
      id: ExploreBlock.fundamentals,
      title: 'DY e ROE',
      spans: _chartSpans,
      minWidth: _chartMin,
    ),
  ],
  'alertas': [
    BlockSpec(
      id: ExploreBlock.create,
      title: 'Criar alerta de preço',
      spans: _textSpans,
      minWidth: _textMin,
    ),
    BlockSpec(
      id: ExploreBlock.alerts,
      title: 'Seus alertas',
      spans: _textSpans,
      minWidth: _textMin,
    ),
  ],
};

/// A faixa de indicadores da Independência. A resposta é fixa.
final fireKpis = _surface(
  '${AppDestination.fire.id}.kpis',
  AppDestination.fire.label,
  [
    BlockSpec(
      id: FireKpi.target,
      title: CntTerm.valorNecessario.label,
      hideable: false,
    ),
    const BlockSpec(
      id: FireKpi.optimistic,
      title: 'Prazo otimista',
      hideable: false,
    ),
    const BlockSpec(
      id: FireKpi.income,
      title: 'Renda passiva estimada',
      hideable: false,
    ),
  ],
);

final fireSurface = _surface(
  AppDestination.fire.id,
  AppDestination.fire.label,
  [
    const BlockSpec(
      id: FireBlock.paths,
      title: 'Caminhos',
      spans: _textSpans,
      minWidth: _textMin,
    ),
    const BlockSpec(
      id: FireBlock.simulation,
      title: 'Parâmetros e projeção',
      spans: _chartSpans,
      minWidth: _chartMin,
    ),
    const BlockSpec(
      id: FireBlock.outcome,
      title: 'Resultado, renda e composição',
      spans: _chartSpans,
      minWidth: _chartMin,
    ),
    BlockSpec(
      id: FireBlock.magicNumber,
      title: CntTerm.cotasMaisUma.label,
      spans: _textSpans,
      minWidth: _textMin,
    ),
  ],
  parts: [fireKpis],
);

/// Os três passos são uma sequência: ficam num bloco só, que não se oculta. Os
/// outros mudam de lugar em volta dele.
final taxSurface = _surface(
  AppDestination.ir.id,
  AppDestination.ir.label,
  const [
    BlockSpec(
      id: TaxBlock.period,
      title: 'Período',
      spans: _textSpans,
      minWidth: _textMin,
    ),
    BlockSpec(
      id: TaxBlock.paths,
      title: 'Caminhos',
      spans: _textSpans,
      minWidth: _textMin,
    ),
    BlockSpec(
      id: TaxBlock.steps,
      title: 'Passos da declaração',
      hideable: false,
    ),
    BlockSpec(
      id: TaxBlock.resources,
      title: 'Recursos da Receita',
      spans: _textSpans,
      minWidth: _textMin,
    ),
  ],
);

final exploreScreens = <ArrangedScreen>[
  for (final MapEntry(key: tab, value: surface) in exploreSurfaces.entries)
    ArrangedScreen(
      surface: surface,
      path: '${AppDestination.explorar.path}?tab=$tab',
    ),
  ArrangedScreen(surface: fireSurface, path: AppDestination.fire.path),
  ArrangedScreen(surface: taxSurface, path: AppDestination.ir.path),
];

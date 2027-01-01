import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/layout_rows.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/arranged_screen.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:material_ui/material_ui.dart';

/// As abas de Risco e metas. O nome vai para a conta e não muda.
enum RiskTab {
  risk('Risco', 'risco'),
  targets('Metas', 'metas'),
  notes('Notas por ativo'),
  stress('Simulações');

  const RiskTab(this.label, [this.query]);
  final String label;

  /// Valor de `?tab=` no endereço. Nulo, a aba não tem endereço próprio.
  final String? query;

  String get path => query == null
      ? AppDestination.risco.path
      : '${AppDestination.risco.path}?tab=$query';
}

/// Os blocos da tela, por id. Vão para a conta e não mudam.
abstract final class RiskBlock {
  static const drawdown = 'queda',
      kpis = 'indicadores',
      paths = 'caminhos',
      largest = 'exposicoes',
      drift = 'desvio',
      exposure = 'exposicao-real',
      correlation = 'correlacao',
      samples = 'amostras',
      goals = 'metas',
      notes = 'notas',
      stress = 'simulador';
}

/// Os indicadores da faixa, por id. A concentração é o valor principal e é fixa.
abstract final class RiskKpi {
  static const volatility = 'volatilidade', beta = 'beta', sharpe = 'sharpe';
}

/// Os assuntos da faixa, sempre nesta ordem. Um indicador só muda de lugar entre
/// os do próprio assunto.
const riskKpiGroups = [
  (title: 'Volatilidade', ids: {RiskKpi.volatility, RiskKpi.beta}),
  (title: 'Retorno ajustado ao risco', ids: {RiskKpi.sharpe}),
];

final _title = AppDestination.risco.label;
String _id(String part) => '${AppDestination.risco.id}.$part';

/// A ordem das abas.
final riskTabs = CntArrangeSurface(
  id: _id('abas'),
  title: _title,
  specs: [
    for (final tab in RiskTab.values)
      BlockSpec(id: tab.name, title: tab.label, hideable: false),
  ],
  defaults: (_, _) => [for (final tab in RiskTab.values) tab.name],
);

/// A faixa de indicadores da aba Risco.
final riskKpis = CntArrangeSurface(
  id: _id('kpis'),
  title: _title,
  specs: [
    for (final (id, term) in [
      (RiskKpi.volatility, CntTerm.oscilacao),
      (RiskKpi.beta, CntTerm.reacaoBolsa),
      (RiskKpi.sharpe, CntTerm.retornoPeloRisco),
    ])
      BlockSpec(id: id, title: term.label, hideable: false),
  ],
  defaults: (_, _) => const [RiskKpi.volatility, RiskKpi.beta, RiskKpi.sharpe],
);

/// Meia área de 900: o que exposições e desvio pedem para ficar em par.
const _pair = 438.0;

/// Largura em que a correlação de [classes] mostra o número em cada célula.
/// Abaixo dela, vale a lista de pares. A grade é o triângulo: uma coluna a menos.
double riskMatrixWidth(int classes) =>
    120 + CntSize.touch * math.max(0, classes - 1);

/// Quantos blocos da aba Risco dividem a linha no padrão, numa área de [area].
@immutable
class RiskGrid {
  const RiskGrid._({
    required this.columns,
    required this.correlationMin,
    required this.exposureAlone,
    this.board,
  });

  /// [classes] são as comparadas na correlação. [paired] diz que maiores
  /// exposições e desvio aparecem os dois.
  factory RiskGrid.of({
    required double window,
    required double area,
    required TextScaler scaler,
    required double cardPadding,
    required int classes,
    required bool paired,
  }) {
    final margins = cardPadding * 2;
    final legible = math.max(_pair, riskMatrixWidth(classes) + margins);
    // O tamanho em que `CntCorrelationMatrix` para de crescer.
    final whole = math.max(_pair, 136 + 66.0 * (classes - 1) + margins);
    bool fits(double least, int count) =>
        CntFlowGrid.columnsFor(
          area,
          minItemWidth: scaler.scale(least),
          maxColumns: count,
        ) ==
        count;
    final columns = fits(whole, 3)
        ? 3
        : fits(legible, 2)
        ? 2
        : 1;
    return RiskGrid._(
      columns: columns,
      correlationMin: legible,
      exposureAlone: columns < 3 && paired,
      board: columns == 3
          ? 12
          : fits(_pair, 2)
          ? math.max(2, layoutColumns(window, scaler.scale(1)))
          : null,
    );
  }

  /// A área de um computador comum, para quem só precisa dos nomes.
  static const standard = RiskGrid._(
    columns: 2,
    correlationMin: _pair,
    exposureAlone: true,
  );

  final int columns;
  final double correlationMin;

  /// Em duas colunas, a exposição toma a linha: é mais alta que a correlação e
  /// deixaria um vazio ao lado.
  final bool exposureAlone;

  /// As colunas do quadro: nunca menos do que o padrão usa.
  final int? board;

  CntSpan get span => switch (columns) {
    3 => CntSpan.third,
    2 => CntSpan.half,
    _ => CntSpan.full,
  };

  /// Maiores exposições e desvio cabem em par antes de a correlação caber ao
  /// lado das amostras.
  CntSpan get pair => columns == 3 ? CntSpan.third : CntSpan.half;
}

const _wide = {CntSpan.half, CntSpan.twoThirds, CntSpan.full};
const _any = {CntSpan.third, ..._wide};

/// A aba Risco, com as larguras que [grid] dá ao padrão.
CntArrangeSurface riskSurface(RiskGrid grid) => CntArrangeSurface(
  id: _id(RiskTab.risk.name),
  title: _title,
  grid: CntArrangeGrid(gap: CntSpace.x6, columns: grid.board),
  specs: [
    BlockSpec(
      id: RiskBlock.drawdown,
      title: CntTerm.quedaMaxima.label,
      spans: _wide,
      minWidth: _pair,
    ),
    const BlockSpec(
      id: RiskBlock.kpis,
      title: 'Indicadores de risco',
      spans: _wide,
      minWidth: _pair,
    ),
    const BlockSpec(
      id: RiskBlock.paths,
      title: 'Caminhos',
      spans: _any,
      minWidth: 320,
    ),
    BlockSpec(
      id: RiskBlock.largest,
      title: 'Maiores exposições',
      span: grid.pair,
      spans: _any,
      minWidth: _pair,
    ),
    BlockSpec(
      id: RiskBlock.drift,
      title: CntTerm.desvioDaMeta.label,
      span: grid.pair,
      spans: _any,
      minWidth: _pair,
    ),
    BlockSpec(
      id: RiskBlock.exposure,
      title: CntTerm.exposicao.label,
      span: grid.exposureAlone ? CntSpan.full : grid.span,
      spans: _any,
      minWidth: _pair,
    ),
    BlockSpec(
      id: RiskBlock.correlation,
      title: 'Correlação entre classes',
      span: grid.span,
      spans: _any,
      minWidth: grid.correlationMin,
    ),
    BlockSpec(
      id: RiskBlock.samples,
      title: 'Amostras por classe e ativo',
      span: grid.span,
      spans: _any,
      minWidth: _pair,
    ),
  ],
  defaults: (_, _) => const [
    RiskBlock.drawdown,
    RiskBlock.kpis,
    RiskBlock.paths,
    RiskBlock.largest,
    RiskBlock.drift,
    RiskBlock.exposure,
    RiskBlock.correlation,
    RiskBlock.samples,
  ],
  parts: [riskTabs, riskKpis],
);

/// Uma aba de um bloco só. Ele não é ocultado: a aba ficaria vazia, e as metas
/// em edição sairiam da tela com o que foi digitado.
CntArrangeSurface _single(RiskTab tab, String block, String title) =>
    CntArrangeSurface(
      id: _id(tab.name),
      title: _title,
      specs: [BlockSpec(id: block, title: title, hideable: false)],
      defaults: (_, _) => [block],
      parts: [riskTabs],
    );

final _targets = _single(RiskTab.targets, RiskBlock.goals, 'Metas de alocação'),
    _notes = _single(RiskTab.notes, RiskBlock.notes, 'Diagrama do Cerrado'),
    _stress = _single(
      RiskTab.stress,
      RiskBlock.stress,
      'Simulador de estresse',
    );

/// A superfície da aba aberta.
CntArrangeSurface riskSurfaceOf(RiskTab tab, RiskGrid grid) => switch (tab) {
  RiskTab.risk => riskSurface(grid),
  RiskTab.targets => _targets,
  RiskTab.notes => _notes,
  RiskTab.stress => _stress,
};

/// As telas organizáveis desta área.
final riskScreens = <ArrangedScreen>[
  for (final tab in RiskTab.values)
    ArrangedScreen(
      surface: riskSurfaceOf(tab, RiskGrid.standard),
      path: tab.path,
      absent: (settings) => {
        if (!settings.riskEnabled)
          for (final spec in riskSurfaceOf(tab, RiskGrid.standard).specs)
            spec.id,
      },
    ),
];

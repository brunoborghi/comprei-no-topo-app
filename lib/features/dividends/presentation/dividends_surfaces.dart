import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/arranged_screen.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';

import 'widgets/dividend_payers_card.dart';

/// Os blocos da análise de Proventos, por id.
abstract final class IncomeBlock {
  static const paths = 'paths',
      monthly = 'monthly',
      annual = 'annual',
      classes = 'classes',
      payers = 'payers',
      reconciliation = 'reconciliation',
      stocks = 'stocks';
}

/// Os blocos do Extrato, por id. A lista de realizados é a cauda.
abstract final class StatementBlock {
  static const summary = 'summary', receivables = 'receivables';
}

/// Como os blocos da análise dividem a linha no padrão. Muda com a área, medida
/// no tamanho do texto.
enum IncomeGrid {
  /// Um por linha.
  single,

  /// Anuais e classes em 8 + 4.
  pair,

  /// Mensais e anuais em 6 + 6, classes e pagadores em 4 + 8.
  full;

  static const _pair = 1040.0;

  /// Oito colunas ainda guardam a tabela de pagadores completa.
  static const _full = _payersMin * 3 / 2 + CntSpace.x6;

  static IncomeGrid forArea(double area) => area >= _full
      ? full
      : area >= _pair
      ? pair
      : single;
}

/// A calha de 24 das duas telas. Onde o padrão é um par, a linha tem 12 colunas
/// mesmo com texto ampliado ou abaixo de 1200 px: [IncomeGrid] já mediu a área.
CntArrangeGrid _gridFor({required bool paired}) =>
    CntArrangeGrid(gap: CntSpace.x6, columns: paired ? 12 : null);

const _wide = {CntSpan.half, CntSpan.twoThirds, CntSpan.full};
const _any = {CntSpan.third, ..._wide};

/// O gráfico na altura média, com os títulos dos meses inteiros.
const _chartMin = CntChartTheme.mediumWidth + 2 * CntSpace.x5;
const _payersMin = DividendPayersCard.tableMax + 2 * CntSpace.x5;

/// Bloco recolhível com texto e selo.
const _disclosureMin = 560.0;

/// A coluna estreita de um par: o anel com a legenda, ou uma lista curta.
const _narrowMin = 320.0;

List<BlockSpec> _incomeSpecs(IncomeGrid grid) => [
  const BlockSpec(id: IncomeBlock.paths, title: 'Caminhos'),
  BlockSpec(
    id: IncomeBlock.monthly,
    title: 'Proventos mensais',
    span: grid == IncomeGrid.full ? CntSpan.half : CntSpan.full,
    spans: _wide,
    minWidth: _chartMin,
  ),
  BlockSpec(
    id: IncomeBlock.annual,
    title: 'Proventos anuais',
    span: switch (grid) {
      IncomeGrid.single => CntSpan.full,
      IncomeGrid.pair => CntSpan.twoThirds,
      IncomeGrid.full => CntSpan.half,
    },
    spans: _wide,
    minWidth: _chartMin,
  ),
  BlockSpec(
    id: IncomeBlock.classes,
    title: 'Proventos por classe',
    span: grid == IncomeGrid.single ? CntSpan.full : CntSpan.third,
    spans: _any,
    minWidth: _narrowMin,
  ),
  BlockSpec(
    id: IncomeBlock.payers,
    title: 'Maiores pagadores',
    span: grid == IncomeGrid.full ? CntSpan.twoThirds : CntSpan.full,
    spans: const {CntSpan.twoThirds, CntSpan.full},
    minWidth: _payersMin,
  ),
  const BlockSpec(
    id: IncomeBlock.reconciliation,
    title: 'Conferência com o arquivo',
    span: CntSpan.half,
    spans: _wide,
    minWidth: _disclosureMin,
  ),
  const BlockSpec(
    id: IncomeBlock.stocks,
    title: 'Proventos de stocks',
    span: CntSpan.half,
    spans: _wide,
    minWidth: _disclosureMin,
  ),
];

List<String> _ids(List<BlockSpec> specs) => [for (final spec in specs) spec.id];

/// As abas de Proventos. Os ids são os da URL.
final incomeTabs = CntArrangeSurface(
  id: '${AppDestination.proventos.id}.abas',
  title: AppDestination.proventos.label,
  specs: _tabs,
  defaults: (_, _) => _ids(_tabs),
);

/// O endereço de uma aba, sem depender da ordem da pessoa.
String incomeTabPath(String tab) => '${AppDestination.proventos.path}?tab=$tab';

const _tabs = [
  BlockSpec(id: 'analise', title: 'Análise', hideable: false),
  BlockSpec(id: 'mapa', title: 'Mapa anual', hideable: false),
];

/// A faixa de indicadores da análise. O recebido no ano é fixo.
final incomeKpis = CntArrangeSurface(
  id: '${AppDestination.proventos.id}.kpis',
  title: AppDestination.proventos.label,
  specs: _kpis,
  defaults: (_, _) => _ids(_kpis),
);

final _kpis = [
  const BlockSpec(id: 'receivable', title: 'A receber', hideable: false),
  const BlockSpec(id: 'average', title: 'Média mensal', hideable: false),
  BlockSpec(
    id: 'yield-on-cost',
    title: CntTerm.rendimentoSobreCusto.label,
    hideable: false,
  ),
];

/// A análise de Proventos.
CntArrangeSurface incomeSurface(IncomeGrid grid) {
  final specs = _incomeSpecs(grid);
  return CntArrangeSurface(
    id: '${AppDestination.proventos.id}.analise',
    title: AppDestination.proventos.label,
    specs: specs,
    defaults: (_, _) => _ids(specs),
    grid: _gridFor(paired: grid != IncomeGrid.single),
    // A aba já montava os cards ao rolar.
    lazy: true,
    parts: [incomeTabs, incomeKpis],
  );
}

/// O Mapa anual é um card só, que não se oculta: ali só a ordem das abas muda.
final incomeMapSurface = CntArrangeSurface(
  id: '${AppDestination.proventos.id}.mapa',
  title: AppDestination.proventos.label,
  specs: const [
    BlockSpec(
      id: incomeMapBlock,
      title: 'Proventos por ativo e mês',
      hideable: false,
    ),
  ],
  defaults: (_, _) => const [incomeMapBlock],
  parts: [incomeTabs],
);

const incomeMapBlock = 'map';

/// O Extrato. Com [beside], o que falta receber fica ao lado do resumo.
CntArrangeSurface statementSurface({required bool beside}) {
  final specs = [
    BlockSpec(
      id: StatementBlock.summary,
      title: 'Resumo do extrato',
      span: beside ? CntSpan.twoThirds : CntSpan.full,
      spans: _wide,
      minWidth: _narrowMin,
    ),
    BlockSpec(
      id: StatementBlock.receivables,
      title: 'A receber',
      span: beside ? CntSpan.third : CntSpan.full,
      spans: _any,
      minWidth: _narrowMin,
    ),
  ];
  return CntArrangeSurface(
    id: AppDestination.extrato.id,
    title: AppDestination.extrato.label,
    specs: specs,
    defaults: (_, _) => _ids(specs),
    grid: _gridFor(paired: beside),
  );
}

final dividendsScreens = <ArrangedScreen>[
  ArrangedScreen(
    surface: incomeSurface(IncomeGrid.single),
    // Sem a aba, abriria a primeira da ordem da pessoa.
    path: incomeTabPath('analise'),
  ),
  ArrangedScreen(surface: incomeMapSurface, path: incomeTabPath('mapa')),
  ArrangedScreen(
    surface: statementSurface(beside: false),
    path: AppDestination.extrato.path,
  ),
];

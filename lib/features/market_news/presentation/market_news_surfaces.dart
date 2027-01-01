import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/arranged_screen.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:flutter/widgets.dart';

const _pairable = {CntSpan.half, CntSpan.twoThirds, CntSpan.full};
const _any = {CntSpan.third, ..._pairable};

/// Os blocos do Mercado, por id.
abstract final class MarketBlock {
  static const chart = 'chart',
      search = 'search',
      watchlist = 'watchlist',
      references = 'references',
      paths = 'paths',
      abroad = 'abroad';
}

/// Na tela larga a carteira acompanha a altura das velas e anda com elas. No
/// celular é um bloco à parte.
List<BlockSpec> _marketSpecs(CntLayoutForm form) => [
  BlockSpec(
    id: MarketBlock.chart,
    title: form == CntLayoutForm.phone ? 'Gráfico' : 'Gráfico e carteira',
  ),
  const BlockSpec(
    id: MarketBlock.search,
    title: 'Busca de ativo',
    spans: _pairable,
    minWidth: 400,
  ),
  if (form == CntLayoutForm.phone)
    const BlockSpec(id: MarketBlock.watchlist, title: 'Carteira'),
  const BlockSpec(
    id: MarketBlock.references,
    title: 'Referências',
    spans: _pairable,
    minWidth: _strip,
  ),
  const BlockSpec(
    id: MarketBlock.paths,
    title: 'Caminhos',
    spans: _any,
    minWidth: 272,
  ),
  const BlockSpec(
    id: MarketBlock.abroad,
    title: 'Brasil no exterior',
    spans: _pairable,
    minWidth: _strip,
  ),
];

/// O Mercado. Cada forma tem a própria ordem padrão: no celular as velas abrem
/// a tela, e na tela larga só "Brasil no exterior" vem depois delas (M-04).
final marketSurface = CntArrangeSurface(
  id: AppDestination.mercado.id,
  title: AppDestination.mercado.label,
  specs: _marketSpecs(CntLayoutForm.phone),
  specsBy: (_, form) => _marketSpecs(form),
  defaults: (_, form) => switch (form) {
    CntLayoutForm.phone => const [
      MarketBlock.chart,
      MarketBlock.search,
      MarketBlock.watchlist,
      MarketBlock.references,
      MarketBlock.paths,
      MarketBlock.abroad,
    ],
    CntLayoutForm.large => const [
      MarketBlock.references,
      MarketBlock.paths,
      MarketBlock.search,
      MarketBlock.chart,
      MarketBlock.abroad,
    ],
  },
);

/// As velas são o último bloco da primeira dobra e ocupam a altura que sobra da
/// janela. "Brasil no exterior" não conta: o lugar dele já é abaixo da dobra.
/// [visible] vem na ordem da tela.
bool chartEndsFold(List<String> visible) {
  final at = visible.indexOf(MarketBlock.chart);
  return at >= 0 &&
      visible.skip(at + 1).every((id) => id == MarketBlock.abroad);
}

/// As abas do Panorama. Elas só mudam de ordem.
enum PanoramaTab {
  noticias('Notícias', PanoramaSection.noticias),
  economia('Economia', PanoramaSection.focus),
  mercados('Tesouro e B3', PanoramaSection.tesouro),
  calendario('Calendário', PanoramaSection.calendario);

  const PanoramaTab(this.label, this.opening);
  final String label;

  /// A seção em que a aba abre.
  final PanoramaSection opening;
}

final panoramaTabs = CntArrangeSurface(
  id: '${AppDestination.noticias.id}.abas',
  title: AppDestination.noticias.label,
  specs: [
    for (final tab in PanoramaTab.values)
      BlockSpec(id: tab.name, title: tab.label, hideable: false),
  ],
  defaults: (_, _) => [for (final tab in PanoramaTab.values) tab.name],
);

/// Os blocos do Panorama, por id.
abstract final class PanoramaBlock {
  static const list = 'list',
      briefing = 'briefing',
      projections = 'projections',
      charts = 'charts',
      rates = 'rates',
      curve = 'curve',
      treasury = 'treasury',
      flow = 'flow',
      agenda = 'agenda';
}

/// Com quatro anos de projeção, a tabela do Focus ainda fica em colunas.
const _focusTable = 600.0;

const _support = 272.0;

/// Mais que metade da área a 1200 px com a barra aberta: ali as telhas e as
/// linhas ficariam apertadas.
const _strip = 440.0;

/// O apoio fica em 4 colunas e o principal em 8, na ordem de leitura de hoje.
List<BlockSpec> _panoramaSpecs(PanoramaSection section, double focusTable) =>
    switch (section) {
      PanoramaSection.noticias => const [
        BlockSpec(
          id: PanoramaBlock.list,
          // A aba já se chama Notícias, e os controles dizem o nome.
          title: 'Lista de notícias',
          span: CntSpan.twoThirds,
          spans: _pairable,
          minWidth: _strip,
        ),
        BlockSpec(
          id: PanoramaBlock.briefing,
          title: 'Resumo do dia',
          span: CntSpan.third,
          spans: _any,
          minWidth: _support,
        ),
      ],
      PanoramaSection.focus => [
        BlockSpec(
          id: PanoramaBlock.projections,
          title: 'Projeções do Boletim Focus',
          span: CntSpan.third,
          spans: _any,
          minWidth: focusTable,
        ),
        const BlockSpec(
          id: PanoramaBlock.charts,
          title: 'Gráficos do indicador',
          span: CntSpan.twoThirds,
          spans: _pairable,
          minWidth: CntChartTheme.mediumWidth,
        ),
      ],
      PanoramaSection.indicadores => const [
        BlockSpec(
          id: PanoramaBlock.rates,
          title: 'Indicadores macroeconômicos',
          span: CntSpan.third,
          spans: _any,
          minWidth: _support,
        ),
        BlockSpec(
          id: PanoramaBlock.curve,
          title: 'Curva de juros',
          span: CntSpan.twoThirds,
          spans: _pairable,
          minWidth: CntChartTheme.mediumWidth,
        ),
      ],
      // O único bloco da aba é a tabela ou a lista dela: ocultar deixaria a aba
      // vazia.
      PanoramaSection.tesouro => const [
        BlockSpec(
          id: PanoramaBlock.treasury,
          title: 'Tesouro Direto',
          hideable: false,
        ),
      ],
      PanoramaSection.fluxo => const [
        BlockSpec(
          id: PanoramaBlock.flow,
          title: 'Fluxo de investidores na B3',
          hideable: false,
        ),
      ],
      PanoramaSection.calendario => const [
        BlockSpec(
          id: PanoramaBlock.agenda,
          title: 'Agenda de eventos',
          hideable: false,
        ),
      ],
    };

/// Uma seção do Panorama. [focusTable] é a largura em que a tabela do Focus
/// ainda fica em colunas.
CntArrangeSurface panoramaSurface(
  PanoramaSection section, {
  double focusTable = _focusTable,
}) {
  final specs = _panoramaSpecs(section, focusTable);
  return CntArrangeSurface(
    id: '${AppDestination.noticias.id}.${section.name}',
    title: '${AppDestination.noticias.mobileLabel}, ${section.label}',
    specs: specs,
    defaults: (_, _) => [for (final spec in specs) spec.id],
    // A calha do par de hoje. Empilhados, vale o respiro das seções.
    grid: const CntArrangeGrid(gap: CntSpace.x6),
    parts: [panoramaTabs],
  );
}

/// Num gesto ou ao abrir a tela: a primeira aba na ordem da pessoa.
PanoramaTab firstPanoramaTab(BuildContext context) {
  final form = CntLayoutForm.forWidth(MediaQuery.sizeOf(context).width);
  final layout = context.arrangeOrigin(panoramaTabs, form).values.single.base;
  return PanoramaTab.values.byName(layout.order.first);
}

/// O endereço de uma seção, também quando Notícias não é a primeira aba.
String panoramaPath(PanoramaSection section) =>
    '${AppDestination.noticias.path}?tab=${section.name}';

/// Num gesto: o endereço de Notícias. Sem a aba no nome, ele abre a primeira da
/// ordem da pessoa, que pode ser outra.
String newsPath(BuildContext context) =>
    firstPanoramaTab(context) == PanoramaTab.noticias
    ? PanoramaSection.noticias.path
    : panoramaPath(PanoramaSection.noticias);

/// As telas organizáveis desta área.
final marketScreens = <ArrangedScreen>[
  ArrangedScreen(surface: marketSurface, path: AppDestination.mercado.path),
  for (final section in PanoramaSection.values)
    ArrangedScreen(
      surface: panoramaSurface(section),
      path: panoramaPath(section),
      absent: (settings) => {if (!settings.aiEnabled) PanoramaBlock.briefing},
    ),
];

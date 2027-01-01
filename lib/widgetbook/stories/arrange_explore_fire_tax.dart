import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/explore_fire_tax_surfaces.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/explorar.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/imposto.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/independencia.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Os blocos na ordem de leitura, cada um na largura dada.
typedef _Spans = Map<String, CntSpan>;

/// A página [child] com os blocos de [surface] no arranjo [blocks].
class _Arranged extends StatelessWidget {
  const _Arranged(this.surface, this.blocks, this.child);

  final CntArrangeSurface surface;
  final _Spans blocks;
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LayoutCubit(
      CatalogLayouts(
        LayoutDocument(
          forms: {
            for (final form in CntLayoutForm.values)
              form: {
                surface.id: ScreenLayout(
                  order: [...blocks.keys],
                  spans: blocks,
                ),
              },
          },
        ),
      ),
    ),
    child: child,
  );
}

/// Uma aba de Explorar com os blocos no arranjo [blocks].
class CntArrangedExplore extends StatelessWidget {
  const CntArrangedExplore(this.tab, this.blocks, {super.key});

  final String tab;
  final Map<String, CntSpan> blocks;

  @override
  Widget build(BuildContext context) => _Arranged(
    exploreSurfaces[tab]!,
    blocks,
    Builder(
      builder: explorarScreens
          .firstWhere((screen) => screen.name.endsWith(exploreTabs[tab]!))
          .states
          .first
          .builder,
    ),
  );
}

/// A Independência financeira com os blocos no arranjo [blocks].
class CntArrangedFire extends StatelessWidget {
  const CntArrangedFire(this.blocks, {super.key});

  final Map<String, CntSpan> blocks;

  @override
  Widget build(BuildContext context) => _Arranged(
    fireSurface,
    blocks,
    Builder(builder: independenciaScreens.single.states.first.builder),
  );
}

/// O Imposto de Renda com os blocos no arranjo [blocks].
class CntArrangedTax extends StatelessWidget {
  const CntArrangedTax(this.blocks, {super.key});

  final Map<String, CntSpan> blocks;

  @override
  Widget build(BuildContext context) =>
      _Arranged(taxSurface, blocks, const TaxStory());
}

const _comparison = <(String, _Spans)>[
  (
    'Comparador · meia',
    {
      ExploreBlock.assets: CntSpan.half,
      ExploreBlock.fundamentals: CntSpan.half,
      ExploreBlock.indicators: CntSpan.full,
    },
  ),
  (
    'Comparador · um e dois terços',
    {
      ExploreBlock.assets: CntSpan.third,
      ExploreBlock.fundamentals: CntSpan.twoThirds,
      ExploreBlock.indicators: CntSpan.full,
    },
  ),
  (
    'Comparador · total, com o gráfico antes',
    {
      ExploreBlock.fundamentals: CntSpan.full,
      ExploreBlock.assets: CntSpan.full,
      ExploreBlock.indicators: CntSpan.full,
    },
  ),
];

const _alerts = <(String, _Spans)>[
  (
    'Alertas de preço · meia',
    {ExploreBlock.create: CntSpan.half, ExploreBlock.alerts: CntSpan.half},
  ),
  (
    'Alertas de preço · um e dois terços',
    {
      ExploreBlock.create: CntSpan.third,
      ExploreBlock.alerts: CntSpan.twoThirds,
    },
  ),
  (
    'Alertas de preço · dois e um terço',
    {
      ExploreBlock.create: CntSpan.twoThirds,
      ExploreBlock.alerts: CntSpan.third,
    },
  ),
  (
    'Alertas de preço · total, com a lista antes',
    {ExploreBlock.alerts: CntSpan.full, ExploreBlock.create: CntSpan.full},
  ),
];

const _fire = <(String, _Spans)>[
  (
    'Meia',
    {
      FireBlock.simulation: CntSpan.half,
      FireBlock.outcome: CntSpan.half,
      FireBlock.paths: CntSpan.half,
      FireBlock.magicNumber: CntSpan.half,
    },
  ),
  (
    'Um e dois terços',
    {
      FireBlock.paths: CntSpan.third,
      FireBlock.simulation: CntSpan.twoThirds,
      FireBlock.outcome: CntSpan.twoThirds,
      FireBlock.magicNumber: CntSpan.third,
    },
  ),
  (
    'Dois terços e um',
    {
      FireBlock.magicNumber: CntSpan.twoThirds,
      FireBlock.paths: CntSpan.third,
      FireBlock.simulation: CntSpan.full,
      FireBlock.outcome: CntSpan.full,
    },
  ),
  (
    'Total, com o resultado antes',
    {
      FireBlock.outcome: CntSpan.full,
      FireBlock.simulation: CntSpan.full,
      FireBlock.magicNumber: CntSpan.full,
      FireBlock.paths: CntSpan.full,
    },
  ),
];

const _tax = <(String, _Spans)>[
  (
    'Meia',
    {
      TaxBlock.period: CntSpan.half,
      TaxBlock.resources: CntSpan.half,
      TaxBlock.steps: CntSpan.full,
      TaxBlock.paths: CntSpan.full,
    },
  ),
  (
    'Um e dois terços',
    {
      TaxBlock.period: CntSpan.third,
      TaxBlock.resources: CntSpan.twoThirds,
      TaxBlock.steps: CntSpan.full,
      TaxBlock.paths: CntSpan.full,
    },
  ),
  (
    'Dois terços e um',
    {
      TaxBlock.period: CntSpan.twoThirds,
      TaxBlock.resources: CntSpan.third,
      TaxBlock.steps: CntSpan.full,
      TaxBlock.paths: CntSpan.full,
    },
  ),
  (
    'Total, com os recursos antes',
    {
      TaxBlock.resources: CntSpan.full,
      TaxBlock.period: CntSpan.full,
      TaxBlock.steps: CntSpan.full,
      TaxBlock.paths: CntSpan.full,
    },
  ),
];

/// A página de 1440 px, reduzida à largura da história. É só para ver: reduzido, o
/// realce do ponteiro não tem as medidas da tela. O respiro destes arranjos é
/// medido em tamanho real em `arrange_respiro_test.dart`.
StoryStage _stage(double height, Widget page) => StoryStage(
  size: Size(1440, height),
  child: IgnorePointer(child: page),
);

/// Os arranjos das histórias, com a altura em que cada página aparece inteira.
final exploreFireTaxArrangements = <(String, double, Widget)>[
  for (final (label, blocks) in _comparison)
    (label, 1100, CntArrangedExplore('comparador', blocks)),
  for (final (label, blocks) in _alerts)
    (label, 1000, CntArrangedExplore('alertas', blocks)),
  for (final (label, blocks) in _fire) (label, 2400, CntArrangedFire(blocks)),
  for (final (label, blocks) in _tax) (label, 1000, CntArrangedTax(blocks)),
];

/// Histórias do modo Organizar desta área: cada bloco em cada largura que
/// aceita.
final exploreFireTaxArrangeStories = <CatalogStory>[
  CatalogStory(
    'CntArrangedExplore',
    StoryFamily.surface,
    'Comparador e Alertas com os blocos em cada largura permitida.\n'
        'Buscar ativos e Fundos imobiliários só organizam as abas.',
    (_) => [
      for (final (label, height, page) in exploreFireTaxArrangements)
        if (page is CntArrangedExplore) (label, _stage(height, page)),
    ],
  ),
  CatalogStory(
    'CntArrangedFire',
    StoryFamily.surface,
    'Independência financeira com os blocos em cada largura permitida.\n'
        'A resposta e os indicadores ficam sempre no alto.',
    (_) => [
      for (final (label, height, page) in exploreFireTaxArrangements)
        if (page is CntArrangedFire) (label, _stage(height, page)),
    ],
  ),
  CatalogStory(
    'CntArrangedTax',
    StoryFamily.surface,
    'Imposto de Renda com os blocos em cada largura permitida.\n'
        'Os três passos são uma sequência: ficam juntos e em largura total.',
    (_) => [
      for (final (label, height, page) in exploreFireTaxArrangements)
        if (page is CntArrangedTax) (label, _stage(height, page)),
    ],
  ),
];

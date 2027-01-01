import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/market_news_surfaces.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Os blocos padrão do Mercado e do Panorama no modo Organizar, com conteúdo de
/// exemplo. As telas com dados estão em "Mercado" e "Panorama".
class CntMarketArrange extends StatelessWidget {
  const CntMarketArrange(this.surface, {super.key, this.tabs = false});

  final CntArrangeSurface surface;

  /// Com as abas do Panorama acima dos blocos.
  final bool tabs;

  @override
  Widget build(BuildContext context) {
    final form = CntLayoutForm.forWidth(MediaQuery.sizeOf(context).width);
    return BlocProvider(
      create: (_) => ArrangeCubit()..start(form),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x6,
          children: [
            if (tabs)
              CntUnderlineTabs<PanoramaTab>.labels(
                items: [
                  for (final tab in PanoramaTab.values)
                    (id: tab, label: tab.label),
                ],
                selected: PanoramaTab.economia,
                onChanged: (_) {},
                order: (surface: panoramaTabs, idOf: (tab) => tab.name),
              ),
            CntArrangeBlocks(
              surface: surface,
              blocks: {
                for (final spec in surface.specsFor(CntLens.business, form))
                  spec.id: CntSectionCard(
                    title: spec.title,
                    child: const Text('Conteúdo do bloco'),
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Histórias do modo Organizar desta área.
final marketNewsArrangeStories = <CatalogStory>[
  CatalogStory(
    'CntMarketArrange',
    StoryFamily.surface,
    'Ordem padrão do Mercado, diferente em cada forma, e de uma seção do '
        'Panorama.\nO gráfico de velas só ocupa a largura toda.',
    (_) => [
      (
        'Mercado, tela larga',
        StoryStage(
          size: const Size(1200, 1000),
          child: CntMarketArrange(marketSurface),
        ),
      ),
      (
        'Mercado, celular',
        StoryStage(
          size: const Size(390, 1160),
          child: CntMarketArrange(marketSurface),
        ),
      ),
      (
        'Panorama, tela larga',
        StoryStage(
          size: const Size(1440, 360),
          child: CntMarketArrange(
            panoramaSurface(PanoramaSection.indicadores),
            tabs: true,
          ),
        ),
      ),
      (
        'Panorama, celular',
        StoryStage(
          size: const Size(390, 640),
          child: CntMarketArrange(
            panoramaSurface(PanoramaSection.indicadores),
            tabs: true,
          ),
        ),
      ),
    ],
  ),
];

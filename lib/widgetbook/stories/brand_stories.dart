import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_summit_panel.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

final brandStories = <CatalogStory>[
  CatalogStory(
    'CntBrandMark',
    StoryFamily.brand,
    'O logotipo. É o único lugar com gradiente.\n'
        'Anima na abertura e enquanto a moldura espera uma resposta.',
    (_) => [
      (
        'Três tamanhos',
        storyRow(const [
          CntBrandMark(size: CntSize.logoSm),
          CntBrandMark(),
          CntBrandMark(size: CntSpace.x16),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntPinChart',
    StoryFamily.brand,
    'A linha e o alfinete: a compra no topo e o que veio depois.\n'
        'Fica sobre grafite nos dois temas.',
    (context) => [
      for (final (label, height, pin) in [
        ('Entrada', 280.0, 'Você comprou aqui'),
        ('Baixo, com outro texto', 160.0, 'Sua compra'),
      ])
        (
          label,
          ColoredBox(
            color: context.cnt.graphite.chrome,
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: CntPinChart(pinLabel: pin),
            ),
          ),
        ),
    ],
  ),
  CatalogStory(
    'CntSummitPanel',
    StoryFamily.brand,
    'Painel ilustrado da primeira carteira.\n'
        'Arte anterior a esta direção, mantida até a tela ser refeita.',
    (context) => [
      (
        'Normal',
        CntSummitPanel(
          sceneHeight: 200,
          child: Padding(
            padding: const EdgeInsets.all(CntSpace.x6),
            child: Text(
              'Comece sua carteira',
              style: context.cntText.pageTitle.copyWith(
                color: context.cnt.graphite.chromeText,
              ),
            ),
          ),
        ),
      ),
    ],
  ),
];

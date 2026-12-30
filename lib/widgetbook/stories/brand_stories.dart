import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

final brandStories = <CatalogStory>[
  CatalogStory(
    'CntBrandMark',
    StoryFamily.brand,
    'O logotipo: a linha, o alfinete da compra e o nível do topo antigo.\n'
        'Sem moldura. Muda de peso com o tamanho: micro, pequeno, padrão e '
        'vitrine, que ganha a hachura do vale.\n'
        'Anima na abertura e enquanto a moldura espera uma resposta.',
    (_) => [
      (
        'Quatro pesos',
        storyRow(const [
          CntBrandMark(size: CntSize.logoXs),
          CntBrandMark(size: CntSize.logoSm),
          CntBrandMark(),
          CntBrandMark(size: CntSpace.x16),
          CntBrandMark(size: 112),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntPinArt',
    StoryFamily.brand,
    'Um recorte de CntPinChart, para vazio, falha e destaque.\n'
        'Estático e fora da leitura. Um por região, nunca atrás de dado.',
    (_) => [
      for (final scene in CntPinScene.values)
        (
          scene.name,
          storyRow([
            for (final size in CntPinArtSize.values)
              CntPinArt(scene, size: size),
          ]),
        ),
    ],
  ),
  CatalogStory(
    'CntPin',
    StoryFamily.brand,
    'As duas marcas da ilustração: a compra e a chegada.\n'
        'Só em gráfico, na ilustração e no preço do momento.',
    (context) => [
      (
        'Compra perto da máxima e as demais',
        storyRow(const [CntPin(), CntPin(nearTop: false)]),
      ),
      (
        'Chegada, e com contorno sobre uma linha',
        storyRow([
          const CntEndDot(),
          CntEndDot(color: context.cnt.positive),
          SizedBox(
            width: CntSpace.x16,
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                Container(height: CntStroke.focus, color: context.cnt.primary),
                CntEndDot(surface: context.cnt.canvas),
              ],
            ),
          ),
        ]),
      ),
    ],
    covers: ['CntEndDot'],
  ),
  CatalogStory(
    'CntIcon',
    StoryFamily.brand,
    'Ícone em cinco tamanhos, na cor do texto em volta.\n'
        'Cada conceito tem um só desenho, em CntIcons.',
    (_) => [
      (
        'Tamanhos',
        storyRow([
          for (final size in CntIconSize.values)
            CntIcon(CntIcons.search, size: size),
        ]),
      ),
      (
        'Tons',
        storyRow([
          for (final tone in CntTone.values) CntIcon(CntIcons.info, tone: tone),
        ]),
      ),
      (
        'Vocabulário',
        storyRow([for (final icon in CntIcons.all.values) CntIcon(icon)]),
      ),
    ],
  ),
  CatalogStory(
    'CntPinChart',
    StoryFamily.brand,
    'A linha e o alfinete: a compra no topo, o vale e o que veio depois.\n'
        'Fica sobre grafite nos dois temas. Sem eixo, sem código, sem número.',
    (context) => [
      for (final (label, height, pin, moments) in [
        ('Entrada no celular e boas-vindas', 280.0, 'Você comprou aqui', false),
        (
          'Entrada larga, com os cinco momentos',
          280.0,
          'Você comprou aqui',
          true,
        ),
        ('Baixo, com outro texto', 160.0, 'Sua compra', false),
      ])
        (
          label,
          ColoredBox(
            color: context.cnt.graphite.chrome,
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: CntPinChart(pinLabel: pin, moments: moments),
            ),
          ),
        ),
    ],
  ),
];

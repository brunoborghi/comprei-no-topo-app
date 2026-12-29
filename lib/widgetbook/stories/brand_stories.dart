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
    'O logotipo Travessia, direto sobre a superfície e sem gradiente.\n'
        'O traço engrossa quando o tamanho diminui. Anima na abertura e na espera.',
    (context) => [
      (
        'Quatro pesos: micro, pequeno, padrão e vitrine',
        storyRow(const [
          CntBrandMark(size: CntSize.iconSm),
          CntBrandMark(size: CntSize.logoSm),
          CntBrandMark(size: CntSpace.x12),
          CntBrandMark(size: CntSpace.x16 * 2),
        ]),
      ),
      (
        'Sobre grafite, como na entrada e no ícone',
        ColoredBox(
          color: context.cnt.graphite.chrome,
          child: Padding(
            padding: const EdgeInsets.all(CntSpace.x4),
            child: storyRow([
              CntBrandMark(
                size: CntSize.logoMd,
                colors: context.cnt.graphite,
              ),
              CntBrandMark(
                size: CntSpace.x16,
                colors: context.cnt.graphite,
              ),
            ]),
          ),
        ),
      ),
      (
        'Com o nome, como na barra lateral',
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: CntSpace.x3,
          children: [
            const CntBrandMark(size: CntSize.logoMd),
            Text('Comprei no Topo', style: context.cntText.sectionTitle),
          ],
        ),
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
];

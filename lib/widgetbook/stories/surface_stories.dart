import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

const _text = Text('Conteúdo do card, com duas ou três linhas de texto.');

final surfaceStories = <CatalogStory>[
  CatalogStory(
    'CntCardSurface',
    StoryFamily.surface,
    'Superfície plana com borda de 1 px, sem sombra.\n'
        'Card dentro de card usa o tom recuado.',
    (_) => [
      for (final (label, tone) in [
        ('Normal', CntCardTone.standard),
        ('Destaque', CntCardTone.featured),
        ('Recuado', CntCardTone.inset),
      ])
        (
          label,
          CntCardSurface(
            tone: tone,
            padding: const EdgeInsets.all(CntSpace.x4),
            child: _text,
          ),
        ),
    ],
  ),
  CatalogStory(
    'CntSectionCard',
    StoryFamily.surface,
    'Seção de uma tela: título, apoio, uma ação e o conteúdo.\n'
        'O título continua no lugar enquanto o conteúdo carrega.',
    (_) => const [
      (
        'Completo',
        CntSectionCard(
          title: 'Próximos proventos',
          subtitle: 'Pagamentos previstos para junho',
          action: CntActionLink(label: 'Ver agenda', onTap: storyNoop),
          child: _text,
        ),
      ),
      ('Sem cabeçalho', CntSectionCard(child: _text)),
      (
        'Dentro de outra superfície',
        CntSectionCard(title: 'Alocação', embedded: true, child: _text),
      ),
      (
        'Celular, carregando',
        StoryPhone(
          CntSectionCard(
            title: 'Próximos proventos',
            subtitle: 'Pagamentos previstos para junho',
            action: CntActionLink(label: 'Ver agenda', onTap: storyNoop),
            child: CntSkeleton(),
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntEqualHeightRow',
    StoryFamily.surface,
    'Cards lado a lado com a altura do mais alto.\n'
        'As proporções mudam por coluna quando uma pede mais espaço.',
    (_) {
      const cards = [
        CntSectionCard(title: 'Curto', child: Text('Uma linha.')),
        CntSectionCard(
          title: 'Longo',
          child: Text('Primeira linha.\nSegunda linha.\nTerceira linha.'),
        ),
      ];
      return const [
        ('Iguais', CntEqualHeightRow(children: cards)),
        ('Dois para um', CntEqualHeightRow(flexes: [2, 1], children: cards)),
      ];
    },
  ),
];

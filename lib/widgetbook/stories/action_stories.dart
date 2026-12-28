import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

final actionStories = <CatalogStory>[
  CatalogStory(
    'CntActionLink',
    StoryFamily.actions,
    'Leva a outra tela ou painel. A seta fica à direita do texto.\n'
        'Para gravar ou confirmar, use um botão.',
    (_) => [
      (
        'Normal',
        storyNatural(
          const CntActionLink(label: 'Ver extrato', onTap: storyNoop),
        ),
      ),
      (
        'Texto longo no celular',
        const StoryPhone(
          CntActionLink(
            label: 'Ver todas as movimentações deste ativo desde a primeira compra',
            onTap: storyNoop,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntActionMenu',
    StoryFamily.actions,
    'Reúne ações pouco usadas de um item.\n'
        'A ação mais frequente fica fora do menu.',
    (_) => [
      (
        'Normal e desabilitado',
        storyRow([
          for (final onSelected in <ValueChanged<String>?>[storyNoop, null])
            CntActionMenu<String>(
              label: 'Mais ações',
              actions: const {'edit': 'Editar', 'delete': 'Excluir'},
              icons: const {
                'edit': LucideIcons.pencil,
                'delete': LucideIcons.trash2,
              },
              onSelected: onSelected,
            ),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntActionBar',
    StoryFamily.actions,
    'Rodapé de formulário, painel e diálogo. A ação que grava vem por último.\n'
        'Em largura estreita ela ganha uma linha inteira.',
    (_) {
      final bar = CntActionBar(
        leading: const TextButton(
          onPressed: storyNoop,
          child: Text('Redefinir'),
        ),
        secondary: const CntCancelButton(onPressed: storyNoop),
        primary: const FilledButton(
          onPressed: storyNoop,
          child: Text('Salvar'),
        ),
      );
      return [
        ('Largo', bar),
        ('Celular', StoryPhone(bar)),
        (
          'Sem ação à esquerda, gravação desabilitada',
          const CntActionBar(
            secondary: CntCancelButton(onPressed: storyNoop),
            primary: FilledButton(onPressed: null, child: Text('Salvar')),
          ),
        ),
      ];
    },
  ),
  CatalogStory(
    'CntActionGroup',
    StoryFamily.actions,
    'Barra de ações de uma tela. Começa pela mais frequente.\n'
        'Quando não cabe, a principal fica sozinha na primeira linha.',
    (_) {
      const group = CntActionGroup(
        primary: FilledButton(
          onPressed: storyNoop,
          child: Text('Registrar movimentação'),
        ),
        secondary: [
          OutlinedButton(onPressed: storyNoop, child: Text('Importar')),
          OutlinedButton(onPressed: storyNoop, child: Text('Exportar')),
        ],
      );
      return const [('Largo', group), ('Celular', StoryPhone(group))];
    },
  ),
  CatalogStory(
    'CntCancelButton',
    StoryFamily.actions,
    'Fecha sem gravar. Tem menos peso que qualquer outra ação do grupo.\n'
        'Não use para uma segunda operação, como exportar.',
    (_) => [
      (
        'Normal, outro texto e desabilitado',
        storyRow(const [
          CntCancelButton(onPressed: storyNoop),
          CntCancelButton(onPressed: storyNoop, label: 'Agora não'),
          CntCancelButton(onPressed: null),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntPressable',
    StoryFamily.actions,
    'Base de toda superfície clicável própria: foco, pressão e toque.\n'
        'Prefira um componente pronto quando ele existir.',
    (context) => [
      (
        'Normal, selecionado e desabilitado',
        storyRow([
          for (final (label, selected, enabled) in [
            ('Normal', false, true),
            ('Selecionado', true, true),
            ('Desabilitado', false, false),
          ])
            CntPressable(
              onTap: storyNoop,
              selected: selected,
              enabled: enabled,
              child: Container(
                padding: const EdgeInsets.all(CntSpace.x4),
                decoration: BoxDecoration(
                  color: selected ? context.cnt.primarySoft : context.cnt.card,
                  borderRadius: CntRadius.panels,
                  border: Border.all(color: context.cnt.borderSubtle),
                ),
                child: Text(label, style: context.cntText.body),
              ),
            ),
        ]),
      ),
    ],
  ),
];

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

final actionStories = <CatalogStory>[
  CatalogStory(
    'CntButton',
    StoryFamily.actions,
    'Um botão cheio por região visível. A ação de uma seção é secundária ou só texto.\n'
        'Começa com verbo e diz o que acontece.',
    (_) => [
      for (final (label, enabled, loading) in [
        ('Variantes', true, false),
        ('Desabilitado', false, false),
        ('Em espera', true, true),
      ])
        (
          label,
          storyRow([
            for (final (text, kind) in [
              ('Registrar', CntButtonKind.primary),
              ('Importar', CntButtonKind.secondary),
              ('Ver tudo', CntButtonKind.ghost),
              ('Agora não', CntButtonKind.quiet),
              ('Excluir', CntButtonKind.danger),
              ('Remover', CntButtonKind.dangerGhost),
            ])
              CntButton(
                label: text,
                kind: kind,
                loading: loading,
                onPressed: enabled ? storyNoop : null,
              ),
          ]),
        ),
      (
        'Tamanhos 32, 40 e 48',
        storyRow([
          for (final size in CntControlSize.values)
            CntButton(label: 'Salvar', size: size, onPressed: storyNoop),
          for (final size in CntControlSize.values)
            CntButton.secondary(
              label: 'Exportar',
              size: size,
              icon: LucideIcons.download,
              onPressed: storyNoop,
            ),
        ]),
      ),
      (
        'Com seta e ligado',
        storyRow(const [
          CntButton.secondary(
            label: 'Todas as classes',
            trailingIcon: LucideIcons.chevronDown,
            onPressed: storyNoop,
          ),
          CntButton.secondary(
            label: 'Filtros',
            icon: LucideIcons.slidersHorizontal,
            selected: true,
            onPressed: storyNoop,
          ),
        ]),
      ),
      (
        'Linha inteira no celular, com texto de espera',
        const StoryPhone(
          CntButton(
            label: 'Salvar metas',
            loadingLabel: 'Salvando…',
            loading: true,
            size: CntControlSize.lg,
            expand: true,
            onPressed: storyNoop,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntIconButton',
    StoryFamily.actions,
    'Ação conhecida, em pouco espaço. O texto de ajuda é obrigatório.\n'
        'Se o ícone precisa de explicação, use um botão com texto.',
    (_) => [
      for (final (label, enabled) in [
        ('Variantes', true),
        ('Desabilitado', false),
      ])
        (
          label,
          storyRow([
            for (final kind in CntIconButtonKind.values)
              CntIconButton(
                icon: LucideIcons.star,
                tooltip: 'Favoritar',
                kind: kind,
                onPressed: enabled ? storyNoop : null,
              ),
            CntIconButton(
              icon: LucideIcons.star,
              tooltip: 'Remover dos favoritos',
              selected: true,
              onPressed: enabled ? storyNoop : null,
            ),
          ]),
        ),
      (
        'Tamanhos 32, 40 e 44',
        storyRow([
          for (final size in CntControlSize.values)
            CntIconButton(
              icon: LucideIcons.refreshCw,
              tooltip: 'Atualizar cotações',
              kind: CntIconButtonKind.outlined,
              size: size,
              onPressed: storyNoop,
            ),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntSpinner',
    StoryFamily.actions,
    'Espera dentro de um botão ou do campo de busca.\n'
        'Para carga de conteúdo, use esqueleto.',
    (_) => [
      (
        '14, 16 e 20',
        storyRow(const [
          CntSpinner(),
          CntSpinner(size: CntSize.iconSm),
          CntSpinner(size: CntSize.iconLg),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntKbd',
    StoryFamily.actions,
    'Tecla de um atalho, ao lado da ação que ele aciona.\n'
        'Mostra ⌘ no macOS e Ctrl nos demais.',
    (_) => [
      (
        'Tecla e combinação',
        storyRow(const [CntKbd('Esc'), CntKbd('/'), CntKbd.command('K')]),
      ),
      (
        'Com o que ela faz',
        storyRow(const [
          CntKbdHint(['↑', '↓'], 'linha'),
          CntKbdHint(['Enter'], 'abrir'),
        ]),
      ),
    ],
    covers: ['CntKbdHint'],
  ),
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
        'Para fora do app e desabilitado',
        storyRow(const [
          CntActionLink(
            label: 'Abrir na Receita',
            external: true,
            onTap: storyNoop,
          ),
          CntActionLink(label: 'Ver extrato', onTap: null),
        ]),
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
      (
        'Com texto no gatilho',
        storyNatural(
          const CntActionMenu<String>(
            label: 'Ações da posição',
            buttonLabel: 'Ações',
            actions: {'edit': 'Editar'},
            onSelected: storyNoop,
          ),
        ),
      ),
      (
        'Aberto: grupo, atalho, marca, divisor e ação destrutiva',
        StoryStage(
          size: const Size(360, 300),
          open: (context) => openCntMenu<String>(
            context,
            label: 'Ações da posição',
            entries: const [
              CntMenuGroup('Posição'),
              CntMenuItem(
                value: 'edit',
                label: 'Editar',
                icon: LucideIcons.pencil,
                shortcut: 'E',
              ),
              CntMenuItem(
                value: 'pin',
                label: 'Fixar no início',
                icon: LucideIcons.pin,
                checked: true,
              ),
              CntMenuItem(
                value: 'move',
                label: 'Mover',
                icon: LucideIcons.arrowRight,
                enabled: false,
              ),
              CntMenuDivider(),
              CntMenuItem(
                value: 'delete',
                label: 'Excluir',
                icon: LucideIcons.trash2,
                destructive: true,
              ),
            ],
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntActionBar',
    StoryFamily.actions,
    'Rodapé de formulário, painel e diálogo. A ação principal fica à direita.\n'
        'Em largura estreita ela vai para o topo, e o cancelamento para o fim.',
    (_) {
      final bar = CntActionBar(
        leading: const CntButton.ghost(
          label: 'Redefinir',
          onPressed: storyNoop,
        ),
        secondary: const CntCancelButton(onPressed: storyNoop),
        primary: const CntButton(label: 'Salvar', onPressed: storyNoop),
      );
      return [
        ('Largo', bar),
        ('Celular', StoryPhone(bar)),
        (
          'Rodapé com divisor, gravação desabilitada',
          const CntActionBar(
            footer: true,
            secondary: CntCancelButton(onPressed: storyNoop),
            primary: CntButton(label: 'Salvar', onPressed: null),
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
        primary: CntButton(
          label: 'Registrar movimentação',
          onPressed: storyNoop,
        ),
        secondary: [
          CntButton.secondary(label: 'Importar', onPressed: storyNoop),
          CntButton.secondary(label: 'Exportar', onPressed: storyNoop),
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

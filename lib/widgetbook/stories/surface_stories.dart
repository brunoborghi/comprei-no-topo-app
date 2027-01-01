import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stage.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const _text = Text('Conteúdo do card, com duas ou três linhas de texto.');

final _pageSurface = CntArrangeSurface(
  id: 'pagina',
  title: 'Página',
  specs: const [
    BlockSpec(id: 'positions', title: 'Posições'),
    BlockSpec(id: 'reading', title: 'Leitura'),
    BlockSpec(id: 'shortcuts', title: 'Atalhos', region: BlockRegion.side),
    BlockSpec(id: 'moves', title: 'Movimentações'),
  ],
  defaults: (_, _) => const ['positions', 'reading', 'shortcuts', 'moves'],
  beside: 2,
);

final surfaceStories = <CatalogStory>[
  CatalogStory(
    'CntStage',
    StoryFamily.surface,
    'O palco da Travessia: o bloco principal de cada aba, em gradiente.\n'
        'Um por aba, só na Travessia. CntJourneyScope dá as cores da página.',
    (_) => [
      for (final (label, highContrast) in [
        ('Na Travessia, com um card de apoio', false),
        ('Alto contraste', true),
      ])
        (
          label,
          Builder(
            builder: (context) => Theme(
              data: !highContrast
                  ? Theme.of(context)
                  : context.cnt.isDarkPalette
                  ? CntTheme.dark(highContrast: true)
                  : CntTheme.light(highContrast: true),
              child: CntJourneyScope(
                ground: true,
                child: Padding(
                  padding: const EdgeInsets.all(CntSpace.x4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CntStage(
                        builder: (context) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Meses seguidos com aporte',
                              style: context.cntText.label,
                            ),
                            Text('24', style: context.cntText.posterSm),
                            Text(
                              'Desde dezembro de 2024',
                              style: context.cntText.caption,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: CntSpace.x4),
                      const CntCardSurface(child: _text),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
    covers: const ['CntJourneyScope'],
  ),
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
        ('Contorno', CntCardTone.outline),
        ('Zona de risco', CntCardTone.danger),
      ])
        (
          label,
          CntCardSurface(
            tone: tone,
            padding: const EdgeInsets.all(CntSpace.x4),
            child: _text,
          ),
        ),
      (
        'Clicável, com escolha',
        StoryValue(
          0,
          (value, set) => CntEqualHeightRow(
            children: [
              for (final (i, label) in ['Escuro', 'Claro', 'Sistema'].indexed)
                CntCardSurface(
                  onTap: () => set(i),
                  selected: value == i,
                  tone: i == 2 ? CntCardTone.inset : CntCardTone.standard,
                  child: Text(label),
                ),
            ],
          ),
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
          subtitle: 'Pagamentos a receber em junho',
          action: CntActionLink(label: 'Ver agenda', onTap: storyNoop),
          child: _text,
        ),
      ),
      (
        'Com contagem e rodapé',
        CntSectionCard(
          title: 'Pendências',
          count: 4,
          footer: CntActionLink(label: 'Ver todas', onTap: storyNoop),
          child: _text,
        ),
      ),
      (
        'Que abre e fecha',
        CntSectionCard(
          title: 'Detalhes do risco',
          subtitle: 'Volatilidade e correlação',
          collapsible: true,
          child: _text,
        ),
      ),
      (
        'Fechado',
        CntSectionCard(
          title: 'Detalhes do risco',
          count: 3,
          collapsible: true,
          initiallyExpanded: false,
          child: _text,
        ),
      ),
      ('Sem cabeçalho', CntSectionCard(child: _text)),
      (
        'Dentro de outra superfície',
        CntSectionCard(title: 'Alocação', embedded: true, child: _text),
      ),
      (
        'Em destaque',
        CntSectionCard(
          title: 'Próximo aporte',
          tone: CntCardTone.featured,
          child: _text,
        ),
      ),
      (
        'Área estreita: a ação desce',
        StoryPhone(
          CntSectionCard(
            title: 'Próximos proventos',
            minInlineWidth: 400,
            action: CntActionLink(label: 'Ver agenda', onTap: storyNoop),
            child: _text,
          ),
        ),
      ),
      (
        'Celular, carregando',
        StoryPhone(
          CntSectionCard(
            title: 'Próximos proventos',
            subtitle: 'Pagamentos a receber em junho',
            action: CntActionLink(label: 'Ver agenda', onTap: storyNoop),
            child: CntSkeleton(),
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntLinkCard',
    StoryFamily.surface,
    'Leva a outro lugar: ícone, título, apoio, valor e seta.\n'
        'Como card, ou como linha dentro de outra superfície.',
    (_) => [
      (
        'Card',
        const CntLinkCard(
          icon: LucideIcons.calendarDays,
          title: 'Próximos proventos',
          subtitle: '3 pagamentos em junho',
          value: CntAmount(1240.5),
          onTap: storyNoop,
        ),
      ),
      (
        'Recuado, sem valor',
        const CntLinkCard(
          icon: LucideIcons.flame,
          title: 'Independência financeira',
          subtitle: '42% da meta',
          tone: CntCardTone.inset,
          onTap: storyNoop,
        ),
      ),
      (
        'Linhas dentro de um card',
        CntCardSurface(
          child: Column(
            children: [
              for (final (icon, title) in [
                (LucideIcons.fileUp, 'Importar planilha'),
                (LucideIcons.fileDown, 'Exportar carteira'),
              ])
                CntLinkCard(
                  icon: icon,
                  title: title,
                  subtitle: 'CSV, XLSX ou JSON',
                  flat: true,
                  onTap: storyNoop,
                ),
              const CntLinkCard(
                icon: LucideIcons.telescope,
                title: 'Explorar ativos',
                subtitle: 'A seção aberta',
                flat: true,
                selected: true,
                onTap: storyNoop,
              ),
            ],
          ),
        ),
      ),
      (
        'Celular, com texto longo',
        const StoryPhone(
          CntLinkCard(
            icon: LucideIcons.bell,
            title: 'Alerta de preço do Banco do Brasil',
            subtitle: 'Avisar quando passar de R\$ 32,00',
            value: CntAmount(123456.78),
            onTap: storyNoop,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntDisclosure',
    StoryFamily.surface,
    'Um cabeçalho que abre e fecha o conteúdo, com o resumo à vista.\n'
        'Em grupo, abrir uma pode fechar as outras.',
    (_) => const [
      (
        'Fechada e aberta',
        CntDisclosureGroup(
          children: [
            CntDisclosure(
              title: 'Vendas de ações',
              summary: Text('Isento'),
              child: _text,
            ),
            CntDisclosure(
              title: 'Fundos imobiliários',
              count: 2,
              summary: Text('R\$ 128,40'),
              initiallyExpanded: true,
              child: _text,
            ),
          ],
        ),
      ),
      (
        'Uma por vez',
        CntDisclosureGroup(
          single: true,
          children: [
            CntDisclosure(
              title: 'Cotações',
              summary: Text('Há 3 min'),
              initiallyExpanded: true,
              child: _text,
            ),
            CntDisclosure(
              title: 'Proventos',
              summary: Text('Hoje, 9h12'),
              child: _text,
            ),
          ],
        ),
      ),
      (
        'Com ação própria',
        CntDisclosure(
          title: 'Conferência',
          subtitle: 'Quatro passos',
          action: CntActionLink(label: 'Conferir', onTap: storyNoop),
          child: _text,
        ),
      ),
    ],
    covers: ['CntDisclosureGroup', 'CntDisclosureBody', 'CntDisclosureArrow'],
  ),
  CatalogStory(
    'CntDivider',
    StoryFamily.surface,
    'Linha de 1 px entre itens, com o espaço em três medidas.\n'
        'Com nome no meio, separa grupos de um formulário.',
    (_) => [
      for (final gap in [0.0, CntSpace.x4, CntSpace.x6, CntSpace.x8])
        (
          'Espaço de ${gap.toInt()} px',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Antes'),
              CntDivider(gap: gap),
              const Text('Depois'),
            ],
          ),
        ),
      ('Com nome', const CntDivider(gap: CntSpace.x6, label: 'Custos')),
      (
        'Vertical',
        const SizedBox(
          height: CntSpace.x10,
          child: Row(
            children: [
              Text('Antes'),
              CntDivider.vertical(gap: CntSpace.x6),
              Text('Depois'),
            ],
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntFlowGrid',
    StoryFamily.surface,
    'Blocos em tantas colunas quantas couberem na área, na ordem de leitura.\n'
        'Diga a largura mínima do item. A janela não entra na conta.',
    (_) {
      Widget grid({int count = 3, double min = 220, bool fill = false}) =>
          CntFlowGrid(
            minItemWidth: min,
            fillLastRow: fill,
            children: [
              for (final title in const [
                'Alocação',
                'Proventos',
                'Risco',
                'Metas',
                'Notícias',
              ].take(count))
                CntSectionCard(title: title, child: _text),
            ],
          );
      return [
        ('Três colunas', grid()),
        ('Duas colunas, com sobra', grid(min: 320)),
        ('A sobra divide a linha', grid(count: 5, fill: true)),
        ('Uma coluna, no celular', StoryPhone(grid(count: 2))),
      ];
    },
  ),
  CatalogStory(
    'CntPageScaffold',
    StoryFamily.surface,
    'Margens, largura total, ritmo e uma só rolagem por tela.\n'
        'Valor principal, corpo e coluna lateral a partir de 1200 px.',
    (_) {
      Widget page({
        CntPageStatus status = CntPageStatus.ready,
        bool full = false,
        Widget? notice,
        Widget? footer,
      }) => CntPageScaffold(
        status: status,
        arrange: _pageSurface,
        notice: notice,
        footer: footer,
        tabs: CntSegmentedTabs<int>(
          items: const [(id: 0, label: 'Resumo'), (id: 1, label: 'Desempenho')],
          selected: 0,
          onChanged: storyNoop,
        ),
        controls: const Text('2026'),
        lead: const [
          CntMetric.hero(label: 'Patrimônio', value: CntAmount(184213.56)),
        ],
        blocks: {
          'positions': const CntSectionCard(title: 'Posições', child: _text),
          'reading': const CntSectionCard(
            title: 'Leitura',
            child: CntReadingWidth(child: _text),
          ),
          'shortcuts': const CntSectionCard(title: 'Atalhos', child: _text),
          if (full)
            'moves': const CntSectionCard(title: 'Movimentações', child: _text),
        },
        loading: const CntSkeleton(height: 200),
      );
      return [
        (
          'Computador, 1280 px',
          StoryStage(size: const Size(1280, 640), child: page()),
        ),
        (
          'Celular, 390 px',
          StoryStage(size: const Size(390, 760), child: page()),
        ),
        for (final (label, size) in const [
          ('Computador', Size(1280, 480)),
          ('Celular', Size(390, 600)),
        ])
          (
            '$label, com rodapé preso',
            StoryStage(
              size: size,
              child: page(
                footer: const CntActionBar(
                  leading: Text('Soma das metas'),
                  secondary: CntButton.quiet(
                    label: 'Cancelar edição',
                    onPressed: storyNoop,
                  ),
                  primary: CntButton(
                    label: 'Salvar metas',
                    onPressed: storyNoop,
                  ),
                ),
              ),
            ),
          ),
        (
          'Carregando, na mesma área',
          StoryStage(
            size: const Size(1280, 360),
            child: page(status: CntPageStatus.loading),
          ),
        ),
        for (final (label, size) in const [
          ('1280', Size(1280, 700)),
          ('2560', Size(2560, 900)),
        ]) ...[
          (
            '$label px, de margem a margem',
            StoryStage(size: size, child: page()),
          ),
          (
            '$label px, com seção na largura toda depois da coluna lateral',
            StoryStage(size: size, child: page(full: true)),
          ),
          (
            '$label px, sem conexão',
            StoryStage(
              size: size,
              child: ConnectionScope(
                signal: const FixedConnection(offline: true),
                child: page(notice: const CntOfflineNotice(onRetry: storyNoop)),
              ),
            ),
          ),
        ],
      ];
    },
    covers: ['CntReadingWidth'],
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

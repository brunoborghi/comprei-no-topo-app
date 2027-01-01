import 'package:comprei_no_topo_app/core/navigation/nav_arrangement.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_nav_arrange.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_portfolio_back_links.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_fixtures.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const _tabs = [
  (id: 0, label: 'Resumo', count: null),
  (id: 1, label: 'Proventos', count: 12),
  (id: 2, label: 'Movimentações', count: 148),
];
const _periods = [
  (id: 0, label: '6 meses'),
  (id: 1, label: '12 meses'),
  (id: 2, label: 'Tudo'),
];

const _ownNav = NavLayout(
  order: ['proventos', 'visao-geral', 'bussola', 'ativos'],
  bar: ['visao-geral', 'ativos', 'proventos', 'travessia'],
);

/// A moldura de quem organizou o menu.
Widget _ownShell(Size size) => BlocProvider(
  create: (_) =>
      LayoutCubit(CatalogLayouts(const LayoutDocument(nav: _ownNav))),
  child: StoryStage(
    size: size,
    child: const CatalogShellPreview(body: SizedBox.expand()),
  ),
);

/// O conteúdo de "Organizar menu", com o rascunho dele.
class _NavArranging extends StatefulWidget {
  const _NavArranging({this.nav = const NavLayout()});
  final NavLayout nav;

  @override
  State<_NavArranging> createState() => _NavArrangingState();
}

class _NavArrangingState extends State<_NavArranging> {
  final _draft = ArrangeCubit()..start(CntLayoutForm.phone);

  @override
  void dispose() {
    _draft.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(CntSpace.x4),
    child: CntNavArrange(nav: NavArrangement(widget.nav), draft: _draft),
  );
}

final navigationStories = <CatalogStory>[
  CatalogStory(
    'CntDesktopSidebar',
    StoryFamily.navigation,
    'Moldura do aplicativo: barra lateral, cabeçalho e barra inferior.\n'
        'Barra lateral a partir de 768 px, barra inferior abaixo disso.',
    (_) {
      const app = CatalogShellPreview(alerts: 2, body: SizedBox.expand());
      return const [
        ('Computador, 1200', StoryStage(size: Size(1200, 720), child: app)),
        ('Tablet, 768', StoryStage(size: Size(768, 720), child: app)),
        ('Celular, 390', StoryStage(size: Size(390, 720), child: app)),
      ];
    },
    covers: ['CntTopHeader', 'CntMobileBottomBar'],
  ),
  CatalogStory(
    'CntNavArrange',
    StoryFamily.navigation,
    'Ordem dos destinos em cada grupo e telas da barra inferior do celular.\n'
        'Abre por "Organizar menu". As rotas e os grupos não mudam.',
    (_) => [
      (
        'Painel, na ordem padrão',
        const StoryStage(size: Size(640, 1080), child: _NavArranging()),
      ),
      (
        'Celular, com ordem própria',
        const StoryStage(
          size: Size(390, 1080),
          child: _NavArranging(nav: _ownNav),
        ),
      ),
      ('Moldura com ordem própria, 1200', _ownShell(const Size(1200, 720))),
      ('Trilho, 768', _ownShell(const Size(768, 720))),
      (
        'Celular, com Travessia na barra inferior',
        _ownShell(const Size(390, 720)),
      ),
    ],
  ),
  CatalogStory(
    'CntUnderlineTabs',
    StoryFamily.navigation,
    'Troca o conteúdo da tela. As abas ficam numa linha e rolam se não couberem.\n'
        'Para período ou escala, use CntSegmentedTabs.',
    (_) {
      final tabs = StoryValue(
        1,
        (value, set) => CntUnderlineTabs<int>(
          items: _tabs,
          selected: value,
          onChanged: set,
        ),
      );
      return [
        ('Com contagem', tabs),
        (
          'Com ícone',
          StoryValue(
            0,
            (value, set) => CntUnderlineTabs<int>.labels(
              items: _periods,
              selected: value,
              onChanged: set,
              iconFor: (_) => LucideIcons.calendar,
            ),
          ),
        ),
        (
          'Uma aba desabilitada',
          StoryValue(
            0,
            (value, set) => CntUnderlineTabs<int>(
              items: _tabs,
              selected: value,
              onChanged: set,
              disabled: const {1},
            ),
          ),
        ),
        (
          'Na voz de display',
          StoryValue(
            0,
            (value, set) => CntUnderlineTabs<int>.labels(
              items: _periods,
              selected: value,
              onChanged: set,
              display: true,
            ),
          ),
        ),
        ('Celular', StoryPhone(tabs)),
      ];
    },
    covers: ['CntSlidingMark'],
  ),
  CatalogStory(
    'CntTabButton',
    StoryFamily.navigation,
    'Uma aba, com indicador e foco. Serve às abas e à barra inferior.\n'
        'Em telas, use CntUnderlineTabs, que já alinha e rola.',
    (context) => [
      (
        'Selecionada e normal',
        storyRow([
          for (final selected in [true, false])
            CntTabButton(
              selected: selected,
              onTap: storyNoop,
              child: Padding(
                padding: const EdgeInsets.all(CntSpace.x3),
                child: Text('Resumo', style: context.cntText.body),
              ),
            ),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntSegmentedTabs',
    StoryFamily.navigation,
    'Escolha curta dentro da aba atual: período, escala ou visão.\n'
        'De duas a quatro opções de uma ou duas palavras.',
    (_) {
      Widget tabs(bool expand) => StoryValue(
        1,
        (value, set) => CntSegmentedTabs<int>(
          items: _periods,
          selected: value,
          onChanged: set,
          expand: expand,
        ),
      );
      return [
        ('Do tamanho do texto', storyNatural(tabs(false))),
        ('Largura toda', tabs(true)),
        (
          'Dentro de um card, com uma opção desabilitada',
          CntCardSurface(
            child: storyNatural(
              StoryValue(
                1,
                (value, set) => CntSegmentedTabs<int>(
                  items: _periods,
                  selected: value,
                  onChanged: set,
                  disabled: const {2},
                ),
              ),
            ),
          ),
        ),
        ('Celular', StoryPhone(tabs(true))),
      ];
    },
  ),
  CatalogStory(
    'CntPager',
    StoryFamily.navigation,
    'Páginas numeradas a partir de 768 px. No celular a lista carrega em lotes.\n'
        'Diz sempre quais itens estão na tela e o total.',
    (_) => [
      for (final (label, page, pages, items) in [
        ('Primeira página', 1, 5, 47),
        ('No meio de muitas', 12, 40, 398),
        ('Última página', 5, 5, 47),
      ])
        (
          label,
          CntPager(
            page: page,
            totalPages: pages,
            totalItems: items,
            pageSize: 10,
            onPageSizeChanged: storyNoop,
            onPageChanged: storyNoop,
          ),
        ),
      (
        'Por cursor, sem total',
        storyNatural(
          const CntPager.cursor(
            page: 2,
            onPrevious: storyNoop,
            onNext: storyNoop,
          ),
        ),
      ),
      (
        'Compacto, para painel e celular',
        storyNatural(
          const CntPager.compact(
            page: 2,
            totalPages: 5,
            onPageChanged: storyNoop,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntStepHeading',
    StoryFamily.navigation,
    'Passos de um roteiro, na ordem em que se fazem.\n'
        'O conteúdo do passo fica dentro dele.',
    (context) => [
      (
        'Feito, atual e a fazer',
        Column(
          children: [
            const CntStepHeading(
              number: 1,
              title: 'Confira as operações',
              state: CntStepState.done,
              summary: '12 vendas em março de 2026',
            ),
            CntStepHeading(
              number: 2,
              title: 'Gere o DARF',
              state: CntStepState.current,
              child: Text(
                'Código 6015, com vencimento em 30/04/2026.',
                style: context.cntText.body,
              ),
            ),
            const CntStepHeading(
              number: 3,
              title: 'Marque como pago',
              state: CntStepState.pending,
              last: true,
            ),
          ],
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntBreadcrumbs',
    StoryFamily.navigation,
    'Mostra onde a pessoa está e volta a um nível anterior.\n'
        'O último item é a página atual e não é um link.',
    (_) => [
      (
        'Três níveis',
        CntBreadcrumbs(
          path: ['Carteira', 'Meus ativos', 'WEGE3'],
          onNavigate: storyNoop,
        ),
      ),
      (
        'Celular',
        StoryPhone(
          CntBreadcrumbs(
            path: [
              'Carteira',
              'Meus ativos',
              'Fundos imobiliários',
              'Fundo Horizonte Logística',
            ],
            onNavigate: storyNoop,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntPathList',
    StoryFamily.navigation,
    'Até três caminhos de uma tela, tirados dos dados dela, do mais ao menos importante.\n'
        'Vêm de cnt_paths.dart. Sem dado ou sem como abrir, o caminho não aparece.',
    (_) {
      final paths = [
        ?goalDriftPath(const [(name: 'Ações BR', driftPp: 9)]),
        ?crossingsPath(2),
        ?topPositionPath(const [(ticker: 'ITSA4', weightPct: 34)]),
      ];
      return [
        ('Três caminhos', CntPathList(paths)),
        (
          'Um, com outro título',
          CntPathList([paths[1]], title: 'Próximos passos'),
        ),
        (
          'Celular, com texto longo',
          StoryPhone(
            CntPathList([
              ?topPayingClassPath(const [
                (name: 'Previdência / Outros', sharePct: 58),
              ], onOpen: storyNoop),
              ?incomeStepPath(20),
            ]),
          ),
        ),
      ];
    },
  ),
  CatalogStory(
    'CntPortfolioBackLinks',
    StoryFamily.navigation,
    'Caminho de volta das telas de planejamento para a carteira.\n'
        'Os atalhos funcionam no aplicativo, não no catálogo.',
    (_) => const [
      ('Largo', CntPortfolioBackLinks()),
      ('Celular', StoryPhone(CntPortfolioBackLinks())),
    ],
  ),
];

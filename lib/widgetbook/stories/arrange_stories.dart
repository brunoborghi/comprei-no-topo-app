import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_board.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_hidden.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

const _spans = {CntSpan.third, CntSpan.half, CntSpan.twoThirds, CntSpan.full};
const _specs = [
  BlockSpec(
    id: 'rentabilidade',
    title: 'Rentabilidade mensal',
    span: CntSpan.half,
    spans: _spans,
  ),
  BlockSpec(
    id: 'alocacao',
    title: 'Alocação por classe',
    span: CntSpan.half,
    spans: _spans,
  ),
  BlockSpec(id: 'posicoes', title: 'Posições', spans: _spans),
];

final _surface = CntArrangeSurface(
  id: 'exemplo',
  title: 'Visão geral',
  specs: _specs,
  defaults: (_, _) => [for (final spec in _specs) spec.id],
);

final _tabs = CntArrangeSurface(
  id: 'exemplo.abas',
  title: 'Visão geral',
  specs: const [
    BlockSpec(id: 'resumo', title: 'Resumo', hideable: false),
    BlockSpec(id: 'proventos', title: 'Proventos', hideable: false),
    BlockSpec(id: 'historico', title: 'Histórico', hideable: false),
  ],
  defaults: (_, _) => const ['resumo', 'proventos', 'historico'],
);

final _kpis = CntArrangeSurface(
  id: 'exemplo.kpis',
  title: 'Visão geral',
  specs: const [
    BlockSpec(id: 'investido', title: 'Valor investido', hideable: false),
    BlockSpec(id: 'resultado', title: 'Resultado', hideable: false),
    BlockSpec(id: 'proventos', title: 'Proventos', hideable: false),
  ],
  defaults: (_, _) => const ['investido', 'resultado', 'proventos'],
);

Map<String, Widget> get _blocks => {
  for (final (i, spec) in _specs.indexed)
    spec.id: CntSectionCard(
      title: spec.title,
      child: Column(
        spacing: CntSpace.x4,
        children: [
          for (var line = 0; line < 4 + i * 4; line++)
            const Text('Conteúdo do bloco'),
        ],
      ),
    ),
};

Widget _board({
  Set<String> hidden = const {},
  String? lifted,
  String? resizing,
}) => SingleChildScrollView(
  child: CntArrangeBoard(
    specs: _specs,
    layout: ScreenLayout(
      order: [for (final spec in _specs) spec.id],
      hidden: hidden,
    ),
    blocks: _blocks,
    arranging: true,
    lifted: lifted,
    resizing: resizing,
    onChanged: (_) {},
  ),
);

Widget _phone(Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(size: const Size(390, 800)),
    child: child,
  ),
);

/// O conteúdo de uma tela com o modo aberto.
class _Arranging extends StatelessWidget {
  const _Arranging(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ArrangeCubit()..start(CntLayoutForm.large),
    child: child,
  );
}

Widget _bar({bool changed = false}) => SingleChildScrollView(
  child: CntArrangeBar(
    screen: 'Visão geral',
    form: CntLayoutForm.large,
    lens: CntLens.business,
    onUndo: changed ? () {} : null,
    onRestore: changed ? () {} : null,
    onCancel: () {},
    onConclude: () {},
  ),
);

final arrangeStories = <CatalogStory>[
  CatalogStory(
    'CntArrangeBoard',
    StoryFamily.surface,
    'Blocos da tela no modo Organizar: mover, ocultar e mudar a largura.\n'
        'Nas telas, use `arrange` e `blocks` de CntPageScaffold.',
    (_) => [
      (
        'Modo aberto, sem ocultos',
        StoryStage(size: const Size(1200, 700), child: _board()),
      ),
      (
        'Bloco erguido, com o marcador',
        StoryStage(
          size: const Size(1200, 700),
          child: _board(lifted: 'alocacao'),
        ),
      ),
      (
        'Mudando a largura, com as guias',
        StoryStage(
          size: const Size(1200, 700),
          child: _board(resizing: 'posicoes'),
        ),
      ),
      (
        'Com um bloco oculto',
        StoryStage(
          size: const Size(1200, 700),
          child: _board(hidden: const {'alocacao'}),
        ),
      ),
      (
        'Celular',
        StoryStage(
          size: const Size(390, 760),
          child: _board(hidden: const {'alocacao'}),
        ),
      ),
    ],
    covers: ['CntArrangeHandle', 'CntArrangeHidden'],
  ),
  CatalogStory(
    'CntArrangeBar',
    StoryFamily.navigation,
    'Barra presa acima do conteúdo enquanto o modo Organizar dura.\n'
        'No celular, Cancelar e Concluir ocupam o lugar da barra inferior.',
    (_) => [
      (
        'Computador, sem mudança',
        StoryStage(size: const Size(1200, 80), child: _bar()),
      ),
      (
        'Computador, com mudança',
        StoryStage(size: const Size(1200, 80), child: _bar(changed: true)),
      ),
      (
        'Tablet',
        StoryStage(size: const Size(768, 80), child: _bar(changed: true)),
      ),
      (
        'Celular',
        StoryStage(
          size: const Size(390, 170),
          child: _phone(
            SingleChildScrollView(
              child: Column(
                spacing: CntSpace.x4,
                children: [
                  CntArrangeBar(
                    screen: 'Visão geral',
                    form: CntLayoutForm.phone,
                    lens: CntLens.business,
                    onUndo: () {},
                    onRestore: () {},
                    onCancel: () {},
                    onConclude: () {},
                  ),
                  CntArrangeActions(onCancel: () {}, onConclude: () {}),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
    covers: ['CntArrangeActions'],
  ),
  CatalogStory(
    'CntArrangeHiddenLine',
    StoryFamily.surface,
    'Última linha de uma tela com blocos ocultos.\n'
        'Diz quantos são e abre o modo Organizar.',
    (_) => [
      ('Um bloco', CntArrangeHiddenLine(count: 1, onArrange: () {})),
      ('Três blocos', CntArrangeHiddenLine(count: 3, onArrange: () {})),
    ],
  ),
  CatalogStory(
    'CntArrangeBlocks',
    StoryFamily.surface,
    'Blocos de uma tela no arranjo da pessoa.\n'
        'Um bloco oculto aberto por um caminho aparece só naquela visita.',
    (_) => [
      (
        'Oculto, aberto por um caminho, e outro oculto',
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => ArrangeCubit()..reveal('alocacao')),
            BlocProvider(
              create: (_) => LayoutCubit(
                CatalogLayouts(
                  LayoutDocument(
                    forms: {
                      for (final form in CntLayoutForm.values)
                        form: {
                          _surface.id: ScreenLayout(
                            order: [for (final spec in _specs) spec.id],
                            hidden: const {'alocacao', 'posicoes'},
                          ),
                        },
                    },
                  ),
                ),
              ),
            ),
          ],
          child: CntArrangeBlocks(surface: _surface, blocks: _blocks),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntArrangedStrip',
    StoryFamily.data,
    'Faixa de indicadores na ordem da pessoa.\n'
        'No modo Organizar, cada indicador ganha alça e menu.',
    (_) {
      final strip = CntArrangedStrip(
        surface: _kpis,
        items: const {
          'investido': CntMetric(
            label: 'Valor investido',
            value: Text('R\$ 80.000'),
          ),
          'resultado': CntMetric(label: 'Resultado', value: Text('12,4%')),
          'proventos': CntMetric(label: 'Proventos', value: Text('R\$ 612')),
        },
      );
      return [('Em uso', strip), ('No modo Organizar', _Arranging(strip))];
    },
  ),
  CatalogStory(
    'CntArrangeCells',
    StoryFamily.navigation,
    'Abas e indicadores no modo Organizar: mudam de ordem, sem ocultar.\n'
        'Nas abas, use `order` de CntUnderlineTabs e CntSegmentedTabs.',
    (_) => [
      (
        'Abas no modo Organizar',
        _Arranging(
          CntUnderlineTabs<String>(
            items: const [
              (id: 'resumo', label: 'Resumo', count: null),
              (id: 'proventos', label: 'Proventos', count: null),
              (id: 'historico', label: 'Histórico', count: null),
            ],
            selected: 'resumo',
            onChanged: (_) {},
            order: (surface: _tabs, idOf: (id) => id),
          ),
        ),
      ),
    ],
  ),
];

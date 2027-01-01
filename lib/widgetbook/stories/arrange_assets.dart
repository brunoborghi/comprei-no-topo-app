import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/bench_positions.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/assets_surfaces.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/bench_column_cells.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/ativos.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Meus ativos, Tabela e Raio-X no modo Organizar.
final assetsArrangeStories = <CatalogStory>[
  CatalogStory(
    'CntArrangingAssets',
    StoryFamily.surface,
    'Meus ativos no modo Organizar.\n'
        'O saldo é fixo, com os blocos dele ao lado, e a lista fica por último.',
    (_) => const [
      ('Computador', CntArrangingAssets(Size(1200, 1300))),
      ('Celular', CntArrangingAssets(Size(390, 1500))),
    ],
  ),
  CatalogStory(
    'CntArrangingBench',
    StoryFamily.surface,
    'Tabela no modo Organizar.\n'
        'As colunas mudam de ordem numa faixa acima dela.',
    (_) => const [('A partir de 1200 px', CntArrangingBench())],
  ),
  CatalogStory(
    'CntArrangingRaioX',
    StoryFamily.surface,
    'Raio-X no modo Organizar, no painel e no celular.\n'
        'O arranjo é por aba. Um bloco que o ativo não tem fica fora da tela.',
    (_) => const [
      ('Fundamentos', CntArrangingRaioX(Size(1440, 3500))),
      (
        'Fundamentos, em meia largura',
        CntArrangingRaioX(Size(1440, 2900), half: true),
      ),
      ('Técnica', CntArrangingRaioX(Size(1440, 3250), lens: CntLens.price)),
      (
        'Técnica, em meia largura',
        CntArrangingRaioX(Size(1920, 2550), lens: CntLens.price, half: true),
      ),
      (
        'Fundo imobiliário',
        CntArrangingRaioX(Size(1440, 2450), kind: RaioXPreviewKind.fund),
      ),
      (
        'Renda fixa, sem visão',
        CntArrangingRaioX(Size(1440, 1400), kind: RaioXPreviewKind.bond),
      ),
      ('Celular', CntArrangingRaioX(Size(390, 3150))),
    ],
  ),
  CatalogStory(
    'CntArrangingColumns',
    StoryFamily.navigation,
    'Colunas da Tabela com alça, na faixa do modo e no seletor.\n'
        'A coluna Ativo é fixa e fica fora.',
    (_) => const [
      ('Na faixa do modo', CntArrangingColumns()),
      ('No seletor de colunas', CntArrangingColumns(list: true)),
    ],
  ),
];

/// Meus ativos no modo Organizar.
class CntArrangingAssets extends StatelessWidget {
  const CntArrangingAssets(this.size, {super.key});
  final Size size;

  @override
  Widget build(BuildContext context) =>
      _Stage(size, ativosScreens.first.states.first.builder);
}

/// A Tabela no modo Organizar.
class CntArrangingBench extends StatelessWidget {
  const CntArrangingBench({super.key});

  @override
  Widget build(BuildContext context) =>
      _Stage(const Size(1200, 1100), ativosScreens.last.states.first.builder);
}

/// O Raio-X no modo Organizar. Com [half], cada bloco que pode fica em meia
/// largura.
class CntArrangingRaioX extends StatelessWidget {
  const CntArrangingRaioX(
    this.size, {
    super.key,
    this.kind = RaioXPreviewKind.stock,
    this.lens = CntLens.business,
    this.half = false,
  });
  final Size size;
  final RaioXPreviewKind kind;
  final CntLens lens;
  final bool half;

  @override
  Widget build(BuildContext context) => _Stage(
    size,
    (_) => RaioXPreview(kind: kind, lens: lens),
    document: half ? _halves(lens) : const LayoutDocument(),
  );

  static LayoutDocument _halves(CntLens lens) {
    final surface = RaioXSurfaces.of(
      lens == CntLens.price ? RaioXTabId.price : RaioXTabId.business,
      lens: true,
    );
    return LayoutDocument(
      forms: {
        CntLayoutForm.large: {
          surface.keyFor(lens): ScreenLayout(
            order: surface.resolve(lens, CntLayoutForm.large, null).order,
            spans: {
              for (final spec in surface.specs)
                if (spec.spans.contains(CntSpan.half)) spec.id: CntSpan.half,
            },
          ),
        },
      },
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage(this.size, this.page, {this.document = const LayoutDocument()});
  final Size size;
  final WidgetBuilder page;
  final LayoutDocument document;

  @override
  Widget build(BuildContext context) => StoryStage(
    size: size,
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(size: size),
      child: _Arranging(document, child: Builder(builder: page)),
    ),
  );
}

/// A tela de verdade, com o modo aberto assim que ela aparece.
class _Arranging extends StatefulWidget {
  const _Arranging(this.document, {required this.child});
  final LayoutDocument document;
  final Widget child;

  @override
  State<_Arranging> createState() => _ArrangingState();
}

class _ArrangingState extends State<_Arranging> {
  final _hub = ArrangeHub();
  late final _layouts = LayoutCubit(CatalogLayouts(widget.document));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) (_hub.state.panel ?? _hub.state.host)?.start();
      }),
    );
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    _hub.close();
    _layouts.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<ArrangeHub>.value(value: _hub),
      BlocProvider<LayoutCubit>.value(value: _layouts),
    ],
    child: widget.child,
  );
}

/// As colunas da Tabela, na faixa do modo ou na lista do seletor.
class CntArrangingColumns extends StatefulWidget {
  const CntArrangingColumns({super.key, this.list = false});
  final bool list;

  @override
  State<CntArrangingColumns> createState() => _ColumnsState();
}

class _ColumnsState extends State<CntArrangingColumns> {
  ScreenLayout _layout = BenchLayout.standard(CntLens.business);

  @override
  Widget build(BuildContext context) {
    final columns = BenchLayout.columns(_layout, BenchColumn.values.toSet());
    void change(ScreenLayout next) => setState(() => _layout = next);
    return widget.list
        ? Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: CntSize.benchPanel,
              child: BenchColumnList(
                layout: _layout,
                columns: columns,
                onChanged: change,
              ),
            ),
          )
        : BenchColumnCells(
            lens: CntLens.business,
            layout: _layout,
            columns: columns,
            onChanged: change,
            builder: (cells) => Wrap(
              spacing: CntSpace.x2,
              runSpacing: CntSpace.x2,
              children: cells,
            ),
          );
  }
}

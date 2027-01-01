import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'cume_widths.dart';

/// Uma tela do catálogo aberta com a organização de uma conta.
class ArrangedPage {
  ArrangedPage(this.tester, {Map<String, ScreenLayout> mine = const {}})
    : layouts = LayoutCubit(
        CatalogLayouts(
          LayoutDocument(
            forms: {
              if (mine.isNotEmpty)
                for (final form in CntLayoutForm.values) form: mine,
            },
          ),
        ),
      ) {
    addTearDown(layouts.close);
    addTearDown(hub.close);
  }

  final WidgetTester tester;
  final LayoutCubit layouts;
  final hub = ArrangeHub();

  /// [page] com os provedores da organização em volta.
  Widget scope(Widget page) => MultiBlocProvider(
    providers: [
      BlocProvider<LayoutCubit>.value(value: layouts),
      BlocProvider<ArrangeHub>.value(value: hub),
    ],
    child: page,
  );

  Future<void> show(
    Widget page, {
    double width = 1440,
    double height = 4000,
    double scale = 1,
    bool dark = true,
    bool masked = false,
  }) async {
    await showCume(tester, scope(page), (
      width: width,
      scale: scale,
      dark: dark,
      masked: masked,
    ), height: height);
    await settle();
  }

  /// O catálogo tem indicadores de carga sem fim: aqui o tempo é contado.
  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  Future<void> start() async {
    hub.state.host!.start();
    await settle();
  }

  Future<void> tap(Finder what) async {
    await tester.ensureVisible(what);
    await settle();
    await tester.tap(what);
    await settle();
  }

  Future<void> menu(String title, String action) async {
    await tap(find.byTooltip('Opções de $title'));
    await tap(find.text(action));
  }

  Future<void> conclude() => tap(find.text('Concluir'));

  ScreenLayout? saved(
    CntArrangeSurface surface, [
    CntLayoutForm form = CntLayoutForm.large,
  ]) => layouts.state.read(surface.id, form);

  /// O começo de cada um destes blocos, sem os que a tela não tem agora.
  List<double> tops(List<String> blocks) => [
    for (final id in blocks)
      if (find.byKey(ValueKey(id)).evaluate().isNotEmpty) top(id),
  ];

  double top(String block) => tester.getTopLeft(find.byKey(ValueKey(block))).dy;
}

/// Todos os blocos de [surface] na ordem dada, ou na do padrão.
ScreenLayout arrangement(
  CntArrangeSurface surface, {
  List<String>? order,
  Set<String> hidden = const {},
  Map<String, CntSpan> spans = const {},
}) => ScreenLayout(
  order: order ?? [for (final spec in surface.specs) spec.id],
  hidden: hidden,
  spans: spans,
);

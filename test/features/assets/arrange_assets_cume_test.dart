import 'package:comprei_no_topo_app/core/navigation/cnt_journey_signals.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/assets_surfaces.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/ativos.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_tese.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';

final _surfaces = [
  assetsSurface(bench: false),
  for (final lens in [true, false])
    for (final tab in [
      if (lens) ...[RaioXTabId.price, RaioXTabId.business],
      RaioXTabId.income,
      RaioXTabId.moves,
    ])
      RaioXSurfaces.of(tab, lens: lens),
];

/// O mesmo arranjo em toda superfície da área, nas duas formas e nas duas
/// visões.
LayoutDocument _document({required bool hidden}) => LayoutDocument(
  forms: {
    for (final form in CntLayoutForm.values)
      form: {
        for (final surface in _surfaces)
          for (final lens in CntLens.values)
            surface.keyFor(lens): _changed(surface, lens, form, hidden: hidden),
      },
  },
);

/// Ao contrário e com cada bloco na menor largura permitida, ou todos ocultos.
ScreenLayout _changed(
  CntArrangeSurface surface,
  CntLens lens,
  CntLayoutForm form, {
  required bool hidden,
}) {
  final standard = surface.resolve(lens, form, null);
  final specs = surface.specsFor(lens, form);
  return ScreenLayout(
    order: standard.order.reversed.toList(),
    hidden: {
      if (hidden)
        for (final spec in specs)
          if (spec.hideable) spec.id,
    },
    spans: {
      if (form == CntLayoutForm.large)
        for (final spec in specs)
          if (spec.spans.contains(CntSpan.half)) spec.id: CntSpan.half,
    },
  );
}

Widget _arranged(Widget screen, {required bool hidden}) => MultiBlocProvider(
  providers: [
    BlocProvider(
      create: (_) => LayoutCubit(CatalogLayouts(_document(hidden: hidden))),
    ),
    BlocProvider(create: (_) => ArrangeHub()),
  ],
  child: CntPathOpener(
    onOpen: (_) {},
    child: CntJourneySignals(crossings: 2, child: screen),
  ),
);

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  // A lista é um sliver com o desenho de card, que a régua de testCume não vê.
  for (final at in cumeCases) {
    testWidgets('Meus ativos, tudo oculto · $at', (tester) async {
      await showCume(
        tester,
        _arranged(
          Builder(builder: ativosScreens.first.states.first.builder),
          hidden: true,
        ),
        at,
      );
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      expect(find.text('Caminhos'), findsNothing);
      expect(find.text('Alocação por classe'), findsNothing);
      expect(find.textContaining('oculto'), findsNWidgets(2));
    });
    testWidgets('Meus ativos, ao contrário · $at', (tester) async {
      await showCume(
        tester,
        _arranged(
          Builder(builder: ativosScreens.first.states.first.builder),
          hidden: false,
        ),
        at,
      );
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  }

  for (final (name, screen) in [
    for (final lens in CntLens.values)
      ('Raio-X, ${lens.label}', RaioXPreview(lens: lens)),
    ('Raio-X com tese', const RaioXPreview(insights: raioXInsights)),
    ('Raio-X de fundo', const RaioXPreview(kind: RaioXPreviewKind.fund)),
    ('Raio-X de renda fixa', const RaioXPreview(kind: RaioXPreviewKind.bond)),
  ]) {
    testCume(
      '$name, ao contrário e em meia largura',
      build: (_) => _arranged(screen, hidden: false),
    );
  }
  for (final lens in CntLens.values) {
    testCume(
      'Raio-X, ${lens.label}, tudo oculto',
      build: (_) => _arranged(RaioXPreview(lens: lens), hidden: true),
    );
  }
}

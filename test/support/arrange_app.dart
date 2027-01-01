import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'cnt_app.dart';

/// O arranjo gravado de uma tela em teste, e a tela à vista.
typedef ArrangeApp = ({LayoutCubit layouts, ArrangeHub hub});

/// Os provedores que a organização de uma tela lê, com [mine] já gravado nas
/// duas formas.
Widget arrangeScope({
  required Widget child,
  Map<String, ScreenLayout> mine = const {},
  LayoutCubit? layouts,
  ArrangeHub? hub,
}) => MultiBlocProvider(
  providers: [
    layouts == null
        ? BlocProvider(create: (_) => LayoutCubit(storedLayouts(mine)))
        : BlocProvider.value(value: layouts),
    hub == null
        ? BlocProvider(create: (_) => ArrangeHub())
        : BlocProvider.value(value: hub),
  ],
  child: child,
);

CatalogLayouts storedLayouts(Map<String, ScreenLayout> mine) => CatalogLayouts(
  LayoutDocument(
    forms: {
      if (mine.isNotEmpty)
        for (final form in CntLayoutForm.values) form: mine,
    },
  ),
);

Future<ArrangeApp> showArranged(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(1440, 1400),
  Map<String, ScreenLayout> mine = const {},
  bool masked = false,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final privacy = await testPrivacy();
  await privacy.setMasked(masked);
  final layouts = LayoutCubit(storedLayouts(mine)), hub = ArrangeHub();
  for (final close in [privacy.close, layouts.close, hub.close]) {
    addTearDown(close);
  }
  await tester.pumpWidget(
    BlocProvider.value(
      value: privacy,
      child: arrangeScope(
        layouts: layouts,
        hub: hub,
        child: MaterialApp(
          theme: CntTheme.dark(),
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: app!,
          ),
          home: Scaffold(body: page),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (layouts: layouts, hub: hub);
}

Future<void> startArranging(WidgetTester tester, ArrangeApp app) async {
  app.hub.state.host!.start();
  await tester.pumpAndSettle();
}

Future<void> tapShown(WidgetTester tester, Finder what) async {
  await tester.ensureVisible(what);
  await tester.pumpAndSettle();
  await tester.tap(what);
  await tester.pumpAndSettle();
}

/// Uma ação no menu do bloco, da aba ou do indicador [title].
Future<void> chooseOption(
  WidgetTester tester,
  String title,
  String action,
) async {
  await tapShown(tester, find.byTooltip('Opções de $title'));
  await tapShown(tester, find.text(action).last);
}

/// Tab até a alça de [title].
Future<void> focusHandle(WidgetTester tester, String title) async {
  final handle = find.bySemanticsLabel('Mover $title');
  for (var i = 0; i < 80; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null) continue;
    if (find
        .descendant(of: handle, matching: find.byWidget(focused.widget))
        .evaluate()
        .isNotEmpty) {
      return;
    }
  }
  fail('O Tab não chega à alça de $title');
}

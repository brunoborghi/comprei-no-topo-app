import 'package:comprei_no_topo_app/core/data/device_layout_store.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/layout_store.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/cume_widths.dart';

class _Remote extends Mock implements LayoutRemote {}

CumeCase cumeAt(
  double width, {
  double scale = 1,
  bool dark = true,
  bool masked = false,
}) => (width: width, scale: scale, dark: dark, masked: masked);

/// Uma tela com a organização da pessoa, sem a moldura do app.
class ArrangedPage {
  ArrangedPage(this.layouts, this.hub);
  final LayoutCubit layouts;
  final ArrangeHub hub;

  static Future<ArrangedPage> create({
    Map<String, ScreenLayout> phone = const {},
    Map<String, ScreenLayout> large = const {},
  }) async {
    registerFallbackValue(CntLayoutForm.large);
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final remote = _Remote();
    when(() => remote.write(any(), any(), any())).thenAnswer((_) async {});
    final layouts = LayoutCubit(DeviceLayoutStore(prefs, remote));
    await layouts.adopt(
      'uid',
      LayoutDocument(
        forms: {
          if (phone.isNotEmpty) CntLayoutForm.phone: phone,
          if (large.isNotEmpty) CntLayoutForm.large: large,
        },
      ),
    );
    final hub = ArrangeHub();
    addTearDown(layouts.close);
    addTearDown(hub.close);
    return ArrangedPage(layouts, hub);
  }

  Widget around(Widget page) => MultiBlocProvider(
    providers: [
      BlocProvider<LayoutCubit>.value(value: layouts),
      BlocProvider<ArrangeHub>.value(value: hub),
    ],
    child: page,
  );

  Future<void> show(
    WidgetTester tester,
    Widget page,
    CumeCase at, {
    double height = 1000,
  }) async {
    await showCume(tester, around(page), at, height: height);
    await settle(tester);
  }

  Future<void> start(WidgetTester tester) async {
    hub.state.host!.start();
    await settle(tester);
  }

  ScreenLayout? read(String key, CntLayoutForm form) =>
      layouts.state.read(key, form);
}

/// As telas têm contagens que não param: `pumpAndSettle` não terminaria.
Future<void> settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(seconds: 1));
}

Future<void> tapOn(WidgetTester tester, Finder what) async {
  await tester.ensureVisible(what);
  await settle(tester);
  await tester.tap(what);
  await settle(tester);
}

Future<void> chooseIn(WidgetTester tester, String title, String action) async {
  await tapOn(tester, find.byTooltip('Opções de $title'));
  await tapOn(tester, find.text(action));
}

ScreenLayout arrangedAs(
  CntArrangeSurface surface,
  CntLayoutForm form, {
  List<String>? order,
  Set<String> hidden = const {},
  Map<String, CntSpan> spans = const {},
}) => ScreenLayout(
  order: order ?? surface.defaults(null, form),
  hidden: hidden,
  spans: spans,
  side: const {},
);

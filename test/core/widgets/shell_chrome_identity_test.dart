import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Color? _boxColor(Widget widget) {
  if (widget is Container) {
    final decoration = widget.decoration;
    if (decoration is BoxDecoration) return decoration.color;
    return widget.color;
  }
  if (widget is DecoratedBox) {
    final decoration = widget.decoration;
    if (decoration is BoxDecoration) return decoration.color;
  }
  return null;
}

void main() {
  late SharedPreferences prefs;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Future<void> pumpShell(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(prefs)),
          BlocProvider(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MediaQuery(
          data: MediaQueryData(size: size),
          child: MaterialApp(
            theme: CntTheme.light(),
            themeMode: ThemeMode.light,
            home: AppShell(
              currentIndex: 0,
              onSelectDestination: (_) {},
              body: const ColoredBox(
                color: Color(0xFFF4F1EA),
                child: Center(child: Text('Papel')),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('light desktop chrome is graphite and content stays paper', (
    tester,
  ) async {
    await pumpShell(tester, const Size(1200, 900));

    final sidebar = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer).first,
    );
    final sidebarDecoration = sidebar.decoration! as BoxDecoration;
    expect(sidebarDecoration.color, const Color(0xFF16141A));

    final headerColors = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(CntTopHeader),
            matching: find.byType(Container),
          ),
        )
        .map(_boxColor)
        .whereType<Color>();
    expect(headerColors, contains(const Color(0xFF16141A)));

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, const Color(0xFFF4F1EA));
  });

  testWidgets('light desktop header and brand row have no hairline', (
    tester,
  ) async {
    await pumpShell(tester, const Size(1200, 900));

    final header = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(CntTopHeader),
            matching: find.byType(Container),
          )
          .first,
    );
    final headerDecoration = header.decoration! as BoxDecoration;
    expect(headerDecoration.border, isNull);

    final brandRow = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(CntDesktopSidebar),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Container &&
                  widget.constraints?.maxHeight == 64,
            ),
          )
          .first,
    );
    final brandDecoration = brandRow.decoration;
    expect(
      brandDecoration is BoxDecoration ? brandDecoration.border : null,
      isNull,
    );
  });

  testWidgets('light mobile chrome is graphite and content stays paper', (
    tester,
  ) async {
    await pumpShell(tester, const Size(390, 844));

    final headerColors = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(CntTopHeader),
            matching: find.byType(Container),
          ),
        )
        .map(_boxColor)
        .whereType<Color>();
    expect(headerColors, contains(const Color(0xFF16141A)));

    final bottomColors = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(CntMobileBottomBar),
            matching: find.byType(Container),
          ),
        )
        .map(_boxColor)
        .whereType<Color>();
    expect(bottomColors, contains(const Color(0xFF16141A)));

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, const Color(0xFFF4F1EA));
  });
}

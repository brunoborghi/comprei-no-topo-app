import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Future<void> pumpShell(
    WidgetTester tester,
    Size size, {
    bool dark = false,
    VoidCallback? toggle,
    ValueChanged<int>? select,
    int alerts = 0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => ThemeCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider(
            create: (_) => PrivacyCubit(SharedDevicePreferences(prefs)),
          ),
        ],
        child: MaterialApp(
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          home: AppShell(
            currentIndex: 0,
            onSelectDestination: select ?? (_) {},
            onToggleTheme: toggle,
            triggeredAlertsCount: alerts,
            onOpenComposer: () {},
            liveQuotesCount: 13,
            body: const Center(child: Text('Carteira do usuário')),
          ),
        ),
      ),
    );
  }

  for (final dark in [false, true]) {
    for (final width in [390.0, 834.0, 1440.0]) {
      testWidgets('Cabeçalho integrado e menu em gradiente $width dark=$dark', (
        tester,
      ) async {
        final mobile = width < 768;
        final c = dark ? CntColors.dark : CntColors.light;
        await pumpShell(tester, Size(width, 900), dark: dark);
        final header = find.byType(CntTopHeader);
        final surface =
            tester
                    .widget<Container>(
                      find
                          .descendant(
                            of: header,
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration;
        final title = tester.widget<Text>(
          find.descendant(of: header, matching: find.text('Visão geral')),
        );
        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(scaffold.backgroundColor, dark ? c.canvas : Colors.white);
        expect(surface.color, scaffold.backgroundColor);
        expect(surface.border, isNull);
        expect(title.style!.color, c.textPrimary);
        expect(tester.getSize(header).height, mobile ? 56 : 64);

        final menu = mobile
            ? tester
                  .widget<Container>(
                    find
                        .descendant(
                          of: find.byType(CntMobileBottomBar),
                          matching: find.byType(Container),
                        )
                        .first,
                  )
                  .decoration
            : tester
                  .widget<AnimatedContainer>(
                    find
                        .descendant(
                          of: find.byType(CntDesktopSidebar),
                          matching: find.byType(AnimatedContainer),
                        )
                        .first,
                  )
                  .decoration;
        final gradient = (menu! as BoxDecoration).gradient! as LinearGradient;
        expect(gradient.colors, contains(c.chrome));
        expect(gradient.colors.toSet().length, greaterThan(1));
        for (final tone in gradient.colors) {
          final contrast =
              (c.chromeMuted.computeLuminance() + .05) /
              (tone.computeLuminance() + .05);
          expect(contrast, greaterThanOrEqualTo(4.5));
        }
        if (!mobile) {
          final brand = tester.widget<Container>(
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
          expect((brand.decoration as BoxDecoration?)?.border, isNull);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Atalho de tema e privacidade no desktop dark=$dark', (
      tester,
    ) async {
      var toggled = false;
      await pumpShell(
        tester,
        const Size(1440, 900),
        dark: dark,
        toggle: () => toggled = true,
      );
      expect(find.text('Cotações (13)'), findsOneWidget);
      await tester.tap(
        find.bySemanticsLabel(dark ? 'Tema claro' : 'Tema escuro'),
      );
      await tester.pumpAndSettle();
      expect(toggled, isTrue);

      await tester.tap(find.bySemanticsLabel('Ocultar valores pessoais'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Mostrar valores'), findsOneWidget);
      expect(find.text('Conta protegida'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Recolher menu lateral'));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(CntDesktopSidebar)).width, 76);
      expect(find.bySemanticsLabel('Expandir menu lateral'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Mais exibe o total de alertas em Explorar e abre a seção', (
    tester,
  ) async {
    int? selected;
    await pumpShell(
      tester,
      const Size(390, 844),
      alerts: 3,
      select: (index) => selected = index,
    );
    await tester.tap(find.text('Mais'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    final explore = find.text('Explorar ativos');
    await tester.ensureVisible(explore);
    await tester.tap(explore);
    await tester.pumpAndSettle();
    expect(selected, AppDestination.explorar.index);
    expect(find.text('Mais seções'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

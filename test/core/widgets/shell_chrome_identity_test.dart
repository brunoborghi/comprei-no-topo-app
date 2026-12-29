import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_sliding_mark.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cnt_app.dart';

void main() {
  late SharedPreferences prefs;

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
    int index = 0,
    bool collapsed = false,
    ValueChanged<bool>? remember,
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
            currentIndex: index,
            sidebarCollapsed: collapsed,
            onSidebarCollapsedChanged: remember,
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
      testWidgets('o cabeçalho não repete o nome que a página traz em cartaz', (
        tester,
      ) async {
        for (final size in const [
          Size(390, 800),
          Size(800, 800),
          Size(1440, 900),
        ]) {
          Finder inHeader(String text) => find.descendant(
            of: find.byType(CntTopHeader),
            matching: find.text(text),
          );
          await pumpShell(tester, size, index: AppDestination.travessia.index);
          expect(inHeader('Travessia'), findsNothing);
          expect(inHeader(AppDestination.travessia.subtitle), findsNothing);
          expect(tester.takeException(), isNull);
          await pumpShell(tester, size, index: AppDestination.fire.index);
          expect(
            find.descendant(
              of: find.byType(CntTopHeader),
              matching: find.textContaining(
                AppDestination.fire.titleFor(compact: size.width < 768),
              ),
            ),
            findsWidgets,
          );
        }
      });

      testWidgets('Cabeçalho integrado e menu liso $width dark=$dark', (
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
        expect(scaffold.backgroundColor, c.canvas);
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
        final decoration = menu! as BoxDecoration;
        expect(decoration.gradient, isNull);
        expect(decoration.color, c.chrome);
        final tones = [
          c.chromeMuted.computeLuminance() + .05,
          c.chrome.computeLuminance() + .05,
        ]..sort();
        expect(tones.last / tones.first, greaterThanOrEqualTo(4.5));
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
      await tester.tap(findNamed(dark ? 'Tema claro' : 'Tema escuro'));
      await tester.pumpAndSettle();
      expect(toggled, isTrue);

      await tester.tap(findNamed('Ocultar valores pessoais'));
      await tester.pumpAndSettle();
      expect(findNamed('Mostrar valores'), findsOneWidget);
      expect(find.text('Conta protegida'), findsOneWidget);
      await tester.tap(findNamed('Recolher menu lateral'));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(CntDesktopSidebar)).width, 76);
      expect(findNamed('Expandir menu lateral'), findsOneWidget);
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

  testWidgets('A barra lateral abre recolhida e avisa cada troca', (
    tester,
  ) async {
    final seen = <bool>[];
    await pumpShell(
      tester,
      const Size(1440, 900),
      collapsed: true,
      remember: seen.add,
    );
    final sidebar = find.byType(CntDesktopSidebar);
    expect(tester.getSize(sidebar).width, 76);
    await tester.tap(find.byTooltip('Expandir menu lateral'));
    await tester.pumpAndSettle();
    expect(tester.getSize(sidebar).width, 252);
    await tester.tap(find.byTooltip('Recolher menu lateral'));
    await tester.pumpAndSettle();
    expect(seen, [false, true]);
  });

  for (final (size, vertical) in [
    (const Size(1440, 900), true),
    (const Size(390, 844), false),
  ]) {
    testWidgets('A marca do item ativo desliza em ${size.width}', (
      tester,
    ) async {
      double at() {
        double? found;
        expect(
          find
              .descendant(
                of: find.byType(CntSlidingMark),
                matching: find.byType(CustomPaint),
              )
              .first,
          paints..something((method, arguments) {
            if (method != #drawRRect) return false;
            final mark = arguments.first as RRect;
            final long = vertical ? mark.height : mark.width;
            if (mark.shortestSide != 2 || long != (vertical ? 20 : 16)) {
              return false;
            }
            found = vertical ? mark.top : mark.left;
            return true;
          }),
        );
        return found!;
      }

      await pumpShell(tester, size);
      final start = at();
      await pumpShell(tester, size, index: AppDestination.ativos.index);
      expect(at(), closeTo(start, .1));
      await tester.pump(const Duration(milliseconds: 110));
      final half = at();
      await tester.pumpAndSettle();
      expect(half, allOf(greaterThan(start), lessThan(at())));
    });
  }

  testWidgets('Item da barra lateral: 40 de desenho, 44 de alvo e alerta', (
    tester,
  ) async {
    await pumpShell(tester, const Size(1440, 900), alerts: 3);
    final item = find.bySemanticsLabel('Explorar ativos, 3 alertas de preço');
    expect(tester.getSize(item).height, 44);
    expect(
      tester
          .getSize(
            find.descendant(of: item, matching: find.byType(Container)).first,
          )
          .height,
      40,
    );
    expect(tester.takeException(), isNull);
  });
}

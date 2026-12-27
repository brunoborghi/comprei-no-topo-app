import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/privacy_mask_text.dart';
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

  Widget wrapWithProviders(Widget child, {required Size size}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit(SharedDevicePreferences(prefs))),
        BlocProvider(
          create: (_) => PrivacyCubit(SharedDevicePreferences(prefs)),
        ),
      ],
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: MaterialApp(
          theme: CntTheme.light(),
          darkTheme: CntTheme.dark(),
          themeMode: ThemeMode.dark,
          home: child,
        ),
      ),
    );
  }

  group('PrivacyMaskText & CntTheme', () {
    testWidgets(
      'masks personal monetary values while keeping public market metrics visible',
      (tester) async {
        final privacyCubit = PrivacyCubit(SharedDevicePreferences(prefs));
        addTearDown(privacyCubit.close);

        await tester.pumpWidget(
          BlocProvider<PrivacyCubit>.value(
            value: privacyCubit,
            child: MaterialApp(
              theme: CntTheme.dark(),
              home: const Scaffold(
                body: Column(
                  children: [
                    PrivacyMaskText('R\$ 128.450,90'),
                    PrivacyMaskText('131.420 pts', isSensitive: false),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(find.text('R\$ 128.450,90'), findsOneWidget);
        expect(find.text('131.420 pts'), findsOneWidget);

        await privacyCubit.setMasked(true);
        await tester.pump();

        expect(find.text('R\$ •••'), findsOneWidget);
        expect(find.bySemanticsLabel('Valor protegido'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('128.450')), findsNothing);
        expect(find.bySemanticsLabel('131.420 pts'), findsOneWidget);
        expect(find.text('R\$ 128.450,90'), findsNothing);
        expect(find.text('131.420 pts'), findsOneWidget);
      },
    );
  });

  group('AppShell 1:1 parity with Shell.tsx', () {
    testWidgets(
      'barra mobile em 390px mostra Início Ativos Proventos Mercado e Explorar em Mais',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrapWithProviders(
            AppShell(
              currentIndex: 0,
              onSelectDestination: (_) {},
              body: const Center(child: Text('Conteúdo Mobile')),
            ),
            size: const Size(390, 844),
          ),
        );

        expect(find.text('Início'), findsOneWidget);
        expect(find.text('Ativos'), findsOneWidget);
        expect(find.text('Proventos'), findsOneWidget);
        expect(find.text('Mercado'), findsOneWidget);
        expect(find.text('Mais'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(CntMobileBottomBar),
            matching: find.text('Explorar'),
          ),
          findsNothing,
        );

        await tester.tap(find.text('Mais'));
        await tester.pumpAndSettle();
        expect(find.text('Explorar ativos'), findsOneWidget);
      },
    );

    testWidgets(
      'Mobile 360x800 renders flat CntMobileBottomBar (no Material NavigationBar) + Mais sheet',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        var selectedIndex = 0;

        await tester.pumpWidget(
          wrapWithProviders(
            AppShell(
              currentIndex: selectedIndex,
              onSelectDestination: (idx) => selectedIndex = idx,
              body: const Center(child: Text('Conteúdo Mobile')),
            ),
            size: const Size(360, 800),
          ),
        );

        expect(find.byType(CntMobileBottomBar), findsOneWidget);
        expect(find.byType(CntTopHeader), findsOneWidget);
        expect(find.byType(CntBrandMark), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.text('Início'), findsOneWidget);
        expect(find.text('Ativos'), findsOneWidget);
        expect(find.text('Proventos'), findsOneWidget);
        expect(find.text('Mercado'), findsOneWidget);
        expect(find.text('Explorar'), findsNothing);
        expect(find.text('Mais'), findsOneWidget);

        await tester.tap(find.text('Mais'));
        await tester.pumpAndSettle();

        expect(find.text('Mais seções'), findsOneWidget);
        expect(find.text('Explorar ativos'), findsOneWidget);
        expect(find.text('Risco e metas'), findsOneWidget);
        expect(find.text('Panorama de mercado'), findsWidgets);
        expect(find.text('Simulador FIRE'), findsOneWidget);
        expect(find.text('Imposto de Renda'), findsOneWidget);
        expect(find.text('Registrar movimentação'), findsOneWidget);
      },
    );

    testWidgets(
      'Tablet 834x1194 renders collapsed CntDesktopSidebar (76px) + CntTopHeader (64px)',
      (tester) async {
        tester.view.physicalSize = const Size(834, 1194);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrapWithProviders(
            AppShell(
              currentIndex: 0,
              onSelectDestination: (_) {},
              body: const Center(child: Text('Conteúdo Tablet')),
            ),
            size: const Size(834, 1194),
          ),
        );

        expect(find.byType(CntDesktopSidebar), findsOneWidget);
        expect(find.byType(CntTopHeader), findsOneWidget);
        expect(find.byType(CntMobileBottomBar), findsNothing);
        expect(find.byType(NavigationRail), findsNothing);
      },
    );

    testWidgets('Menu lateral cabe durante a expansão de tablet para desktop', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1100, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Widget shell() => wrapWithProviders(
        AppShell(
          currentIndex: 0,
          onSelectDestination: (_) {},
          body: const SizedBox.shrink(),
        ),
        size: tester.view.physicalSize,
      );
      await tester.pumpWidget(shell());
      expect(find.text('Comprei no Topo'), findsNothing);
      tester.view.physicalSize = const Size(1440, 900);
      await tester.pumpWidget(shell());
      await tester.pump(const Duration(milliseconds: 12));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Comprei no Topo'), findsOneWidget);
    });

    testWidgets(
      'Desktop 1440x900 renders expanded CntDesktopSidebar (252px) with 3 semantic groups and 9 sections',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrapWithProviders(
            AppShell(
              currentIndex: 0,
              onSelectDestination: (_) {},
              body: const Center(child: Text('Conteúdo Desktop')),
            ),
            size: const Size(1440, 900),
          ),
        );

        expect(find.byType(CntDesktopSidebar), findsOneWidget);
        expect(find.byType(CntTopHeader), findsOneWidget);
        expect(find.byType(CntMobileBottomBar), findsNothing);
        expect(find.text('Comprei no Topo'), findsOneWidget);
        expect(find.text('Carteira'), findsOneWidget);
        expect(find.text('Mercado e notícias'), findsOneWidget);
        expect(find.text('Planejamento'), findsOneWidget);
        expect(find.text('Simulador FIRE'), findsOneWidget);
        expect(find.text('Imposto de Renda'), findsOneWidget);
        expect(find.text('Registrar'), findsOneWidget);
      },
    );
  });
}

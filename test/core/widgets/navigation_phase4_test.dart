import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  Future<void> host(
    WidgetTester tester,
    double width,
    bool dark,
    bool admin, {
    bool reduced = false,
    double scale = 1,
    TargetPlatform platform = TargetPlatform.windows,
  }) async {
    tester.view.physicalSize = Size(width, width < 600 ? 568 : 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final portfolio = _Portfolio();
    when(() => portfolio.state)
        .thenReturn(const PortfolioState(isAuthenticated: true));
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(prefs)),
          BlocProvider(create: (_) => PrivacyCubit(prefs)),
          AppPortfolioScope.value(value: portfolio),
        ],
        child: MaterialApp(
          theme: (dark ? CntTheme.dark() : CntTheme.light()).copyWith(
            platform: platform,
          ),
          builder: (ctx, child) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              disableAnimations: reduced,
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: Builder(
            builder: (ctx) => AppShell(
              onOpenComposer: () {},
              currentIndex: 0,
              isAdmin: admin,
              onSelectDestination: (_) {},
              onOpenCommandSearch: () =>
                  CntCommandBar.show(ctx, isAdmin: admin),
              body: const TextField(autofocus: true),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final dark in [false, true]) {
    for (final width in [
      320.0,
      360.0,
      390.0,
      679.0,
      680.0,
      767.0,
      768.0,
      1039.0,
      1040.0,
      1200.0,
      1440.0,
    ]) {
      testWidgets('Busca e calendário $width dark=$dark', (tester) async {
        await host(tester, width, dark, true, scale: width == 320 ? 2 : 1);
        await tester.tap(find.bySemanticsLabel('Buscar ativo ou seção'));
        await tester.pumpAndSettle();
        final field = find.descendant(
          of: find.byType(CntCommandBar),
          matching: find.byType(TextField),
        );
        await tester.enterText(field, 'focus');
        await tester.pumpAndSettle();
        expect(find.text('Boletim Focus'), findsOneWidget);
        expect(find.text('Buscar FOCUS no mercado'), findsNothing);
        await tester.enterText(field, 'calendario');
        await tester.pumpAndSettle();
        expect(find.text('Calendário de mercado'), findsOneWidget);
        expect(find.text('Buscar CALENDARIO no mercado'), findsNothing);
        await tester.enterText(field, 'IR');
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(CntCommandBar),
            matching: find.text('Imposto de Renda'),
          ),
          findsOneWidget,
        );
        expect(find.text('AÇÕES RÁPIDAS'), findsNothing);
        await tester.enterText(field, 'admin');
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(CntCommandBar),
            matching: find.text('Administração'),
          ),
          findsOneWidget,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(CntCommandBar), findsNothing);
        expect(FocusManager.instance.primaryFocus?.debugLabel, 'Header action');
        expect(tester.takeException(), isNull);
      });
    }
    for (final width in [320.0, 390.0, 680.0, 768.0, 1040.0, 1200.0, 1440.0]) {
      testWidgets('Fase 5 nomes, foco e alvos $width dark=$dark', (
        tester,
      ) async {
        await host(tester, width, dark, false, reduced: true);
        final mobile = width < 768;
        for (final name in [
          'Buscar ativo ou seção',
          'Ocultar valores pessoais',
          'Registrar',
          if (mobile) 'Mais',
          if (!mobile) 'Comprei no Topo, ir à Visão geral',
          if (width >= 1200) 'Recolher menu lateral',
        ]) {
          final item = find.bySemanticsLabel(name);
          expect(item, findsOneWidget, reason: name);
          final size = tester.getSize(item);
          expect(size.shortestSide, greaterThanOrEqualTo(44), reason: name);
        }
        final search = find.bySemanticsLabel('Buscar ativo ou seção');
        final button = tester.widget<CntPressable>(
          find.descendant(of: search, matching: find.byType(CntPressable)),
        );
        final c = tester.element(search).cnt;
        double ratio(Color a, Color b) {
          final x = a.computeLuminance() + 0.05,
              y = b.computeLuminance() + 0.05;
          return x > y ? x / y : y / x;
        }

        expect(ratio(c.textSecondary, c.elevated), greaterThanOrEqualTo(4.5));
        expect(
          ratio(c.primaryButtonFg, c.primaryButtonBg),
          greaterThanOrEqualTo(4.5),
        );
        expect(ratio(c.textSecondary, c.card), greaterThanOrEqualTo(4.5));
        expect(
          ratio(button.focusColor ?? c.focus, c.elevated),
          greaterThanOrEqualTo(3),
        );
        if (!mobile) {
          final panel = find.ancestor(
            of: find.byType(CntBrandMark).first,
            matching: find.byType(AnimatedContainer),
          );
          expect(
            tester.widget<AnimatedContainer>(panel.first).duration,
            Duration.zero,
          );
        }
      });
    }
    for (final admin in [false, true]) {
      testWidgets('V13 Mais 200% admin=$admin dark=$dark', (tester) async {
        await host(tester, 320, dark, admin, scale: 2);
        await tester.tap(find.text('Mais'));
        await tester.pumpAndSettle();
        expect(
          find.text('Administração'),
          admin ? findsOneWidget : findsNothing,
        );
        expect(
          tester.getTopLeft(find.text('Conta e preferências')).dy,
          lessThan(tester.getTopLeft(find.text('Risco e metas')).dy),
        );
        final close = find.bySemanticsLabel('Fechar');
        final top = tester.getTopLeft(close);
        await tester.ensureVisible(find.text('Registrar movimentação'));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(close), top);
        await tester.tap(close);
        await tester.pumpAndSettle();
        expect(find.text('Mais seções'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
    testWidgets('V14 busca perfil comum dark=$dark', (tester) async {
      await host(tester, 390, dark, false);
      await tester.tap(find.bySemanticsLabel('Buscar ativo ou seção'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(CntCommandBar),
          matching: find.byType(TextField),
        ),
        'admin',
      );
      await tester.pumpAndSettle();
      expect(find.text('Administração'), findsNothing);
      await tester.tap(find.byTooltip('Fechar busca'));
      await tester.pumpAndSettle();
      expect(find.byType(CntCommandBar), findsNothing);
    });
    for (final platform in [TargetPlatform.windows, TargetPlatform.macOS]) {
      testWidgets('V14 atalho $platform dark=$dark', (tester) async {
        await host(tester, 1200, dark, false, platform: platform);
        final mac = platform == TargetPlatform.macOS;
        expect(find.text(mac ? '⌘K' : 'Ctrl+K'), findsOneWidget);
        final before = FocusManager.instance.primaryFocus;
        final key = mac
            ? LogicalKeyboardKey.metaLeft
            : LogicalKeyboardKey.controlLeft;
        await tester.sendKeyDownEvent(key);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await tester.sendKeyUpEvent(key);
        await tester.pumpAndSettle();
        expect(find.byType(CntCommandBar), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(CntCommandBar), findsNothing);
        expect(FocusManager.instance.primaryFocus, same(before));
      });
    }
  }
}

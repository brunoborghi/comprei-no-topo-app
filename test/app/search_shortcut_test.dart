import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

const _screens = [AppDestination.visaoGeral, AppDestination.ativos];

void main() {
  Future<void> open(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1440, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final portfolio = _Portfolio();
    when(() => portfolio.state)
        .thenReturn(const PortfolioState(isAuthenticated: true));
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    final router = GoRouter(
      initialLocation: _screens.first.path,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, _, shell) => AppShell(
            currentIndex: _screens[shell.currentIndex].index,
            onSelectDestination: (index) =>
                shell.goBranch(_screens.indexWhere((at) => at.index == index)),
            onOpenCommandSearch: () => CntCommandBar.show(context),
            body: shell,
          ),
          branches: [
            for (final at in _screens)
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: at.path,
                    builder: (context, _) => Center(
                      child: TextButton(
                        onPressed: () => showCntDialog<void>(
                          context: context,
                          builder: (_) => const CntActionDialog(
                            title: 'Diálogo',
                            content: Text('Conteúdo'),
                            action: 'Ok',
                          ),
                        ),
                        child: Text('Tela ${at.label}'),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: portfolio),
          BlocProvider(create: (_) => ThemeCubit(prefs)),
          BlocProvider(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp.router(theme: CntTheme.dark(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> shortcut(WidgetTester tester, LogicalKeyboardKey held) async {
    await tester.sendKeyDownEvent(held);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(held);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  final bar = find.byType(CntCommandBar);

  for (final held in [
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.metaLeft,
  ]) {
    testWidgets('${held.keyLabel} + K abre depois de ir pela busca e voltar '
        'pela barra lateral', (tester) async {
      await open(tester);
      await shortcut(tester, held);
      await tester.enterText(find.byType(EditableText), 'meus ativos');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Tela Meus ativos'), findsOneWidget);
      // Cada volta troca a tela e abre e fecha a busca.
      for (final label in ['Visão geral', 'Meus ativos']) {
        await tester.tap(
          find
              .descendant(
                of: find.byType(CntDesktopSidebar),
                matching: find.text(label),
              )
              .hitTestable(),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Tela $label'), findsOneWidget);
        await shortcut(tester, held);
        expect(bar, findsOneWidget, reason: label);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(bar, findsNothing);
      }
    });
  }

  testWidgets('com um diálogo aberto, a busca não abre por baixo', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Tela Visão geral');
    expect(find.text('Diálogo'), findsOneWidget);
    await shortcut(tester, LogicalKeyboardKey.controlLeft);
    expect(bar, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await shortcut(tester, LogicalKeyboardKey.controlLeft);
    expect(bar, findsOneWidget);
  });
}

/// A moldura com o arranjo da navegação, para os testes de "Organizar menu".
library;

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/device_layout_store.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/layout_store.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_nav_arrange.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NavRemote extends Mock implements LayoutRemote {}

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _Alerts extends MockBloc<PriceAlertsEvent, PriceAlertsState>
    implements PriceAlertsBloc {}

const navDesktop = Size(1440, 1000), navTablet = Size(1024, 1000);
const navPhone = Size(390, 844);

final _surface = CntArrangeSurface(
  id: 'ativos',
  title: 'Meus ativos',
  specs: const [
    BlockSpec(id: 'um', title: 'Bloco um'),
    BlockSpec(id: 'dois', title: 'Bloco dois'),
  ],
  defaults: (_, _) => const ['um', 'dois'],
);

typedef NavApp = ({LayoutCubit layouts, NavRemote remote, GoRouter router});

/// A moldura com todas as telas, nos mesmos ramos do app. Só "Meus ativos" se
/// organiza.
Future<NavApp> openNav(
  WidgetTester tester, {
  Size size = navDesktop,
  NavLayout nav = const NavLayout(),
  AppDestination at = AppDestination.visaoGeral,
  bool collapsed = false,
  bool isAdmin = false,
  int alerts = 0,
  double scale = 1,
  bool dark = true,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  SharedPreferences.setMockInitialValues({});
  final prefs = SharedDevicePreferences(await SharedPreferences.getInstance());
  final remote = NavRemote();
  when(() => remote.writeNav(any(), any())).thenAnswer((_) async {});
  final layouts = LayoutCubit(DeviceLayoutStore(prefs, remote));
  await layouts.adopt('a', LayoutDocument(nav: nav));
  final hub = ArrangeHub();
  final portfolio = _Portfolio(), priceAlerts = _Alerts();
  when(() => portfolio.state)
      .thenReturn(const PortfolioState(isAuthenticated: true));
  when(() => priceAlerts.state).thenReturn(const PriceAlertsState());
  final router = GoRouter(
    initialLocation: at.path,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, _, shell) => AppShell(
          currentIndex: shell.currentIndex,
          isAdmin: isAdmin,
          triggeredAlertsCount: alerts,
          sidebarCollapsed: collapsed,
          onSelectDestination: shell.goBranch,
          onOpenCommandSearch: () => CntCommandBar.show(context),
          body: shell,
        ),
        branches: [
          for (final item in AppDestination.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: item.path,
                  builder: (_, _) => item == AppDestination.ativos
                      ? CntPageScaffold(
                          arrange: _surface,
                          blocks: const {
                            'um': Text('Conteúdo um'),
                            'dois': Text('Conteúdo dois'),
                          },
                        )
                      : Center(child: Text('Tela ${item.id}')),
                ),
              ],
            ),
        ],
      ),
    ],
  );
  addTearDown(layouts.close);
  addTearDown(hub.close);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        AppPortfolioScope.value(value: portfolio),
        BlocProvider<PriceAlertsBloc>.value(value: priceAlerts),
        BlocProvider(create: (_) => ThemeCubit(prefs)),
        BlocProvider(create: (_) => PrivacyCubit(prefs)),
        BlocProvider<LayoutCubit>.value(value: layouts),
        BlocProvider<ArrangeHub>.value(value: hub),
      ],
      child: MaterialApp.router(
        theme: dark ? CntTheme.dark() : CntTheme.light(),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (layouts: layouts, remote: remote, router: router);
}

Future<void> tapOn(WidgetTester tester, Finder what) async {
  await tester.ensureVisible(what);
  await tester.pumpAndSettle();
  await tester.tap(what);
  await tester.pumpAndSettle();
}

Future<void> chooseIn(WidgetTester tester, String title, String action) async {
  await tapOn(tester, find.byTooltip('Opções de $title'));
  await tapOn(tester, find.text(action).last);
}

Finder get navSidebar => find.byType(CntDesktopSidebar);

/// No trilho, a entrada é só o ícone.
Finder get navRailEntry => find.descendant(
  of: navSidebar,
  matching: find.byIcon(LucideIcons.arrowUpDown),
);
Finder get navBar => find.byType(CntMobileBottomBar);
Finder get navPanel => find.byType(CntNavArrange);
Finder textIn(Finder where, String text) =>
    find.descendant(of: where, matching: find.text(text));

Future<void> openNavFromSidebar(WidgetTester tester) async {
  await tapOn(tester, textIn(navSidebar, 'Organizar menu'));
  expect(navPanel, findsOneWidget);
}

Future<void> openMore(WidgetTester tester) =>
    tapOn(tester, textIn(navBar, 'Mais'));

void registerNavFallbacks() => registerFallbackValue(const NavLayout());

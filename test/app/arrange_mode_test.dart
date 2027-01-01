import 'package:comprei_no_topo_app/app/arrange.dart';
import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/app/portfolio_overview.dart';
import 'package:comprei_no_topo_app/app/router/arrange_exit.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/data/device_layout_store.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/leave_to.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/layout_store.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_tip_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_board.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_lens_blocks.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_wealth_card.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_remote_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/overview_lens_fixture.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Alerts extends Mock implements PriceAlertsBloc {}

class _Remote extends Mock implements LayoutRemote {}

const _desktop = Size(1440, 1000), _phone = Size(390, 844);
const _business = 'visao-geral--business';

class _App {
  _App(
    this.layouts,
    this.lens,
    this.settings,
    this.remote,
    this.router,
    this.tip,
  );
  final LayoutCubit layouts;
  final LensCubit lens;
  final CatalogRemoteSettings settings;
  final _Remote remote;
  final GoRouter router;
  final ArrangeTipCubit tip;
}

Future<_App> _open(
  WidgetTester tester, {
  Size size = _desktop,
  ScreenLayout? mine,
  String key = _business,
  bool panel = false,
  bool tip = false,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = SharedDevicePreferences(await SharedPreferences.getInstance());
  final remote = _Remote();
  when(() => remote.write(any(), any(), any())).thenAnswer((_) async {});
  final layouts = LayoutCubit(DeviceLayoutStore(prefs, remote));
  await layouts.adopt(
    'uid',
    LayoutDocument(
      forms: {
        if (mine != null) CntLayoutForm.forWidth(size.width): {key: mine},
      },
    ),
  );
  final lens = LensCubit(prefs);
  final settings = CatalogRemoteSettings(RemoteSettings.defaults);
  final hub = ArrangeHub();
  final snapshot = overviewLensSnapshot();
  final portfolio = _Portfolio();
  when(() => portfolio.state).thenReturn(
    PortfolioState(
      ownerId: 'uid',
      isAuthenticated: true,
      status: PortfolioLoadStatus.ready,
      quotesSettled: true,
      snapshot: snapshot,
      summary: const PortfolioValuationService().computeSummary(snapshot),
    ),
  );
  when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
  final alerts = _Alerts();
  when(() => alerts.state).thenReturn(const PriceAlertsState());
  when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
  final once = ArrangeTipCubit(prefs);
  if (!tip) once.dismiss();
  late final GoRouter router;
  router = GoRouter(
    redirect: arrangeExit(() => router),
    initialLocation: AppDestination.visaoGeral.path,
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
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppDestination.visaoGeral.path,
                builder: (_, _) => panel
                    ? const Row(
                        children: [
                          Expanded(child: AppPortfolioOverview()),
                          SizedBox(width: 420, child: _Panel()),
                        ],
                      )
                    : const AppPortfolioOverview(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppDestination.ativos.path,
                builder: (_, _) => const Center(child: Text('Tela de ativos')),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  for (final close in [
    layouts.close,
    lens.close,
    settings.close,
    hub.close,
    once.close,
  ]) {
    addTearDown(close);
  }
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        AppPortfolioScope.value(value: portfolio),
        BlocProvider<PriceAlertsBloc>.value(value: alerts),
        BlocProvider(create: (_) => ThemeCubit(prefs)),
        BlocProvider(create: (_) => PrivacyCubit(prefs)),
        BlocProvider<LensCubit>.value(value: lens),
        BlocProvider<LayoutCubit>.value(value: layouts),
        BlocProvider<ArrangeHub>.value(value: hub),
        BlocProvider<ArrangeTipCubit>.value(value: once),
        BlocProvider<SettingsCubit>.value(value: settings),
      ],
      child: MaterialApp.router(theme: CntTheme.dark(), routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return _App(layouts, lens, settings, remote, router, once);
}

/// Um painel aberto ao lado da tela, com a entrada dele.
class _Panel extends StatelessWidget {
  const _Panel();

  static final surface = CntArrangeSurface(
    id: 'painel',
    title: 'Painel',
    specs: const [
      BlockSpec(id: 'one', title: 'Primeiro'),
      BlockSpec(id: 'two', title: 'Segundo'),
    ],
    defaults: (_, _) => const ['one', 'two'],
  );

  @override
  Widget build(BuildContext context) => CntArrangeHost(
    surface: surface,
    panel: true,
    child: SingleChildScrollView(
      child: Column(
        children: [
          TextButton(
            onPressed: () => context.read<ArrangeHub>().state.panel!.start(),
            child: const Text('Organizar o painel'),
          ),
          CntArrangeBlocks(
            surface: surface,
            blocks: const {
              'one': CntSectionCard(title: 'Primeiro', child: Text('um')),
              'two': CntSectionCard(title: 'Segundo', child: Text('dois')),
            },
          ),
        ],
      ),
    ),
  );
}

/// As telas do teste, na ordem dos ramos do roteador.
const _screens = [AppDestination.visaoGeral, AppDestination.ativos];

Finder get _enter => find.byTooltip('Organizar esta tela');

/// A entrada do celular, que não tem o botão no cabeçalho.
Future<void> _enterBySearch(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(EditableText), 'organizar');
  await tester.pumpAndSettle();
  await _tap(tester, find.text('Organizar esta tela'));
}

Future<void> _tap(WidgetTester tester, Finder what) async {
  await tester.ensureVisible(what);
  await tester.pumpAndSettle();
  await tester.tap(what);
  await tester.pumpAndSettle();
}

Future<void> _menu(WidgetTester tester, String title, String action) async {
  await _tap(tester, find.byTooltip('Opções de $title'));
  await _tap(tester, find.text(action));
}

double _top(WidgetTester tester, OverviewBlock block) =>
    tester.getTopLeft(find.byKey(ValueKey(block))).dy;

ScreenLayout _hiding(Set<String> ids) => ScreenLayout(
  order: [for (final spec in arrangedScreens.first.surface.specs) spec.id],
  hidden: ids,
);

void main() {
  setUpAll(() => registerFallbackValue(CntLayoutForm.large));

  testWidgets('entra pelo botão, move, conclui e guarda', (tester) async {
    final app = await _open(tester);
    expect(tester.getSize(_enter).shortestSide, greaterThanOrEqualTo(44));
    await _tap(tester, _enter);
    expect(_enter, findsNothing);
    expect(
      find.textContaining('Organizando Visão geral · Fundamentos · Tela larga'),
      findsOneWidget,
    );
    await _menu(tester, 'Alocação por classe', 'Mover para o início');
    verifyNever(() => app.remote.write(any(), any(), any()));
    await _tap(tester, find.text('Concluir'));
    expect(find.byType(CntArrangeBar), findsNothing);
    expect(_enter, findsOneWidget);
    expect(
      app.layouts.state.read(_business, CntLayoutForm.large)!.order.first,
      'allocation',
    );
    final sent =
        verify(() => app.remote.write('uid', CntLayoutForm.large, captureAny()))
                .captured
                .single
            as Map<String, ScreenLayout?>;
    expect(sent.keys, [_business]);
    expect(
      _top(tester, OverviewBlock.allocation),
      lessThan(tester.getTopLeft(find.byType(OverviewWealthCard)).dy),
    );
    // A outra visão continua com o padrão dela.
    await app.lens.setLens(CntLens.price);
    await tester.pumpAndSettle();
    expect(
      _top(tester, OverviewBlock.returns),
      lessThan(_top(tester, OverviewBlock.allocation)),
    );
    expect(tester.takeException(), isNull);
  });

  group('saída no roteador', () {
    /// O voltar e o avançar do navegador chegam como um endereço.
    Future<void> browse(WidgetTester tester, _App app, String path) async {
      await app.router.routeInformationProvider.didPushRouteInformation(
        RouteInformation(uri: Uri.parse(path)),
      );
      await tester.pumpAndSettle();
    }

    String at(_App app) =>
        app.router.routerDelegate.currentConfiguration.uri.toString();

    testWidgets('com mudança, o voltar do navegador pergunta', (tester) async {
      final app = await _open(tester);
      await _tap(tester, _enter);
      await _menu(tester, 'Alocação por classe', 'Mover para cima');
      await browse(tester, app, '/ativos');
      expect(find.text('Descartar organização?'), findsOneWidget);
      // Voltar de novo, com a pergunta aberta, não abre outra nem sai.
      await browse(tester, app, '/ativos');
      expect(find.text('Descartar organização?'), findsOneWidget);
      await _tap(tester, find.text('Continuar organizando'));
      expect(find.byType(CntArrangeBar), findsOneWidget);
      expect(at(app), '/visao-geral');
      expect(app.router.routeInformationProvider.value.uri.path, at(app));
      await browse(tester, app, '/ativos');
      await _tap(tester, find.text('Descartar'));
      expect(find.text('Tela de ativos'), findsOneWidget);
      expect(app.layouts.state.document.isEmpty, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('um link da página pergunta, e sem mudança só sai', (
      tester,
    ) async {
      final app = await _open(tester);
      await _tap(tester, _enter);
      await _menu(tester, 'Alocação por classe', 'Mover para cima');
      final page = tester.element(find.byType(AppPortfolioOverview));
      for (final go in [
        () => page.go('/ativos'),
        () => leaveTo(app.router, '/ativos'),
      ]) {
        go();
        await tester.pumpAndSettle();
        expect(find.text('Descartar organização?'), findsOneWidget);
        await _tap(tester, find.text('Continuar organizando'));
        expect(at(app), '/visao-geral');
      }
      await _tap(tester, find.text('Desfazer'));
      page.go('/ativos');
      await tester.pumpAndSettle();
      expect(find.text('Descartar organização?'), findsNothing);
      expect(at(app), '/ativos');
    });

    testWidgets('a mesma tela com outro parâmetro não pergunta', (
      tester,
    ) async {
      final app = await _open(tester);
      await _tap(tester, _enter);
      await _menu(tester, 'Alocação por classe', 'Mover para cima');
      await browse(tester, app, '/visao-geral?periodo=ano');
      expect(find.text('Descartar organização?'), findsNothing);
      expect(find.byType(CntArrangeBar), findsOneWidget);
    });
  });

  testWidgets('num painel estreito, as ações ficam juntas na mesma linha', (
    tester,
  ) async {
    await _open(tester, panel: true);
    await _tap(tester, find.text('Organizar o painel'));
    final bar = find.byType(CntArrangeBar);
    Finder action(Finder what) => find.descendant(of: bar, matching: what);
    final line = tester.getCenter(action(find.text('Concluir'))).dy;
    for (final what in [
      find.text('Cancelar'),
      find.byTooltip('Desfazer'),
      find.byTooltip('Restaurar padrão'),
    ]) {
      expect(tester.getCenter(action(what)).dy, closeTo(line, 1));
    }
    // Na tela inteira os nomes continuam.
    await _tap(tester, find.text('Cancelar'));
    await _tap(tester, _enter);
    expect(find.text('Restaurar padrão'), findsOneWidget);
  });

  group('dica única', () {
    const balloon =
        'Mude a ordem dos blocos desta tela, ou oculte o que não usa.';
    const line = 'Segure o título para organizar';

    testWidgets('aponta o botão, sem tirar o foco, e não volta', (
      tester,
    ) async {
      final app = await _open(tester, tip: true);
      expect(find.text(balloon), findsOneWidget);
      expect(find.text(line), findsNothing);
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<CntPopover>(),
        isNull,
      );
      expect(app.tip.state, isTrue);
      await tester.tapAt(const Offset(700, 600));
      await tester.pumpAndSettle();
      expect(find.text(balloon), findsNothing);
      expect(app.tip.state, isFalse);
      final prefs = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
      expect(prefs.momentSeen(ArrangeTipCubit.event), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('some ao entrar no modo', (tester) async {
      await _open(tester, tip: true);
      await _tap(tester, _enter);
      expect(find.byType(CntArrangeBar), findsOneWidget);
      expect(find.text(balloon), findsNothing);
      await _tap(tester, find.text('Cancelar'));
      expect(find.text(balloon), findsNothing);
    });

    testWidgets('quem já organizou não a vê', (tester) async {
      await _open(tester, tip: true, mine: _hiding({'contribution'}));
      expect(find.text(balloon), findsNothing);
    });

    testWidgets(
      'no celular é uma linha acima do primeiro bloco, até trocar de tela',
      (tester) async {
        final app = await _open(tester, tip: true, size: _phone);
        expect(find.text(balloon), findsNothing);
        expect(find.text(line), findsOneWidget);
        expect(
          tester.getBottomLeft(find.text(line)).dy,
          lessThan(tester.getTopLeft(find.byType(CntArrangeBoard)).dy),
        );
        await tester.ensureVisible(find.text(line));
        await tester.pumpAndSettle();
        final prefs = SharedDevicePreferences(
          await SharedPreferences.getInstance(),
        );
        expect(prefs.momentSeen(ArrangeTipCubit.event), isTrue);
        expect(find.text(line), findsOneWidget);
        app.router.go('/ativos');
        await tester.pumpAndSettle();
        app.router.go('/visao-geral');
        await tester.pumpAndSettle();
        expect(find.text(line), findsNothing);
        expect(tester.takeException(), isNull);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    testWidgets('no celular, sem tela de toque, não há linha', (tester) async {
      final app = await _open(tester, tip: true, size: _phone);
      expect(find.text(line), findsNothing);
      expect(app.tip.state, isTrue);
    }, variant: const TargetPlatformVariant({TargetPlatform.windows}));
  });

  testWidgets('desfazer, restaurar e cancelar', (tester) async {
    final app = await _open(tester, mine: _hiding({'contribution'}));
    final before = app.layouts.state.document;
    await _tap(tester, _enter);
    await _menu(tester, 'Posições e variações do dia', 'Ocultar');
    expect(find.text('Posições e variações do dia'), findsOneWidget);
    await _tap(tester, find.text('Desfazer'));
    expect(find.byTooltip('Opções de Posições e variações do dia'), findsOne);
    await _tap(tester, find.text('Restaurar padrão'));
    expect(
      find.byTooltip('Opções de Atribuição de resultado por classe'),
      findsOneWidget,
    );
    await _tap(tester, find.text('Cancelar'));
    expect(find.text('Descartar organização?'), findsOneWidget);
    await _tap(tester, find.text('Continuar organizando'));
    expect(find.byType(CntArrangeBar), findsOneWidget);
    await _tap(tester, find.text('Cancelar'));
    await _tap(tester, find.text('Descartar'));
    expect(find.byType(CntArrangeBar), findsNothing);
    expect(app.layouts.state.document, before);
    verifyNever(() => app.remote.write(any(), any(), any()));
    // Restaurar e concluir apaga a chave.
    await _tap(tester, _enter);
    await _tap(tester, find.text('Restaurar padrão'));
    await _tap(tester, find.text('Concluir'));
    expect(app.layouts.state.document.isEmpty, isTrue);
  });

  testWidgets('sair com mudança pergunta, na barra lateral e na busca', (
    tester,
  ) async {
    await _open(tester);
    await _tap(tester, _enter);
    await _menu(tester, 'Alocação por classe', 'Mover para cima');
    await _tap(tester, find.text('Meus ativos'));
    expect(find.text('Descartar organização?'), findsOneWidget);
    await _tap(tester, find.text('Continuar organizando'));
    expect(find.text('Tela de ativos'), findsNothing);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'meus ativos');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Descartar organização?'), findsOneWidget);
    await _tap(tester, find.text('Descartar'));
    expect(find.text('Tela de ativos'), findsOneWidget);
    expect(_enter, findsNothing);
  });

  group('com um painel ao lado', () {
    final pane = find.text('Organizar o painel');
    final discard = find.text('Descartar organização?');
    const size = Size(1920, 1000);

    testWidgets('cada um tem a sua entrada, e um modo por vez', (tester) async {
      final app = await _open(tester, size: size, panel: true);
      await _tap(tester, _enter);
      expect(find.textContaining('Organizando Visão geral'), findsOneWidget);
      expect(find.byTooltip('Opções de Segundo'), findsNothing);
      // Com mudança, entrar no outro pergunta antes.
      await _menu(tester, 'Alocação por classe', 'Mover para o início');
      await _tap(tester, pane);
      expect(discard, findsOneWidget);
      await _tap(tester, find.text('Continuar organizando'));
      expect(find.textContaining('Organizando Visão geral'), findsOneWidget);
      await _tap(tester, pane);
      await _tap(tester, find.text('Descartar'));
      expect(find.byType(CntArrangeBar), findsOneWidget);
      expect(find.textContaining('Organizando Painel'), findsOneWidget);
      expect(_enter, findsNothing);
      await _menu(tester, 'Segundo', 'Mover para o início');
      await _tap(tester, find.text('Concluir'));
      expect(_enter, findsOneWidget);
      expect(app.layouts.state.read('painel', CntLayoutForm.large)!.order, [
        'two',
        'one',
      ]);
      expect(app.layouts.state.read(_business, CntLayoutForm.large), isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a busca organiza a tela de trás', (tester) async {
      await _open(tester, size: size, panel: true);
      await _enterBySearch(tester);
      expect(find.textContaining('Organizando Visão geral'), findsOneWidget);
    });

    testWidgets('o menu lateral e a busca perguntam pelo painel', (
      tester,
    ) async {
      await _open(tester, size: size, panel: true);
      await _tap(tester, pane);
      await _menu(tester, 'Segundo', 'Mover para o início');
      await _tap(tester, find.text('Meus ativos'));
      expect(discard, findsOneWidget);
      await _tap(tester, find.text('Continuar organizando'));
      expect(find.text('Tela de ativos'), findsNothing);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'organizar');
      await tester.pumpAndSettle();
      expect(find.text('Organizar esta tela'), findsNothing);
      await tester.enterText(find.byType(EditableText), 'meus ativos');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(discard, findsOneWidget);
      await _tap(tester, find.text('Descartar'));
      expect(find.text('Tela de ativos'), findsOneWidget);
    });

    testWidgets('com um no modo, o toque longo no outro não ergue nada', (
      tester,
    ) async {
      await _open(tester, size: size, panel: true);
      await _tap(tester, _enter);
      final press = await tester.startGesture(
        tester.getCenter(find.text('Segundo')),
      );
      await tester.pump(const Duration(seconds: 1));
      await press.up();
      await tester.pumpAndSettle();
      expect(find.textContaining('Organizando Visão geral'), findsOneWidget);
      expect(find.byType(CntArrangeBar), findsOneWidget);
      expect(find.byTooltip('Opções de Segundo'), findsNothing);
      // Sem o outro no modo, ergue.
      await _tap(tester, find.text('Cancelar'));
      await tester.longPress(find.text('Segundo'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Organizando Painel'), findsOneWidget);
    });
  });

  testWidgets('Esc larga o bloco erguido e, sem ele, sai do modo', (
    tester,
  ) async {
    await _open(tester);
    await _tap(tester, _enter);
    final handle = find.bySemanticsLabel('Mover Evolução do patrimônio');
    final mouse = await tester.startGesture(
      tester.getCenter(handle),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await mouse.up();
    expect(find.byType(CntArrangeBar), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(CntArrangeBar), findsNothing);
  });

  testWidgets('no celular, Concluir fica no lugar da barra inferior', (
    tester,
  ) async {
    final app = await _open(tester, size: _phone);
    final bar = tester.getRect(find.byType(CntMobileBottomBar));
    expect(_enter, findsNothing);
    await _enterBySearch(tester);
    expect(find.byType(CntMobileBottomBar), findsNothing);
    final actions = tester.getRect(find.byType(CntArrangeActions));
    expect(actions.bottom, bar.bottom);
    expect(find.textContaining('· Celular'), findsOneWidget);
    await _menu(tester, 'Mercado e notícias', 'Mover para o início');
    await _tap(tester, find.text('Concluir'));
    expect(find.byType(CntMobileBottomBar), findsOneWidget);
    expect(app.layouts.state.read(_business, CntLayoutForm.large), isNull);
    expect(
      app.layouts.state.read(_business, CntLayoutForm.phone)!.order.first,
      'market',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('cruzar 768 px com mudança pergunta e sai', (tester) async {
    await _open(tester);
    await _tap(tester, _enter);
    await _menu(tester, 'Alocação por classe', 'Mover para cima');
    tester.view.physicalSize = _phone;
    await tester.pumpAndSettle();
    expect(find.text('Descartar organização?'), findsOneWidget);
    await _tap(tester, find.text('Descartar'));
    expect(find.byType(CntArrangeBar), findsNothing);
    expect(find.byType(CntMobileBottomBar), findsOneWidget);
  });

  testWidgets('voltar do sistema sai do modo, e não da tela', (tester) async {
    await _open(tester, size: _phone);
    expect(_enter, findsNothing);
    await _enterBySearch(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CntArrangeBar), findsNothing);
    expect(find.byType(AppPortfolioOverview), findsOneWidget);
  });

  testWidgets('indicador reordenado, com o patrimônio no lugar', (
    tester,
  ) async {
    final app = await _open(tester);
    List<String> labels() => [
      for (final metric in tester.widgetList<CntMetric>(
        find.descendant(
          of: find.byType(CntArrangedStrip),
          matching: find.byType(CntMetric),
        ),
      ))
        metric.label,
    ];
    final before = labels();
    await _tap(tester, _enter);
    await _menu(tester, before.last, 'Mover para o início');
    await _tap(tester, find.text('Concluir'));
    expect(labels(), [before.last, ...before.take(3)]);
    expect(
      app.layouts.state
          .read('visao-geral.kpis--business', CntLayoutForm.large)!
          .order
          .first,
      'yield-on-cost',
    );
    expect(app.layouts.state.read(_business, CntLayoutForm.large), isNull);
  });

  group('ocultos', () {
    testWidgets('a tela termina com a contagem e a entrada no modo', (
      tester,
    ) async {
      await _open(tester, mine: _hiding({'health', 'returns', 'contribution'}));
      expect(find.byKey(const ValueKey(OverviewBlock.health)), findsNothing);
      expect(find.text('3 blocos ocultos'), findsOneWidget);
      await _tap(tester, find.text('Organizar'));
      expect(find.text('Ocultos'), findsOneWidget);
      final show = find.bySemanticsLabel('Mostrar Risco');
      await _tap(tester, show);
      expect(find.byTooltip('Opções de Risco'), findsOneWidget);
    });

    testWidgets('todos ocultos mostra o vazio, e restaurar volta ao padrão', (
      tester,
    ) async {
      final app = await _open(
        tester,
        mine: _hiding({
          for (final spec in arrangedScreens.first.surface.specs) spec.id,
        }),
      );
      expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
      expect(find.byType(CntArrangedStrip), findsOneWidget);
      await _tap(tester, find.text('Restaurar padrão'));
      expect(app.layouts.state.document.isEmpty, isTrue);
      expect(find.byType(CntArrangeBoard), findsOneWidget);
    });

    testWidgets('a busca acha, mostra na visita e mostra sempre', (
      tester,
    ) async {
      final app = await _open(tester, mine: _hiding({'health'}));
      await _tap(tester, find.text('Meus ativos'));
      Future<void> search(String text) async {
        await _tap(tester, find.textContaining('Buscar').first);
        await tester.enterText(find.byType(EditableText), text);
        await tester.pumpAndSettle();
      }

      await search('mostrar bloco');
      await _tap(tester, find.text('Mostrar bloco · Risco'));
      final risk = find.byKey(const ValueKey(OverviewBlock.health));
      expect(risk, findsOneWidget);
      expect(tester.getTopLeft(risk).dy, lessThan(_desktop.height));
      expect(find.text('Oculto na sua organização'), findsOneWidget);
      // Sair da tela encerra a visita.
      await _tap(tester, find.text('Meus ativos'));
      await _tap(tester, find.text('Visão geral'));
      expect(risk, findsNothing);
      await search('mostrar bloco');
      await _tap(tester, find.text('Mostrar bloco · Risco'));
      await _tap(tester, find.text('Mostrar sempre'));
      expect(risk, findsOneWidget);
      expect(find.text('Oculto na sua organização'), findsNothing);
      expect(
        app.layouts.state.read(_business, CntLayoutForm.large)?.hidden ?? {},
        isEmpty,
      );
    });

    testWidgets('desligado na plataforma não aparece, e a posição fica', (
      tester,
    ) async {
      final app = await _open(tester, mine: _hiding({'health'}));
      app.settings.show(const RemoteSettings(riskEnabled: false));
      await tester.pumpAndSettle();
      expect(find.textContaining('bloco oculto'), findsNothing);
      await _tap(tester, _enter);
      expect(find.bySemanticsLabel('Mostrar Risco'), findsNothing);
      await _menu(tester, 'Alocação por classe', 'Mover para o início');
      await _tap(tester, find.text('Concluir'));
      final kept = app.layouts.state.read(_business, CntLayoutForm.large)!;
      expect(kept.hidden, {'health'});
      expect(kept.order, contains('risk-return'));
      expect(
        hiddenBlocks(
          document: app.layouts.state.document,
          lens: CntLens.business,
          form: CntLayoutForm.large,
          settings: const RemoteSettings(riskEnabled: false),
        ),
        isEmpty,
      );
    });
  });

  testWidgets('o comando abre o modo', (tester) async {
    await _open(tester);
    await _enterBySearch(tester);
    expect(find.byType(CntArrangeBar), findsOneWidget);
  });

  testWidgets('no celular, segurar o título de um bloco abre o modo', (
    tester,
  ) async {
    await _open(tester, size: _phone);
    final block = find.byKey(const ValueKey(OverviewBlock.health));
    await tester.ensureVisible(block);
    await tester.pumpAndSettle();
    final finger = await tester.startGesture(
      tester.getTopLeft(block) + const Offset(60, 20),
    );
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
    expect(find.byType(CntArrangeBar), findsOneWidget);
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.byType(CntArrangeBar), findsOneWidget);
    expect(find.byType(CntArrangeActions), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('toda superfície cabe nos limites da conta', () {
    final keys = <String>{};
    for (final screen in arrangedScreens) {
      for (final surface in [screen.surface, ...screen.surface.parts]) {
        for (final lens in CntLens.values) {
          keys.add(surface.keyFor(lens));
          for (final form in CntLayoutForm.values) {
            final specs = surface.specsFor(lens, form);
            expect(specs.length, lessThanOrEqualTo(ScreenLayout.maxBlocks));
            for (final spec in specs) {
              expect(spec.id, matches(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$')));
              expect(spec.id.length, lessThanOrEqualTo(32));
            }
            expect(surface.resolve(lens, form, null).order.toSet(), {
              for (final spec in specs) spec.id,
            });
          }
        }
      }
    }
    expect(keys.every(validLayoutKey), isTrue);
    expect(keys.length, lessThanOrEqualTo(LayoutDocument.maxSurfaces));
  });
}

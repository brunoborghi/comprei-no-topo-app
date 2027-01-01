import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/app/path_opener.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/raiox_fixture.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Analyst extends Mock implements AiAnalystBloc {}

const _alertsUri = '/explorar?tab=alertas&ticker=$raioxStock';
const _marketUri = '/mercado?symbol=$raioxStock';

/// O Raio-X como cada tela o abre, sobre abas como as do app.
void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  late GoRouter router;

  Widget page(String label, [Widget? child]) =>
      Scaffold(body: Column(children: [Text(label), ?child]));

  Future<void> start(
    WidgetTester tester,
    double width, {
    Widget? inline,
  }) async {
    tester.view
      ..physicalSize = Size(width, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    registerRaioX();
    getIt.registerFactory<AiAnalystBloc>(() {
      final analyst = _Analyst();
      when(() => analyst.state).thenReturn(const AiAnalystState());
      when(() => analyst.stream).thenAnswer((_) => const Stream.empty());
      when(analyst.close).thenAnswer((_) async {});
      return analyst;
    });
    addTearDown(() => getIt.unregister<AiAnalystBloc>());
    final bloc = _Portfolio();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        ownerId: 'uid',
        isAuthenticated: true,
        status: PortfolioLoadStatus.ready,
        snapshot: raioxSnapshot(),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    router = GoRouter(
      initialLocation: '/ativos',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => shell,
          branches: [
            for (final (path, body) in [
              (
                '/ativos',
                (BuildContext context) => page(
                  'Ativos',
                  inline == null
                      ? TextButton(
                          onPressed: () => CntCommandBar.show(context),
                          child: const Text('Abrir busca'),
                        )
                      : Expanded(child: inline),
                ),
              ),
              ('/explorar', (BuildContext _) => page('Tela Explorar')),
              ('/mercado', (BuildContext _) => page('Tela Mercado')),
              ('/travessia', (BuildContext _) => page('Tela Travessia')),
            ])
              StatefulShellBranch(
                routes: [
                  GoRoute(path: path, builder: (context, _) => body(context)),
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
          AppPortfolioScope.value(value: bloc),
          BlocProvider(create: (_) => PrivacyCubit(prefs)),
          BlocProvider(create: (_) => LensCubit(prefs)),
        ],
        child: MaterialApp.router(
          theme: CntTheme.dark(),
          routerConfig: router,
          builder: (_, child) => CntPathOpener(
            onOpen: (target) => openPath(router, target),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// O voltar do navegador chega ao app como um endereço novo.
  Future<void> browserBack(WidgetTester tester, String uri) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/navigation',
      const JSONMethodCodec().encodeMethodCall(
        MethodCall('pushRouteInformation', {'location': uri, 'state': null}),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester) async {
    await tester.tap(find.text('Abrir busca'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, raioxStock);
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(SecurityRaioXPane), findsOneWidget);
  }

  Future<void> alert(WidgetTester tester) async {
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is CntActionMenu && w.label == 'Mais ações de $raioxStock',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criar alerta de preço'));
    await tester.pumpAndSettle();
  }

  Future<void> market(WidgetTester tester) async {
    await tester.tap(find.text('Ver no Mercado'));
    await tester.pumpAndSettle();
  }

  /// Só a tela de destino: sem camada, barreira nem foco preso na anterior.
  void arrived(WidgetTester tester, String screen, String uri) {
    expect(tester.takeException(), isNull);
    expect(router.state.uri.toString(), uri);
    expect(find.byType(SecurityRaioXPane), findsNothing);
    expect(router.routerDelegate.navigatorKey.currentState!.canPop(), isFalse);
    // Atrás de uma barreira, o toque não alcançaria o texto.
    expect(find.text(screen).hitTestable(), findsOneWidget);
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused != null && focused.mounted) {
      expect(
        focused.findAncestorWidgetOfExactType<SecurityRaioXPane>(),
        isNull,
      );
    }
  }

  for (final width in [390.0, 1024.0, 1440.0]) {
    final at = width.toInt();
    for (final (name, leave, screen, uri) in [
      ('Criar alerta de preço', alert, 'Tela Explorar', _alertsUri),
      ('Ver no Mercado', market, 'Tela Mercado', _marketUri),
    ]) {
      testWidgets('$name fecha o Raio-X da busca global em $at', (
        tester,
      ) async {
        await start(tester, width);
        await search(tester);
        await leave(tester);
        arrived(tester, screen, uri);
        // Voltar mostra a tela de antes, sem reabrir o Raio-X.
        await browserBack(tester, '/ativos');
        arrived(tester, 'Ativos', '/ativos');
      });

      testWidgets('$name sai da página, sem painel, em $at', (tester) async {
        await start(
          tester,
          width,
          inline: SecurityRaioXPane(asset: raioxAsset(raioxStock)),
        );
        await leave(tester);
        arrived(tester, screen, uri);
        await browserBack(tester, '/ativos');
        // A página de origem continua montada: nada a mais foi fechado.
        expect(find.byType(SecurityRaioXPane).hitTestable(), findsOneWidget);
      });
    }
  }

  NavigatorState branch(WidgetTester tester, String screen) =>
      Navigator.of(tester.element(find.text(screen)));

  Future<void> pushOver(WidgetTester tester, String screen) async {
    branch(tester, screen)
        .push(
          MaterialPageRoute<void>(
            builder: (context) => TextButton(
              onPressed: CntPathOpener.actionOf(context, CntPathTarget.tops),
              child: const Text('Raio-X na aba'),
            ),
          ),
        )
        .ignore();
    await tester.pumpAndSettle();
  }

  testWidgets('um caminho fecha a página aberta dentro da aba', (tester) async {
    await start(tester, 390);
    router.go('/explorar');
    await tester.pumpAndSettle();
    await pushOver(tester, 'Tela Explorar');
    await tester.tap(find.text('Raio-X na aba'));
    await tester.pumpAndSettle();
    expect(find.text('Tela Travessia'), findsOneWidget);
    router.go('/explorar');
    await tester.pumpAndSettle();
    expect(find.text('Raio-X na aba'), findsNothing);
    expect(find.text('Tela Explorar').hitTestable(), findsOneWidget);
  });

  testWidgets('o destino aparece mesmo com uma página deixada na aba dele', (
    tester,
  ) async {
    await start(tester, 390);
    router.go('/explorar');
    await tester.pumpAndSettle();
    await pushOver(tester, 'Tela Explorar');
    // A troca pela barra guarda a aba como estava.
    router.go('/ativos');
    await tester.pumpAndSettle();
    await search(tester);
    await alert(tester);
    expect(find.text('Raio-X na aba'), findsNothing);
    arrived(tester, 'Tela Explorar', _alertsUri);
  });
}

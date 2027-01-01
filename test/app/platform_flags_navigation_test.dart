import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/app/router/destination_gate.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_remote_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

const _off = RemoteSettings(riskEnabled: false, fireEnabled: false);
const _notice = 'Plataforma em manutenção';

/// Nulo é o app sem a configuração, como nas telas isoladas.
Widget _with(CatalogRemoteSettings? settings, Widget child) => settings == null
    ? child
    : BlocProvider<SettingsCubit>.value(value: settings, child: child);

void main() {
  late SharedDevicePreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
  });

  CatalogRemoteSettings settingsOf(RemoteSettings settings) {
    final cubit = CatalogRemoteSettings(settings);
    addTearDown(cubit.close);
    return cubit;
  }

  Future<void> pumpShell(
    WidgetTester tester,
    Size size, {
    CatalogRemoteSettings? settings,
    AppDestination at = AppDestination.visaoGeral,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _with(
        settings,
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => ThemeCubit(preferences)),
            BlocProvider(create: (_) => PrivacyCubit(preferences)),
          ],
          child: MaterialApp(
            theme: CntTheme.light(),
            home: AppShell(
              currentIndex: at.index,
              onSelectDestination: (_) {},
              body: const Center(child: Text('Conteúdo')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('menu', () {
    for (final (name, settings) in [
      ('sem configuração', null),
      ('com as chaves ligadas', RemoteSettings.defaults),
    ]) {
      testWidgets('$name, Risco e Independência aparecem', (tester) async {
        await pumpShell(
          tester,
          const Size(1440, 1000),
          settings: settings == null ? null : settingsOf(settings),
        );
        expect(find.text(AppDestination.risco.label), findsOneWidget);
        expect(find.text(AppDestination.fire.label), findsOneWidget);
        expect(find.text(_notice), findsNothing);
      });
    }

    testWidgets('desligadas, saem da barra lateral na mesma hora', (
      tester,
    ) async {
      final settings = settingsOf(RemoteSettings.defaults);
      await pumpShell(
        tester,
        const Size(1440, 1000),
        settings: settings,
        at: AppDestination.fire,
      );
      settings.show(_off);
      await tester.pumpAndSettle();
      expect(find.text(AppDestination.risco.label), findsNothing);
      // O cabeçalho ainda diz em que tela a pessoa está.
      expect(find.text(AppDestination.fire.label), findsOneWidget);
      expect(find.text(AppDestination.travessia.label), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('desligadas, saem da folha Mais', (tester) async {
      await pumpShell(tester, const Size(390, 900), settings: settingsOf(_off));
      await tester.tap(find.text('Mais'));
      await tester.pumpAndSettle();
      expect(find.text(AppDestination.extrato.label), findsOneWidget);
      expect(find.text(AppDestination.risco.label), findsNothing);
      expect(find.text(AppDestination.fire.label), findsNothing);
    });

    test('cada chave tira só o destino dela', () {
      bool on(AppDestination at, RemoteSettings settings) =>
          at.enabledIn(settings);
      const risk = RemoteSettings(riskEnabled: false);
      const fire = RemoteSettings(fireEnabled: false);
      for (final at in AppDestination.values) {
        expect(on(at, RemoteSettings.defaults), isTrue);
        expect(on(at, risk), at != AppDestination.risco);
        expect(on(at, fire), at != AppDestination.fire);
      }
      expect(
        on(AppDestination.bussola, const RemoteSettings(aiEnabled: false)),
        isTrue,
      );
    });
  });

  for (final width in [375.0, 1024.0, 1440.0]) {
    testWidgets('manutenção avisa no topo e não fecha a tela · $width', (
      tester,
    ) async {
      final settings = settingsOf(const RemoteSettings(maintenance: true));
      await pumpShell(tester, Size(width, 900), settings: settings);
      expect(find.text(_notice), findsOneWidget);
      expect(find.text('Conteúdo'), findsOneWidget);
      expect(
        tester.getRect(find.text(_notice)).bottom,
        lessThan(tester.getRect(find.text('Conteúdo')).top),
      );
      expect(tester.takeException(), isNull);
      settings.show(RemoteSettings.defaults);
      await tester.pumpAndSettle();
      expect(find.text(_notice), findsNothing);
      expect(find.text('Conteúdo'), findsOneWidget);
    });
  }

  group('busca', () {
    Future<void> search(
      WidgetTester tester,
      String text,
      RemoteSettings settings,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final portfolio = _Portfolio();
      when(() => portfolio.state)
          .thenReturn(const PortfolioState(isAuthenticated: true));
      when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () => CntCommandBar.show(context),
                child: const Text('Abrir busca'),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _with(
          settingsOf(settings),
          AppPortfolioScope.value(
            value: portfolio,
            child: MaterialApp.router(
              theme: CntTheme.dark(),
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abrir busca'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), text);
      await tester.pumpAndSettle();
    }

    for (final (text, at) in [
      ('risco e metas', AppDestination.risco),
      ('simulador fire', AppDestination.fire),
    ]) {
      testWidgets('"$text" acha a tela ligada', (tester) async {
        await search(tester, text, RemoteSettings.defaults);
        expect(find.text(at.label), findsOneWidget);
      });
      testWidgets('"$text" não acha a tela desligada', (tester) async {
        await search(tester, text, _off);
        expect(find.text(at.label), findsNothing);
      });
    }
  });

  group('endereço direto', () {
    Future<void> open(
      WidgetTester tester,
      CatalogRemoteSettings? settings,
    ) async {
      final router = GoRouter(
        initialLocation: AppDestination.risco.path,
        routes: [
          GoRoute(
            path: AppDestination.visaoGeral.path,
            builder: (_, _) => const Text('Início da carteira'),
          ),
          GoRoute(
            path: AppDestination.risco.path,
            builder: (_, _) => const DestinationGate(
              AppDestination.risco,
              child: Text('Tela de risco'),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _with(
          settings,
          MaterialApp.router(theme: CntTheme.dark(), routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('ligada ou sem configuração, abre a tela', (tester) async {
      await open(tester, null);
      expect(find.text('Tela de risco'), findsOneWidget);
      await open(tester, settingsOf(RemoteSettings.defaults));
      expect(find.text('Tela de risco'), findsOneWidget);
    });

    testWidgets('desligada, diz por quê e leva ao início', (tester) async {
      await open(tester, settingsOf(_off));
      expect(find.text('Tela de risco'), findsNothing);
      expect(find.text('Seção desligada pelo administrador'), findsOneWidget);
      expect(find.text('Tentar de novo'), findsNothing);
      await tester.tap(find.text('Ir para a Visão geral'));
      await tester.pumpAndSettle();
      expect(find.text('Início da carteira'), findsOneWidget);
    });
  });

  testWidgets('um caminho para a tela desligada não aparece', (tester) async {
    final settings = settingsOf(RemoteSettings.defaults);
    await tester.pumpWidget(
      _with(
        settings,
        MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: CntPathOpener(
              onOpen: (_) {},
              child: const CntPathList([
                (text: 'Ver metas', target: CntPathTarget.goals),
                (text: 'Ver topos', target: CntPathTarget.tops),
              ]),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Ver metas'), findsOneWidget);
    settings.show(_off);
    await tester.pumpAndSettle();
    expect(find.text('Ver metas'), findsNothing);
    expect(find.text('Ver topos'), findsOneWidget);
  });
}

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_welcome_overlay.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_scene.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_strip.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

Widget _wrapWithTheme(Widget child, {ThemeData? theme}) {
  return MaterialApp(theme: theme ?? CntTheme.dark(), home: child);
}

void main() {
  setUpAll(() {
    registerFallbackValue(const AuthSignInWithGoogleRequested());
  });

  group('CntUserAvatar', () {
    testWidgets('displays initials when photoUrl is null or invalid', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          const Scaffold(
            body: Center(child: CntUserAvatar(initials: 'BB', size: 42)),
          ),
        ),
      );

      expect(find.text('BB'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('uses Image.network when photoUrl is valid HTTPS', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          const Scaffold(
            body: Center(
              child: CntUserAvatar(
                initials: 'BB',
                photoUrl: 'https://example.com/avatar.png',
                size: 42,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
    });
  });

  group('AuthLoginGate', () {
    late _MockAuthBloc authBloc;

    setUp(() {
      authBloc = _MockAuthBloc();
    });

    testWidgets('renders branded loading screen while checking session', (
      tester,
    ) async {
      final state = AuthState.initial();
      whenListen(authBloc, Stream<AuthState>.value(state), initialState: state);

      await tester.pumpWidget(
        _wrapWithTheme(
          BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: const AuthLoginGate(child: Text('Workspace')),
          ),
        ),
      );

      expect(find.byType(CntBrandMark), findsOneWidget);
      expect(find.text('Comprei no Topo'), findsOneWidget);
      expect(find.text('Preparando sua carteira...'), findsOneWidget);
      expect(find.text('Workspace'), findsNothing);
    });

    final guest = AuthState(
      status: AuthStatus.guest,
      session: AuthSessionEntity.guest(UserProfileEntity.guest()),
    );
    final enter = find.widgetWithText(CntButton, 'Entrar');
    final google = find.widgetWithText(CntButton, 'Entrar com Google');

    Future<void> pumpEntrance(
      WidgetTester tester,
      Size size, {
      Stream<AuthState>? states,
      DevicePreferences? preferences,
      ThemeData? theme,
      bool still = true,
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      whenListen(
        authBloc,
        states ?? Stream<AuthState>.value(guest),
        initialState: guest,
      );
      await tester.pumpWidget(
        _wrapWithTheme(
          BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: MediaQuery(
              data: MediaQueryData(size: size, disableAnimations: still),
              child: AuthLoginGate(
                preferences: preferences,
                child: const Text('Workspace'),
              ),
            ),
          ),
          theme: theme,
        ),
      );
      await tester.pump();
    }

    double progress(WidgetTester tester) =>
        tester.widget<LandingScene>(find.byType(LandingScene)).progress.value;

    testWidgets('"Entrar" fica à vista em todas as paradas e inicia o acesso', (
      tester,
    ) async {
      await pumpEntrance(tester, const Size(1440, 900));
      expect(find.text('Workspace'), findsNothing);
      for (final stop in LandingStop.values) {
        await tester.tap(
          find.descendant(
            of: find.byType(LandingStrip),
            matching: find.text(stop.copy.name),
          ),
        );
        await tester.pump();
        expect(progress(tester), closeTo(stop.index, 1e-6));
        expect(find.text(stop.copy.title), findsOneWidget);
        await tester.tap(enter);
        await tester.pump();
      }
      verify(() => authBloc.add(const AuthSignInWithGoogleRequested()))
          .called(7);
    });

    testWidgets('o cartão de acesso fica na Chegada', (tester) async {
      await pumpEntrance(
        tester,
        const Size(1440, 900),
        theme: CntTheme.light(),
      );
      expect(google, findsNothing);
      await tester.tap(find.text('Chegada'));
      await tester.pump();
      expect(find.textContaining('O acesso é por convite.'), findsOneWidget);
      await tester.tap(google);
      verify(() => authBloc.add(const AuthSignInWithGoogleRequested()))
          .called(1);
    });

    testWidgets('o app instalado no celular abre no acesso', (tester) async {
      for (final size in [const Size(390, 844), const Size(360, 640)]) {
        await pumpEntrance(tester, size);
        expect(progress(tester), 6);
        expect(google.hitTestable(), findsOneWidget);
        expect(enter.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('erro do acesso pelo cabeçalho leva à Chegada', (tester) async {
      final states = StreamController<AuthState>();
      addTearDown(states.close);
      await pumpEntrance(tester, const Size(1440, 900), states: states.stream);
      await tester.tap(find.text('Topo'));
      await tester.pump();
      await tester.tap(enter);

      states.add(guest.copyWith(status: AuthStatus.authenticating));
      await tester.pump();
      await tester.pump();
      // A página não é remontada: a pessoa continua onde estava.
      expect(progress(tester), closeTo(2, 1e-6));
      expect(find.bySemanticsLabel('Autenticando'), findsOneWidget);

      states.add(guest.copyWith(errorMessage: 'Não deu para entrar.'));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(progress(tester), 6);
      expect(find.text('Não deu para entrar.'), findsOneWidget);
      expect(google.hitTestable(), findsOneWidget);
    });

    testWidgets('o primeiro acesso concluído faz a entrada abrir na Chegada', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
      final states = StreamController<AuthState>();
      addTearDown(states.close);
      await pumpEntrance(
        tester,
        const Size(1440, 900),
        states: states.stream,
        preferences: preferences,
      );
      expect(progress(tester), 0);
      expect(preferences.returning, isFalse);

      states.add(
        AuthState(
          status: AuthStatus.authenticated,
          session: AuthSessionEntity(
            mode: AuthSessionMode.authenticated,
            profile: UserProfileEntity.guest().copyWith(ownerId: 'uid_1'),
            hasExistingCloudProfile: true,
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('Workspace'), findsOneWidget);
      expect(preferences.returning, isTrue);

      states.add(guest);
      await tester.pumpAndSettle();
      expect(progress(tester), 6);
    });

    testWidgets('a entrada não anima sozinha nem mostra resultado', (
      tester,
    ) async {
      await pumpEntrance(tester, const Size(1440, 900), still: false);
      expect(tester.binding.transientCallbackCount, 0);
      for (final stop in LandingStop.values) {
        await tester.tap(
          find.descendant(
            of: find.byType(LandingStrip),
            matching: find.text(stop.copy.name),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('%'), findsNothing);
        expect(find.textContaining(r'R$'), findsNothing);
      }
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('renders Restricted Access screen and dispatches sign-out', (
      tester,
    ) async {
      final state = AuthState(
        status: AuthStatus.forbidden,
        session: AuthSessionEntity.forbidden(
          email: 'blocked@example.com',
          reason: 'Conta fora da allowlist.',
          profile: UserProfileEntity.guest(),
        ),
      );
      whenListen(authBloc, Stream<AuthState>.value(state), initialState: state);

      await tester.pumpWidget(
        _wrapWithTheme(
          BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: const AuthLoginGate(child: Text('Workspace')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Acesso restrito'), findsOneWidget);
      expect(
        find.widgetWithText(CntBadge, 'blocked@example.com'),
        findsOneWidget,
      );
      expect(find.byType(CntPinArt), findsOneWidget);

      await tester.tap(find.text('Entrar com outra conta'));
      await tester.pump();

      verify(() => authBloc.add(const AuthSignOutRequested())).called(1);
    });
  });

  group('Boas-vindas após o login', () {
    late _MockAuthBloc authBloc;
    late StreamController<AuthState> states;

    final guest = AuthState(
      status: AuthStatus.guest,
      session: AuthSessionEntity.guest(UserProfileEntity.guest()),
    );
    AuthState signedIn() => AuthState(
      status: AuthStatus.authenticated,
      session: AuthSessionEntity(
        mode: AuthSessionMode.authenticated,
        profile: UserProfileEntity.guest().copyWith(
          ownerId: 'uid_1',
          displayName: 'Marina Duarte',
        ),
        hasExistingCloudProfile: true,
      ),
    );

    setUp(() {
      authBloc = _MockAuthBloc();
      states = StreamController<AuthState>();
    });
    // Not awaited: a stream nobody listened to never reports done.
    tearDown(() {
      states.close();
    });

    Future<void> pumpGate(
      WidgetTester tester,
      AuthState initial, {
      bool reduceMotion = false,
      Widget workspace = const Text('Workspace'),
    }) async {
      whenListen(authBloc, states.stream, initialState: initial);
      await tester.pumpWidget(
        _wrapWithTheme(
          BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: MediaQuery(
              data: MediaQueryData(
                size: const Size(800, 600),
                disableAnimations: reduceMotion,
              ),
              child: AuthLoginGate(child: workspace),
            ),
          ),
        ),
      );
    }

    testWidgets('cumprimenta pelo primeiro nome e abre a carteira sozinha', (
      tester,
    ) async {
      await pumpGate(tester, guest);
      await tester.pump(const Duration(milliseconds: 2900));

      states.add(guest.copyWith(status: AuthStatus.authenticating));
      await tester.pump();
      states.add(signedIn());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      // The workspace is already mounted and loading under the greeting.
      expect(find.text('Workspace'), findsOneWidget);
      expect(find.textContaining(', Marina.'), findsOneWidget);
      expect(find.text('Abrindo sua carteira.'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.textContaining('Marina'), findsNothing);
      expect(find.text('Workspace'), findsOneWidget);
    });

    testWidgets('um toque dispensa a saudação', (tester) async {
      await pumpGate(tester, guest);
      await tester.pump(const Duration(milliseconds: 2900));
      states.add(signedIn());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Abrindo sua carteira.'), findsOneWidget);

      await tester.tapAt(const Offset(400, 500));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.text('Abrindo sua carteira.'), findsNothing);
    });

    testWidgets('sessão restaurada entra direto, sem saudação', (tester) async {
      await pumpGate(tester, AuthState.initial());
      states.add(signedIn());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Workspace'), findsOneWidget);
      expect(find.text('Abrindo sua carteira.'), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('movimento reduzido pula a saudação', (tester) async {
      await pumpGate(tester, guest, reduceMotion: true);
      states.add(signedIn());
      await tester.pump();
      await tester.pump();
      expect(find.text('Workspace'), findsOneWidget);
      expect(find.text('Abrindo sua carteira.'), findsNothing);
      expect(tester.binding.transientCallbackCount, 0);
    });

    // Como no app: o navegador, com foco próprio, fica dentro do portão.
    Widget page(List<String> taps) => Navigator(
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: Column(
            children: [
              for (final name in ['Primeira', 'Segunda'])
                TextButton(onPressed: () => taps.add(name), child: Text(name)),
            ],
          ),
        ),
      ),
    );

    bool focused(WidgetTester tester, String name) =>
        Focus.of(tester.element(find.text(name))).hasPrimaryFocus;

    for (final key in [
      LogicalKeyboardKey.escape,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.space,
    ]) {
      testWidgets(
        '${key.debugName} pula a saudação e leva o foco à primeira ação',
        (tester) async {
          final taps = <String>[];
          await pumpGate(tester, guest, workspace: page(taps));
          await tester.pump(const Duration(milliseconds: 2900));
          states.add(signedIn());
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.text('Abrindo sua carteira.'), findsOneWidget);

          await tester.sendKeyEvent(key);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 1200));
          await tester.pump();
          expect(find.text('Abrindo sua carteira.'), findsNothing);
          expect(focused(tester, 'Primeira'), isTrue);
          expect(taps, isEmpty);

          // A tecla volta a valer para a tela.
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          expect(taps, ['Primeira']);
        },
      );
    }

    testWidgets('outra tecla não pula a saudação', (tester) async {
      await pumpGate(tester, guest);
      await tester.pump(const Duration(milliseconds: 2900));
      states.add(signedIn());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.text('Abrindo sua carteira.'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('leitor de tela encontra a ação de pular', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpGate(tester, guest);
      await tester.pump(const Duration(milliseconds: 2900));
      states.add(signedIn());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.semantics.byLabel('Workspace'), findsNothing);
      tester.semantics.tap(find.semantics.byLabel('Pular boas-vindas'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.text('Abrindo sua carteira.'), findsNothing);
      expect(find.semantics.byLabel('Workspace'), findsOne);
      semantics.dispose();
    });

    testWidgets('a tela não é remontada quando a saudação entra e sai', (
      tester,
    ) async {
      var mounts = 0;
      await pumpGate(tester, guest, workspace: _Mounted(() => mounts++));
      await tester.pump(const Duration(milliseconds: 2900));
      states.add(signedIn());
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('Abrindo sua carteira.'), findsNothing);
      expect(mounts, 1);
    });

    test('saudação acompanha a hora do dia', () {
      expect(authGreeting(DateTime(2026, 1, 5, 4, 59)), 'Boa noite');
      expect(authGreeting(DateTime(2026, 1, 5, 5)), 'Bom dia');
      expect(authGreeting(DateTime(2026, 1, 5, 12)), 'Boa tarde');
      expect(authGreeting(DateTime(2026, 1, 5, 18)), 'Boa noite');
    });
  });
}

class _Mounted extends StatefulWidget {
  const _Mounted(this.onMount);
  final VoidCallback onMount;

  @override
  State<_Mounted> createState() => _MountedState();
}

class _MountedState extends State<_Mounted> {
  @override
  void initState() {
    super.initState();
    widget.onMount();
  }

  @override
  Widget build(BuildContext context) => const Text('Workspace');
}

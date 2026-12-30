import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_chart.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_welcome_overlay.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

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

    testWidgets(
      'renders Fintech Showcase login on mobile and dispatches Google sign-in',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final state = AuthState(
          status: AuthStatus.guest,
          session: AuthSessionEntity.guest(UserProfileEntity.guest()),
        );
        whenListen(
          authBloc,
          Stream<AuthState>.value(state),
          initialState: state,
        );

        await tester.pumpWidget(
          _wrapWithTheme(
            BlocProvider<AuthBloc>.value(
              value: authBloc,
              child: const AuthLoginGate(child: Text('Workspace')),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Todo mundo já'), findsOneWidget);
        expect(find.text('comprou no topo.'), findsOneWidget);
        expect(find.byType(CntPinChart), findsOneWidget);
        expect(find.bySemanticsLabel(CntPinChart.description), findsOneWidget);
        expect(find.text('Continuar com Google'), findsOneWidget);
        expect(find.text('Workspace'), findsNothing);

        await tester.ensureVisible(find.text('Continuar com Google'));
        await tester.tap(find.text('Continuar com Google'));
        await tester.pump();

        verify(() => authBloc.add(const AuthSignInWithGoogleRequested()))
            .called(1);
      },
    );

    testWidgets('renders Fintech Showcase login as one scene on desktop', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final state = AuthState(
        status: AuthStatus.guest,
        session: AuthSessionEntity.guest(UserProfileEntity.guest()),
      );
      whenListen(authBloc, Stream<AuthState>.value(state), initialState: state);

      await tester.pumpWidget(
        _wrapWithTheme(
          BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: const AuthLoginGate(child: Text('Workspace')),
          ),
          theme: CntTheme.light(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Acesse sua carteira'), findsOneWidget);
      expect(find.text('Evolução consolidada'), findsNothing);
      expect(find.text('+24,8%'), findsNothing);
      expect(find.textContaining('12M'), findsNothing);
      expect(find.text('Continuar com Google'), findsOneWidget);
    });

    testWidgets(
      'Google aparece no primeiro viewport no mobile e no split 768',
      (tester) async {
        Future<void> pumpAt(Size size) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          final state = AuthState(
            status: AuthStatus.guest,
            session: AuthSessionEntity.guest(UserProfileEntity.guest()),
          );
          whenListen(
            authBloc,
            Stream<AuthState>.value(state),
            initialState: state,
          );
          await tester.pumpWidget(
            _wrapWithTheme(
              BlocProvider<AuthBloc>.value(
                value: authBloc,
                child: const AuthLoginGate(child: Text('Workspace')),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final google = tester.getRect(find.text('Continuar com Google'));
          expect(google.top, greaterThanOrEqualTo(0));
          expect(google.bottom, lessThanOrEqualTo(size.height));
          expect(find.text('Continuar com Google'), findsOneWidget);
        }

        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await pumpAt(const Size(390, 844));
        await pumpAt(const Size(800, 900));
        expect(find.text('Todo mundo já'), findsOneWidget);
        expect(find.text('Acesse sua carteira'), findsOneWidget);
      },
    );

    testWidgets('telefone baixo mantém o Google no primeiro viewport', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AuthState(
        status: AuthStatus.guest,
        session: AuthSessionEntity.guest(UserProfileEntity.guest()),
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

      expect(tester.takeException(), isNull);
      final google = tester.getRect(find.text('Continuar com Google'));
      expect(google.bottom, lessThanOrEqualTo(640));
      // The scene gives up copy before it pushes the action down.
      expect(find.text('Comprei no Topo'), findsOneWidget);
    });

    testWidgets('entrada do login assenta e não deixa animação em loop', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AuthState(
        status: AuthStatus.guest,
        session: AuthSessionEntity.guest(UserProfileEntity.guest()),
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
      // The action is usable before the scene finishes drawing.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Continuar com Google'));
      verify(() => authBloc.add(const AuthSignInWithGoogleRequested()))
          .called(1);

      await tester.pump(const Duration(milliseconds: 2900));
      expect(tester.binding.transientCallbackCount, 0);
      // Cada momento da história diz o que o app faz naquela hora.
      for (final text in [
        'Euforia',
        'Mercado ao vivo',
        'Topo',
        'Meus ativos',
        'Arrependimento',
        'Risco e metas',
        'Paciência',
        'Proventos',
        'Novo topo',
        'Travessia',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('passar por um momento destaca o momento e apaga os outros', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AuthState(
        status: AuthStatus.guest,
        session: AuthSessionEntity.guest(UserProfileEntity.guest()),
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

      double shown(String text) => tester
          .widgetList<Opacity>(
            find.ancestor(of: find.text(text), matching: find.byType(Opacity)),
          )
          .map((opacity) => opacity.opacity)
          .reduce((a, b) => a * b);
      expect(shown('Proventos'), 1);
      expect(shown('Mercado ao vivo'), 1);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Proventos')));
      await tester.pump();
      expect(shown('Proventos'), 1);
      expect(shown('Mercado ao vivo'), CntOpacity.dimmed);

      // No gráfico o cursor é o mesmo: o momento sob ele continua aceso.
      final chart = tester.getRect(find.byType(CntPinChart));
      await mouse.moveTo(chart.centerLeft + const Offset(40, 0));
      await tester.pump();
      expect(shown('Mercado ao vivo'), 1);
      expect(shown('Proventos'), CntOpacity.dimmed);

      await mouse.moveTo(const Offset(700, 20));
      await tester.pump();
      expect(shown('Proventos'), 1);
      expect(shown('Mercado ao vivo'), 1);
    });

    testWidgets('movimento reduzido mostra o login pronto, sem animar', (
      tester,
    ) async {
      final state = AuthState(
        status: AuthStatus.guest,
        session: AuthSessionEntity.guest(UserProfileEntity.guest()),
      );
      whenListen(authBloc, Stream<AuthState>.value(state), initialState: state);
      await tester.pumpWidget(
        _wrapWithTheme(
          BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: const MediaQuery(
              data: MediaQueryData(
                size: Size(800, 600),
                disableAnimations: true,
              ),
              child: AuthLoginGate(child: Text('Workspace')),
            ),
          ),
        ),
      );
      expect(find.text('Continuar com Google'), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('login gate não mostra retorno nem curva de vitrine', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final state = AuthState(
        status: AuthStatus.guest,
        session: AuthSessionEntity.guest(UserProfileEntity.guest()),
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

      expect(find.text('+24,8%'), findsNothing);
      expect(find.text('+24,8% 12M'), findsNothing);
      expect(find.textContaining('12M'), findsNothing);
      expect(find.text('Carteira vs CDI'), findsNothing);
      expect(find.text('Continuar com Google'), findsOneWidget);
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

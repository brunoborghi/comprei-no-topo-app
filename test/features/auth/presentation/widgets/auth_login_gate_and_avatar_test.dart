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

    testWidgets('renders Fintech Showcase login in desktop split layout', (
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
      for (final feature in [
        'Mercado ao vivo',
        'Diagrama do Cerrado',
        'Proventos & IA',
      ]) {
        expect(find.text(feature), findsOneWidget);
      }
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
              child: const AuthLoginGate(child: Text('Workspace')),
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

    test('saudação acompanha a hora do dia', () {
      expect(authGreeting(DateTime(2026, 1, 5, 4, 59)), 'Boa noite');
      expect(authGreeting(DateTime(2026, 1, 5, 5)), 'Bom dia');
      expect(authGreeting(DateTime(2026, 1, 5, 12)), 'Boa tarde');
      expect(authGreeting(DateTime(2026, 1, 5, 18)), 'Boa noite');
    });
  });
}

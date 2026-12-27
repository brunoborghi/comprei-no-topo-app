import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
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

        expect(
          find.text('Patrimônio, risco e proventos sob controle.'),
          findsOneWidget,
        );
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
        expect(
          find.text('Patrimônio, risco e proventos sob controle.'),
          findsOneWidget,
        );
        expect(find.text('Acesse sua carteira'), findsOneWidget);
      },
    );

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
      expect(find.text('blocked@example.com'), findsOneWidget);

      await tester.tap(find.text('Sair e trocar de conta'));
      await tester.pump();

      verify(() => authBloc.add(const AuthSignOutRequested())).called(1);
    });
  });
}

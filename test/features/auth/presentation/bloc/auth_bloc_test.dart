import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late SignInWithGoogleUseCase signInWithGoogle;
  late ContinueAsGuestUseCase continueAsGuest;
  late SignOutUseCase signOut;

  final cloudProfile = UserProfileEntity(
    ownerId: 'uid_42',
    displayName: 'Bruno',
    email: 'bruno@compreinotopo.app',
    initials: 'BR',
    theme: AppThemePreference.dark,
    density: AppDensityPreference.confortavel,
    startMasked: false,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
  );

  final authenticatedSession = AuthSessionEntity(
    mode: AuthSessionMode.authenticated,
    profile: cloudProfile,
    hasExistingCloudProfile: true,
  );

  setUp(() {
    repository = _MockAuthRepository();
    signInWithGoogle = SignInWithGoogleUseCase(repository);
    continueAsGuest = ContinueAsGuestUseCase(repository);
    signOut = SignOutUseCase(repository);
  });

  AuthBloc buildBloc() =>
      AuthBloc(repository, signInWithGoogle, continueAsGuest, signOut);

  group('AuthBloc', () {
    blocTest<AuthBloc, AuthState>(
      'emits loading then authenticated when AuthStarted receives cloud session',
      build: () {
        when(() => repository.watchAuthSession())
            .thenAnswer((_) => Stream.value(authenticatedSession));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthStarted()),
      expect: () => [
        isA<AuthState>().having((s) => s.status, 'status', AuthStatus.loading),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.authenticated)
            .having((s) => s.session.profile.ownerId, 'ownerId', 'uid_42'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits authenticating then authenticated on Google Sign-In success',
      build: () {
        when(() => repository.signInWithGoogle())
            .thenAnswer((_) async => Success(authenticatedSession));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthSignInWithGoogleRequested()),
      expect: () => [
        isA<AuthState>().having(
          (s) => s.status,
          'status',
          AuthStatus.authenticating,
        ),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.authenticated)
            .having((s) => s.session, 'session', authenticatedSession)
            .having((s) => s.errorMessage, 'errorMessage', isNull),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'recovers to guest state with friendly error message when login is cancelled',
      build: () {
        when(() => repository.signInWithGoogle()).thenAnswer(
          (_) async => const Err(
            AuthFailure(
              message: 'Login com Google cancelado.',
              isCancelled: true,
            ),
          ),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthSignInWithGoogleRequested()),
      expect: () => [
        isA<AuthState>().having(
          (s) => s.status,
          'status',
          AuthStatus.authenticating,
        ),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.guest)
            .having(
              (s) => s.errorMessage,
              'errorMessage',
              'Login com Google cancelado.',
            ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'keeps the authenticated profile when preference sync fails',
      build: () {
        when(
          () => repository.updatePreferences(
            theme: any(named: 'theme'),
            density: any(named: 'density'),
            startMasked: any(named: 'startMasked'),
            textScale: any(named: 'textScale'),
            highContrast: any(named: 'highContrast'),
            reduceMotion: any(named: 'reduceMotion'),
          ),
        ).thenAnswer(
          (_) async => const Err(
            FirestoreFailure(
              message: 'Permissão negada ao acessar o Firestore. Verifique sua autenticação.',
            ),
          ),
        );
        return buildBloc();
      },
      seed: () => AuthState(
        status: AuthStatus.authenticated,
        session: authenticatedSession,
      ),
      act: (bloc) => bloc.add(const AuthPreferencesRequested(textScale: 150)),
      expect: () => [
        isA<AuthState>().having(
          (s) => s.preferenceStatus,
          'gravando',
          'saving',
        ),
        isA<AuthState>()
            .having((s) => s.preferenceStatus, 'falha parcial', 'failed')
            .having((s) => s.isAuthenticated, 'login', true)
            .having((s) => s.session.profile.textScale, 'textScale', 100)
            .having(
              (s) => s.errorMessage,
              'errorMessage',
              'Permissão negada ao acessar o Firestore. Verifique sua autenticação.',
            ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'returns to guest mode on AuthSignOutRequested success',
      build: () {
        when(() => repository.signOut())
            .thenAnswer((_) async => const Success(null));
        return buildBloc();
      },
      seed: () => AuthState(
        status: AuthStatus.authenticated,
        session: authenticatedSession,
      ),
      act: (bloc) => bloc.add(const AuthSignOutRequested()),
      expect: () => [
        isA<AuthState>().having((s) => s.status, 'status', AuthStatus.loading),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.guest)
            .having((s) => s.isGuest, 'isGuest', isTrue),
      ],
    );

    for (final fails in [false, true]) {
      test('limpa o aparelho antes de sair, com falha=$fails', () async {
        final order = <String>[];
        when(() => repository.signOut()).thenAnswer((_) async {
          order.add('saiu');
          return const Success(null);
        });
        signOut = SignOutUseCase(
          repository,
          beforeSignOut: (ownerId) async {
            order.add(ownerId);
            if (fails) throw StateError('sem rede');
          },
        );
        final bloc = buildBloc();
        addTearDown(bloc.close);
        bloc.emit(
          AuthState(
            status: AuthStatus.authenticated,
            session: authenticatedSession,
          ),
        );
        bloc.add(const AuthSignOutRequested());
        await bloc.stream.firstWhere((s) => s.status == AuthStatus.guest);
        expect(order, ['uid_42', 'saiu']);
      });
    }

    group('medição', () {
      Future<Result<UserProfileEntity>> save({bool? enabled, bool? seen}) =>
          repository.updatePreferences(
            analyticsEnabled: enabled,
            analyticsNoticeSeen: seen,
          );
      AuthState signedIn({bool measured = true}) => AuthState(
        status: AuthStatus.authenticated,
        session: AuthSessionEntity(
          mode: AuthSessionMode.authenticated,
          profile: cloudProfile.copyWith(analyticsEnabled: measured),
        ),
      );
      const refused = Err<UserProfileEntity>(FirestoreFailure(message: 'não'));
      AuthBloc open({bool measured = true}) {
        final bloc = buildBloc()..emit(signedIn(measured: measured));
        addTearDown(bloc.close);
        return bloc;
      }

      bool measured(AuthBloc bloc) =>
          bloc.state.session.profile.analyticsEnabled;

      test(
        'desligar vale antes da gravação, mesmo com outra à espera',
        () async {
          final slow = Completer<Result<UserProfileEntity>>();
          when(() => repository.updatePreferences(textScale: 150))
              .thenAnswer((_) => slow.future);
          when(() => save(enabled: false)).thenAnswer(
            (_) async =>
                Success(cloudProfile.copyWith(analyticsEnabled: false)),
          );
          final bloc = open()
            ..add(const AuthPreferencesRequested(textScale: 150));
          await pumpEventQueue();
          bloc.add(
            const AuthMeasurementChosen(ownerId: 'uid_42', enabled: false),
          );
          await pumpEventQueue();
          expect(measured(bloc), isFalse);
          verifyNever(() => save(enabled: false));
          slow.complete(Success(cloudProfile.copyWith(textScale: 150)));
          await pumpEventQueue();
          expect(measured(bloc), isFalse);
          verify(() => save(enabled: false)).called(1);
          expect(bloc.state.preferenceStatus, 'confirmed');
        },
      );

      test('sem gravar, continua desligada e diz que falhou', () async {
        when(() => save(enabled: false)).thenAnswer((_) async => refused);
        final bloc = open()
          ..add(const AuthMeasurementChosen(ownerId: 'uid_42', enabled: false));
        await pumpEventQueue();
        expect(measured(bloc), isFalse);
        expect(bloc.state.preferenceStatus, 'failed');
      });

      test('ligar espera a conta confirmar', () async {
        final answer = Completer<Result<UserProfileEntity>>();
        when(() => save(enabled: true)).thenAnswer((_) => answer.future);
        final bloc = open(measured: false)
          ..add(const AuthMeasurementChosen(ownerId: 'uid_42', enabled: true));
        await pumpEventQueue();
        expect(measured(bloc), isFalse);
        answer.complete(Success(cloudProfile));
        await pumpEventQueue();
        expect(measured(bloc), isTrue);
      });

      test('ligar e desligar em seguida não liga no meio', () async {
        final on = Completer<Result<UserProfileEntity>>();
        when(() => save(enabled: true)).thenAnswer((_) => on.future);
        when(() => save(enabled: false)).thenAnswer((_) async => refused);
        final bloc = open(measured: false);
        final seen = <bool>[];
        final states = bloc.stream.listen((_) => seen.add(measured(bloc)));
        addTearDown(states.cancel);
        bloc
          ..add(const AuthMeasurementChosen(ownerId: 'uid_42', enabled: true))
          ..add(const AuthMeasurementChosen(ownerId: 'uid_42', enabled: false));
        await pumpEventQueue();
        on.complete(Success(cloudProfile));
        await pumpEventQueue();
        expect(seen, isNot(contains(true)));
      });

      test('a escolha de outra conta é ignorada', () async {
        final bloc = open()
          ..add(const AuthMeasurementChosen(ownerId: 'outra', enabled: false))
          ..add(const AuthMeasurementNoticeSeen('outra'));
        await pumpEventQueue();
        expect(measured(bloc), isTrue);
        verifyZeroInteractions(repository);
      });

      test('o visto grava em silêncio, e a falha não aparece', () async {
        when(() => save(seen: true)).thenAnswer((_) async => refused);
        final bloc = open();
        final before = bloc.state;
        bloc.add(const AuthMeasurementNoticeSeen('uid_42'));
        await pumpEventQueue();
        expect(bloc.state, before);

        when(() => save(seen: true))
            .thenAnswer((_) async => Success(cloudProfile));
        bloc.add(const AuthMeasurementNoticeSeen('uid_42'));
        await pumpEventQueue();
        expect(bloc.state.session.profile.analyticsNoticeSeen, isTrue);
        expect(bloc.state.preferenceStatus, before.preferenceStatus);
      });
    });
  });
}

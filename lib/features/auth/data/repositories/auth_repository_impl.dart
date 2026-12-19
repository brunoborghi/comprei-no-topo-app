import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:comprei_no_topo_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
  );

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  @override
  Stream<AuthSessionEntity> watchAuthSession() {
    return _remoteDataSource.authStateChanges().asyncMap((user) async {
      if (user == null) {
        return AuthSessionEntity.guest(_localDataSource.readGuestProfile());
      }
      try {
        final resolution = await _remoteDataSource.fetchOrCreateUserProfile(
          user: user,
          localFallback: _localDataSource.readGuestProfile(),
        );
        return AuthSessionEntity(
          mode: AuthSessionMode.authenticated,
          profile: resolution.profile.toEntity(),
          hasExistingCloudProfile: resolution.existedBefore,
        );
      } catch (_) {
        // Fallback safely without crashing stream; keep local preferences intact.
        return AuthSessionEntity.guest(_localDataSource.readGuestProfile());
      }
    });
  }

  @override
  Future<Result<AuthSessionEntity>> getCurrentSession() async {
    try {
      final user = _remoteDataSource.currentUser;
      if (user == null) {
        return Success(
          AuthSessionEntity.guest(_localDataSource.readGuestProfile()),
        );
      }
      final resolution = await _remoteDataSource.fetchOrCreateUserProfile(
        user: user,
        localFallback: _localDataSource.readGuestProfile(),
      );
      return Success(
        AuthSessionEntity(
          mode: AuthSessionMode.authenticated,
          profile: resolution.profile.toEntity(),
          hasExistingCloudProfile: resolution.existedBefore,
        ),
      );
    } on FirebaseException catch (e) {
      return Err(_mapFirebaseException(e));
    } catch (_) {
      return const Err(
        AuthFailure(
          message: 'Não foi possível carregar sua sessão atual.',
        ),
      );
    }
  }

  @override
  Future<Result<AuthSessionEntity>> signInWithGoogle() async {
    try {
      final user = await _remoteDataSource.signInWithGoogle();
      final resolution = await _remoteDataSource.fetchOrCreateUserProfile(
        user: user,
        localFallback: _localDataSource.readGuestProfile(),
      );
      return Success(
        AuthSessionEntity(
          mode: AuthSessionMode.authenticated,
          profile: resolution.profile.toEntity(),
          hasExistingCloudProfile: resolution.existedBefore,
        ),
      );
    } on GoogleSignInException catch (e) {
      final isCancelled = e.code == GoogleSignInExceptionCode.canceled;
      return Err(
        AuthFailure(
          message: isCancelled
              ? 'Login com Google cancelado.'
              : 'Não foi possível entrar com o Google. Tente novamente.',
          isCancelled: isCancelled,
          code: e.code.name,
        ),
      );
    } on FirebaseAuthException catch (e) {
      final isCancelled = e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request';
      return Err(
        AuthFailure(
          message: isCancelled
              ? 'Login com Google cancelado.'
              : _friendlyFirebaseAuthMessage(e.code),
          isCancelled: isCancelled,
          code: e.code,
        ),
      );
    } on FirebaseException catch (e) {
      return Err(_mapFirebaseException(e));
    } catch (_) {
      return const Err(
        AuthFailure(
          message: 'Ocorreu um erro inesperado ao autenticar com o Google.',
        ),
      );
    }
  }

  @override
  Future<Result<AuthSessionEntity>> continueAsGuest() async {
    return Success(
      AuthSessionEntity.guest(_localDataSource.readGuestProfile()),
    );
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _remoteDataSource.signOut();
      return const Success(null);
    } on FirebaseException catch (e) {
      return Err(_mapFirebaseException(e));
    } catch (_) {
      return const Err(
        AuthFailure(message: 'Não foi possível encerrar a sessão.'),
      );
    }
  }

  @override
  Future<Result<UserProfileEntity>> updatePreferences({
    AppThemePreference? theme,
    AppDensityPreference? density,
    bool? startMasked,
  }) async {
    try {
      final localProfile = await _localDataSource.savePreferences(
        theme: theme,
        density: density,
        startMasked: startMasked,
      );

      final user = _remoteDataSource.currentUser;
      if (user == null) {
        return Success(localProfile);
      }

      final remoteModel = await _remoteDataSource.updateUserPreferences(
        uid: user.uid,
        theme: theme,
        density: density,
        startMasked: startMasked,
      );
      return Success(remoteModel.toEntity());
    } on FirebaseException catch (e) {
      return Err(_mapFirebaseException(e));
    } catch (_) {
      return const Err(
        FirestoreFailure(
          message: 'Não foi possível salvar suas preferências.',
        ),
      );
    }
  }

  Failure _mapFirebaseException(FirebaseException e) {
    if (e.code == 'permission-denied') {
      return FirestoreFailure(
        message:
            'Permissão negada ao acessar o Firestore. Verifique sua autenticação.',
        code: e.code,
      );
    }
    if (e.code == 'unavailable') {
      return NetworkFailure(
        message: 'Serviço temporariamente indisponível. Seus dados locais foram preservados.',
        code: e.code,
      );
    }
    return FirestoreFailure(
      message: e.message ?? 'Erro ao sincronizar dados com o Firestore.',
      code: e.code,
    );
  }

  String _friendlyFirebaseAuthMessage(String code) {
    return switch (code) {
      'network-request-failed' =>
        'Sem conexão com a internet para autenticar com o Google.',
      'popup-blocked' =>
        'O navegador bloqueou a janela de login. Permita pop-ups e tente novamente.',
      'account-exists-with-different-credential' =>
        'Esta conta já está associada a outro método de login.',
      _ => 'Não foi possível concluir o login com o Google ($code).',
    };
  }
}

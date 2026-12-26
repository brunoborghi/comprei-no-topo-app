import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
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
    this._authClient,
  );

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final CntApiAuthClient _authClient;

  @override
  Stream<AuthSessionEntity> watchAuthSession() {
    return Stream.multi((controller) {
      var revision = 0;
      String? previousUid;
      void revoked() {
        revision++;
        previousUid = null;
        controller.add(
          AuthSessionEntity.guest(_localDataSource.readGuestProfile()),
        );
      }

      _authClient.session.onRevoked = revoked;
      final subscription = _remoteDataSource.authStateChanges().listen(
        (user) async {
          final request = ++revision;
          if (user == null) {
            previousUid = null;
            _authClient.session.invalidate();
            controller.add(
              AuthSessionEntity.guest(_localDataSource.readGuestProfile()),
            );
            return;
          }
          if (user.uid != _remoteDataSource.currentUser?.uid) return;
          final session = _authClient.session;
          final replacing = previousUid != null && previousUid != user.uid;
          previousUid = user.uid;
          session.begin(user.uid);
          if (replacing) {
            controller.add(
              AuthSessionEntity.guest(_localDataSource.readGuestProfile()),
            );
          }
          final result = await getCurrentSession();
          if (request != revision ||
              _remoteDataSource.currentUser?.uid != user.uid) {
            return;
          }
          result.fold(
            onSuccess: controller.add,
            onFailure: (failure) {
              if (failure.code == 'SESSION_CHANGED') return;
              controller.add(
                failure is AuthFailure && failure.isForbidden
                    ? AuthSessionEntity.forbidden(
                        email: user.email,
                        reason: failure.message,
                        profile: _localDataSource.readGuestProfile(),
                      )
                    : AuthSessionEntity.guest(
                        _localDataSource.readGuestProfile(),
                      ),
              );
            },
          );
        },
        onError: (Object error, StackTrace stack) {
          revision++;
          _authClient.session.invalidate();
          controller.addError(error, stack);
        },
        onDone: controller.close,
      );
      controller.onCancel = () {
        revision++;
        if (_authClient.session.onRevoked == revoked) {
          _authClient.session.onRevoked = null;
        }
        return subscription.cancel();
      };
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

      final access = _authClient.session;
      final generation = access.begin(user.uid);
      final verification = await _authClient.verifyBackendAccess();
      bool current() =>
          access.allows(user.uid, generation) &&
          user.uid == verification.profile?.uid &&
          _remoteDataSource.currentUser?.uid == user.uid;
      if (verification.status == CntAuthGateStatus.forbidden) {
        return Err(
          AuthFailure(
            message:
                verification.errorMessage ??
                'Conta não autorizada na allowlist do servidor.',
            isForbidden: true,
            email: verification.email ?? user.email,
            code: verification.code ?? 'EMAIL_NOT_ALLOWLISTED',
          ),
        );
      }
      if (verification.status != CntAuthGateStatus.authorized) {
        return Err(
          AuthFailure(
            message:
                verification.errorMessage ?? 'Sessão expirada ou inválida.',
            code: verification.code ?? 'UNAUTHENTICATED',
          ),
        );
      }

      if (!current()) return _changed();
      final resolution = await _remoteDataSource.fetchOrCreateUserProfile(
        user: user,
        localFallback: _localDataSource.readGuestProfile(),
      );
      if (!current() || resolution.profile.ownerId != user.uid) {
        return _changed();
      }
      return Success(
        AuthSessionEntity(
          mode: AuthSessionMode.authenticated,
          profile: resolution.profile.toEntity().copyWith(
            photoUrl: user.photoURL,
          ),
          hasExistingCloudProfile: resolution.existedBefore,
          backendAuth: verification.profile,
        ),
      );
    } on FirebaseException catch (e) {
      return Err(_mapFirebaseException(e));
    } catch (_) {
      return const Err(
        AuthFailure(message: 'Não foi possível carregar sua sessão atual.'),
      );
    }
  }

  @override
  Future<Result<AuthSessionEntity>> signInWithGoogle() async {
    try {
      final user = await _remoteDataSource.signInWithGoogle();
      if (user.uid != _remoteDataSource.currentUser?.uid) return _changed();
      return await getCurrentSession();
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
      final isCancelled =
          e.code == 'popup-closed-by-user' ||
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
    return const Err(
      AuthFailure(
        message: 'Acesso visitante desativado. Entre com uma conta Google autorizada.',
        code: 'GUEST_DISABLED',
      ),
    );
  }

  Result<AuthSessionEntity> _changed() => const Err(
    AuthFailure(
      message: 'A sessão mudou.',
      code: 'SESSION_CHANGED',
      isCancelled: true,
    ),
  );

  @override
  Future<Result<void>> signOut() async {
    _authClient.session.invalidate();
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
    int? textScale,
    bool? highContrast,
    bool? reduceMotion,
  }) async {
    try {
      final expectedOwner = _remoteDataSource.currentUser?.uid;
      final localProfile = await _localDataSource.savePreferences(
        theme: theme,
        density: density,
        startMasked: startMasked,
        textScale: textScale,
        highContrast: highContrast,
        reduceMotion: reduceMotion,
      );

      final user = _remoteDataSource.currentUser;
      if (user?.uid != expectedOwner) throw StateError("Sessão alterada");
      if (user == null) {
        return Success(localProfile);
      }

      final remoteModel = await _remoteDataSource.updateUserPreferences(
        uid: user.uid,
        theme: theme,
        density: density,
        startMasked: startMasked,
        textScale: textScale,
        highContrast: highContrast,
        reduceMotion: reduceMotion,
      );
      return Success(remoteModel.toEntity().copyWith(photoUrl: user.photoURL));
    } on FirebaseException catch (e) {
      return Err(_mapFirebaseException(e));
    } catch (_) {
      return const Err(
        FirestoreFailure(message: 'Não foi possível salvar suas preferências.'),
      );
    }
  }

  Failure _mapFirebaseException(FirebaseException e) {
    if (e.code == 'permission-denied') {
      return FirestoreFailure(
        message: 'Permissão negada ao acessar o Firestore. Verifique sua autenticação.',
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
      'popup-blocked' => 'O navegador bloqueou a janela de login. Permita pop-ups e tente novamente.',
      'account-exists-with-different-credential' =>
        'Esta conta já está associada a outro método de login.',
      _ => 'Não foi possível concluir o login com o Google ($code).',
    };
  }
}

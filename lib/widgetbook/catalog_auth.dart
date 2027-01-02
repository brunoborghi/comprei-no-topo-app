import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';

/// In-memory auth used only by the isolated Widgetbook catalog.
final class CatalogAuthRepository implements AuthRepository {
  const CatalogAuthRepository();

  static final AuthSessionEntity session = AuthSessionEntity(
    mode: AuthSessionMode.guest,
    profile: UserProfileEntity.guest(),
  );

  @override
  Stream<AuthSessionEntity> watchAuthSession() => Stream.value(session);

  @override
  Future<Result<AuthSessionEntity>> getCurrentSession() async =>
      Success(session);

  @override
  Future<Result<AuthSessionEntity>> signInWithGoogle() async =>
      Success(session);

  @override
  Future<Result<AuthSessionEntity>> continueAsGuest() async => Success(session);

  @override
  Future<Result<void>> signOut() async => const Success(null);

  @override
  Future<Result<UserProfileEntity>> updatePreferences({
    AppThemePreference? theme,
    AppDensityPreference? density,
    bool? startMasked,
    int? textScale,
    bool? highContrast,
    bool? reduceMotion,
    bool? analyticsEnabled,
    bool? analyticsNoticeSeen,
  }) async {
    return Success(session.profile);
  }
}

AuthBloc createCatalogAuthBloc() {
  const repository = CatalogAuthRepository();
  return AuthBloc(
    repository,
    const SignInWithGoogleUseCase(repository),
    const ContinueAsGuestUseCase(repository),
    const SignOutUseCase(repository),
  )..add(const AuthStarted());
}

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';

abstract interface class AuthRepository {
  /// Emits updates whenever Firebase auth state or user profile changes.
  Stream<AuthSessionEntity> watchAuthSession();

  /// Resolves the current session (authenticated cloud user or local guest).
  Future<Result<AuthSessionEntity>> getCurrentSession();

  /// Authenticates with Google (Web popup or Android/iOS native) and hydrates
  /// or initializes `/users/{uid}` in the named Firestore database.
  Future<Result<AuthSessionEntity>> signInWithGoogle();

  /// Enters or stays in local guest mode without forcing cloud login.
  Future<Result<AuthSessionEntity>> continueAsGuest();

  /// Signs out from Firebase/Google and returns safely to local guest mode.
  Future<Result<void>> signOut();

  /// Persists user preferences locally and, when authenticated, to `/users/{uid}`.
  Future<Result<UserProfileEntity>> updatePreferences({
    AppThemePreference? theme,
    AppDensityPreference? density,
    bool? startMasked,
    int? textScale,
    bool? highContrast,
    bool? reduceMotion,
    bool? analyticsEnabled,
    bool? analyticsNoticeSeen,
  });
}

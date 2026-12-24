import 'package:comprei_no_topo_app/app/auth_profile_sync.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final profile = UserProfileEntity(
    ownerId: 'uid_42',
    displayName: 'Bruno',
    email: 'bruno@compreinotopo.app',
    initials: 'BR',
    theme: AppThemePreference.light,
    density: AppDensityPreference.confortavel,
    startMasked: false,
    textScale: 100,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
  );

  final authenticated = AuthState(
    status: AuthStatus.authenticated,
    session: AuthSessionEntity(
      mode: AuthSessionMode.authenticated,
      profile: profile,
      hasExistingCloudProfile: true,
    ),
  );

  test('a theme save cannot hydrate the session mask again', () {
    final saved = authenticated.copyWith(
      session: AuthSessionEntity(
        mode: AuthSessionMode.authenticated,
        profile: profile.copyWith(theme: AppThemePreference.dark),
        hasExistingCloudProfile: true,
      ),
    );
    for (final pair in [(authenticated, saved), (saved, authenticated)]) {
      expect(shouldApplyAuthenticatedPreferences(pair.$1, pair.$2), isTrue);
      expect(shouldHydrateAuthenticatedProfile(pair.$1, pair.$2), isFalse);
    }
    expect(
      shouldHydrateAuthenticatedProfile(AuthState.initial(), saved),
      isTrue,
    );
  });

  test('preference error does not rehydrate the previous cloud profile', () {
    final failed = authenticated.copyWith(
      errorMessage: 'Permissão negada ao acessar o Firestore. Verifique sua autenticação.',
    );

    expect(shouldHydrateAuthenticatedProfile(authenticated, failed), isFalse);
    expect(shouldApplyAuthenticatedPreferences(authenticated, failed), isFalse);
  });

  test(
    'successful preference save applies the new profile without resubscribing',
    () {
      final saved = authenticated.copyWith(
        session: AuthSessionEntity(
          mode: AuthSessionMode.authenticated,
          profile: profile.copyWith(textScale: 150, highContrast: true),
          hasExistingCloudProfile: true,
        ),
      );

      expect(shouldHydrateAuthenticatedProfile(authenticated, saved), isFalse);
      expect(shouldApplyAuthenticatedPreferences(authenticated, saved), isTrue);
    },
  );
}

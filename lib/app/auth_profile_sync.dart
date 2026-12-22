import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';

/// Profile hydration and portfolio subscription follow identity changes only.
/// A preference error must not re-apply the previous cloud profile.
bool shouldHydrateAuthenticatedProfile(AuthState previous, AuthState current) {
  if (!current.isAuthenticated) return false;
  return previous.session.profile.ownerId != current.session.profile.ownerId ||
      previous.isAuthenticated != current.isAuthenticated;
}

/// Preference writes update the in-memory profile after a successful save.
/// Theme, privacy and accessibility follow that profile without resubscribing
/// the portfolio.
bool shouldApplyAuthenticatedPreferences(AuthState previous, AuthState current) {
  if (!current.isAuthenticated) return false;
  if (shouldHydrateAuthenticatedProfile(previous, current)) return false;
  final before = previous.session.profile;
  final after = current.session.profile;
  return before.theme != after.theme ||
      before.density != after.density ||
      before.startMasked != after.startMasked ||
      before.textScale != after.textScale ||
      before.highContrast != after.highContrast ||
      before.reduceMotion != after.reduceMotion;
}

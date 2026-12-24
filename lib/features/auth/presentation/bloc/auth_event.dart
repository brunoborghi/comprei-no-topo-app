import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class AuthSignInWithGoogleRequested extends AuthEvent {
  const AuthSignInWithGoogleRequested();
}

final class AuthContinueAsGuestRequested extends AuthEvent {
  const AuthContinueAsGuestRequested();
}

final class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

final class AuthErrorDismissed extends AuthEvent {
  const AuthErrorDismissed();
}

final class AuthPreferencesRequested extends AuthEvent {
  const AuthPreferencesRequested({
    this.ownerId,
    this.theme,
    this.density,
    this.startMasked,
    this.textScale,
    this.highContrast,
    this.reduceMotion,
  });

  final String? ownerId;
  final AppThemePreference? theme;
  final AppDensityPreference? density;
  final bool? startMasked;
  final int? textScale;
  final bool? highContrast;
  final bool? reduceMotion;

  @override
  List<Object?> get props => [
    ownerId,
    theme,
    density,
    startMasked,
    textScale,
    highContrast,
    reduceMotion,
  ];
}

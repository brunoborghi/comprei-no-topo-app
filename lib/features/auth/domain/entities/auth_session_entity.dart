import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:equatable/equatable.dart';

enum AuthSessionMode { guest, authenticated }

/// Active authentication session state exposed by the Auth domain.
final class AuthSessionEntity extends Equatable {
  const AuthSessionEntity({
    required this.mode,
    required this.profile,
    this.hasExistingCloudProfile = false,
  });

  factory AuthSessionEntity.guest([UserProfileEntity? profile]) {
    return AuthSessionEntity(
      mode: AuthSessionMode.guest,
      profile: profile ?? UserProfileEntity.guest(),
      hasExistingCloudProfile: false,
    );
  }

  final AuthSessionMode mode;
  final UserProfileEntity profile;
  final bool hasExistingCloudProfile;

  bool get isAuthenticated => mode == AuthSessionMode.authenticated;
  bool get isGuest => mode == AuthSessionMode.guest;

  @override
  List<Object?> get props => [mode, profile, hasExistingCloudProfile];
}

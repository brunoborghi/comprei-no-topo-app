import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_user_identity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:equatable/equatable.dart';

enum AuthSessionMode { guest, authenticated, forbidden }

/// Active authentication session state exposed by the Auth domain.
final class AuthSessionEntity extends Equatable {
  const AuthSessionEntity({
    required this.mode,
    required this.profile,
    this.hasExistingCloudProfile = false,
    this.backendAuth,
    this.forbiddenEmail,
    this.forbiddenReason,
  });

  factory AuthSessionEntity.guest([UserProfileEntity? profile]) {
    return AuthSessionEntity(
      mode: AuthSessionMode.guest,
      profile: profile ?? UserProfileEntity.guest(),
      hasExistingCloudProfile: false,
    );
  }

  factory AuthSessionEntity.forbidden({
    required String? email,
    required String reason,
    UserProfileEntity? profile,
  }) {
    return AuthSessionEntity(
      mode: AuthSessionMode.forbidden,
      profile: profile ?? UserProfileEntity.guest(),
      hasExistingCloudProfile: false,
      forbiddenEmail: email,
      forbiddenReason: reason,
    );
  }

  final AuthSessionMode mode;
  final UserProfileEntity profile;
  final bool hasExistingCloudProfile;
  final AuthUserIdentity? backendAuth;
  final String? forbiddenEmail;
  final String? forbiddenReason;

  bool get isAuthenticated => mode == AuthSessionMode.authenticated;
  bool get isGuest => mode == AuthSessionMode.guest;
  bool get isForbidden => mode == AuthSessionMode.forbidden;
  List<String> get roles => backendAuth?.roles ?? const ['investor'];
  bool get isAdmin => backendAuth?.isAdmin ?? false;

  @override
  List<Object?> get props => [
        mode,
        profile,
        hasExistingCloudProfile,
        backendAuth,
        forbiddenEmail,
        forbiddenReason,
      ];
}

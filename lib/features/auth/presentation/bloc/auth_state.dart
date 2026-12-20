import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:equatable/equatable.dart';

enum AuthStatus {
  initial,
  loading,
  guest,
  authenticated,
  authenticating,
  forbidden,
}

final class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    required this.session,
    this.errorMessage,
  });

  factory AuthState.initial() => AuthState(
        status: AuthStatus.initial,
        session: AuthSessionEntity.guest(),
      );

  final AuthStatus status;
  final AuthSessionEntity session;
  final String? errorMessage;

  bool get isAuthenticated => session.isAuthenticated;
  bool get isGuest => session.isGuest;
  bool get isForbidden =>
      status == AuthStatus.forbidden || session.isForbidden;
  bool get isBusy =>
      status == AuthStatus.loading || status == AuthStatus.authenticating;
  List<String> get roles => session.roles;
  bool get isAdmin => session.isAdmin;

  AuthState copyWith({
    AuthStatus? status,
    AuthSessionEntity? session,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: session ?? this.session,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, session, errorMessage];
}

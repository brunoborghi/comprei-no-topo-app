import 'package:equatable/equatable.dart';

/// Pure-domain authenticated investor identity resolved by the backend auth gate.
class AuthUserIdentity extends Equatable {
  const AuthUserIdentity({
    required this.uid,
    required this.email,
    required this.name,
    required this.authProvider,
    required this.serverRuntime,
    required this.serverVersion,
    required this.scalarUrl,
    this.picture,
    this.scopes = const [],
    this.roles = const ['investor'],
    this.isAdmin = false,
  });

  final String uid;
  final String email;
  final String name;
  final String? picture;
  final String authProvider;
  final List<String> scopes;
  final List<String> roles;
  final bool isAdmin;
  final String serverRuntime;
  final String serverVersion;
  final String scalarUrl;

  @override
  List<Object?> get props => [
    uid,
    email,
    name,
    picture,
    authProvider,
    scopes,
    roles,
    isAdmin,
    serverRuntime,
    serverVersion,
    scalarUrl,
  ];
}

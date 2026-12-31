import 'package:equatable/equatable.dart';

final class AccessEntry extends Equatable {
  const AccessEntry({required this.email, required this.fromDeploy});

  final String email;

  /// Definido no deploy: a plataforma não remove.
  final bool fromDeploy;

  @override
  List<Object?> get props => [email, fromDeploy];
}

final class AccessLists extends Equatable {
  const AccessLists({
    required this.revision,
    required this.allowed,
    required this.admins,
    required this.takesEffect,
    required this.tokenLifetime,
    this.updatedBy,
    this.updatedAt,
  });

  final int revision;
  final List<AccessEntry> allowed, admins;

  /// Em quanto tempo a saída de alguém vale.
  final Duration takesEffect;

  /// Quanto ainda dura o acesso já emitido.
  final Duration tokenLifetime;
  final String? updatedBy;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    revision,
    allowed,
    admins,
    takesEffect,
    tokenLifetime,
    updatedBy,
    updatedAt,
  ];
}

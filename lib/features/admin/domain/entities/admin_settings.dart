import 'package:equatable/equatable.dart';

/// `unknown` é um tipo que esta versão do app não sabe editar.
enum SettingType { int, bool, decimal, text, choice, time, list, unknown }

/// De onde vem o valor em uso.
enum SettingOrigin { platform, env, standard }

/// Uma chave do catálogo da API. Os valores são `num`, `bool`, `String` ou
/// `List<String>`, conforme [type].
final class AdminSetting extends Equatable {
  const AdminSetting({
    required this.key,
    required this.group,
    required this.type,
    required this.value,
    required this.defaultValue,
    required this.origin,
    this.min,
    this.max,
    this.choices = const [],
    this.usedByApp = false,
    this.updatedBy,
    this.updatedAt,
  });

  final String key;
  final String group;
  final SettingType type;
  final Object value;
  final Object defaultValue;

  /// Do número, ou da quantidade de itens de uma lista.
  final double? min, max;
  final List<String> choices;
  final SettingOrigin origin;

  /// A chave também chega ao app, e não só ao servidor.
  final bool usedByApp;
  final String? updatedBy;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    key,
    group,
    type,
    value,
    defaultValue,
    min,
    max,
    choices,
    origin,
    usedByApp,
    updatedBy,
    updatedAt,
  ];
}

final class AdminSettings extends Equatable {
  const AdminSettings({
    required this.revision,
    required this.settings,
    this.fromDeploy = false,
  });

  final int revision;
  final List<AdminSetting> settings;

  /// O deploy ignora a plataforma: os valores são só para leitura.
  final bool fromDeploy;

  @override
  List<Object?> get props => [revision, settings, fromDeploy];
}

/// Nulo é a chave sem valor da plataforma.
final class SettingChange extends Equatable {
  const SettingChange({required this.key, this.before, this.after});

  final String key;
  final Object? before, after;

  @override
  List<Object?> get props => [key, before, after];
}

final class SettingsRevision extends Equatable {
  const SettingsRevision({
    required this.revision,
    required this.changes,
    this.updatedBy,
    this.updatedAt,
  });

  final int revision;
  final List<SettingChange> changes;
  final String? updatedBy;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [revision, changes, updatedBy, updatedAt];
}

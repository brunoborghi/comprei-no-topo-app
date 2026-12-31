import 'package:comprei_no_topo_app/core/network/json_values.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/access_lists.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/platform_usage.dart';

/// `num`, `bool`, `String` ou `List<String>`. Outra forma é nula.
Object? settingValue(Object? raw) => switch (raw) {
  num() || bool() || String() => raw,
  List() when raw.every((item) => item is String) => List<String>.unmodifiable(
    raw,
  ),
  _ => null,
};

AdminSettings adminSettingsFromJson(Map<String, Object?> json) => AdminSettings(
  revision: _requiredCount(json['revision'], 'revision'),
  fromDeploy: json['source'] == 'env',
  settings: List.unmodifiable(
    _requiredRows(json['settings'], 'settings').map(_setting),
  ),
);

AdminSetting _setting(Map<String, Object?> json) => AdminSetting(
  key: requiredText(json['key'], 'key'),
  group: jsonText(json['group']) ?? '',
  type: switch (json['type']) {
    'int' => SettingType.int,
    'bool' => SettingType.bool,
    'decimal' => SettingType.decimal,
    'text' => SettingType.text,
    'choice' => SettingType.choice,
    'time' => SettingType.time,
    'list' => SettingType.list,
    _ => SettingType.unknown,
  },
  // Uma forma nova da API ainda aparece, como texto e sem edição.
  value: settingValue(json['value']) ?? '${json['value']}',
  defaultValue: settingValue(json['default']) ?? '${json['default']}',
  min: jsonNumber(json['min']),
  max: jsonNumber(json['max']),
  choices: List.unmodifiable(jsonTexts(json['choices'])),
  origin: switch (json['origin']) {
    'platform' => SettingOrigin.platform,
    'env' => SettingOrigin.env,
    _ => SettingOrigin.standard,
  },
  usedByApp: json['audience'] == 'client',
  updatedBy: jsonText(json['updatedBy']),
  updatedAt: jsonDate(json['updatedAt']),
);

List<SettingsRevision> settingsHistoryFromJson(Map<String, Object?> json) =>
    List.unmodifiable(
      _requiredRows(json['revisions'], 'revisions').map(
        (row) => SettingsRevision(
          revision: _requiredCount(row['revision'], 'revision'),
          updatedBy: jsonText(row['updatedBy']),
          updatedAt: jsonDate(row['updatedAt']),
          changes: List.unmodifiable(
            jsonRows(row['changes']).map(
              (change) => SettingChange(
                key: requiredText(change['key'], 'key'),
                before: settingValue(change['before']),
                after: settingValue(change['after']),
              ),
            ),
          ),
        ),
      ),
    );

BrapiUsage brapiUsageFromJson(Map<String, Object?> json) => BrapiUsage(
  days: List.unmodifiable(_requiredRows(json['days'], 'days').map(_usageDay)),
  today: json['today'] == null ? null : _usageDay(jsonMap(json['today'])),
  monthRemaining: jsonCount(json['monthRemaining']),
  monthLimit: jsonCount(json['monthLimit']),
  monthReset: jsonText(json['monthReset']),
  timezone: requiredText(json['timezone'], 'timezone'),
);

UsageDay _usageDay(Map<String, Object?> json) => UsageDay(
  day: requiredDate(json['day'], 'day'),
  sent: _byClass(json['sent']),
  refused: _byClass(json['refused']),
  total: jsonCount(json['total']),
  budget: jsonCount(json['budget']),
  pausedMinutes: jsonCount(json['pausedMinutes']),
  monthRemaining: jsonCount(json['monthRemaining']),
  monthLimit: jsonCount(json['monthLimit']),
);

UsageByClass? _byClass(Object? raw) {
  if (raw is! Map) return null;
  return UsageByClass(
    quote: jsonCount(raw['quote']),
    history: jsonCount(raw['history']),
    events: jsonCount(raw['events']),
    profile: jsonCount(raw['profile']),
    detail: jsonCount(raw['detail']),
  );
}

AiUsage aiUsageFromJson(Map<String, Object?> json) => AiUsage(
  timezone: requiredText(json['timezone'], 'timezone'),
  days: List.unmodifiable(
    _requiredRows(json['days'], 'days').map(
      (day) => AiUsageDay(
        day: requiredDate(day['day'], 'day'),
        entries: List.unmodifiable(
          jsonRows(day['entries']).map(
            (entry) => AiUsageEntry(
              route: requiredText(entry['route'], 'route'),
              model: requiredText(entry['model'], 'model'),
              calls: _requiredCount(entry['calls'], 'calls'),
              fallbacks: _requiredCount(entry['fallbacks'], 'fallbacks'),
              failures: _requiredCount(entry['failures'], 'failures'),
              promptTokens: jsonCount(entry['promptTokens']),
              outputTokens: jsonCount(entry['outputTokens']),
            ),
          ),
        ),
      ),
    ),
  ),
);

AccessLists accessListsFromJson(Map<String, Object?> json) {
  List<AccessEntry> entries(String field) => List.unmodifiable(
    _requiredRows(json[field], field).map(
      (row) => AccessEntry(
        email: requiredText(row['email'], 'email'),
        // Origem desconhecida fica travada, como a do deploy.
        fromDeploy: row['origin'] != 'platform',
      ),
    ),
  );
  return AccessLists(
    revision: _requiredCount(json['revision'], 'revision'),
    allowed: entries('allowed'),
    admins: entries('admins'),
    takesEffect: Duration(
      seconds: _requiredCount(json['takesEffectSeconds'], 'takesEffectSeconds'),
    ),
    tokenLifetime: Duration(
      seconds: _requiredCount(
        json['tokenLifetimeSeconds'],
        'tokenLifetimeSeconds',
      ),
    ),
    updatedBy: jsonText(json['updatedBy']),
    updatedAt: jsonDate(json['updatedAt']),
  );
}

int _requiredCount(Object? raw, String field) =>
    jsonCount(raw) ?? (throw FormatException('Número ausente: $field'));

/// Lista ausente é resposta quebrada, não lista vazia.
List<Map<String, Object?>> _requiredRows(Object? raw, String field) =>
    raw is List
    ? jsonRows(raw)
    : throw FormatException('Lista ausente: $field');

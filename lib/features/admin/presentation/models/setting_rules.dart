import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/admin_setting_labels.dart';

final _clock = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');
final _symbol = RegExp(r'^[A-Z0-9^=.\-]{1,16}$');
final _model = RegExp(r'^gemini-[a-z0-9.\-]{1,56}$');
final _query = RegExp(r'^[\p{L}\p{N} \-]{1,80}$', unicode: true);

bool _isDay(String text) {
  if (!_day.hasMatch(text)) return false;
  final date = DateTime.tryParse(text);
  // 30 de fevereiro vira março sem reclamar.
  return date != null &&
      date.month == int.parse(text.substring(5, 7)) &&
      date.day == int.parse(text.substring(8));
}

/// A forma do texto, ou de cada item. O app só confere a das chaves que
/// conhece: nas outras, quem decide é o servidor.
bool _accepts(AdminSetting setting, String text) {
  if (setting.choices.isNotEmpty) return setting.choices.contains(text);
  if (setting.type == SettingType.time) return _clock.hasMatch(text);
  final key = setting.key;
  if (isDateList(key)) return _isDay(text);
  return switch (key) {
    'ai.primaryModel' || 'ai.fallbackModel' => _model.hasMatch(text),
    'lists.newsQueries' => _query.hasMatch(text) && text.trim().isNotEmpty,
    'lists.defaultStrip' ||
    'lists.highlights' ||
    'lists.discovery' => _symbol.hasMatch(text),
    _ => text.isNotEmpty,
  };
}

/// O que o servidor recusaria em [value], com os mesmos códigos. Nulo, está
/// aceito. É conferência antecipada: a palavra final é da API.
RefusedField? settingProblem(AdminSetting setting, Object? value) {
  RefusedField refuse(String code) => RefusedField(
    key: setting.key,
    code: code,
    min: setting.min,
    max: setting.max,
  );
  final AdminSetting(:min, :max) = setting;
  switch (setting.type) {
    case SettingType.bool:
      return value is bool ? null : refuse('wrong_type');
    case SettingType.int || SettingType.decimal:
      if (value is! num || !value.isFinite) return refuse('wrong_type');
      if (setting.type == SettingType.int && value != value.roundToDouble()) {
        return refuse('wrong_type');
      }
      final scaled = value * 10000;
      if ((scaled - scaled.roundToDouble()).abs() > 1e-6) {
        return refuse('bad_format');
      }
      if (min != null &&
          value < min &&
          !(value == 0 && zeroTurnsOff(setting.key))) {
        return refuse('below_min');
      }
      return max != null && value > max ? refuse('above_max') : null;
    case SettingType.list:
      if (value is! List<String>) return refuse('wrong_type');
      final items = value.toSet();
      if (max != null && items.length > max) return refuse('too_many');
      if (min != null && items.length < min) return refuse('below_min');
      return items.every((item) => _accepts(setting, item))
          ? null
          : refuse('bad_format');
    case SettingType.text || SettingType.choice || SettingType.time:
      if (value is! String) return refuse('wrong_type');
      return _accepts(setting, value) ? null : refuse('bad_format');
    case SettingType.unknown:
      return refuse('wrong_type');
  }
}

/// As pendentes que contradizem outra chave. Uma volta ao padrão fica para o
/// servidor: o deploy pode ter outro valor, que esta tela não conhece.
Map<String, RefusedField> crossProblems(
  AdminSettings data,
  Map<String, Object?> pending,
) {
  final values = {
    for (final setting in data.settings) setting.key: setting.value,
    ...pending,
  };
  final limits = {for (final setting in data.settings) setting.key: setting};
  final problems = <String, RefusedField>{};
  void refuse(String key, {num? min, num? max}) {
    if (!pending.containsKey(key)) return;
    problems[key] = RefusedField(
      key: key,
      code: 'cross_check',
      min: min?.toDouble() ?? limits[key]?.min,
      max: max?.toDouble() ?? limits[key]?.max,
    );
  }

  final daily = values['brapi.dailyBudget'];
  final quotes = values['brapi.quoteDailyBudget'];
  if (daily is num && quotes is num && quotes > daily) {
    refuse('brapi.dailyBudget', min: quotes);
    refuse('brapi.quoteDailyBudget', max: daily);
  }
  for (final market in const ['session.b3', 'session.us']) {
    final open = values['$market.open'], close = values['$market.close'];
    if (open is String && close is String && close.compareTo(open) <= 0) {
      refuse('$market.open');
      refuse('$market.close');
    }
  }
  return problems;
}

/// Verdadeiro quando os dois valores são o mesmo para o servidor.
bool sameSetting(Object? a, Object? b) => a is List && b is List
    ? a.length == b.length &&
          Iterable<int>.generate(a.length).every((i) => a[i] == b[i])
    : a == b;

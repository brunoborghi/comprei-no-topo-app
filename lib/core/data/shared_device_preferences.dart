import 'package:comprei_no_topo_app/core/preferences/app_density_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: DevicePreferences)
final class SharedDevicePreferences implements DevicePreferences {
  const SharedDevicePreferences(this._store);

  final SharedPreferences _store;
  static const _theme = 'comprei_no_topo_theme_mode';
  static const _mask = 'comprei_no_topo_privacy_masked';
  static const _page = 'comprei_no_topo_page_size';
  static const _scale = 'comprei_no_topo_text_scale';
  static const _contrast = 'comprei_no_topo_high_contrast';
  static const _motion = 'comprei_no_topo_reduce_motion';
  static const _density = 'comprei_no_topo_density_mode';
  static const _playful = 'comprei_no_topo_playful_tone';
  static const _readings = 'comprei_no_topo_chart_readings';
  static const _lens = 'comprei_no_topo_lens';
  static const _bench = 'comprei_no_topo_bench';
  static const _wealth = 'comprei_no_topo_wealth_period';
  static const _sidebar = 'comprei_no_topo_sidebar_collapsed';
  static const _moments = 'comprei_no_topo_moments';
  static const _journey = 'comprei_no_topo_journey_seen';

  static const _returning = 'landing.returning';

  static String _layout(String ownerId) => 'comprei_no_topo_layout_$ownerId';

  /// Os mais recentes bastam: um evento antigo não volta a ser disparado.
  static const _seenLimit = 200;

  T? _value<T>(String key) {
    final value = _store.get(key);
    return value is T ? value : null;
  }

  @override
  bool get lightTheme => _value<String>(_theme) == 'light';

  @override
  bool get masked => _value<bool>(_mask) ?? _store.containsKey(_mask);

  @override
  int get pageSize => DevicePreferences.validPageSize(_value<int>(_page));

  @override
  int get textScale => DevicePreferences.validScale(_value<int>(_scale));

  @override
  bool get highContrast => _value<bool>(_contrast) ?? false;

  @override
  bool get reduceMotion => _value<bool>(_motion) ?? false;

  @override
  AppDensityPreference get density =>
      AppDensityPreference.fromContract(_value<String>(_density));

  @override
  bool get playfulTone => _value<bool>(_playful) ?? false;

  @override
  bool get chartReadings => _value<bool>(_readings) ?? false;

  @override
  CntLens get lens => CntLens.fromStored(_value<String>(_lens));

  @override
  bool get bench => _value<bool>(_bench) ?? false;

  static String _columns(CntLens lens) => '${_bench}_columns_${lens.value}';

  @override
  List<String>? benchColumns(CntLens lens) =>
      _value<List<Object?>>(_columns(lens))?.whereType<String>().toList();

  @override
  String? get wealthPeriod => _value<String>(_wealth);

  @override
  bool get sidebarCollapsed => _value<bool>(_sidebar) ?? false;

  @override
  Future<void> setLightTheme(bool light) =>
      _store.setString(_theme, light ? 'light' : 'dark');

  @override
  Future<void> setMasked(bool masked) => _store.setBool(_mask, masked);

  @override
  Future<void> setPageSize(int size) =>
      _store.setInt(_page, DevicePreferences.validPageSize(size));

  @override
  Future<void> setTextScale(int scale) =>
      _store.setInt(_scale, DevicePreferences.validScale(scale));

  @override
  Future<void> setHighContrast(bool enabled) =>
      _store.setBool(_contrast, enabled);

  @override
  Future<void> setReduceMotion(bool enabled) =>
      _store.setBool(_motion, enabled);

  @override
  Future<void> setDensity(AppDensityPreference density) =>
      _store.setString(_density, density.value);

  @override
  Future<void> setPlayfulTone(bool enabled) =>
      _store.setBool(_playful, enabled);

  @override
  Future<void> setChartReadings(bool enabled) =>
      _store.setBool(_readings, enabled);

  @override
  Future<void> setLens(CntLens lens) => _store.setString(_lens, lens.value);

  @override
  Future<void> setBench(bool enabled) => _store.setBool(_bench, enabled);

  @override
  Future<void> setBenchColumns(CntLens lens, List<String>? columns) =>
      columns == null
      ? _store.remove(_columns(lens))
      : _store.setStringList(_columns(lens), columns);

  @override
  Future<void> setWealthPeriod(String period) =>
      _store.setString(_wealth, period);

  @override
  Future<void> setSidebarCollapsed(bool collapsed) =>
      _store.setBool(_sidebar, collapsed);

  List<String> _list(String key) =>
      (_value<List<Object?>>(key) ?? const []).whereType<String>().toList();

  /// Guarda [entry] por último. Acima do limite, saem os mais antigos.
  Future<void> _remember(String key, String entry) {
    final seen = _list(key)
      ..remove(entry)
      ..add(entry);
    final extra = seen.length - _seenLimit;
    return _store.setStringList(key, extra > 0 ? seen.sublist(extra) : seen);
  }

  @override
  bool momentSeen(String event) => _list(_moments).contains(event);

  @override
  Future<void> markMomentSeen(String event) => _remember(_moments, event);

  @override
  Set<String> journeySeen(String ownerId) {
    final prefix = '$ownerId/';
    return {
      for (final entry in _list(_journey))
        if (entry.startsWith(prefix)) entry.substring(prefix.length),
    };
  }

  @override
  Future<void> markJourneySeen(String ownerId, String id) =>
      _remember(_journey, '$ownerId/$id');

  @override
  bool get returning => _value<bool>(_returning) ?? false;

  @override
  Future<void> markReturning() => _store.setBool(_returning, true);

  @override
  String? layout(String ownerId) => _value<String>(_layout(ownerId));

  @override
  Future<void> setLayout(String ownerId, String? json) => json == null
      ? _store.remove(_layout(ownerId))
      : _store.setString(_layout(ownerId), json);
}

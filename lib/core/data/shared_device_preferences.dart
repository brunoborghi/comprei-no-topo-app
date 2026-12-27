import 'package:comprei_no_topo_app/core/preferences/app_density_preference.dart';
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
}

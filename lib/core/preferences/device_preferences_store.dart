import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction for lightweight device key-value preferences, keeping
/// `package:shared_preferences` out of feature presentation/BLoC layers.
abstract interface class DevicePreferencesStore {
  String? getString(String key);
  Future<bool> setString(String key, String value);
  List<String>? getStringList(String key);
  Future<bool> setStringList(String key, List<String> value);
}

@LazySingleton(as: DevicePreferencesStore)
final class SharedPreferencesDeviceStore implements DevicePreferencesStore {
  SharedPreferencesDeviceStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  List<String>? getStringList(String key) => _prefs.getStringList(key);

  @override
  Future<bool> setStringList(String key, List<String> value) =>
      _prefs.setStringList(key, value);
}

Future<DevicePreferencesStore> resolveDevicePreferencesStore(
  DevicePreferencesStore? injected,
) async =>
    injected ??
    SharedPreferencesDeviceStore(await SharedPreferences.getInstance());


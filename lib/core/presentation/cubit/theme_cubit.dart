import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Manages global theme switching between `Obsidian Escuro` (default) and `Editorial Claro`.
@lazySingleton
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._prefs)
    : super(_prefs.lightTheme ? ThemeMode.light : ThemeMode.dark);

  final DevicePreferences _prefs;

  bool get isDark => state == ThemeMode.dark;

  String get contractValue => state == ThemeMode.light ? 'light' : 'dark';

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state == mode) return;
    emit(mode);
    await _prefs.setLightTheme(mode == ThemeMode.light);
  }

  Future<void> toggleTheme() =>
      setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);

  /// Syncs theme from `UserProfileEntity.theme` (`'dark'` | `'light'`).
  Future<void> syncFromProfile(String themeValue) =>
      setThemeMode(themeValue == 'light' ? ThemeMode.light : ThemeMode.dark);
}

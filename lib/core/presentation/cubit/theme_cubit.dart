import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages global theme switching between `Obsidian Escuro` (default) and `Editorial Claro`.
@lazySingleton
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._prefs) : super(_readInitialTheme(_prefs));

  static const String storageKey = 'comprei_no_topo_theme_mode';

  final SharedPreferences _prefs;

  static ThemeMode _readInitialTheme(SharedPreferences prefs) {
    final stored = prefs.getString(storageKey);
    return stored == 'light' ? ThemeMode.light : ThemeMode.dark;
  }

  bool get isDark => state == ThemeMode.dark;

  String get contractValue => state == ThemeMode.light ? 'light' : 'dark';

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state == mode) return;
    emit(mode);
    await _prefs.setString(
      storageKey,
      mode == ThemeMode.light ? 'light' : 'dark',
    );
  }

  Future<void> toggleTheme() =>
      setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);

  /// Syncs theme from Firestore `UserProfileEntity.theme` (`'dark'` | `'light'`).
  Future<void> syncFromProfile(String themeValue) =>
      setThemeMode(themeValue == 'light' ? ThemeMode.light : ThemeMode.dark);
}

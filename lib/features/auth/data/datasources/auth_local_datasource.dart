import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:injectable/injectable.dart';

abstract interface class AuthLocalDataSource {
  UserProfileEntity readGuestProfile();
  Future<UserProfileEntity> savePreferences({
    AppThemePreference? theme,
    AppDensityPreference? density,
    bool? startMasked,
    int? textScale,
    bool? highContrast,
    bool? reduceMotion,
  });
}

@LazySingleton(as: AuthLocalDataSource)
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._prefs);

  final DevicePreferences _prefs;

  @override
  UserProfileEntity readGuestProfile() => UserProfileEntity.guest(
    theme: _prefs.lightTheme
        ? AppThemePreference.light
        : AppThemePreference.dark,
    density: _prefs.density,
    startMasked: _prefs.masked,
    textScale: _prefs.textScale,
    highContrast: _prefs.highContrast,
    reduceMotion: _prefs.reduceMotion,
  );

  @override
  Future<UserProfileEntity> savePreferences({
    AppThemePreference? theme,
    AppDensityPreference? density,
    bool? startMasked,
    int? textScale,
    bool? highContrast,
    bool? reduceMotion,
  }) async {
    if (theme != null) {
      await _prefs.setLightTheme(theme == AppThemePreference.light);
    }
    if (density != null) await _prefs.setDensity(density);
    if (startMasked != null) await _prefs.setMasked(startMasked);
    if (textScale != null) await _prefs.setTextScale(textScale);
    if (highContrast != null) await _prefs.setHighContrast(highContrast);
    if (reduceMotion != null) await _prefs.setReduceMotion(reduceMotion);
    return readGuestProfile();
  }
}

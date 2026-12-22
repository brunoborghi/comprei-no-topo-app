import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  static const String densityStorageKey = 'comprei_no_topo_density_mode';

  final SharedPreferences _prefs;

  @override
  UserProfileEntity readGuestProfile() {
    final theme = AppThemePreference.fromContract(
      _prefs.getString(ThemeCubit.storageKey),
    );
    final density = AppDensityPreference.fromContract(
      _prefs.getString(densityStorageKey),
    );
    final startMasked = _prefs.getBool(PrivacyCubit.storageKey) ?? false;
    final storedScale = _prefs.getInt(A11yCubit.textScaleKey) ?? 100;
    final textScale = A11yState.textScaleSteps.contains(storedScale)
        ? storedScale
        : 100;

    return UserProfileEntity.guest(
      theme: theme,
      density: density,
      startMasked: startMasked,
      textScale: textScale,
      highContrast: _prefs.getBool(A11yCubit.highContrastKey) ?? false,
      reduceMotion: _prefs.getBool(A11yCubit.reduceMotionKey) ?? false,
    );
  }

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
      await _prefs.setString(ThemeCubit.storageKey, theme.value);
    }
    if (density != null) {
      await _prefs.setString(densityStorageKey, density.value);
    }
    if (startMasked != null) {
      await _prefs.setBool(PrivacyCubit.storageKey, startMasked);
    }
    if (textScale != null) {
      final next = A11yState.textScaleSteps.contains(textScale)
          ? textScale
          : 100;
      await _prefs.setInt(A11yCubit.textScaleKey, next);
    }
    if (highContrast != null) {
      await _prefs.setBool(A11yCubit.highContrastKey, highContrast);
    }
    if (reduceMotion != null) {
      await _prefs.setBool(A11yCubit.reduceMotionKey, reduceMotion);
    }
    return readGuestProfile();
  }
}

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

    return UserProfileEntity.guest(
      theme: theme,
      density: density,
      startMasked: startMasked,
    );
  }

  @override
  Future<UserProfileEntity> savePreferences({
    AppThemePreference? theme,
    AppDensityPreference? density,
    bool? startMasked,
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
    return readGuestProfile();
  }
}

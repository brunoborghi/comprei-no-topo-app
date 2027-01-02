import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/repositories/auth_repository.dart';

class UpdateUserPreferencesUseCase {
  const UpdateUserPreferencesUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UserProfileEntity>> call({
    AppThemePreference? theme,
    AppDensityPreference? density,
    bool? startMasked,
    int? textScale,
    bool? highContrast,
    bool? reduceMotion,
    bool? analyticsEnabled,
    bool? analyticsNoticeSeen,
  }) {
    return _repository.updatePreferences(
      theme: theme,
      density: density,
      startMasked: startMasked,
      textScale: textScale,
      highContrast: highContrast,
      reduceMotion: reduceMotion,
      analyticsEnabled: analyticsEnabled,
      analyticsNoticeSeen: analyticsNoticeSeen,
    );
  }
}

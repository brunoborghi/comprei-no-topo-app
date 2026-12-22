import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class A11yState extends Equatable {
  const A11yState({
    this.textScale = 100,
    this.highContrast = false,
    this.reduceMotion = false,
    this.density = AppDensityPreference.confortavel,
  });

  static const List<int> textScaleSteps = [100, 115, 130, 150, 200];

  final int textScale;
  final bool highContrast;
  final bool reduceMotion;
  final AppDensityPreference density;

  double get userTextScaleFactor => textScale / 100;

  A11yState copyWith({
    int? textScale,
    bool? highContrast,
    bool? reduceMotion,
    AppDensityPreference? density,
  }) {
    return A11yState(
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      density: density ?? this.density,
    );
  }

  @override
  List<Object?> get props => [textScale, highContrast, reduceMotion, density];
}

@lazySingleton
class A11yCubit extends Cubit<A11yState> {
  A11yCubit(this._prefs) : super(_read(_prefs));

  static const String textScaleKey = 'comprei_no_topo_text_scale';
  static const String highContrastKey = 'comprei_no_topo_high_contrast';
  static const String reduceMotionKey = 'comprei_no_topo_reduce_motion';
  static const String densityKey = 'comprei_no_topo_density_mode';

  final SharedPreferences _prefs;

  static A11yState _read(SharedPreferences prefs) {
    final storedScale = prefs.getInt(textScaleKey) ?? 100;
    final scale = A11yState.textScaleSteps.contains(storedScale)
        ? storedScale
        : 100;
    return A11yState(
      textScale: scale,
      highContrast: prefs.getBool(highContrastKey) ?? false,
      reduceMotion: prefs.getBool(reduceMotionKey) ?? false,
      density: AppDensityPreference.fromContract(prefs.getString(densityKey)),
    );
  }

  Future<void> setTextScale(int scale) async {
    final next = A11yState.textScaleSteps.contains(scale) ? scale : 100;
    if (state.textScale == next) return;
    emit(state.copyWith(textScale: next));
    await _prefs.setInt(textScaleKey, next);
  }

  Future<void> setHighContrast(bool enabled) async {
    if (state.highContrast == enabled) return;
    emit(state.copyWith(highContrast: enabled));
    await _prefs.setBool(highContrastKey, enabled);
  }

  Future<void> setReduceMotion(bool enabled) async {
    if (state.reduceMotion == enabled) return;
    emit(state.copyWith(reduceMotion: enabled));
    await _prefs.setBool(reduceMotionKey, enabled);
  }

  Future<void> setDensity(AppDensityPreference density) async {
    if (state.density == density) return;
    emit(state.copyWith(density: density));
    await _prefs.setString(densityKey, density.value);
  }

  Future<void> syncFromProfile({
    required int textScale,
    required bool highContrast,
    required bool reduceMotion,
    required AppDensityPreference density,
  }) async {
    await setTextScale(textScale);
    await setHighContrast(highContrast);
    await setReduceMotion(reduceMotion);
    await setDensity(density);
  }
}

/// Effective text scale is the max of OS scale and in-app preference.
double effectiveTextScale({
  required double systemScale,
  required int userTextScale,
}) {
  final user = userTextScale / 100;
  return systemScale > user ? systemScale : user;
}

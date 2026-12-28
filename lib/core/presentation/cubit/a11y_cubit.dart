import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/app_density_preference.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class A11yState extends Equatable {
  const A11yState({
    this.textScale = 100,
    this.highContrast = false,
    this.reduceMotion = false,
    this.density = AppDensityPreference.confortavel,
    this.playfulTone = false,
    this.chartReadings = false,
  });

  static const List<int> textScaleSteps = DevicePreferences.textScales;

  final int textScale;
  final bool highContrast;
  final bool reduceMotion;
  final AppDensityPreference density;
  final bool playfulTone;
  final bool chartReadings;

  double get userTextScaleFactor => textScale / 100;

  A11yState copyWith({
    int? textScale,
    bool? highContrast,
    bool? reduceMotion,
    AppDensityPreference? density,
    bool? playfulTone,
    bool? chartReadings,
  }) {
    return A11yState(
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      density: density ?? this.density,
      playfulTone: playfulTone ?? this.playfulTone,
      chartReadings: chartReadings ?? this.chartReadings,
    );
  }

  @override
  List<Object?> get props => [
    textScale,
    highContrast,
    reduceMotion,
    density,
    playfulTone,
    chartReadings,
  ];
}

@lazySingleton
class A11yCubit extends Cubit<A11yState> {
  A11yCubit(this._prefs)
    : super(
        A11yState(
          textScale: _prefs.textScale,
          highContrast: _prefs.highContrast,
          reduceMotion: _prefs.reduceMotion,
          density: _prefs.density,
          playfulTone: _prefs.playfulTone,
          chartReadings: _prefs.chartReadings,
        ),
      );

  final DevicePreferences _prefs;

  Future<void> setTextScale(int scale) async {
    final next = DevicePreferences.validScale(scale);
    if (state.textScale == next) return;
    emit(state.copyWith(textScale: next));
    await _prefs.setTextScale(next);
  }

  Future<void> setHighContrast(bool enabled) async {
    if (state.highContrast == enabled) return;
    emit(state.copyWith(highContrast: enabled));
    await _prefs.setHighContrast(enabled);
  }

  Future<void> setReduceMotion(bool enabled) async {
    if (state.reduceMotion == enabled) return;
    emit(state.copyWith(reduceMotion: enabled));
    await _prefs.setReduceMotion(enabled);
  }

  Future<void> setDensity(AppDensityPreference density) async {
    if (state.density == density) return;
    emit(state.copyWith(density: density));
    await _prefs.setDensity(density);
  }

  Future<void> setPlayfulTone(bool enabled) async {
    if (state.playfulTone == enabled) return;
    emit(state.copyWith(playfulTone: enabled));
    await _prefs.setPlayfulTone(enabled);
  }

  Future<void> setChartReadings(bool enabled) async {
    if (state.chartReadings == enabled) return;
    emit(state.copyWith(chartReadings: enabled));
    await _prefs.setChartReadings(enabled);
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

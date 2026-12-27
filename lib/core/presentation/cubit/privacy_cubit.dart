import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Manages global monetary privacy masking (`isMasked`).
@lazySingleton
class PrivacyCubit extends Cubit<bool> {
  PrivacyCubit(this._prefs) : super(_prefs.masked);

  final DevicePreferences _prefs;

  bool get isMasked => state;

  Future<void> setMasked(bool masked) async {
    if (state == masked) return;
    emit(masked);
    await _prefs.setMasked(masked);
  }

  Future<void> toggle() => setMasked(!state);
}

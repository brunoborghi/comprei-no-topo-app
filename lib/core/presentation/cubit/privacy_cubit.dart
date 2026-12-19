import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages global monetary privacy masking (`isMasked`).
@lazySingleton
class PrivacyCubit extends Cubit<bool> {
  PrivacyCubit(this._prefs) : super(_prefs.getBool(storageKey) ?? false);

  static const String storageKey = 'comprei_no_topo_privacy_masked';

  final SharedPreferences _prefs;

  bool get isMasked => state;

  Future<void> setMasked(bool masked) async {
    if (state == masked) return;
    emit(masked);
    await _prefs.setBool(storageKey, masked);
  }

  Future<void> toggle() => setMasked(!state);
}

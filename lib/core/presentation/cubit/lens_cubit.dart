import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// A lente das telas de análise. Leia com `BlocSelector` ou `context.select` só
/// onde ela muda o conteúdo: a troca não pode reconstruir a árvore inteira.
@lazySingleton
class LensCubit extends Cubit<CntLens> {
  LensCubit(this._prefs) : super(_prefs.lens);

  final DevicePreferences _prefs;

  Future<void> setLens(CntLens lens) async {
    if (state == lens) return;
    emit(lens);
    await _prefs.setLens(lens);
  }
}

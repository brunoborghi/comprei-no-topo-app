import 'dart:async';

import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// A dica única do modo Organizar. Verdadeiro, ainda há o que mostrar.
///
/// Usa o mesmo registro de `CntMoment`: aparece uma vez neste aparelho.
@lazySingleton
class ArrangeTipCubit extends Cubit<bool> {
  ArrangeTipCubit(this._device) : super(!_device.momentSeen(event));

  static const event = 'organizar';

  final DevicePreferences _device;
  bool _recorded = false;

  /// Chegou à vista. Continua na tela até [dismiss], e não volta depois.
  void seen() {
    if (_recorded || !state) return;
    _recorded = true;
    unawaited(_device.markMomentSeen(event));
  }

  /// A pessoa fechou, entrou no modo ou foi a outra tela.
  void dismiss() {
    if (!state || isClosed) return;
    seen();
    emit(false);
  }

  /// A tela com a dica saiu. Se ninguém a viu, ela vale para a próxima.
  void left() {
    if (_recorded) dismiss();
  }
}

extension CntArrangeTip on BuildContext {
  /// A dica ainda vale: ninguém a viu neste aparelho, e a conta não tem nenhuma
  /// tela organizada.
  bool get arrangeTip =>
      select<ArrangeTipCubit?, bool>((cubit) => cubit?.state ?? false) &&
      select<LayoutCubit?, bool>(
        (cubit) => cubit != null && cubit.state.document.isEmpty,
      );
}

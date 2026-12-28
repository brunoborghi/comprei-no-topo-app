import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class BenchState extends Equatable {
  const BenchState({this.enabled = false, this.columns = const {}});

  final bool enabled;

  /// Só as lentes em que a pessoa mudou as colunas.
  final Map<CntLens, List<String>> columns;

  @override
  List<Object?> get props => [enabled, columns];
}

/// A bancada de Meus ativos: o nível mais denso, com colunas por lente. Só vale
/// no computador, e só neste aparelho.
@lazySingleton
class BenchCubit extends Cubit<BenchState> {
  BenchCubit(this._prefs)
    : super(
        BenchState(
          enabled: _prefs.bench,
          columns: {
            for (final lens in CntLens.values) lens: ?_prefs.benchColumns(lens),
          },
        ),
      );

  final DevicePreferences _prefs;

  Future<void> setEnabled(bool enabled) async {
    if (state.enabled == enabled) return;
    emit(BenchState(enabled: enabled, columns: state.columns));
    await _prefs.setBench(enabled);
  }

  /// Nulo volta às colunas da lente.
  Future<void> setColumns(CntLens lens, List<String>? columns) async {
    emit(
      BenchState(
        enabled: state.enabled,
        columns: {...state.columns, lens: ?columns}
          ..removeWhere((key, _) => key == lens && columns == null),
      ),
    );
    await _prefs.setBenchColumns(lens, columns);
  }
}

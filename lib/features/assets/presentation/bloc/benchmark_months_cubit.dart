import 'dart:async';

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Os retornos mensais do Ibovespa, de "AAAA-MM" ao percentual. Vazio antes de
/// chegarem e com falha: a comparação só fica sem essa coluna.
final class BenchmarkMonthsCubit extends Cubit<Map<String, double>> {
  BenchmarkMonthsCubit(this._load) : super(const {});

  final LoadBenchmarkHistory? _load;
  String? _owner;

  /// Pede uma vez por titular. [owner] nulo é sem sessão: nada a pedir.
  Future<void> show(String? owner) async {
    final load = _load;
    if (load == null || owner == null || owner == _owner) return;
    _owner = owner;
    try {
      final history = await load(owner);
      if (isClosed || owner != _owner) return;
      emit(history['^BVSP']?.returnsPct ?? const {});
    } on Object {
      if (!isClosed && owner == _owner) _owner = null;
    }
  }
}

import 'dart:async';

import 'package:comprei_no_topo_app/features/insights/domain/entities/what_if.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/what_if_service.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/what_if_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'what_if_state.dart';

enum _IndexRead { waiting, loading, ready, failed }

/// O mesmo dinheiro no CDI e no Ibovespa. O CDI já vem com a carteira; o
/// Ibovespa é lido uma vez, e a falta dele não esconde o CDI. Cada titular tem o
/// seu cubit: quem cria alimenta e encerra.
@injectable
final class WhatIfCubit extends Cubit<WhatIfState> {
  WhatIfCubit([@ignoreParam this._loadIndex]) : super(const WhatIfLoading());

  final LoadBenchmarkHistory? _loadIndex;
  WhatIfReading? _reading;
  Map<String, double> _ibov = const {};
  var _index = _IndexRead.waiting;
  bool _retrying = false;

  void portfolioChanged(WhatIfReading reading) {
    _reading = reading;
    if (_index == _IndexRead.waiting && reading.authenticated) {
      unawaited(_load());
    } else {
      _publish();
    }
  }

  /// Lê o Ibovespa de novo, se foi ele que falhou.
  Future<void> retryIndex() async {
    if (_index != _IndexRead.failed) return;
    _retrying = true;
    await _load();
  }

  Future<void> _load() async {
    final load = _loadIndex, owner = _reading?.ownerId;
    if (load == null || owner == null) {
      _index = _IndexRead.ready;
      return _publish();
    }
    _index = _IndexRead.loading;
    _publish();
    try {
      final index = (await load(owner))['^BVSP'];
      _ibov = index != null && index.currency == 'BRL'
          ? index.returnsPct
          : const {};
      _index = _IndexRead.ready;
    } on Object {
      _index = _IndexRead.failed;
    }
    _retrying = false;
    _publish();
  }

  void _publish() {
    final reading = _reading;
    if (isClosed || reading == null) return;
    final balances = reading.balances;
    if (balances == null) {
      emit(reading.unavailable ? const WhatIfFailure() : const WhatIfLoading());
      return;
    }
    if (!reading.complete) return emit(const WhatIfPartial());
    if (balances.length < 2 ||
        !WhatIfService.hasContributions(reading.flows.values)) {
      return emit(WhatIfReady(const [], stale: reading.unavailable));
    }
    final scenarios = WhatIfService.scenarios(
      balances,
      flows: reading.flows,
      cdi: reading.cdi,
      ibov: _ibov,
    );
    final waiting =
        _index == _IndexRead.waiting || _index == _IndexRead.loading;
    emit(
      scenarios.isNotEmpty
          ? WhatIfReady(
              scenarios,
              stale:
                  reading.unavailable ||
                  _retrying ||
                  _index == _IndexRead.failed,
              retrying: _retrying,
              ibovFailed:
                  !reading.unavailable &&
                  (_retrying || _index == _IndexRead.failed),
            )
          : waiting && !_retrying
          ? const WhatIfLoading()
          : WhatIfFailure(retrying: _retrying),
    );
  }
}

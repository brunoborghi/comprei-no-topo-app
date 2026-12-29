import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/wealth_daily.dart';
import '../../domain/repositories/portfolio_repository.dart';

/// O que a tela mostra: de quem, de qual revisão da carteira e de quantos meses.
final class WealthDailyQuery extends Equatable {
  const WealthDailyQuery({
    required this.ownerId,
    required this.revision,
    required this.months,
  });

  final String ownerId;
  final int revision, months;

  @override
  List<Object?> get props => [ownerId, revision, months];
}

sealed class WealthDailyEvent extends Equatable {
  const WealthDailyEvent();

  @override
  List<Object?> get props => [];
}

final class WealthDailyRequested extends WealthDailyEvent {
  const WealthDailyRequested(this.query, {this.retry = false});
  final WealthDailyQuery query;

  /// "Tentar de novo". Sem ele, repetir o mesmo pedido não consulta nada.
  final bool retry;

  @override
  List<Object?> get props => [query, retry];
}

/// A tela saiu de vista: a consulta em andamento é cancelada.
final class WealthDailyReleased extends WealthDailyEvent {
  const WealthDailyReleased({this.forget = false});

  /// Trocou o titular: nada da conta anterior fica na memória.
  final bool forget;

  @override
  List<Object?> get props => [forget];
}

enum WealthDailyStatus {
  idle,
  loading,
  ready,

  /// A carteira não tem a série.
  unavailable,

  /// A série é de outra revisão. Só uma carteira nova resolve.
  stale,
  failure,
}

final class WealthDailyState extends Equatable {
  const WealthDailyState({
    this.status = WealthDailyStatus.idle,
    this.query,
    this.series,
    this.failure,
  });

  final WealthDailyStatus status;

  /// O pedido a que o estado responde.
  final WealthDailyQuery? query;

  /// Só em [WealthDailyStatus.ready].
  final WealthDailySeries? series;
  final Failure? failure;

  @override
  List<Object?> get props => [status, query, series, failure];
}

/// Uma consulta por período e por revisão. O período já lido volta da memória.
class WealthDailyBloc extends Bloc<WealthDailyEvent, WealthDailyState> {
  WealthDailyBloc(this._repository) : super(const WealthDailyState()) {
    on<WealthDailyEvent>(
      _onEvent,
      // O pedido repetido sai antes, para não reiniciar a consulta em curso.
      transformer: (events, mapper) =>
          restartable<WealthDailyEvent>()(events.where(_isNew), mapper),
    );
  }

  final PortfolioRepository _repository;
  final _read = <WealthDailyQuery, WealthDailySeries>{};
  WealthDailyQuery? _wanted;
  CancellationSignal? _signal;

  bool _isNew(WealthDailyEvent event) => switch (event) {
    WealthDailyRequested(:final query, :final retry) =>
      retry || query != _wanted,
    WealthDailyReleased(:final forget) =>
      forget || state.status == WealthDailyStatus.loading,
  };

  @override
  Future<void> close() {
    _signal?.cancel();
    return super.close();
  }

  Future<void> _onEvent(
    WealthDailyEvent event,
    Emitter<WealthDailyState> emit,
  ) async {
    _signal?.cancel();
    switch (event) {
      case WealthDailyReleased(:final forget):
        if (forget) _read.clear();
        _wanted = null;
        emit(const WealthDailyState());
      case WealthDailyRequested(:final query):
        await _load(query, emit);
    }
  }

  Future<void> _load(
    WealthDailyQuery query,
    Emitter<WealthDailyState> emit,
  ) async {
    _wanted = query;
    _read.removeWhere(
      (read, _) =>
          read.ownerId != query.ownerId || read.revision != query.revision,
    );
    if (_read[query] case final series?) {
      emit(_answer(query, series));
      return;
    }
    final signal = _signal = CancellationSignal();
    emit(WealthDailyState(status: WealthDailyStatus.loading, query: query));
    // Hoje em Brasília, como o resto da carteira.
    final now = clock.now().toUtc().subtract(const Duration(hours: 3));
    final to = DateTime(now.year, now.month, now.day);
    // A revisão pode ter mudado entre as duas leituras: vale pedir mais uma vez.
    for (var attempt = 0; attempt < 2; attempt++) {
      final result = await _repository.wealthDaily(
        query.ownerId,
        monthsBefore(to, query.months),
        to,
        cancellation: signal,
      );
      if (signal.cancelled || isClosed || emit.isDone) return;
      switch (result) {
        case Success(:final data)
            when data.unavailable || data.revision == query.revision:
          _read[query] = data;
          emit(_answer(query, data));
          return;
        case Success():
          continue;
        case Err(:final failure) when failure.code == 'cancelled':
          // A sessão ou a carteira mudou no caminho. O próximo pedido vale.
          _wanted = null;
          emit(const WealthDailyState());
          return;
        case Err(:final failure):
          emit(
            WealthDailyState(
              status: WealthDailyStatus.failure,
              query: query,
              failure: failure,
            ),
          );
          return;
      }
    }
    emit(WealthDailyState(status: WealthDailyStatus.stale, query: query));
  }

  static WealthDailyState _answer(
    WealthDailyQuery query,
    WealthDailySeries series,
  ) => series.unavailable
      ? WealthDailyState(status: WealthDailyStatus.unavailable, query: query)
      : WealthDailyState(
          status: WealthDailyStatus.ready,
          query: query,
          series: series,
        );

  /// O mesmo dia [months] meses antes, ou o último do mês quando ele não existe.
  static DateTime monthsBefore(DateTime day, int months) {
    final last = DateTime(day.year, day.month - months + 1, 0);
    return day.day > last.day
        ? last
        : DateTime(day.year, day.month - months, day.day);
  }
}

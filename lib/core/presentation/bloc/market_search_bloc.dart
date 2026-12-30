import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_tokens.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class MarketSearchEvent extends Equatable {
  const MarketSearchEvent();

  @override
  List<Object?> get props => [];
}

final class MarketSearchQueryChanged extends MarketSearchEvent {
  const MarketSearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class MarketSearchCleared extends MarketSearchEvent {
  const MarketSearchCleared();
}

final class MarketSearchVisibilityChanged extends MarketSearchEvent {
  const MarketSearchVisibilityChanged(this.visible);
  final bool visible;

  @override
  List<Object?> get props => [visible];
}

enum MarketSearchStatus { idle, searching, ready, failure }

final class MarketSearchState extends Equatable {
  const MarketSearchState({
    this.status = MarketSearchStatus.idle,
    this.query = '',
    this.results = const [],
    this.errorMessage,
  });

  final MarketSearchStatus status;
  final String query;
  final List<MarketSearchItemEntity> results;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, query, results, errorMessage];
}

final class _SearchDue extends MarketSearchEvent {
  const _SearchDue(this.query, this.version);
  final String query;
  final int version;

  @override
  List<Object?> get props => [query, version];
}

@injectable
class MarketSearchBloc extends Bloc<MarketSearchEvent, MarketSearchState> {
  MarketSearchBloc(this._repository) : super(const MarketSearchState()) {
    on<MarketSearchQueryChanged>((event, emit) {
      if (isClosed) return;
      _stop();
      if (state.query != event.query.trim() &&
          (state.results.isNotEmpty ||
              state.status == MarketSearchStatus.failure)) {
        emit(MarketSearchState(query: event.query.trim()));
      }
      final version = ++_version;
      _pending = Timer(CntMotion.debounce, () {
        if (!isClosed) add(_SearchDue(event.query, version));
      });
    });
    on<MarketSearchVisibilityChanged>((event, emit) {
      if (isClosed || event.visible == _visible) return;
      _visible = event.visible;
      if (!_visible && _active != null) {
        _deferred = _active;
        _active = null;
        _reads.cancel();
      }
      final waiting = _deferred;
      if (_visible && waiting != null && !isClosed) {
        _deferred = null;
        add(waiting);
      }
    });
    on<MarketSearchCleared>((event, emit) {
      _stop();
      _version++;
      emit(const MarketSearchState());
    });
    on<_SearchDue>(_onSearch);
  }

  final MarketQuotesRepository _repository;
  int _version = 0;
  Timer? _pending;
  bool _visible = true;
  _SearchDue? _deferred;

  final _reads = LatestMarketRead();
  _SearchDue? _active;
  void _stop() {
    _deferred = null;
    _active = null;
    _pending?.cancel();
    _reads.cancel();
  }

  @override
  Future<void> close() {
    _stop();
    _version++;
    return super.close();
  }

  Future<void> _onSearch(
    _SearchDue event,
    Emitter<MarketSearchState> emit,
  ) async {
    if (event.version != _version || isClosed) return;
    if (!_visible) {
      _deferred = event;
      return;
    }
    final trimmed = event.query.trim();
    if (trimmed.length < 2) {
      emit(MarketSearchState(status: MarketSearchStatus.idle, query: trimmed));
      return;
    }

    emit(
      MarketSearchState(
        status: MarketSearchStatus.searching,
        query: trimmed,
        results: state.query == trimmed ? state.results : const [],
      ),
    );

    final read = _reads.start();
    _active = event;
    final result = await _repository.searchSymbols(trimmed, read: read);
    if (read.cancelled) return;
    _active = null;
    if (event.version != _version || emit.isDone || isClosed) return;
    result.fold(
      onSuccess: (items) {
        emit(
          MarketSearchState(
            status: MarketSearchStatus.ready,
            query: trimmed,
            results: items,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          MarketSearchState(
            status: MarketSearchStatus.failure,
            query: trimmed,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }
}

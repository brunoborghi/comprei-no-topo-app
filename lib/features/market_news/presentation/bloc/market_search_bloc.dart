import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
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

EventTransformer<E> _debounceRestartable<E>(Duration duration) {
  return (events, mapper) {
    final debounced = _debounceStream(events, duration);
    return restartable<E>().call(debounced, mapper);
  };
}

Stream<T> _debounceStream<T>(Stream<T> source, Duration duration) {
  late StreamController<T> controller;
  Timer? timer;
  StreamSubscription<T>? subscription;

  controller = StreamController<T>(
    onListen: () {
      subscription = source.listen(
        (event) {
          timer?.cancel();
          timer = Timer(duration, () {
            if (!controller.isClosed) {
              controller.add(event);
            }
          });
        },
        onError: controller.addError,
        onDone: () {
          timer?.cancel();
          controller.close();
        },
      );
    },
    onCancel: () async {
      timer?.cancel();
      await subscription?.cancel();
    },
  );

  return controller.stream;
}

@injectable
class MarketSearchBloc extends Bloc<MarketSearchEvent, MarketSearchState> {
  MarketSearchBloc(this._repository) : super(const MarketSearchState()) {
    on<MarketSearchQueryChanged>(
      _onQueryChanged,
      transformer: _debounceRestartable(const Duration(milliseconds: 350)),
    );
    on<MarketSearchCleared>(_onCleared);
  }

  final MarketQuotesRepository _repository;

  Future<void> _onQueryChanged(
    MarketSearchQueryChanged event,
    Emitter<MarketSearchState> emit,
  ) async {
    final trimmed = event.query.trim();
    if (trimmed.length < 2) {
      emit(MarketSearchState(status: MarketSearchStatus.idle, query: trimmed));
      return;
    }

    emit(
      MarketSearchState(
        status: MarketSearchStatus.searching,
        query: trimmed,
        results: state.results,
      ),
    );

    final result = await _repository.searchSymbols(trimmed);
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

  void _onCleared(
    MarketSearchCleared event,
    Emitter<MarketSearchState> emit,
  ) {
    emit(const MarketSearchState());
  }
}

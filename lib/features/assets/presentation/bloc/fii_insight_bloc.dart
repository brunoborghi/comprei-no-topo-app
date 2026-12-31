import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class FiiInsightRequested {
  const FiiInsightRequested(this.ticker);
  final String ticker;
}

final class FiiInsightState extends Equatable {
  const FiiInsightState({
    this.ticker = '',
    this.loading = false,
    this.data,
    this.gap,
    this.failure,
  });

  final String ticker;
  final bool loading;
  final FiiInsight? data;

  /// A fonte respondeu que não há o que mostrar. Não é falha.
  final ReadingGap? gap;
  final Failure? failure;

  @override
  List<Object?> get props => [ticker, loading, data, gap, failure];
}

/// A leitura de um fundo imobiliário no Raio-X. Outro pedido ou o fechamento
/// cancela o que está pendente.
final class FiiInsightBloc extends Bloc<FiiInsightRequested, FiiInsightState> {
  FiiInsightBloc(this._load) : super(const FiiInsightState()) {
    on<FiiInsightRequested>(_request, transformer: restartable());
  }

  final LoadFiiInsight _load;
  final _reads = LatestMarketRead();

  Future<void> _request(
    FiiInsightRequested event,
    Emitter<FiiInsightState> emit,
  ) async {
    final ticker = event.ticker.trim().toUpperCase();
    final read = _reads.start();
    emit(FiiInsightState(ticker: ticker, loading: true));
    final result = await _load(ticker, read: read);
    if (emit.isDone || read.cancelled) return;
    emit(
      result.fold(
        onSuccess: (reading) => FiiInsightState(
          ticker: ticker,
          data: reading.dataOrNull,
          gap: reading.gapOrNull,
        ),
        onFailure: (failure) =>
            FiiInsightState(ticker: ticker, failure: failure),
      ),
    );
  }

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}

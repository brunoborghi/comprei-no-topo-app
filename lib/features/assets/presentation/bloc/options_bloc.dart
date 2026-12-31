import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class OptionsRequested {
  const OptionsRequested(this.ticker);
  final String ticker;
}

final class OptionsState extends Equatable {
  const OptionsState({
    this.ticker = '',
    this.loading = false,
    this.data,
    this.gap,
    this.failure,
  });

  final String ticker;
  final bool loading;
  final OptionsOverview? data;

  /// A fonte respondeu que não há o que mostrar. Não é falha.
  final ReadingGap? gap;
  final Failure? failure;

  /// O ativo não tem opções: a seção não aparece.
  bool get absent =>
      gap == ReadingGap.notApplicable || (data?.expirations.isEmpty ?? false);

  @override
  List<Object?> get props => [ticker, loading, data, gap, failure];
}

/// Vencimentos e volatilidade implícita de um ativo no Raio-X. Outro pedido ou o
/// fechamento cancela o que está pendente.
final class OptionsBloc extends Bloc<OptionsRequested, OptionsState> {
  OptionsBloc(this._load) : super(const OptionsState()) {
    on<OptionsRequested>(_request, transformer: restartable());
  }

  final LoadOptions _load;
  final _reads = LatestMarketRead();

  Future<void> _request(
    OptionsRequested event,
    Emitter<OptionsState> emit,
  ) async {
    final ticker = event.ticker.trim().toUpperCase();
    final read = _reads.start();
    emit(OptionsState(ticker: ticker, loading: true));
    final result = await _load(ticker, read: read);
    if (emit.isDone || read.cancelled) return;
    emit(
      result.fold(
        onSuccess: (reading) => OptionsState(
          ticker: ticker,
          data: reading.dataOrNull,
          gap: reading.gapOrNull,
        ),
        onFailure: (failure) => OptionsState(ticker: ticker, failure: failure),
      ),
    );
  }

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}

final class OptionChainRequested {
  const OptionChainRequested(this.expiration);
  final DateTime expiration;
}

typedef _Side = ({List<OptionSeries> rows, double? nearest});

final class OptionChainState extends Equatable {
  const OptionChainState({
    this.expiration,
    this.loading = false,
    this.gap,
    this.failure,
  }) : data = null,
       _sides = const {};

  /// Separa as pontas uma vez, e não a cada desenho da lista.
  OptionChainState.ready(DateTime this.expiration, OptionChain this.data)
    : loading = false,
      gap = null,
      failure = null,
      _sides = {for (final side in OptionSide.values) side: _split(data, side)};

  final DateTime? expiration;
  final bool loading;
  final OptionChain? data;
  final ReadingGap? gap;
  final Failure? failure;
  final Map<OptionSide, _Side> _sides;

  /// As séries de uma ponta, na ordem da API.
  List<OptionSeries> rows(OptionSide side) => _sides[side]?.rows ?? const [];

  /// O strike mais próximo do preço do ativo. Nulo sem o preço. No empate, o
  /// primeiro.
  double? nearestStrike(OptionSide side) => _sides[side]?.nearest;

  static _Side _split(OptionChain chain, OptionSide side) {
    final rows = [
      for (final row in chain.series)
        if (row.side == side) row,
    ];
    final price = chain.underlyingPrice;
    double? nearest;
    if (price != null) {
      for (final strike in rows.map((row) => row.strike).nonNulls) {
        if (nearest == null ||
            (strike - price).abs() < (nearest - price).abs()) {
          nearest = strike;
        }
      }
    }
    return (rows: List.unmodifiable(rows), nearest: nearest);
  }

  @override
  List<Object?> get props => [expiration, loading, data, gap, failure];
}

/// As séries de um vencimento. Vive com o painel: só há pedido quando a pessoa
/// abre um vencimento, e trocar ou fechar cancela o anterior.
final class OptionChainBloc
    extends Bloc<OptionChainRequested, OptionChainState> {
  OptionChainBloc(this._load, this.ticker) : super(const OptionChainState()) {
    on<OptionChainRequested>(_request, transformer: restartable());
  }

  final LoadOptionChain _load;
  final String ticker;
  final _reads = LatestMarketRead();

  Future<void> _request(
    OptionChainRequested event,
    Emitter<OptionChainState> emit,
  ) async {
    final expiration = event.expiration;
    final read = _reads.start();
    emit(OptionChainState(expiration: expiration, loading: true));
    final result = await _load(ticker, expiration, read: read);
    if (emit.isDone || read.cancelled) return;
    emit(
      result.fold(
        onSuccess: (reading) => switch (reading) {
          ReadingReady(:final data) => OptionChainState.ready(expiration, data),
          ReadingMissing(:final gap) => OptionChainState(
            expiration: expiration,
            gap: gap,
          ),
        },
        onFailure: (failure) =>
            OptionChainState(expiration: expiration, failure: failure),
      ),
    );
  }

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}

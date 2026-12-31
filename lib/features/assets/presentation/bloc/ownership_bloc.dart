import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class OwnershipRequested {
  const OwnershipRequested(this.ticker);
  final String ticker;
}

final class OwnershipState extends Equatable {
  const OwnershipState({
    this.ticker = '',
    this.loading = false,
    this.data,
    this.gap,
    this.failure,
  });

  final String ticker;
  final bool loading;
  final CompanyOwnership? data;

  /// A fonte respondeu que não há o que mostrar. Não é falha.
  final ReadingGap? gap;
  final Failure? failure;

  @override
  List<Object?> get props => [ticker, loading, data, gap, failure];
}

/// Acionistas e administradores de uma ação no Raio-X. Outro pedido ou o
/// fechamento cancela o que está pendente.
final class OwnershipBloc extends Bloc<OwnershipRequested, OwnershipState> {
  OwnershipBloc(this._load) : super(const OwnershipState()) {
    on<OwnershipRequested>(_request, transformer: restartable());
  }

  final LoadOwnership _load;
  final _reads = LatestMarketRead();

  Future<void> _request(
    OwnershipRequested event,
    Emitter<OwnershipState> emit,
  ) async {
    final ticker = event.ticker.trim().toUpperCase();
    final read = _reads.start();
    emit(OwnershipState(ticker: ticker, loading: true));
    final result = await _load(ticker, read: read);
    if (emit.isDone || read.cancelled) return;
    emit(
      result.fold(
        onSuccess: (reading) => OwnershipState(
          ticker: ticker,
          data: reading.dataOrNull,
          gap: reading.gapOrNull,
        ),
        onFailure: (failure) =>
            OwnershipState(ticker: ticker, failure: failure),
      ),
    );
  }

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}

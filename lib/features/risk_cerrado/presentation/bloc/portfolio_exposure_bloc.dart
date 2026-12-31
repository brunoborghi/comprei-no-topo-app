import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/usecases/load_portfolio_exposure.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Pede a exposição de uma revisão da carteira. A mesma revisão não é lida de
/// novo, salvo com [retry].
final class PortfolioExposureRequested extends Equatable {
  const PortfolioExposureRequested(
    this.ownerId, {
    this.revision,
    this.retry = false,
  });

  final String ownerId;
  final int? revision;
  final bool retry;

  @override
  List<Object?> get props => [ownerId, revision, retry];
}

final class PortfolioExposureState extends Equatable {
  const PortfolioExposureState({
    this.request,
    this.loading = false,
    this.data,
    this.missing = false,
    this.failure,
  });

  /// Titular e revisão da última leitura. Nulo antes da primeira.
  final (String, int?)? request;
  final bool loading;

  /// Continua à vista enquanto outra revisão carrega ou se ela falhar.
  final PortfolioExposure? data;

  /// A API respondeu que ainda não há exposição para mostrar.
  final bool missing;
  final Failure? failure;

  /// Ainda sem nada para mostrar no lugar do esqueleto.
  bool get waiting => data == null && !missing && failure == null;

  @override
  List<Object?> get props => [request, loading, data, missing, failure];
}

/// Uma por titular: a tela a cria com a sessão e a mantém entre as abas.
class PortfolioExposureBloc
    extends Bloc<PortfolioExposureRequested, PortfolioExposureState> {
  PortfolioExposureBloc(this._load) : super(const PortfolioExposureState()) {
    on<PortfolioExposureRequested>(
      _read,
      transformer: (events, mapper) =>
          restartable<PortfolioExposureRequested>()(
            events.where(
              (event) =>
                  event.retry ||
                  state.request != (event.ownerId, event.revision),
            ),
            mapper,
          ),
    );
  }

  final LoadPortfolioExposure _load;
  CancellationSignal? _signal;

  Future<void> _read(
    PortfolioExposureRequested event,
    Emitter<PortfolioExposureState> emit,
  ) async {
    _signal?.cancel();
    final signal = _signal = CancellationSignal();
    final request = (event.ownerId, event.revision);
    final before = state.request?.$1 == event.ownerId
        ? state
        : const PortfolioExposureState();
    emit(
      PortfolioExposureState(
        request: request,
        loading: true,
        data: before.data,
        missing: before.missing,
        failure: before.failure,
      ),
    );
    final result = await _load(event.ownerId, read: signal);
    if (emit.isDone || signal.cancelled) return;
    emit(
      result.fold(
        onSuccess: (reading) => PortfolioExposureState(
          request: request,
          data: reading.dataOrNull,
          missing: reading is ReadingMissing<PortfolioExposure>,
        ),
        onFailure: (failure) => PortfolioExposureState(
          request: request,
          data: before.data,
          failure: failure,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _signal?.cancel();
    return super.close();
  }
}

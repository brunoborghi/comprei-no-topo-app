import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class PriceAlertsEvent extends Equatable {
  const PriceAlertsEvent();

  @override
  List<Object?> get props => [];
}

final class PriceAlertsSubscriptionRequested extends PriceAlertsEvent {
  const PriceAlertsSubscriptionRequested({
    required this.ownerId,
    required this.isAuthenticated,
  });

  final String ownerId;
  final bool isAuthenticated;

  @override
  List<Object?> get props => [ownerId, isAuthenticated];
}

final class PriceAlertSaved extends PriceAlertsEvent {
  const PriceAlertSaved(this.alert);

  final PriceAlertEntity alert;

  @override
  List<Object?> get props => [alert];
}

final class PriceAlertDeleted extends PriceAlertsEvent {
  const PriceAlertDeleted(this.alertId);

  final String alertId;

  @override
  List<Object?> get props => [alertId];
}

final class PriceAlertsState extends Equatable {
  const PriceAlertsState({
    this.ownerId = 'guest',
    this.isAuthenticated = false,
    this.alerts = const [],
    this.errorMessage,
    this.loading = false,
    this.saving = false,
    this.savedId,
  });

  final String ownerId;
  final bool isAuthenticated;
  final List<PriceAlertEntity> alerts;
  final bool loading, saving;
  final String? savedId;
  final String? errorMessage;

  int get activeCount => alerts.where((alert) => alert.active).length;

  /// Disparados à espera de o titular reativar ou excluir.
  int get firedCount => alerts.where((alert) => alert.isFired).length;

  bool get full => activeCount >= PriceAlertEntity.maxActive;

  @override
  List<Object?> get props => [
    ownerId,
    isAuthenticated,
    alerts,
    errorMessage,
    loading,
    saving,
    savedId,
  ];
}

@lazySingleton
class PriceAlertsBloc extends Bloc<PriceAlertsEvent, PriceAlertsState> {
  PriceAlertsBloc(this._repository) : super(const PriceAlertsState()) {
    on<PriceAlertsSubscriptionRequested>(
      _onSubscriptionRequested,
      transformer: restartable(),
    );
    on<PriceAlertSaved>(_onSaved, transformer: droppable());
    on<PriceAlertDeleted>(_onDeleted, transformer: droppable());
  }

  int _generation = 0;
  final LiveMarketRepository _repository;

  Future<void> _onSubscriptionRequested(
    PriceAlertsSubscriptionRequested event,
    Emitter<PriceAlertsState> emit,
  ) async {
    _generation++;
    if (!event.isAuthenticated) {
      emit(const PriceAlertsState());
      return;
    }
    final sameOwner =
        event.ownerId == state.ownerId &&
        event.isAuthenticated == state.isAuthenticated;
    emit(
      PriceAlertsState(
        ownerId: event.ownerId,
        isAuthenticated: event.isAuthenticated,
        loading: true,
        alerts: sameOwner ? state.alerts : const [],
        saving: sameOwner && state.saving,
      ),
    );
    await emit.forEach<List<PriceAlertEntity>>(
      _repository.watchPriceAlerts(
        ownerId: event.ownerId,
        isAuthenticated: event.isAuthenticated,
      ),
      onData: (alerts) => PriceAlertsState(
        ownerId: event.ownerId,
        isAuthenticated: event.isAuthenticated,
        alerts: alerts,
        saving: state.saving,
        savedId: state.savedId,
      ),
      onError: (_, _) => PriceAlertsState(
        ownerId: event.ownerId,
        isAuthenticated: event.isAuthenticated,
        alerts: state.alerts,
        saving: state.saving,
        errorMessage: 'Não foi possível carregar alertas de preço.',
      ),
    );
  }

  Future<void> _onSaved(
    PriceAlertSaved event,
    Emitter<PriceAlertsState> emit,
  ) async {
    final owner = state.ownerId;
    final generation = _generation;
    if (event.alert.ownerId != owner) return;
    emit(_writeState(saving: true));
    final others = state.alerts.where(
      (alert) => alert.active && alert.id != event.alert.id,
    );
    if (event.alert.active && others.length >= PriceAlertEntity.maxActive) {
      emit(
        _writeState(
          error:
              'Você já tem ${PriceAlertEntity.maxActive} alertas ativos. '
              'Exclua um para continuar.',
        ),
      );
      return;
    }
    final result = await _repository.upsertPriceAlert(
      ownerId: state.ownerId,
      isAuthenticated: state.isAuthenticated,
      alert: event.alert,
    );
    if (state.ownerId != owner || generation != _generation) return;
    result.fold(
      onSuccess: (_) => emit(_writeState(savedId: event.alert.id)),
      onFailure: (failure) => emit(_writeState(error: failure.message)),
    );
  }

  PriceAlertsState _writeState({
    bool saving = false,
    String? savedId,
    String? error,
  }) => PriceAlertsState(
    ownerId: state.ownerId,
    isAuthenticated: state.isAuthenticated,
    alerts: state.alerts,
    loading: state.loading,
    saving: saving,
    savedId: savedId,
    errorMessage: error,
  );

  Future<void> _onDeleted(
    PriceAlertDeleted event,
    Emitter<PriceAlertsState> emit,
  ) async {
    final owner = state.ownerId;
    final generation = _generation;
    final result = await _repository.deletePriceAlert(
      ownerId: state.ownerId,
      isAuthenticated: state.isAuthenticated,
      alertId: event.alertId,
    );
    if (owner != state.ownerId || generation != _generation) return;
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) =>
          emit(_writeState(saving: state.saving, error: failure.message)),
    );
  }
}

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/technical_indicators_service.dart';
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
    this.livePrices = const {},
  });

  final String ownerId;
  final bool isAuthenticated;
  final Map<String, double> livePrices;

  @override
  List<Object?> get props => [ownerId, isAuthenticated, livePrices];
}

final class PriceAlertsPricesUpdated extends PriceAlertsEvent {
  const PriceAlertsPricesUpdated(this.livePrices);

  final Map<String, double> livePrices;

  @override
  List<Object?> get props => [livePrices];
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
    this.evaluated = const [],
    this.livePrices = const {},
    this.errorMessage,
  });

  final String ownerId;
  final bool isAuthenticated;
  final List<PriceAlertEntity> alerts;
  final List<EvaluatedPriceAlert> evaluated;
  final Map<String, double> livePrices;
  final String? errorMessage;

  int get triggeredCount => evaluated.where((e) => e.isTriggered).length;

  @override
  List<Object?> get props => [
        ownerId,
        isAuthenticated,
        alerts,
        evaluated,
        livePrices,
        errorMessage,
      ];
}

@lazySingleton
class PriceAlertsBloc extends Bloc<PriceAlertsEvent, PriceAlertsState> {
  PriceAlertsBloc(this._repository, this._evaluator)
      : super(const PriceAlertsState()) {
    on<PriceAlertsSubscriptionRequested>(
      _onSubscriptionRequested,
      transformer: restartable(),
    );
    on<PriceAlertsPricesUpdated>(_onPricesUpdated);
    on<PriceAlertSaved>(_onSaved, transformer: droppable());
    on<PriceAlertDeleted>(_onDeleted, transformer: droppable());
  }

  final LiveMarketRepository _repository;
  final PriceAlertEvaluatorService _evaluator;

  Future<void> _onSubscriptionRequested(
    PriceAlertsSubscriptionRequested event,
    Emitter<PriceAlertsState> emit,
  ) async {
    final prices =
        event.livePrices.isNotEmpty ? event.livePrices : state.livePrices;

    await emit.forEach<List<PriceAlertEntity>>(
      _repository.watchPriceAlerts(
        ownerId: event.ownerId,
        isAuthenticated: event.isAuthenticated,
      ),
      onData: (alerts) => PriceAlertsState(
        ownerId: event.ownerId,
        isAuthenticated: event.isAuthenticated,
        alerts: alerts,
        evaluated: _evaluator.evaluate(alerts: alerts, livePrices: prices),
        livePrices: prices,
      ),
      onError: (_, _) => PriceAlertsState(
        ownerId: event.ownerId,
        isAuthenticated: event.isAuthenticated,
        alerts: state.alerts,
        evaluated: state.evaluated,
        livePrices: prices,
        errorMessage: 'Não foi possível carregar alertas de preço.',
      ),
    );
  }

  void _onPricesUpdated(
    PriceAlertsPricesUpdated event,
    Emitter<PriceAlertsState> emit,
  ) {
    emit(
      PriceAlertsState(
        ownerId: state.ownerId,
        isAuthenticated: state.isAuthenticated,
        alerts: state.alerts,
        evaluated: _evaluator.evaluate(
          alerts: state.alerts,
          livePrices: event.livePrices,
        ),
        livePrices: event.livePrices,
      ),
    );
  }

  Future<void> _onSaved(
    PriceAlertSaved event,
    Emitter<PriceAlertsState> emit,
  ) async {
    final result = await _repository.upsertPriceAlert(
      ownerId: state.ownerId,
      isAuthenticated: state.isAuthenticated,
      alert: event.alert,
    );
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) {
        emit(
          PriceAlertsState(
            ownerId: state.ownerId,
            isAuthenticated: state.isAuthenticated,
            alerts: state.alerts,
            evaluated: state.evaluated,
            livePrices: state.livePrices,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  Future<void> _onDeleted(
    PriceAlertDeleted event,
    Emitter<PriceAlertsState> emit,
  ) async {
    await _repository.deletePriceAlert(
      ownerId: state.ownerId,
      isAuthenticated: state.isAuthenticated,
      alertId: event.alertId,
    );
  }
}

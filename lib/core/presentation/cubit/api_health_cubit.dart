import 'package:comprei_no_topo_app/core/network/api_health_service.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum HealthLoadStatus { initial, loading, online, offline }

final class ApiHealthState extends Equatable {
  const ApiHealthState({
    this.status = HealthLoadStatus.initial,
    this.health,
    this.errorMessage,
  });

  final HealthLoadStatus status;
  final ApiHealthStatus? health;
  final String? errorMessage;

  ApiHealthState copyWith({
    HealthLoadStatus? status,
    ApiHealthStatus? health,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ApiHealthState(
      status: status ?? this.status,
      health: health ?? this.health,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, health, errorMessage];
}

@lazySingleton
class ApiHealthCubit extends Cubit<ApiHealthState> {
  ApiHealthCubit(this._healthService) : super(const ApiHealthState());

  final ApiHealthService _healthService;
  CancelToken? _cancelToken;

  Future<void> checkHealth() async {
    _cancelToken?.cancel('new_health_check');
    final token = _cancelToken = CancelToken();

    emit(state.copyWith(status: HealthLoadStatus.loading, clearError: true));
    final result = await _healthService.checkHealth(cancelToken: token);
    if (isClosed || token != _cancelToken) return;

    result.fold(
      onSuccess: (health) {
        emit(
          state.copyWith(
            status: health.isOperational
                ? HealthLoadStatus.online
                : HealthLoadStatus.offline,
            health: health,
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: HealthLoadStatus.offline,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('cubit_closed');
    return super.close();
  }
}

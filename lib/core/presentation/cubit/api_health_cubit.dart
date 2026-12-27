import 'package:comprei_no_topo_app/core/contracts/api_health.dart';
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

  final ApiHealthProbe _healthService;
  HealthCheck? _pending;

  Future<void> checkHealth() async {
    if (isClosed) return;
    _pending?.cancel();
    final check = _pending = _healthService.start();

    emit(state.copyWith(status: HealthLoadStatus.loading, clearError: true));
    final result = await check.result;
    if (isClosed || !identical(check, _pending)) return;
    _pending = null;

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
    _pending?.cancel();
    _pending = null;
    return super.close();
  }
}

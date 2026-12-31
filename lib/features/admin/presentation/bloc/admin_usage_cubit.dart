import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/platform_usage.dart';
import 'package:comprei_no_topo_app/features/admin/domain/usecases/admin_usecases.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// O que uma das fontes de consumo tem para mostrar.
sealed class UsagePart<T> extends Equatable {
  const UsagePart();
  @override
  List<Object?> get props => const [];
}

final class UsageLoading<T> extends UsagePart<T> {
  const UsageLoading();
}

final class UsageFailed<T> extends UsagePart<T> {
  const UsageFailed(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure];
}

final class UsageReady<T> extends UsagePart<T> {
  const UsageReady(this.data, {this.staleFailure});
  final T data;

  /// A última releitura falhou e [data] é a anterior.
  final Failure? staleFailure;
  @override
  List<Object?> get props => [data, staleFailure];
}

final class AdminUsageState extends Equatable {
  const AdminUsageState({
    this.days = 30,
    this.brapi = const UsageLoading(),
    this.ai = const UsageLoading(),
  });

  /// O período pedido, em dias.
  final int days;
  final UsagePart<BrapiUsage> brapi;
  final UsagePart<AiUsage> ai;

  @override
  List<Object?> get props => [days, brapi, ai];
}

/// O consumo da BRAPI e da IA. As duas leituras são independentes.
class AdminUsageCubit extends Cubit<AdminUsageState> {
  AdminUsageCubit({required this._brapi, required this._ai})
    : super(const AdminUsageState());

  final LoadBrapiUsage _brapi;
  final LoadAiUsage _ai;
  static const periods = [7, 30, 90];

  Future<void> select(int days) async {
    if (days == state.days) return;
    emit(AdminUsageState(days: days));
    await load();
  }

  Future<void> load() => Future.wait([loadBrapi(), loadAi()]);

  Future<void> loadBrapi() async {
    final days = state.days;
    if (state.brapi is! UsageReady) _show(days, brapi: const UsageLoading());
    final result = await _brapi(days: days);
    _show(days, brapi: _part(result, state.brapi));
  }

  Future<void> loadAi() async {
    final days = state.days;
    if (state.ai is! UsageReady) _show(days, ai: const UsageLoading());
    final result = await _ai(days: days);
    _show(days, ai: _part(result, state.ai));
  }

  static UsagePart<T> _part<T>(Result<T> result, UsagePart<T> before) =>
      switch (result) {
        Success(:final data) => UsageReady(data),
        // É o mesmo período: os números anteriores continuam à vista.
        Err(:final failure) when before is UsageReady<T> => UsageReady(
          before.data,
          staleFailure: failure,
        ),
        Err(:final failure) => UsageFailed(failure),
      };

  /// A resposta de um período que já não é o escolhido não entra.
  void _show(int days, {UsagePart<BrapiUsage>? brapi, UsagePart<AiUsage>? ai}) {
    if (isClosed || days != state.days) return;
    emit(
      AdminUsageState(
        days: days,
        brapi: brapi ?? state.brapi,
        ai: ai ?? state.ai,
      ),
    );
  }
}

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/domain/usecases/admin_usecases.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class AdminHistoryState extends Equatable {
  const AdminHistoryState();
  @override
  List<Object?> get props => const [];
}

final class AdminHistoryLoading extends AdminHistoryState {
  const AdminHistoryLoading();
}

final class AdminHistoryFailed extends AdminHistoryState {
  const AdminHistoryFailed(this.failure, {this.retrying = false});
  final Failure failure;
  final bool retrying;
  @override
  List<Object?> get props => [failure, retrying];
}

final class AdminHistoryReady extends AdminHistoryState {
  const AdminHistoryReady(
    this.revisions, {
    required this.limit,
    this.loadingMore = false,
    this.failure,
  });

  final List<SettingsRevision> revisions;

  /// Quantas foram pedidas.
  final int limit;
  final bool loadingMore;

  /// A última leitura falhou e a lista é a anterior.
  final Failure? failure;

  bool get _full => revisions.length >= limit;
  bool get hasMore => _full && limit < AdminHistoryCubit.most;

  /// Chegou ao máximo que o servidor devolve: pode haver mais antigas.
  bool get capped => _full && limit >= AdminHistoryCubit.most;

  @override
  List<Object?> get props => [revisions, limit, loadingMore, failure];
}

/// Quem mudou a configuração, e quando.
class AdminHistoryCubit extends Cubit<AdminHistoryState> {
  AdminHistoryCubit(this._history) : super(const AdminHistoryLoading());

  final LoadSettingsHistory _history;
  static const step = 20, most = 100;
  int _turn = 0;

  /// Lê de novo o que já estava à vista.
  Future<void> load() {
    final now = state;
    if (now is AdminHistoryFailed) {
      emit(AdminHistoryFailed(now.failure, retrying: true));
    }
    return _read(now is AdminHistoryReady ? now.limit : step);
  }

  /// O servidor não tem páginas: pede a lista inteira de novo, maior.
  Future<void> more() async {
    final now = state;
    if (now is! AdminHistoryReady || now.loadingMore || !now.hasMore) return;
    emit(AdminHistoryReady(now.revisions, limit: now.limit, loadingMore: true));
    await _read(now.limit + step);
  }

  Future<void> _read(int limit) async {
    final turn = ++_turn;
    final result = await _history(limit: limit);
    if (isClosed || turn != _turn) return;
    final now = state;
    emit(switch (result) {
      Success(:final data) => AdminHistoryReady(data, limit: limit),
      Err(:final failure) when now is AdminHistoryReady => AdminHistoryReady(
        now.revisions,
        limit: now.limit,
        failure: failure,
      ),
      Err(:final failure) => AdminHistoryFailed(failure),
    });
  }
}

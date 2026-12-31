import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/notices/domain/entities/notice_entity.dart';
import 'package:comprei_no_topo_app/features/notices/domain/usecases/notices_usecases.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class NoticesEvent extends Equatable {
  const NoticesEvent();

  @override
  List<Object?> get props => [];
}

/// Acompanha os avisos de [ownerId]. Nulo, a sessão terminou.
final class NoticesRequested extends NoticesEvent {
  const NoticesRequested(this.ownerId);
  final String? ownerId;

  @override
  List<Object?> get props => [ownerId];
}

/// Repete a leitura do titular atual.
final class NoticesRetried extends NoticesEvent {
  const NoticesRetried();
}

final class NoticesMarkedRead extends NoticesEvent {
  const NoticesMarkedRead(this.notices);
  final List<NoticeEntity> notices;

  @override
  List<Object?> get props => [notices];
}

final class NoticeDeleted extends NoticesEvent {
  const NoticeDeleted(this.noticeId);
  final String noticeId;

  @override
  List<Object?> get props => [noticeId];
}

final class NoticesState extends Equatable {
  const NoticesState({
    this.ownerId,
    this.notices = const [],
    this.loading = false,
    this.loadError,
    this.actionError,
  });

  final String? ownerId;

  /// Do mais novo ao mais antigo.
  final List<NoticeEntity> notices;
  final bool loading;

  /// A leitura parou. O que já tinha chegado continua em [notices].
  final String? loadError;

  /// Marcar ou apagar falhou. A lista continua valendo.
  final String? actionError;

  int get unread => notices.where((notice) => !notice.isRead).length;

  NoticesState _next({
    List<NoticeEntity>? notices,
    bool loading = false,
    String? loadError,
    String? actionError,
  }) => NoticesState(
    ownerId: ownerId,
    notices: notices ?? this.notices,
    loading: loading,
    loadError: loadError,
    actionError: actionError,
  );

  @override
  List<Object?> get props => [
    ownerId,
    notices,
    loading,
    loadError,
    actionError,
  ];
}

/// Os avisos do titular, uma assinatura por sessão. O sino e a caixa leem daqui.
@lazySingleton
class NoticesBloc extends Bloc<NoticesEvent, NoticesState> {
  NoticesBloc(this._watch, this._markRead, this._delete)
    : super(const NoticesState()) {
    on<_Subscribe>(_subscribe, transformer: restartable());
    on<NoticesRequested>((event, _) => add(_Subscribe(event.ownerId)));
    on<NoticesRetried>((_, _) => add(_Subscribe(state.ownerId)));
    on<NoticesMarkedRead>(
      (event, emit) => _act(emit, (owner) => _markRead(owner, event.notices)),
    );
    on<NoticeDeleted>(
      (event, emit) => _act(emit, (owner) => _delete(owner, event.noticeId)),
    );
  }

  final WatchNotices _watch;
  final MarkNoticesRead _markRead;
  final DeleteNotice _delete;

  Future<void> _subscribe(_Subscribe event, Emitter<NoticesState> emit) async {
    final owner = event.ownerId;
    if (owner == null) {
      emit(const NoticesState());
      return;
    }
    emit(
      NoticesState(
        ownerId: owner,
        notices: owner == state.ownerId ? state.notices : const [],
        loading: true,
      ),
    );
    await emit.forEach<Result<List<NoticeEntity>>>(
      _watch(owner),
      onData: (result) => switch (result) {
        Success(:final data) => state._next(
          notices: data,
          actionError: state.actionError,
        ),
        Err(:final failure) => state._next(loadError: failure.message),
      },
    );
  }

  Future<void> _act(
    Emitter<NoticesState> emit,
    Future<Result<void>> Function(String owner) write,
  ) async {
    final owner = state.ownerId;
    if (owner == null) return;
    final result = await write(owner);
    if (emit.isDone || state.ownerId != owner) return;
    final message = result.failureOrNull?.message;
    if (message == state.actionError) return;
    emit(
      state._next(
        loading: state.loading,
        loadError: state.loadError,
        actionError: message,
      ),
    );
  }
}

final class _Subscribe extends NoticesEvent {
  const _Subscribe(this.ownerId);
  final String? ownerId;

  @override
  List<Object?> get props => [ownerId];
}

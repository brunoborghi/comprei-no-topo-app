import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/ledger.dart';
import '../../domain/repositories/ledger_repository.dart';
import '../../domain/services/ledger_csv.dart';
import '../../domain/usecases/query_ledger.dart';

sealed class LedgerEvent extends Equatable {
  const LedgerEvent();
  @override
  List<Object?> get props => const [];
}

final class LedgerRequested extends LedgerEvent {
  const LedgerRequested(this.filters);
  final LedgerFilters filters;
  @override
  List<Object?> get props => [filters];
}

sealed class LedgerAction extends LedgerEvent {
  const LedgerAction();
}

final class LedgerNext extends LedgerAction {
  const LedgerNext();
}

final class LedgerPrevious extends LedgerAction {
  const LedgerPrevious();
}

final class LedgerExport extends LedgerAction {
  const LedgerExport();
}

final class _PrivacyChanged extends LedgerEvent {
  const _PrivacyChanged(this.masked);
  final bool masked;
  @override
  List<Object?> get props => [masked];
}

enum LedgerActivity { idle, loading, paging, exporting }

final class LedgerState extends Equatable {
  const LedgerState({
    required this.masked,
    this.filters,
    this.page,
    this.number = 1,
    this.activity = LedgerActivity.idle,
    this.failure,
  });

  final LedgerFilters? filters;
  final LedgerPage? page;
  final int number;
  final LedgerActivity activity;
  final Failure? failure;
  final bool masked;
  bool get busy => activity != LedgerActivity.idle;
  bool get canExport => !busy && !masked && page?.canExport == true;

  LedgerState retainPage({required LedgerActivity activity, bool? masked}) =>
      LedgerState(
        masked: masked ?? this.masked,
        filters: filters,
        page: page,
        number: number,
        activity: activity,
        failure: failure,
      );

  @override
  List<Object?> get props => [filters, page, number, activity, failure, masked];
}

/// One generation owns the query, cursor stack and any pending file effect.
final class LedgerBloc extends Bloc<LedgerEvent, LedgerState> {
  LedgerBloc(
    this._query,
    this._file, {
    required bool Function() masked,
    required Stream<bool> privacyChanges,
  }) : _masked = masked,
       super(LedgerState(masked: masked())) {
    on<LedgerRequested>(
      _start,
      transformer: (events, mapper) => restartable<LedgerRequested>()(
        events.where(
          (e) => e.filters != state.filters || state.failure != null,
        ),
        mapper,
      ),
    );
    on<LedgerAction>(_continue);
    on<_PrivacyChanged>(_privacyChanged);
    _privacy = privacyChanges.listen((value) {
      if (!_closing) add(_PrivacyChanged(value));
    });
  }

  final QueryLedger _query;
  final LedgerFile _file;
  final bool Function() _masked;
  late final StreamSubscription<bool> _privacy;
  final _history = <String?>[];
  int _generation = 0;
  bool _closing = false;

  void _invalidate() {
    _generation++;
    _query.cancel();
  }

  void _privacyChanged(_PrivacyChanged event, Emitter<LedgerState> emit) {
    if (_closing) return;
    final abort = event.masked && state.activity == LedgerActivity.exporting;
    if (abort) _invalidate();
    emit(
      state.retainPage(
        masked: event.masked,
        activity: abort ? LedgerActivity.idle : state.activity,
      ),
    );
  }

  Future<void> _start(LedgerRequested event, Emitter<LedgerState> emit) async {
    if (_closing) return;
    _invalidate();
    _history.clear();
    emit(
      LedgerState(
        masked: _masked(),
        filters: event.filters,
        activity: LedgerActivity.loading,
      ),
    );
    await _read(event.filters, emit);
  }

  Future<void> _continue(LedgerAction action, Emitter<LedgerState> emit) async {
    final previous = state.page;
    // Mark busy synchronously, shared by paging and export. A replacement query
    // can proceed immediately even if a cancelled transport has not finished.
    if (_closing || state.busy || previous == null) return;
    final back = action is LedgerPrevious;
    final export = action is LedgerExport;
    if (back && _history.length < 2 ||
        action is LedgerNext && previous.nextCursor == null ||
        export && (!state.canExport || _masked())) {
      return;
    }

    emit(
      state.retainPage(
        activity: export ? LedgerActivity.exporting : LedgerActivity.paging,
      ),
    );
    await _read(
      state.filters!,
      emit,
      previous: previous,
      back: back,
      export: export,
      cursor: export
          ? null
          : back
          ? _history[_history.length - 2]
          : previous.nextCursor,
    );
  }

  Future<void> _read(
    LedgerFilters filters,
    Emitter<LedgerState> emit, {
    LedgerPage? previous,
    String? cursor,
    bool back = false,
    bool export = false,
  }) async {
    final generation = _generation;
    bool stale() => _closing || emit.isDone || generation != _generation;
    void fail(Failure error) {
      _history.clear();
      emit(LedgerState(masked: _masked(), filters: filters, failure: error));
    }

    final response = await _query(
      filters,
      cursor: cursor,
      previous: previous,
      export: export,
    );
    if (stale()) return;
    if (!_query.active) return fail(QueryLedger.ended);
    if (response case Err<LedgerPage>(:final failure)) return fail(failure);
    final page = response.dataOrNull!;
    if (export) {
      if (_masked() || state.masked) {
        emit(state.retainPage(activity: LedgerActivity.idle, masked: true));
        return;
      }
      final result = await _file.save(
        'extrato-${filters.view.name}-${page.revision}.csv',
        ledgerCsv(page),
      );
      if (stale()) return;
      if (!_query.active) return fail(QueryLedger.ended);
      if (result case Err<void>(:final failure)) return fail(failure);
      emit(state.retainPage(activity: LedgerActivity.idle));
      return;
    }
    if (back) {
      _history.removeLast();
    } else {
      _history.add(cursor);
    }
    emit(
      LedgerState(
        masked: _masked(),
        filters: filters,
        page: page,
        number: _history.length,
      ),
    );
  }

  @override
  Future<void> close() {
    _closing = true;
    _invalidate();
    unawaited(_privacy.cancel());
    return super.close();
  }
}

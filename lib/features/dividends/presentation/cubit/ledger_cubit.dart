import 'dart:async';

import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger_entities.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/repositories/ledger_repository.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/ledger_csv_export_service.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum LedgerStatus { initial, loading, loaded, failure }

final class LedgerState extends Equatable {
  const LedgerState({
    this.status = LedgerStatus.initial,
    this.view = 'transactions',
    this.searchQuery = '',
    this.filters = const <String, String>{},
    this.savedStatuses = const <String, String>{'income': 'Pago'},
    this.page,
    this.cursorHistory = const <String?>[],
    this.monthly = false,
    this.busy = false,
    this.errorMessage,
  });

  final LedgerStatus status;
  final String view;
  final String searchQuery;
  final Map<String, String> filters;
  final Map<String, String> savedStatuses;
  final LedgerPageEntity? page;
  final List<String?> cursorHistory;
  final bool monthly;
  final bool busy;
  final String? errorMessage;

  int get currentPageNumber => cursorHistory.length;
  bool get hasPreviousPage => cursorHistory.length >= 2;
  bool get hasNextPage => page?.nextCursor != null;

  LedgerState copyWith({
    LedgerStatus? status,
    String? view,
    String? searchQuery,
    Map<String, String>? filters,
    Map<String, String>? savedStatuses,
    LedgerPageEntity? page,
    bool clearPage = false,
    List<String?>? cursorHistory,
    bool? monthly,
    bool? busy,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LedgerState(
      status: status ?? this.status,
      view: view ?? this.view,
      searchQuery: searchQuery ?? this.searchQuery,
      filters: filters ?? this.filters,
      savedStatuses: savedStatuses ?? this.savedStatuses,
      page: clearPage ? null : (page ?? this.page),
      cursorHistory: cursorHistory ?? this.cursorHistory,
      monthly: monthly ?? this.monthly,
      busy: busy ?? this.busy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    view,
    searchQuery,
    filters,
    savedStatuses,
    page,
    cursorHistory,
    monthly,
    busy,
    errorMessage,
  ];
}

@injectable
final class LedgerCubit extends Cubit<LedgerState> {
  LedgerCubit(
    this._repository,
    this._csvService,
    this._fileSaver,
  ) : super(const LedgerState());

  final LedgerRepository _repository;
  final LedgerCsvExportService _csvService;
  final LedgerFileSaver _fileSaver;

  int _requestId = 0;
  Completer<void>? _activeCancel;

  void _cancelActive() {
    final pending = _activeCancel;
    _activeCancel = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete();
    }
  }

  @override
  Future<void> close() {
    _requestId++;
    _cancelActive();
    return super.close();
  }

  void configure({
    required String view,
    required Map<String, String> filters,
    String searchQuery = '',
    Map<String, String>? savedStatuses,
  }) {
    emit(
      state.copyWith(
        view: view,
        filters: Map<String, String>.unmodifiable(filters),
        searchQuery: searchQuery,
        savedStatuses: Map<String, String>.unmodifiable(
          savedStatuses ?? state.savedStatuses,
        ),
      ),
    );
  }

  void toggleMonthly(bool value) {
    if (state.monthly == value) return;
    emit(state.copyWith(monthly: value));
  }

  Future<void> reset({
    String? view,
    Map<String, String>? filters,
    String? searchQuery,
    Map<String, String>? savedStatuses,
  }) async {
    _cancelActive();
    _requestId++;
    emit(
      state.copyWith(
        status: LedgerStatus.loading,
        view: view ?? state.view,
        filters: filters == null
            ? state.filters
            : Map<String, String>.unmodifiable(filters),
        searchQuery: searchQuery ?? state.searchQuery,
        savedStatuses: savedStatuses == null
            ? state.savedStatuses
            : Map<String, String>.unmodifiable(savedStatuses),
        clearPage: true,
        clearError: true,
        busy: true,
        monthly: false,
        cursorHistory: const <String?>[],
      ),
    );
    await load();
  }

  Future<void> load({
    String? cursor,
    bool export = false,
    bool back = false,
    bool masked = false,
    String? searchQueryOverride,
  }) async {
    final effectiveSearch = (searchQueryOverride ?? state.searchQuery).trim();
    final current = ++_requestId;
    _cancelActive();
    final cancel = Completer<void>();
    _activeCancel = cancel;

    final previous = state.page;
    emit(
      state.copyWith(
        status: previous == null ? LedgerStatus.loading : state.status,
        searchQuery: effectiveSearch,
        busy: true,
        clearError: true,
      ),
    );

    final result = await _repository.fetchLedger(
      query: LedgerQueryEntity(
        view: state.view,
        filters: state.filters,
        searchQuery: effectiveSearch,
        cursor: cursor,
        exportQueryId: export ? previous?.queryId : null,
      ),
      cancelled: cancel.future,
    );

    if (identical(_activeCancel, cancel)) {
      _activeCancel = null;
    }
    if (isClosed || current != _requestId || cancel.isCompleted) return;

    await result.fold(
      onSuccess: (page) async {
        if ((export || cursor != null || back) &&
            page.queryId != previous?.queryId) {
          emit(
            state.copyWith(
              status: LedgerStatus.failure,
              clearPage: true,
              cursorHistory: const <String?>[],
              busy: false,
              errorMessage:
                  'Consulta interrompida ou carteira atualizada. Reinicie a consulta.',
            ),
          );
          return;
        }

        if (export) {
          if (masked ||
              !page.complete ||
              page.totalCount != page.rows.length) {
            emit(
              state.copyWith(
                status: LedgerStatus.failure,
                clearPage: true,
                cursorHistory: const <String?>[],
                busy: false,
                errorMessage:
                    'Consulta interrompida ou carteira atualizada. Reinicie a consulta.',
              ),
            );
            return;
          }
          final csv = _csvService.buildCsv(page);
          final saved = await _fileSaver.saveCsv(
            fileName: 'extrato-${state.view}-${page.revision}.csv',
            csvContent: csv,
          );
          if (isClosed || current != _requestId) return;
          saved.fold(
            onSuccess: (_) => emit(state.copyWith(busy: false)),
            onFailure: (_) => emit(
              state.copyWith(
                status: LedgerStatus.failure,
                clearPage: true,
                cursorHistory: const <String?>[],
                busy: false,
                errorMessage:
                    'Consulta interrompida ou carteira atualizada. Reinicie a consulta.',
              ),
            ),
          );
          return;
        }

        final nextHistory = List<String?>.of(state.cursorHistory);
        if (back) {
          if (nextHistory.isNotEmpty) nextHistory.removeLast();
        } else if (cursor == null) {
          nextHistory.clear();
          nextHistory.add(null);
        } else {
          nextHistory.add(cursor);
        }

        emit(
          state.copyWith(
            status: LedgerStatus.loaded,
            page: page,
            cursorHistory: List<String?>.unmodifiable(nextHistory),
            busy: false,
            clearError: true,
          ),
        );
      },
      onFailure: (failure) async {
        emit(
          state.copyWith(
            status: LedgerStatus.failure,
            clearPage: true,
            cursorHistory: const <String?>[],
            busy: false,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }
}

import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_dividend_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum DividendReconciliationStatus {
  idle,
  loading,
  ready,
  previewing,
  previewReady,
  confirming,
  confirmed,
  failure,
}

final class DividendReconciliationState extends Equatable {
  const DividendReconciliationState({
    this.status = DividendReconciliationStatus.idle,
    this.ticker = '',
    this.diagnosis,
    this.selectedSource,
    this.preview,
    this.errorMessage,
    this.reconcileRequested = false,
  });

  final DividendReconciliationStatus status;
  bool get busy =>
      status == DividendReconciliationStatus.loading ||
      status == DividendReconciliationStatus.previewing ||
      status == DividendReconciliationStatus.confirming;
  final String ticker;
  final AdminDividendDiagnosis? diagnosis;
  final String? selectedSource;
  final AdminDividendPreview? preview;
  final String? errorMessage;
  final bool reconcileRequested;

  DividendReconciliationState copyWith({
    DividendReconciliationStatus? status,
    String? ticker,
    AdminDividendDiagnosis? diagnosis,
    String? selectedSource,
    AdminDividendPreview? preview,
    String? errorMessage,
    bool? reconcileRequested,
    bool clearPreview = false,
    bool clearError = false,
    bool clearSelection = false,
  }) {
    return DividendReconciliationState(
      status: status ?? this.status,
      ticker: ticker ?? this.ticker,
      diagnosis: diagnosis ?? this.diagnosis,
      selectedSource: clearSelection
          ? null
          : (selectedSource ?? this.selectedSource),
      preview: clearPreview ? null : (preview ?? this.preview),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      reconcileRequested: reconcileRequested ?? this.reconcileRequested,
    );
  }

  @override
  List<Object?> get props => [
    status,
    ticker,
    diagnosis,
    selectedSource,
    preview,
    errorMessage,
    reconcileRequested,
  ];
}

@injectable
final class DividendReconciliationCubit
    extends Cubit<DividendReconciliationState> {
  DividendReconciliationCubit(this._repository)
    : super(const DividendReconciliationState());

  final AdminDividendRepository _repository;

  Completer<void>? _diagnostic;

  void cancelDiagnosis() {
    if (state.status != DividendReconciliationStatus.loading) return;
    _diagnostic?.complete();
    _diagnostic = null;
    emit(const DividendReconciliationState());
  }

  @override
  Future<void> close() {
    _diagnostic?.complete();
    return super.close();
  }

  Future<void> diagnose(String ticker) async {
    final clean = ticker.trim().toUpperCase();
    if (state.busy) return;
    if (clean.isEmpty) {
      emit(
        const DividendReconciliationState(
          status: DividendReconciliationStatus.failure,
          errorMessage: 'Informe o ticker para consultar.',
        ),
      );
      return;
    }
    emit(
      DividendReconciliationState(
        status: DividendReconciliationStatus.loading,
        ticker: clean,
      ),
    );
    final token = _diagnostic = Completer<void>();
    final result = await _repository.fetchSources(
      clean,
      cancelled: token.future,
    );
    if (isClosed || token.isCompleted) return;
    result.fold(
      onSuccess: (diagnosis) {
        if (diagnosis.ticker.toUpperCase() != clean) {
          emit(
            state.copyWith(
              status: DividendReconciliationStatus.failure,
              errorMessage:
                  'Não foi possível consultar as fontes. Confira a conexão e o ticker.',
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            status: DividendReconciliationStatus.ready,
            diagnosis: diagnosis,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: DividendReconciliationStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  void editTicker(String value) {
    if (!state.busy && value.trim().toUpperCase() != state.ticker) {
      emit(const DividendReconciliationState());
    }
  }

  void selectSource(String source) {
    if (state.busy ||
        state.diagnosis?.cacheAvailable != true ||
        state.diagnosis?.sources.any((s) => s.source == source && s.canWin) !=
            true) {
      return;
    }
    emit(
      state.copyWith(
        selectedSource: source,
        clearPreview: true,
        status: DividendReconciliationStatus.ready,
      ),
    );
  }

  Future<void> previewSelected() async {
    final source = state.selectedSource;
    if (state.busy || source == null || state.ticker.isEmpty) return;
    emit(
      state.copyWith(
        status: DividendReconciliationStatus.previewing,
        clearPreview: true,
        clearError: true,
      ),
    );
    final result = await _repository.preview(
      ticker: state.ticker,
      chosenSource: source,
    );
    if (isClosed) return;
    result.fold(
      onSuccess: (preview) {
        if (preview.ticker.toUpperCase() != state.ticker ||
            preview.chosenSource != source) {
          emit(
            state.copyWith(
              status: DividendReconciliationStatus.failure,
              errorMessage:
                  'Não foi possível gerar a prévia. Consulte as fontes novamente.',
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            status: DividendReconciliationStatus.previewReady,
            preview: preview,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: DividendReconciliationStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  Future<void> confirmSelected() async {
    final source = state.selectedSource;
    final preview = state.preview;
    if (state.busy ||
        source == null ||
        preview == null ||
        state.ticker.isEmpty ||
        preview.ticker.toUpperCase() != state.ticker ||
        preview.chosenSource != source) {
      return;
    }
    if (!preview.canConfirm) {
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.failure,
          clearPreview: true,
          errorMessage:
              'Prévia vencida ou incompleta. Consulte as fontes novamente.',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: DividendReconciliationStatus.confirming,
        clearError: true,
      ),
    );
    final result = await _repository.confirm(
      ticker: state.ticker,
      chosenSource: source,
      version: preview.version!,
      acceptEventCap: false,
    );
    if (isClosed) return;
    result.fold(
      onSuccess: (_) {
        emit(
          state.copyWith(
            status: DividendReconciliationStatus.confirmed,
            clearPreview: true,
            clearSelection: true,
            reconcileRequested: true,
          ),
        );
      },
      onFailure: (failure) {
        final status = failure is ServerFailure ? failure.statusCode : null;
        emit(
          state.copyWith(
            status: DividendReconciliationStatus.failure,
            errorMessage: failure.message,
            clearPreview: status == 403 || status == 409,
          ),
        );
      },
    );
  }

  void markReconcileHandled() {
    emit(state.copyWith(reconcileRequested: false));
  }
}

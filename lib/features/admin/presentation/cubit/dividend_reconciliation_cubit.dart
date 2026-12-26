import 'dart:async';

import 'package:dio/dio.dart';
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
    try {
      final diagnosis = await _repository.fetchSources(
        clean,
        cancelled: token.future,
      );
      if (isClosed || token.isCompleted) return;
      if (diagnosis.ticker.toUpperCase() != clean) {
        throw StateError('ticker');
      }
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.ready,
          diagnosis: diagnosis,
        ),
      );
    } catch (error) {
      if (isClosed || token.isCompleted) return;
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.failure,
          errorMessage: switch (error) {
            DioException(
              type: DioExceptionType.receiveTimeout ||
                  DioExceptionType.connectionTimeout,
            ) =>
              'As fontes demoraram para responder. Tente novamente.',
            DioException(response: Response(statusCode: 401 || 403)) =>
              'Confira sua sessão e a permissão de administrador.',
            DioException(response: Response(statusCode: final int code)) =>
              'Consulta indisponível (HTTP $code). Tente novamente.',
            _ => 'Não foi possível consultar as fontes. Confira a conexão e o ticker.',
          },
        ),
      );
    }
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
    try {
      final preview = await _repository.preview(
        ticker: state.ticker,
        chosenSource: source,
      );
      if (isClosed) return;
      if (preview.ticker.toUpperCase() != state.ticker ||
          preview.chosenSource != source) {
        throw StateError("preview");
      }
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.previewReady,
          preview: preview,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.failure,
          errorMessage:
              'Não foi possível gerar a prévia. Consulte as fontes novamente.',
        ),
      );
    }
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
    try {
      await _repository.confirm(
        ticker: state.ticker,
        chosenSource: source,
        version: preview.version!,
        acceptEventCap: false,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.confirmed,
          clearPreview: true,
          clearSelection: true,
          reconcileRequested: true,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      final status = error is DioException ? error.response?.statusCode : null;
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.failure,
          errorMessage: switch (status) {
            403 => 'Acesso administrativo não confirmado.',
            409 => 'A prévia mudou ou venceu. Consulte as fontes novamente.',
            503 => 'Confirmação pausada. A consulta continua disponível.',
            _ => 'Gravação sem confirmação. Repita a mesma prévia para recuperar o recibo.',
          },
          clearPreview: status == 403 || status == 409,
        ),
      );
    }
  }

  void markReconcileHandled() {
    emit(state.copyWith(reconcileRequested: false));
  }
}

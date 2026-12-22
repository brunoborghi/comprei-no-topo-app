import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_dividend_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

final class DividendReconciliationCubit
    extends Cubit<DividendReconciliationState> {
  DividendReconciliationCubit(this._repository)
    : super(const DividendReconciliationState());

  final AdminDividendRepository _repository;

  Future<void> diagnose(String ticker) async {
    final clean = ticker.trim().toUpperCase();
    emit(
      state.copyWith(
        status: DividendReconciliationStatus.loading,
        ticker: clean,
        clearPreview: true,
        clearError: true,
        clearSelection: true,
        reconcileRequested: false,
      ),
    );
    try {
      final diagnosis = await _repository.fetchSources(clean);
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.ready,
          diagnosis: diagnosis,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void selectSource(String source) {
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
    if (source == null || state.ticker.isEmpty) return;
    emit(
      state.copyWith(
        status: DividendReconciliationStatus.previewing,
        clearError: true,
      ),
    );
    try {
      final preview = await _repository.preview(
        ticker: state.ticker,
        chosenSource: source,
      );
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.previewReady,
          preview: preview,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> confirmSelected() async {
    final source = state.selectedSource;
    final preview = state.preview;
    if (source == null || preview == null || state.ticker.isEmpty) return;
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
        acceptEventCap: preview.exceedsEventCap,
      );
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.confirmed,
          reconcileRequested: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: DividendReconciliationStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void markReconcileHandled() {
    emit(state.copyWith(reconcileRequested: false));
  }
}

import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/repositories/tax_report_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum TaxReportStatus { initial, loading, ready, failure }

final class TaxReportState extends Equatable {
  const TaxReportState({
    this.status = TaxReportStatus.initial,
    this.selectedYear,
    this.report,
    this.failureMessage = '',
    this.isSavingInputs = false,
    this.isGeneratingPdf = false,
  });

  final TaxReportStatus status;
  final int? selectedYear;
  final TaxReportEntity? report;
  final String failureMessage;
  final bool isSavingInputs;
  final bool isGeneratingPdf;

  bool get failed => status == TaxReportStatus.failure;

  TaxReportState copyWith({
    TaxReportStatus? status,
    int? selectedYear,
    TaxReportEntity? report,
    bool clearReport = false,
    String? failureMessage,
    bool? isSavingInputs,
    bool? isGeneratingPdf,
  }) {
    return TaxReportState(
      status: status ?? this.status,
      selectedYear: selectedYear ?? this.selectedYear,
      report: clearReport ? null : (report ?? this.report),
      failureMessage: failureMessage ?? this.failureMessage,
      isSavingInputs: isSavingInputs ?? this.isSavingInputs,
      isGeneratingPdf: isGeneratingPdf ?? this.isGeneratingPdf,
    );
  }

  @override
  List<Object?> get props => [
    status,
    selectedYear,
    report,
    failureMessage,
    isSavingInputs,
    isGeneratingPdf,
  ];
}

@injectable
class TaxReportCubit extends Cubit<TaxReportState> {
  TaxReportCubit(
    this._repository,
    this._pdfGenerator,
    this._fileTransfer,
  ) : super(const TaxReportState());

  final TaxReportRepository _repository;
  final TaxPdfGeneratorService _pdfGenerator;
  final TaxFileTransferService _fileTransfer;

  int _generation = 0;

  Future<void> load([int? year, List<int>? fileBytes]) async {
    final id = ++_generation;
    final targetYear = year ?? state.selectedYear;
    emit(
      state.copyWith(
        status: TaxReportStatus.loading,
        selectedYear: targetYear,
        clearReport: true,
        failureMessage: '',
      ),
    );

    final result = fileBytes == null
        ? await _repository.fetchReport(year: targetYear)
        : await _repository.reconcileReport(fileBytes: fileBytes);

    if (isClosed || id != _generation) return;
    result.fold(
      onSuccess: (report) => emit(
        state.copyWith(
          status: TaxReportStatus.ready,
          selectedYear: report.year,
          report: report,
          failureMessage: '',
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: TaxReportStatus.failure,
          clearReport: true,
          failureMessage: failure.message,
        ),
      ),
    );
  }

  Future<Result<TaxReportEntity>> updateInputs(
    TaxReportEntity report,
    TaxInputsEntity changes,
  ) async {
    if (isClosed || !identical(report, state.report)) {
      return const Err(
        ValidationFailure(message: 'A consulta mudou. Reabra os ajustes.'),
      );
    }
    final id = ++_generation;
    emit(state.copyWith(isSavingInputs: true));

    final result = await _repository.updateInputs(
      year: report.year,
      revision: report.revision,
      inputs: changes,
    );

    if (isClosed) return result;
    result.fold(
      onSuccess: (updated) {
        if (id == _generation && identical(report, state.report)) {
          emit(
            state.copyWith(
              status: TaxReportStatus.ready,
              selectedYear: updated.year,
              report: updated,
              failureMessage: '',
              isSavingInputs: false,
            ),
          );
        } else {
          emit(state.copyWith(isSavingInputs: false));
        }
      },
      onFailure: (_) {
        emit(state.copyWith(isSavingInputs: false));
      },
    );
    return result;
  }

  Future<Result<TaxScenarioResultEntity>> simulateScenario(
    TaxScenarioRequestEntity request,
  ) {
    return _repository.simulateScenario(request);
  }

  Future<Result<void>> exportPdf(TaxReportEntity report) async {
    if (isClosed || !identical(report, state.report)) {
      return const Err(ValidationFailure(message: 'Consulta indisponível.'));
    }
    emit(state.copyWith(isGeneratingPdf: true));
    try {
      final bytes = await _pdfGenerator.generatePdf(report);
      if (isClosed || !identical(report, state.report)) {
        return const Err(ValidationFailure(message: 'Consulta indisponível.'));
      }
      return await _fileTransfer.saveFile(
        fileName: 'Conferencia-IR-${report.year}.pdf',
        bytes: bytes,
        mimeType: 'application/pdf',
      );
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível gerar o PDF.'),
      );
    } finally {
      if (!isClosed) {
        emit(state.copyWith(isGeneratingPdf: false));
      }
    }
  }

  Future<Result<void>> saveFile({
    required TaxReportEntity report,
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    if (isClosed || !identical(report, state.report)) {
      return const Err(ValidationFailure(message: 'Consulta indisponível.'));
    }
    return _fileTransfer.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
    );
  }

  Future<Result<Uint8List?>> pickJsonFile({
    required int maxBytes,
    required String limitExceededMessage,
  }) {
    return _fileTransfer.pickJsonFile(
      maxBytes: maxBytes,
      limitExceededMessage: limitExceededMessage,
    );
  }
}

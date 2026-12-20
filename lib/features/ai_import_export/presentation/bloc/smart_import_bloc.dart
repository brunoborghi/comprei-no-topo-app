import 'dart:typed_data';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_preset_detector.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class SmartImportEvent extends Equatable {
  const SmartImportEvent();

  @override
  List<Object?> get props => [];
}

final class SmartImportFileSelected extends SmartImportEvent {
  const SmartImportFileSelected({
    required this.fileName,
    required this.bytes,
    required this.existingSnapshot,
  });

  final String fileName;
  final Uint8List bytes;
  final PortfolioSnapshot existingSnapshot;

  @override
  List<Object?> get props => [fileName, bytes.length, existingSnapshot];
}

final class SmartImportRetryAiRequested extends SmartImportEvent {
  const SmartImportRetryAiRequested({required this.existingSnapshot});

  final PortfolioSnapshot existingSnapshot;

  @override
  List<Object?> get props => [existingSnapshot];
}

final class SmartImportFallbackLocalRequested extends SmartImportEvent {
  const SmartImportFallbackLocalRequested({required this.existingSnapshot});

  final PortfolioSnapshot existingSnapshot;

  @override
  List<Object?> get props => [existingSnapshot];
}

final class SmartImportRowUpdated extends SmartImportEvent {
  const SmartImportRowUpdated(this.updatedRow);

  final ImportPreviewRowEntity updatedRow;

  @override
  List<Object?> get props => [updatedRow];
}

final class SmartImportCommitRequested extends SmartImportEvent {
  const SmartImportCommitRequested({
    required this.ownerId,
    required this.isAuthenticated,
    required this.currentSnapshot,
  });

  final String ownerId;
  final bool isAuthenticated;
  final PortfolioSnapshot currentSnapshot;

  @override
  List<Object?> get props => [ownerId, isAuthenticated, currentSnapshot];
}

final class SmartImportReset extends SmartImportEvent {
  const SmartImportReset();
}

/// Strict linear sealed state machine per `.agents/rules/02-bloc-state-management.md`.
sealed class SmartImportState extends Equatable {
  const SmartImportState();

  @override
  List<Object?> get props => [];
}

final class SmartImportIdle extends SmartImportState {
  const SmartImportIdle();
}

final class SmartImportReadingFile extends SmartImportState {
  const SmartImportReadingFile(this.fileName);
  final String fileName;

  @override
  List<Object?> get props => [fileName];
}

final class SmartImportAnalyzingWithAi extends SmartImportState {
  const SmartImportAnalyzingWithAi(this.fileName);
  final String fileName;

  @override
  List<Object?> get props => [fileName];
}

final class SmartImportAiFailed extends SmartImportState {
  const SmartImportAiFailed({
    required this.fileName,
    required this.fileType,
    required this.sheets,
    required this.errorMessage,
  });

  final String fileName;
  final String fileType;
  final List<ParsedSheetData> sheets;
  final String errorMessage;

  @override
  List<Object?> get props => [fileName, fileType, sheets, errorMessage];
}

final class SmartImportReviewingProposal extends SmartImportState {
  const SmartImportReviewingProposal({
    required this.fileName,
    required this.sourceLabel,
    required this.usedAi,
    required this.usedFallback,
    required this.rows,
  });

  final String fileName;
  final String sourceLabel;
  final bool usedAi;
  final bool usedFallback;
  final List<ImportPreviewRowEntity> rows;

  int get newCount =>
      rows.where((r) => r.matchStatus == ImportMatchStatus.novo).length;
  int get duplicateCount =>
      rows.where((r) => r.matchStatus == ImportMatchStatus.duplicado).length;
  int get conflictCount =>
      rows.where((r) => r.matchStatus == ImportMatchStatus.conflito).length;
  int get actionableCount =>
      rows.where((r) => r.action != ImportRowAction.ignorar).length;

  @override
  List<Object?> get props => [fileName, sourceLabel, usedAi, usedFallback, rows];
}

final class SmartImportApplyingBatch extends SmartImportState {
  const SmartImportApplyingBatch(
    this.totalRows, {
    this.currentChunk = 1,
    this.totalChunks = 1,
  });

  final int totalRows;
  final int currentChunk;
  final int totalChunks;

  @override
  List<Object?> get props => [totalRows, currentChunk, totalChunks];
}

final class SmartImportCompleted extends SmartImportState {
  const SmartImportCompleted({
    required this.importedCount,
    required this.ignoredCount,
  });

  final int importedCount;
  final int ignoredCount;

  @override
  List<Object?> get props => [importedCount, ignoredCount];
}

final class SmartImportError extends SmartImportState {
  const SmartImportError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

@injectable
class SmartImportBloc extends Bloc<SmartImportEvent, SmartImportState> {
  SmartImportBloc(
    this._repository,
    this._deduplicationService,
    this._recordTransactionUseCase, [
    this._portfolioRepository,
    this._presetRegistry = const ImportPresetRegistry(),
  ]) : super(const SmartImportIdle()) {
    on<SmartImportFileSelected>(_onFileSelected, transformer: droppable());
    on<SmartImportRetryAiRequested>(_onRetryAi, transformer: droppable());
    on<SmartImportFallbackLocalRequested>(_onFallbackLocal);
    on<SmartImportRowUpdated>(_onRowUpdated);
    on<SmartImportCommitRequested>(_onCommit, transformer: droppable());
    on<SmartImportReset>((_, emit) => emit(const SmartImportIdle()));
  }

  static const int batchChunkSize = 400;

  final AiImportExportRepository _repository;
  final ImportDeduplicationService _deduplicationService;
  final RecordTransactionUseCase _recordTransactionUseCase;
  final PortfolioRepository? _portfolioRepository;
  final ImportPresetRegistry _presetRegistry;

  Future<void> _onFileSelected(
    SmartImportFileSelected event,
    Emitter<SmartImportState> emit,
  ) async {
    emit(SmartImportReadingFile(event.fileName));

    final parsedResult = await _repository.parseLocalFile(
      fileName: event.fileName,
      bytes: event.bytes,
    );

    await parsedResult.fold(
      onSuccess: (parsed) async {
        // Native Comprei no Topo JSON backup -> zero AI calls!
        if (parsed.isNativeBackup) {
          final rows = _deduplicationService.reconcileNativeBackup(
            backupSnapshot: parsed.nativeBackupSnapshot!,
            existingSnapshot: event.existingSnapshot,
          );
          emit(
            SmartImportReviewingProposal(
              fileName: event.fileName,
              sourceLabel: 'Backup Nativo Comprei no Topo (zero IA)',
              usedAi: false,
              usedFallback: false,
              rows: rows,
            ),
          );
          return;
        }

        // Level 1: Deterministic pluggable presets (zero AI calls)
        final presetOutcome = _presetRegistry.tryDetect(
          sheets: parsed.sheets,
          existingSnapshot: event.existingSnapshot,
        );
        if (presetOutcome is PresetRejectedFile) {
          emit(SmartImportError(presetOutcome.reason));
          return;
        }
        if (presetOutcome is PresetMatched) {
          emit(
            SmartImportReviewingProposal(
              fileName: event.fileName,
              sourceLabel: presetOutcome.sourceLabel,
              usedAi: false,
              usedFallback: false,
              rows: presetOutcome.rows,
            ),
          );
          return;
        }

        // Level 2: Universal Gemini AI + local heuristic fallback for any CSV/XLSX
        await _analyzeExternalSheetsWithAi(
          fileName: parsed.fileName,
          fileType: parsed.fileType,
          sheets: parsed.sheets,
          existingSnapshot: event.existingSnapshot,
          emit: emit,
        );
      },
      onFailure: (failure) async {
        emit(SmartImportError(failure.message));
      },
    );
  }

  Future<void> _onRetryAi(
    SmartImportRetryAiRequested event,
    Emitter<SmartImportState> emit,
  ) async {
    final current = state;
    if (current is! SmartImportAiFailed) return;

    await _analyzeExternalSheetsWithAi(
      fileName: current.fileName,
      fileType: current.fileType,
      sheets: current.sheets,
      existingSnapshot: event.existingSnapshot,
      emit: emit,
    );
  }

  void _onFallbackLocal(
    SmartImportFallbackLocalRequested event,
    Emitter<SmartImportState> emit,
  ) {
    final current = state;
    if (current is! SmartImportAiFailed) return;

    final proposal = _deduplicationService.buildLocalHeuristicProposal(
      current.sheets,
    );
    final rows = _deduplicationService.buildPreviewRows(
      sheets: current.sheets,
      proposal: proposal,
      existingSnapshot: event.existingSnapshot,
    );
    emit(
      SmartImportReviewingProposal(
        fileName: current.fileName,
        sourceLabel: proposal.detectedSource,
        usedAi: false,
        usedFallback: true,
        rows: rows,
      ),
    );
  }

  void _onRowUpdated(
    SmartImportRowUpdated event,
    Emitter<SmartImportState> emit,
  ) {
    final current = state;
    if (current is! SmartImportReviewingProposal) return;

    final updatedRows = current.rows
        .map(
          (r) => r.rowId == event.updatedRow.rowId ? event.updatedRow : r,
        )
        .toList(growable: false);

    emit(
      SmartImportReviewingProposal(
        fileName: current.fileName,
        sourceLabel: current.sourceLabel,
        usedAi: current.usedAi,
        usedFallback: current.usedFallback,
        rows: updatedRows,
      ),
    );
  }

  Future<void> _onCommit(
    SmartImportCommitRequested event,
    Emitter<SmartImportState> emit,
  ) async {
    final current = state;
    if (current is! SmartImportReviewingProposal) return;

    final toApply = current.rows
        .where((r) => r.action != ImportRowAction.ignorar)
        .where((r) => r.type.isCorporateEvent || r.totalBrl > 0 || r.quantity > 0)
        .toList(growable: false);
    final ignoredCount = current.rows.length - toApply.length;

    if (event.isAuthenticated &&
        event.ownerId != 'guest' &&
        _portfolioRepository != null) {
      final now = DateTime.now().toUtc();
      final entities = toApply
          .map(
            (row) => PortfolioTransactionEntity(
              id: row.rowId,
              ownerId: event.ownerId,
              date: row.date,
              group: row.type.defaultGroup,
              type: row.type,
              ticker: row.ticker,
              assetClass: row.assetClass,
              quantity: row.quantity,
              unitPrice: row.unitPrice,
              totalBrl: row.totalBrl,
              feesBrl: row.feesBrl,
              status: 'Confirmado',
              notes: row.notes,
              yieldCurve: row.yieldCurve,
              currency: row.currency,
              externalId: row.externalId,
              eventFactor: row.eventFactor,
              createdAt: now,
              updatedAt: now,
            ),
          )
          .toList(growable: false);

      final totalChunks =
          entities.isEmpty ? 1 : (entities.length / batchChunkSize).ceil();
      var imported = 0;
      var skippedByServer = 0;

      for (var chunkIndex = 0; chunkIndex < totalChunks; chunkIndex++) {
        final start = chunkIndex * batchChunkSize;
        final end = (start + batchChunkSize).clamp(0, entities.length);
        final chunk = entities.sublist(start, end);
        if (chunk.isEmpty) continue;

        emit(
          SmartImportApplyingBatch(
            toApply.length,
            currentChunk: chunkIndex + 1,
            totalChunks: totalChunks,
          ),
        );

        final res = await _portfolioRepository.importTransactionsBatch(
          ownerId: event.ownerId,
          isAuthenticated: event.isAuthenticated,
          transactions: chunk,
        );

        String? chunkError;
        res.fold(
          onSuccess: (outcome) {
            imported += outcome.importedCount;
            skippedByServer += outcome.skippedDuplicatesCount;
          },
          onFailure: (failure) {
            chunkError = failure.message;
          },
        );

        if (chunkError != null) {
          emit(SmartImportError(chunkError!));
          return;
        }
      }

      emit(
        SmartImportCompleted(
          importedCount: imported,
          ignoredCount: ignoredCount + skippedByServer,
        ),
      );
      return;
    }

    emit(SmartImportApplyingBatch(toApply.length));

    var workingSnapshot = event.currentSnapshot;
    var imported = 0;

    for (final row in toApply) {
      if (!row.type.isCorporateEvent && row.totalBrl <= 0) continue;
      final res = await _recordTransactionUseCase(
        RecordTransactionParams(
          ownerId: event.ownerId,
          isAuthenticated: event.isAuthenticated,
          currentSnapshot: workingSnapshot,
          date: row.date,
          type: row.type,
          ticker: row.ticker,
          assetName: row.name,
          assetClass: row.assetClass,
          sector: 'Importado',
          currency: row.currency,
          quantity: row.quantity,
          unitPrice: row.unitPrice,
          totalBrl: row.totalBrl,
          feesBrl: row.feesBrl,
          notes: row.notes,
          yieldCurve: row.yieldCurve,
        ),
      );
      res.fold(
        onSuccess: (outcome) {
          workingSnapshot = outcome.snapshot;
          imported++;
        },
        onFailure: (_) {},
      );
    }

    emit(
      SmartImportCompleted(
        importedCount: imported,
        ignoredCount: ignoredCount,
      ),
    );
  }

  Future<void> _analyzeExternalSheetsWithAi({
    required String fileName,
    required String fileType,
    required List<ParsedSheetData> sheets,
    required PortfolioSnapshot existingSnapshot,
    required Emitter<SmartImportState> emit,
  }) async {
    emit(SmartImportAnalyzingWithAi(fileName));

    final aiResult = await _repository.analyzeImportWithAi(
      fileName: fileName,
      fileType: fileType,
      sheets: sheets,
    );

    aiResult.fold(
      onSuccess: (proposal) {
        final rows = _deduplicationService.buildPreviewRows(
          sheets: sheets,
          proposal: proposal,
          existingSnapshot: existingSnapshot,
        );
        emit(
          SmartImportReviewingProposal(
            fileName: fileName,
            sourceLabel: '${proposal.detectedSource} (${proposal.model})',
            usedAi: true,
            usedFallback: proposal.usedFallback,
            rows: rows,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          SmartImportAiFailed(
            fileName: fileName,
            fileType: fileType,
            sheets: sheets,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }
}

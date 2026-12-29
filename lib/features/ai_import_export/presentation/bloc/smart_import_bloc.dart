import 'dart:typed_data';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_preset_detector.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/usecases/read_transfer_file.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:crypto/crypto.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class SmartImportEvent extends Equatable {
  const SmartImportEvent();

  @override
  List<Object?> get props => [];
}

final class SmartImportPickRequested extends SmartImportEvent {
  const SmartImportPickRequested(this.ownerId, this.snapshot, {this.dropped});
  final String ownerId;
  final PortfolioSnapshot snapshot;

  /// Arquivo solto na área. Nulo abre o seletor.
  final ImportSource? dropped;
  @override
  List<Object?> get props => [ownerId, snapshot, dropped];
}

final class SmartImportFileSelected extends SmartImportEvent {
  const SmartImportFileSelected({
    required this.fileName,
    required this.bytes,
    this.ownerId,
    required this.existingSnapshot,
  });

  final String fileName;
  final Uint8List bytes;
  final String? ownerId;
  final PortfolioSnapshot existingSnapshot;

  @override
  List<Object?> get props => [
    fileName,
    bytes.length,
    existingSnapshot,
    ownerId,
  ];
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

final class SmartImportStopRequested extends SmartImportEvent {
  const SmartImportStopRequested();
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

final class SmartImportSelecting extends SmartImportState {
  const SmartImportSelecting();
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
    required this.failure,
  });

  final String fileName;
  final String fileType;
  final List<ParsedSheetData> sheets;
  final Failure failure;
  String get errorMessage => failure.message;

  @override
  List<Object?> get props => [fileName, fileType, sheets, failure];
}

final class SmartImportReviewingProposal extends SmartImportState {
  const SmartImportReviewingProposal({
    required this.fileName,
    required this.sourceLabel,
    required this.usedAi,
    required this.usedFallback,
    this.checkpoint,
    required this.rows,
  });

  final String fileName;
  final String sourceLabel;
  final bool usedAi;
  final bool usedFallback;
  final ImportCheckpoint? checkpoint;
  final List<ImportPreviewRowEntity> rows;

  int get newCount =>
      rows.where((r) => r.matchStatus == ImportMatchStatus.novo).length;
  int get duplicateCount =>
      rows.where((r) => r.matchStatus == ImportMatchStatus.duplicado).length;
  int get conflictCount =>
      rows.where((r) => r.matchStatus == ImportMatchStatus.conflito).length;
  int get unresolved =>
      rows.where((r) => r.action == ImportRowAction.revisar).length;
  int get actionableCount => rows.where(canApply).length;
  static bool canApply(ImportPreviewRowEntity r) =>
      r.action == ImportRowAction.importar &&
      (r.type != TransactionType.amortizacao ||
          (r.assetClass == AssetClass.rendaFixa && r.totalBrl > 0)) &&
      (r.type.isCorporateEvent || r.totalBrl > 0 || r.quantity > 0);

  @override
  List<Object?> get props => [
    fileName,
    sourceLabel,
    usedAi,
    usedFallback,
    checkpoint,
    rows,
  ];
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
    this.batch,
  });

  final int importedCount;
  final int ignoredCount;

  /// Identifica o arquivo que esta tela acabou de enviar, para o destaque
  /// aparecer uma vez. Nulo quando ele já estava importado. Não diferencia dois
  /// resultados.
  final String? batch;

  @override
  List<Object?> get props => [importedCount, ignoredCount];
}

final class SmartImportError extends SmartImportState {
  SmartImportError(String message, {this.refresh = false})
    : failure = ValidationFailure(message: message);
  const SmartImportError.fromFailure(this.failure, {this.refresh = false});
  final bool refresh;
  final Failure failure;
  String get message => failure.message;

  @override
  List<Object?> get props => [failure, refresh];
}

@injectable
class SmartImportBloc extends Bloc<SmartImportEvent, SmartImportState> {
  SmartImportBloc(
    this._repository,
    this._deduplicationService,
    this._recordTransactionUseCase,
    this._portfolioRepository,
    this._commands,
    this._files, [
    this._presetRegistry = const ImportPresetRegistry(),
  ]) : super(const SmartImportIdle()) {
    on<SmartImportPickRequested>(_pick);
    on<SmartImportFileSelected>(_onFileSelected, transformer: restartable());
    on<SmartImportRetryAiRequested>(_onRetryAi);
    on<SmartImportFallbackLocalRequested>(_onFallbackLocal);
    on<SmartImportRowUpdated>(_onRowUpdated);
    on<SmartImportCommitRequested>(_onCommit, transformer: droppable());
    on<SmartImportStopRequested>((_, emit) {
      if (state is SmartImportApplyingBatch) {
        _stopping = true;
      }
    });
    on<SmartImportReset>((_, emit) {
      if (state is SmartImportApplyingBatch) return;
      _invalidate();
      emit(const SmartImportIdle());
    });
  }

  static const int batchChunkSize = 400;

  final AiImportExportRepository _repository;
  final ImportDeduplicationService _deduplicationService;
  final RecordTransactionUseCase _recordTransactionUseCase;
  final PortfolioRepository _portfolioRepository;
  final ImportPresetRegistry _presetRegistry;
  final PortfolioCommandCoordinator _commands;
  final TransferFiles _files;
  static const _read = ReadTransferFile();

  bool _stopping = false;
  String _fileId = '';
  String? _owner;
  int? _revision;
  ImportCheckpoint? _checkpoint;

  List<ImportPreviewRowEntity> _review(List<ImportPreviewRowEntity> rows) {
    final seen = <String>{};
    final result = <ImportPreviewRowEntity>[];
    for (final (index, row) in rows.indexed) {
      final key =
          row.externalId?.trim().toLowerCase() ??
          [
            row.date,
            row.type.label,
            row.ticker.toUpperCase(),
            row.quantity.toStringAsFixed(8),
            row.unitPrice.toStringAsFixed(4),
            row.totalBrl.toStringAsFixed(2),
          ].join('|');
      final repeated = !seen.add(key);
      if (index < (_checkpoint?.processed ?? 0)) {
        continue;
      }
      result.add(
        repeated
            ? row.copyWith(
                matchStatus: ImportMatchStatus.conflito,
                action: ImportRowAction.revisar,
                reason: row.externalId == null
                    ? 'Valores repetidos no arquivo. Importe somente se for outra operação.'
                    : 'Identificador externo repetido. Confira a origem.',
              )
            : row.matchStatus == ImportMatchStatus.novo
            ? row
            : row.copyWith(action: ImportRowAction.revisar),
      );
    }
    return result;
  }

  int _generation = 0;
  CancellationSignal? _pending;
  void _invalidate() {
    _generation++;
    _pending?.cancel();
    _pending = null;
    _fileId = '';
    _owner = null;
    _revision = null;
    _checkpoint = null;
  }

  @override
  Future<void> close() {
    _invalidate();
    return super.close();
  }

  Future<void> _pick(
    SmartImportPickRequested event,
    Emitter<SmartImportState> emit,
  ) async {
    if (isClosed || state is! SmartImportIdle) return;
    _invalidate();
    final signal = _pending = CancellationSignal();
    bool active() => !isClosed && !emit.isDone && !signal.cancelled;
    var source = event.dropped;
    if (source == null) {
      emit(const SmartImportSelecting());
      final picked = await _files.select();
      if (!active()) return;
      source = picked.dataOrNull;
      if (source == null) {
        final error = picked.failureOrNull;
        emit(
          error == null
              ? const SmartImportIdle()
              : SmartImportError.fromFailure(error),
        );
        return;
      }
    }
    emit(SmartImportReadingFile(source.name));
    final result = await _read(source, signal);
    if (!active()) return;
    final bytes = result.dataOrNull;
    if (bytes == null) {
      final error = result.failureOrNull;
      emit(
        error == null
            ? const SmartImportIdle()
            : SmartImportError.fromFailure(error),
      );
      return;
    }
    await _prepare(
      SmartImportFileSelected(
        fileName: source.name,
        bytes: bytes,
        ownerId: event.ownerId,
        existingSnapshot: event.snapshot,
      ),
      emit,
    );
  }

  Future<void> _onFileSelected(
    SmartImportFileSelected event,
    Emitter<SmartImportState> emit,
  ) async {
    if (state is SmartImportApplyingBatch) return;
    if (isClosed) return;
    _invalidate();
    _pending = CancellationSignal();
    emit(SmartImportReadingFile(event.fileName));
    await _prepare(event, emit);
  }

  Future<void> _prepare(
    SmartImportFileSelected event,
    Emitter<SmartImportState> emit,
  ) async {
    final version = _generation;

    final epoch = event.existingSnapshot.importEpoch;
    final hash = sha256.convert(event.bytes).toString();
    _fileId = epoch == 0 ? hash : 'r${epoch}_$hash';
    _owner = event.ownerId;
    _revision = event.existingSnapshot.revision;
    _checkpoint = null;
    if (event.ownerId != null) {
      final result = await _portfolioRepository.importProgress(
        event.ownerId!,
        _fileId,
        cancellation: _pending,
      );
      if (emit.isDone || version != _generation) return;
      if (result.isErr) {
        emit(
          const SmartImportError.fromFailure(
            NetworkFailure(
              message:
                  'Não foi possível consultar a importação. Nada foi enviado.',
            ),
          ),
        );
        return;
      }
      final progress = result.dataOrNull;
      if (progress != null && progress.processed == progress.total) {
        emit(
          SmartImportCompleted(
            importedCount: progress.confirmed,
            ignoredCount: progress.ignored,
          ),
        );
        return;
      }
      if (progress != null && progress.revision != _revision) {
        emit(
          SmartImportError(
            'Carteira alterada. ${progress.confirmed} confirmados e ${progress.total - progress.processed} não enviados. Confira o extrato antes de continuar.',
            refresh: true,
          ),
        );
        return;
      }
      _checkpoint = progress;
    }
    final parsedResult = await _repository.parseLocalFile(
      fileName: event.fileName,
      bytes: event.bytes,
    );

    if (emit.isDone || version != _generation) return;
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
              sourceLabel: 'JSON · somente operações, sem restaurar a carteira',
              usedAi: false,
              usedFallback: false,
              checkpoint: _checkpoint,
              rows: _review(rows),
            ),
          );
          return;
        }

        final ledger = _deduplicationService.nativeLedger(
          parsed.sheets,
          event.existingSnapshot,
        );
        if (ledger != null) {
          emit(
            SmartImportReviewingProposal(
              fileName: event.fileName,
              sourceLabel: 'Extrato nativo · leitura local',
              usedAi: false,
              usedFallback: false,
              checkpoint: _checkpoint,
              rows: _review(ledger),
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
              checkpoint: _checkpoint,
              rows: _review(presetOutcome.rows),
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
        emit(SmartImportError.fromFailure(failure));
      },
    );
  }

  Future<void> _onRetryAi(
    SmartImportRetryAiRequested event,
    Emitter<SmartImportState> emit,
  ) async {
    final current = state;
    if (isClosed || current is! SmartImportAiFailed) return;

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
        checkpoint: _checkpoint,
        rows: _review(rows),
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
        .map((r) => r.rowId == event.updatedRow.rowId ? event.updatedRow : r)
        .toList(growable: false);

    emit(
      SmartImportReviewingProposal(
        fileName: current.fileName,
        sourceLabel: current.sourceLabel,
        usedAi: current.usedAi,
        usedFallback: current.usedFallback,
        checkpoint: current.checkpoint,
        rows: updatedRows,
      ),
    );
  }

  Future<void> _onCommit(
    SmartImportCommitRequested event,
    Emitter<SmartImportState> emit,
  ) async {
    final version = _generation;
    final proposal = state;
    if (proposal is! SmartImportReviewingProposal) return;
    await _commands.run(event.ownerId, () async {
      if (isClosed ||
          emit.isDone ||
          version != _generation ||
          !identical(proposal, state)) {
        return;
      }
      await _apply(event, emit, proposal);
    });
  }

  Future<void> _apply(
    SmartImportCommitRequested event,
    Emitter<SmartImportState> emit,
    SmartImportReviewingProposal current,
  ) async {
    if (current.unresolved > 0) {
      return;
    }
    final toApply = current.rows
        .where(SmartImportReviewingProposal.canApply)
        .toList(growable: false);
    if (toApply.isEmpty &&
        current.checkpoint == null &&
        current.rows.every((r) => r.action == ImportRowAction.ignorar)) {
      return;
    }
    for (final (index, row) in current.rows.indexed) {
      if (row.action != ImportRowAction.importar) {
        continue;
      }
      final date = DateTime.tryParse(row.date);
      if (row.ticker.isEmpty ||
          date == null ||
          date.toIso8601String().substring(0, 10) != row.date ||
          ![
            row.quantity,
            row.unitPrice,
            row.totalBrl,
            row.feesBrl,
          ].every((n) => n.isFinite && n >= 0) ||
          (!row.type.isCorporateEvent && row.totalBrl <= 0)) {
        emit(
          SmartImportError(
            'Linha ${(current.checkpoint?.processed ?? 0) + index + 1} rejeitada. Confira data, moeda, valor, sinais e taxas. Nada foi enviado.',
          ),
        );
        return;
      }
    }
    final ignoredCount = current.rows.length - toApply.length;

    if (_owner != null && _owner != event.ownerId) {
      emit(SmartImportError('A conta mudou. Selecione o arquivo novamente.'));
      return;
    }
    if (event.isAuthenticated && event.ownerId != 'guest') {
      final prior = current.checkpoint;
      final offset = prior?.processed ?? 0;
      final total = offset + current.rows.length;
      final revision = event.currentSnapshot.revision;
      if (_owner != event.ownerId ||
          revision == null ||
          revision != _revision ||
          (prior != null && prior.total != total) ||
          total > 100000) {
        emit(
          SmartImportError(
            'Arquivo, conta ou revisão incompatível. Atualize a carteira e selecione o arquivo novamente.',
          ),
        );
        return;
      }
      _stopping = false;
      final now = DateTime.now().toUtc();
      final entities = current.rows
          .map((row) => row.toImportTransaction(event.ownerId, now))
          .toList(growable: false);

      final totalChunks = (total / batchChunkSize).ceil();
      var imported = prior?.confirmed ?? 0;
      var skippedByServer = prior?.ignored ?? 0;
      final first = offset ~/ batchChunkSize;
      for (var chunkIndex = first; chunkIndex < totalChunks; chunkIndex++) {
        if (emit.isDone || isClosed) {
          return;
        }
        if (_stopping) {
          emit(
            SmartImportError(
              'Envio interrompido. $imported confirmados, $skippedByServer ignorados e ${total - imported - skippedByServer} não enviados. Selecione o mesmo arquivo para retomar.',
              refresh: true,
            ),
          );
          return;
        }
        final start = (chunkIndex - first) * batchChunkSize;
        final end = (start + batchChunkSize).clamp(0, entities.length);
        final chunk = entities.sublist(start, end);
        if (chunk.isEmpty) continue;

        emit(
          SmartImportApplyingBatch(
            total,
            currentChunk: chunkIndex + 1,
            totalChunks: totalChunks,
          ),
        );

        final res = await _portfolioRepository.importTransactionsBatch(
          ownerId: event.ownerId,
          isAuthenticated: event.isAuthenticated,
          transactions: chunk,
          window: ImportWindow(
            _fileId,
            total,
            chunkIndex,
            revision + chunkIndex - first,
            current.rows
                .sublist(start, end)
                .map(
                  (r) => !SmartImportReviewingProposal.canApply(r)
                      ? 'ignore'
                      : r.matchStatus == ImportMatchStatus.novo
                      ? 'include'
                      : 'distinct',
                )
                .toList(),
          ),
        );

        if (emit.isDone || isClosed) return;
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
          emit(
            SmartImportError(
              'Não recebemos a confirmação da parte ${chunkIndex + 1} de $totalChunks. Antes dela, $imported registros foram confirmados e $skippedByServer ignorados. Selecione o mesmo arquivo para consultar o progresso. $chunkError',
              refresh: true,
            ),
          );
          return;
        }
      }

      emit(
        SmartImportCompleted(
          importedCount: imported,
          ignoredCount: skippedByServer,
          batch: _fileId,
        ),
      );
      return;
    }

    emit(SmartImportApplyingBatch(toApply.length));

    var workingSnapshot = event.currentSnapshot;
    var imported = 0;

    _stopping = false;
    for (final row in toApply) {
      if (isClosed || emit.isDone) return;
      if (_stopping) {
        emit(
          SmartImportError(
            'Envio interrompido. $imported registros confirmados. Confira o extrato antes de reenviar.',
            refresh: true,
          ),
        );
        return;
      }
      if (!row.type.isCorporateEvent && row.totalBrl <= 0) {
        emit(
          SmartImportError(
            'Valor inválido para ${row.ticker}. $imported registros confirmados. Confira o extrato.',
            refresh: true,
          ),
        );
        return;
      }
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
      if (isClosed || emit.isDone) return;
      String? error;
      res.fold(
        onSuccess: (outcome) {
          workingSnapshot = outcome.snapshot;
          imported++;
        },
        onFailure: (failure) {
          error = failure.message;
        },
      );
      if (error != null) {
        emit(
          SmartImportError(
            'Importação interrompida. $imported registros confirmados. Confira o extrato antes de reenviar. $error',
            refresh: true,
          ),
        );
        return;
      }
    }

    emit(
      SmartImportCompleted(
        importedCount: imported,
        ignoredCount: ignoredCount,
        batch: _fileId,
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
    final version = _generation;
    emit(SmartImportAnalyzingWithAi(fileName));

    final aiResult = await _repository.analyzeImportWithAi(
      cancellation: _pending,
      fileName: fileName,
      fileType: fileType,
      sheets: sheets,
    );

    if (emit.isDone || version != _generation) return;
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
            checkpoint: _checkpoint,
            rows: _review(rows),
          ),
        );
      },
      onFailure: (failure) {
        emit(
          SmartImportAiFailed(
            fileName: fileName,
            fileType: fileType,
            sheets: sheets,
            failure: failure,
          ),
        );
      },
    );
  }
}

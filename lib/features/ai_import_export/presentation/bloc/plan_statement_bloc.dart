import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/copy/plan_statement_copy.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/usecases/read_transfer_file.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/plan_statement_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class PlanStatementEvent extends Equatable {
  const PlanStatementEvent();
  @override
  List<Object?> get props => [];
}

/// Escolher o PDF e pedir a primeira prévia, sem migrar.
final class PlanFileRequested extends PlanStatementEvent {
  const PlanFileRequested({
    required this.ownerId,
    required this.revision,
    this.dropped,
  });
  final String ownerId;

  /// A do livro à vista. É a que a gravação vai exigir.
  final int revision;

  /// Arquivo solto na área. Nulo abre o seletor.
  final ImportSource? dropped;
  @override
  List<Object?> get props => [ownerId, revision];
}

/// Outra prévia do mesmo arquivo: para migrar ou porque a carteira mudou.
final class PlanPreviewRequested extends PlanStatementEvent {
  const PlanPreviewRequested({required this.revision, this.mode});
  final int revision;

  /// Nulo mantém o modo da prévia anterior.
  final PlanStatementMode? mode;
  @override
  List<Object?> get props => [revision, mode];
}

/// A pessoa conferiu e confirmou. Sem resposta, o mesmo evento repete o envio
/// com a mesma chave.
final class PlanImportConfirmed extends PlanStatementEvent {
  const PlanImportConfirmed();
}

final class PlanStatementReset extends PlanStatementEvent {
  const PlanStatementReset();
}

sealed class PlanStatementState extends Equatable {
  const PlanStatementState();
  @override
  List<Object?> get props => [];
}

final class PlanIdle extends PlanStatementState {
  const PlanIdle();
}

final class PlanSelecting extends PlanStatementState {
  const PlanSelecting();
}

final class PlanReadingFile extends PlanStatementState {
  const PlanReadingFile(this.fileName);
  final String fileName;
  @override
  List<Object?> get props => [fileName];
}

final class PlanPreviewing extends PlanStatementState {
  const PlanPreviewing(this.fileName, this.mode);
  final String fileName;
  final PlanStatementMode mode;
  @override
  List<Object?> get props => [fileName, mode];
}

final class PlanReviewing extends PlanStatementState {
  const PlanReviewing({
    required this.fileName,
    required this.mode,
    required this.revision,
    required this.preview,
    this.failure,
  });
  final String fileName;
  final PlanStatementMode mode;
  final int revision;
  final PlanStatementPreview preview;

  /// O último envio não teve confirmação. A prévia continua aberta.
  final Failure? failure;
  bool get unconfirmed => failure != null;
  bool get migrating => mode == PlanStatementMode.migrate;

  PlanReviewing withFailure(Failure? failure) => PlanReviewing(
    fileName: fileName,
    mode: mode,
    revision: revision,
    preview: preview,
    failure: failure,
  );

  @override
  List<Object?> get props => [fileName, mode, revision, preview, failure];
}

final class PlanImporting extends PlanStatementState {
  const PlanImporting(this.review);
  final PlanReviewing review;
  @override
  List<Object?> get props => [review];
}

final class PlanImported extends PlanStatementState {
  const PlanImported(this.receipt, this.mode);
  final PlanImportReceipt receipt;
  final PlanStatementMode mode;
  bool get migrated => mode == PlanStatementMode.migrate && receipt.changed;
  @override
  List<Object?> get props => [receipt, mode];
}

/// Nada foi gravado e a prévia venceu. O arquivo continua na memória.
final class PlanOutdated extends PlanStatementState {
  const PlanOutdated(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure];
}

final class PlanFailed extends PlanStatementState {
  const PlanFailed(this.failure, {this.canRetry = false});
  final Failure failure;

  /// O arquivo está bom: dá para pedir a prévia de novo.
  final bool canRetry;
  @override
  List<Object?> get props => [failure, canRetry];
}

/// O extrato da previdência, do arquivo à gravação. Eventos: a escolha e a
/// prévia são canceláveis por [PlanStatementReset] e por [close]; a gravação é
/// `droppable` e passa pela fila única do titular.
@injectable
class PlanStatementBloc extends Bloc<PlanStatementEvent, PlanStatementState> {
  PlanStatementBloc(this._plans, this._files, this._commands)
    : super(const PlanIdle()) {
    on<PlanFileRequested>(_pick);
    on<PlanPreviewRequested>(_again);
    on<PlanImportConfirmed>(_import, transformer: droppable());
    on<PlanStatementReset>((_, emit) {
      if (state is PlanImporting) return;
      _invalidate();
      emit(const PlanIdle());
    });
  }

  final PlanStatementRepository _plans;
  final TransferFiles _files;
  final PortfolioCommandCoordinator _commands;
  static const _read = ReadTransferFile();

  CancellationSignal? _pending;
  PlanStatementFile? _file;
  String? _owner;
  PlanStatementMode _mode = PlanStatementMode.append;

  /// A gravação sem resposta. Repetir usa este mesmo objeto.
  PlanImportAttempt? _attempt;

  void _invalidate() {
    _pending?.cancel();
    _pending = null;
    _file = null;
    _owner = null;
    _attempt = null;
    _mode = PlanStatementMode.append;
  }

  @override
  Future<void> close() {
    _invalidate();
    return super.close();
  }

  Future<void> _pick(
    PlanFileRequested event,
    Emitter<PlanStatementState> emit,
  ) async {
    if (isClosed || state is! PlanIdle) return;
    _invalidate();
    final signal = _pending = CancellationSignal();
    bool active() => !isClosed && !emit.isDone && !signal.cancelled;
    void fail(Failure? failure) =>
        emit(failure == null ? const PlanIdle() : PlanFailed(failure));

    var source = event.dropped;
    if (source == null) {
      emit(const PlanSelecting());
      final picked = await _files.selectPdf();
      if (!active()) return;
      source = picked.dataOrNull;
      if (source == null) return fail(picked.failureOrNull);
    }
    // O seletor de alguns aparelhos ignora o filtro de extensão.
    if (!PlanStatementFile.hasPdfName(source.name)) {
      return fail(
        const ImportParseFailure(message: PlanStatementCopy.invalidFile),
      );
    }
    emit(PlanReadingFile(source.name));
    final result = await _read(
      source,
      signal,
      maxBytes: PlanStatementFile.maxBytes,
    );
    if (!active()) return;
    final bytes = result.dataOrNull;
    if (bytes == null) return fail(result.failureOrNull);
    if (!PlanStatementFile.isPdf(bytes)) {
      return fail(
        const ImportParseFailure(message: PlanStatementCopy.invalidFile),
      );
    }
    _file = PlanStatementFile(source.name, bytes);
    _owner = event.ownerId;
    await _preview(event.revision, PlanStatementMode.append, emit);
  }

  Future<void> _again(
    PlanPreviewRequested event,
    Emitter<PlanStatementState> emit,
  ) async {
    final current = state;
    final allowed = switch (current) {
      // Um envio sem resposta primeiro se confirma, com a mesma chave.
      PlanReviewing(:final unconfirmed) => !unconfirmed,
      PlanOutdated() => true,
      PlanFailed(:final canRetry) => canRetry,
      _ => false,
    };
    if (!allowed || _file == null) return;
    await _preview(event.revision, event.mode ?? _mode, emit);
  }

  Future<void> _preview(
    int revision,
    PlanStatementMode mode,
    Emitter<PlanStatementState> emit,
  ) async {
    final file = _file!, owner = _owner!;
    _pending?.cancel();
    final signal = _pending = CancellationSignal();
    _attempt = null;
    _mode = mode;
    emit(PlanPreviewing(file.name, mode));
    final result = await _plans.preview(
      ownerId: owner,
      file: file,
      mode: mode,
      cancellation: signal,
    );
    if (isClosed || emit.isDone || signal.cancelled) return;
    result.fold(
      onSuccess: (preview) => emit(
        PlanReviewing(
          fileName: file.name,
          mode: mode,
          revision: revision,
          preview: preview,
        ),
      ),
      onFailure: (failure) => emit(PlanFailed(failure, canRetry: true)),
    );
  }

  Future<void> _import(
    PlanImportConfirmed event,
    Emitter<PlanStatementState> emit,
  ) async {
    final review = state;
    final file = _file, owner = _owner;
    if (isClosed ||
        review is! PlanReviewing ||
        !review.preview.canImport ||
        file == null ||
        owner == null) {
      return;
    }
    final preview = review.preview;
    final attempt = _attempt ??= PlanImportAttempt(
      operationId: _plans.newOperation(),
      ownerId: owner,
      revision: review.revision,
      file: file,
      mode: review.mode,
      migratedTicker: review.migrating && (preview.swap?.removedCount ?? 0) > 0
          ? preview.ticker
          : null,
    );
    emit(PlanImporting(review.withFailure(null)));
    // Fechar a tela não interrompe o envio. A próxima leitura da carteira
    // confirma o que aconteceu.
    final result = await _commands.run(owner, () => _plans.import(attempt));
    if (isClosed || emit.isDone) return;
    result.fold(
      onSuccess: (outcome) {
        switch (outcome) {
          case PlanImportReceipt():
            _invalidate();
            emit(PlanImported(outcome, review.mode));
          case PlanImportBlocked(:final preview):
            _attempt = null;
            emit(
              PlanReviewing(
                fileName: review.fileName,
                mode: review.mode,
                revision: review.revision,
                preview: preview,
              ),
            );
        }
      },
      onFailure: (failure) {
        if (PlanFailure.isUncertain(failure)) {
          emit(review.withFailure(failure));
          return;
        }
        _attempt = null;
        emit(
          PlanFailure.isOutdated(failure)
              ? PlanOutdated(failure)
              : PlanFailed(failure),
        );
      },
    );
  }
}

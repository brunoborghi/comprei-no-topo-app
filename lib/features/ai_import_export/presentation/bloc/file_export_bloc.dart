import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class FileExportEvent extends Equatable {
  const FileExportEvent();
  @override
  List<Object?> get props => [];
}

sealed class FileExportRequested extends FileExportEvent {
  const FileExportRequested();
}

final class PortfolioFileRequested extends FileExportRequested {
  const PortfolioFileRequested(this.snapshot, this.format);
  final PortfolioSnapshot snapshot;
  final ExportFormat format;
  @override
  List<Object?> get props => [snapshot, format];
}

final class ResetBackupRequested extends FileExportRequested {
  const ResetBackupRequested(this.json);
  final String json;
  @override
  List<Object?> get props => [json];
  @override
  String toString() => 'ResetBackupRequested';
}

final class FileExportCancelled extends FileExportEvent {
  const FileExportCancelled();
}

enum FileExportStatus {
  idle,
  preparing,
  delivering,
  cancelled,
  delivered,
  unconfirmed,
  failed,
}

final class FileExportState extends Equatable {
  const FileExportState(this.status, {this.format, this.name, this.failure});
  final FileExportStatus status;
  final ExportFormat? format;
  final String? name;
  final Failure? failure;
  bool get busy =>
      status == FileExportStatus.preparing ||
      status == FileExportStatus.delivering;
  @override
  List<Object?> get props => [status, format, name, failure];
}

@injectable
class FileExportBloc extends Bloc<FileExportEvent, FileExportState> {
  FileExportBloc(this._files, this._encoder)
    : super(const FileExportState(FileExportStatus.idle)) {
    on<FileExportRequested>(_export);
    on<FileExportCancelled>((event, emit) {
      if (state.status != FileExportStatus.preparing) return;
      _generation++;
      emit(FileExportState(FileExportStatus.cancelled, format: state.format));
    });
  }
  final TransferFiles _files;
  final ExportEncoder _encoder;
  int _generation = 0;
  Future<void> _export(
    FileExportRequested event,
    Emitter<FileExportState> emit,
  ) async {
    if (isClosed || state.busy) return;
    final id = ++_generation;
    bool active() => id == _generation && !emit.isDone && !isClosed;
    final format = event is PortfolioFileRequested ? event.format : null;
    emit(FileExportState(FileExportStatus.preparing, format: format));
    final prepared = await switch (event) {
      PortfolioFileRequested() => _encoder.portfolio(
        event.snapshot,
        event.format,
      ),
      ResetBackupRequested() => _encoder.backup(event.json),
    };
    if (!active()) return;
    final doc = prepared.dataOrNull;
    if (doc == null) {
      emit(
        FileExportState(
          FileExportStatus.failed,
          format: format,
          failure: prepared.failureOrNull,
        ),
      );
      return;
    }
    // From here only the system dialog can dismiss the handoff.
    emit(FileExportState(FileExportStatus.delivering, format: format));
    final sent = await (format == null ? _files.save(doc) : _files.share(doc));
    if (!active()) return;
    final status = switch (sent.dataOrNull) {
      FileDelivery.delivered => FileExportStatus.delivered,
      FileDelivery.dismissed => FileExportStatus.cancelled,
      FileDelivery.unconfirmed => FileExportStatus.unconfirmed,
      null => FileExportStatus.failed,
    };
    emit(
      FileExportState(
        status,
        format: format,
        name: doc.name,
        failure: sent.failureOrNull,
      ),
    );
  }

  @override
  Future<void> close() {
    _generation++;
    return super.close();
  }
}

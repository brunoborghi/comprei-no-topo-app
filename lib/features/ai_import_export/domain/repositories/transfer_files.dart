import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

/// A handle to a selected file. No path or SDK object crosses this boundary.
final class ImportSource {
  const ImportSource(this.name, this.open);
  final String name;
  final Stream<Uint8List> Function() open;
}

final class TransferDocument {
  TransferDocument(this.name, this.mimeType, Uint8List bytes)
    : bytes = bytes.asUnmodifiableView();
  final String name, mimeType;
  final Uint8List bytes;
}

enum FileDelivery { delivered, dismissed, unconfirmed }

abstract interface class TransferFiles {
  /// A dismissed chooser returns Success(null).
  Future<Result<ImportSource?>> select();

  /// O extrato em PDF. Fechar o seletor também devolve Success(null).
  Future<Result<ImportSource?>> selectPdf();
  Future<Result<FileDelivery>> share(TransferDocument document);
  Future<Result<FileDelivery>> save(TransferDocument document);
}

abstract interface class ExportEncoder {
  Future<Result<TransferDocument>> portfolio(
    PortfolioSnapshot snapshot,
    ExportFormat format,
  );
  Future<Result<TransferDocument>> backup(String json);
}

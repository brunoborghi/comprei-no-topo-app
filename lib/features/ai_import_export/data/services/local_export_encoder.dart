import 'dart:convert';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:injectable/injectable.dart';

TransferDocument _encode(
  (LocalFileParserAndExporter, PortfolioSnapshot, ExportFormat) job,
) => job.$1.encode(snapshot: job.$2, format: job.$3);

@LazySingleton(as: ExportEncoder)
class LocalExportEncoder implements ExportEncoder {
  const LocalExportEncoder(this._codec);
  final LocalFileParserAndExporter _codec;
  @override
  Future<Result<TransferDocument>> portfolio(
    PortfolioSnapshot snapshot,
    ExportFormat format,
  ) async {
    try {
      return Success(await compute(_encode, (_codec, snapshot, format)));
    } catch (_) {
      return const Err(
        FileFailure(message: 'Não foi possível gerar o arquivo exportado.'),
      );
    }
  }

  @override
  Future<Result<TransferDocument>> backup(String json) async {
    if (json.isEmpty) {
      return const Err(FileFailure(message: 'Backup indisponível.'));
    }
    return Success(
      TransferDocument(
        'backup-carteira-${DateTime.now().millisecondsSinceEpoch}.json',
        'application/json',
        utf8.encode(json),
      ),
    );
  }
}

import 'dart:async';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_export_encoder.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';

FileExportBloc testFileExportBloc() => FileExportBloc(
  TestTransferFiles(),
  LocalExportEncoder(
    LocalFileParserAndExporter(const PortfolioExportService()),
  ),
);

class TestTransferFiles implements TransferFiles {
  final picks = <Completer<Result<ImportSource?>>>[];
  final saved = <TransferDocument>[], shared = <TransferDocument>[];
  Result<FileDelivery> result = const Success(FileDelivery.delivered);
  Completer<Result<FileDelivery>>? pending;
  @override
  Future<Result<ImportSource?>> selectPdf() => select();

  @override
  Future<Result<ImportSource?>> select() {
    final request = Completer<Result<ImportSource?>>();
    picks.add(request);
    return request.future;
  }

  @override
  Future<Result<FileDelivery>> save(TransferDocument doc) async {
    saved.add(doc);
    if (pending case final waiting?) return waiting.future;
    return result;
  }

  @override
  Future<Result<FileDelivery>> share(TransferDocument doc) async {
    shared.add(doc);
    if (pending case final waiting?) return waiting.future;
    return result;
  }
}

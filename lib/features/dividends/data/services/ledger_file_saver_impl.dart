import 'dart:convert';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/repositories/ledger_repository.dart';
import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LedgerFileSaver)
final class LedgerFileSaverImpl implements LedgerFileSaver {
  const LedgerFileSaverImpl();

  @override
  Future<Result<void>> saveCsv({
    required String fileName,
    required String csvContent,
  }) async {
    try {
      await FilePicker.saveFile(
        fileName: fileName,
        bytes: utf8.encode(csvContent),
        mimeType: 'text/csv',
      );
      return const Success(null);
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível salvar o arquivo CSV.'),
      );
    }
  }
}

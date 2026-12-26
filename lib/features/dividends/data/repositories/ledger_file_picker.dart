import 'dart:convert';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:file_picker/file_picker.dart';

import '../../domain/repositories/ledger_repository.dart';

final class LedgerFilePicker implements LedgerFile {
  @override
  Future<Result<void>> save(String filename, String csv) async {
    try {
      await FilePicker.saveFile(
        fileName: filename,
        bytes: utf8.encode(csv),
        mimeType: 'text/csv',
      );
      return const Success(null);
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível salvar o extrato.'),
      );
    }
  }
}

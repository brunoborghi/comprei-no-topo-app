import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:injectable/injectable.dart';
import 'package:share_plus/share_plus.dart';

@LazySingleton(as: TransferFiles)
class DeviceTransferFiles implements TransferFiles {
  @override
  Future<Result<ImportSource?>> select() =>
      _pick(const ['xlsx', 'csv', 'json']);

  @override
  Future<Result<ImportSource?>> selectPdf() => _pick(const ['pdf']);

  Future<Result<ImportSource?>> _pick(List<String> extensions) async {
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: extensions,
      );
      if (picked.isEmpty) return const Success(null);
      final file = picked.single;
      return Success(ImportSource(file.name, file.readAsByteStream));
    } catch (_) {
      return const Err(
        ImportParseFailure(
          message:
              'Não foi possível abrir o arquivo. Nenhum arquivo foi enviado.',
        ),
      );
    }
  }

  @override
  Future<Result<FileDelivery>> share(TransferDocument document) async {
    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          fileNameOverrides: [document.name],
          files: [
            XFile.fromData(
              document.bytes,
              name: document.name,
              mimeType: document.mimeType,
            ),
          ],
        ),
      );
      return Success(switch (result.status) {
        ShareResultStatus.dismissed => FileDelivery.dismissed,
        ShareResultStatus.success => FileDelivery.delivered,
        ShareResultStatus.unavailable => FileDelivery.unconfirmed,
      });
    } catch (_) {
      return const Err(
        FileFailure(
          message: 'Não foi possível compartilhar o arquivo exportado.',
        ),
      );
    }
  }

  @override
  Future<Result<FileDelivery>> save(TransferDocument document) async {
    try {
      final uri = await FilePicker.saveFile(
        fileName: document.name,
        bytes: document.bytes,
        mimeType: document.mimeType,
      );
      // The default web picker dispatches a download without a receipt.
      if (uri == null) {
        return Success(
          kIsWeb ? FileDelivery.unconfirmed : FileDelivery.dismissed,
        );
      }
      return const Success(FileDelivery.delivered);
    } catch (_) {
      return const Err(
        FileFailure(
          message: 'Não foi possível salvar o backup. Tente novamente.',
        ),
      );
    }
  }
}

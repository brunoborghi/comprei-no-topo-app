import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/repositories/tax_report_repository.dart';
import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: TaxFileTransferService)
final class TaxFileTransferServiceImpl implements TaxFileTransferService {
  const TaxFileTransferServiceImpl();

  @override
  Future<Result<void>> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    try {
      await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: mimeType,
      );
      return const Success(null);
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível salvar o arquivo.'),
      );
    }
  }

  @override
  Future<Result<Uint8List?>> pickJsonFile({
    required int maxBytes,
    required String limitExceededMessage,
  }) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result.isEmpty) return const Success(null);
      if ((await result.single.length() ?? 0) > maxBytes) {
        return Err(ValidationFailure(message: limitExceededMessage));
      }
      final bytes = await result.single.readAsBytes();
      if (bytes.length > maxBytes) {
        return Err(ValidationFailure(message: limitExceededMessage));
      }
      return Success(bytes);
    } catch (_) {
      return const Err(
        ImportParseFailure(message: 'Não foi possível abrir o arquivo JSON.'),
      );
    }
  }
}

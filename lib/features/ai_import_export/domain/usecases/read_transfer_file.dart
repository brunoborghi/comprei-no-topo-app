import 'dart:async';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';

/// Cancellation closes the stream and releases partial contents. Only a
/// complete, non-empty file may reach the parser or the progress endpoint.
final class ReadTransferFile {
  const ReadTransferFile();
  Future<Result<Uint8List?>> call(
    ImportSource source,
    CancellationSignal signal, {
    int? maxBytes,
  }) async {
    if (signal.cancelled) return const Success(null);
    final bytes = BytesBuilder(copy: false);
    try {
      final reader = StreamIterator(source.open());
      Future<void>? closing;
      final detach = signal.onCancel(() {
        bytes.clear();
        closing = reader.cancel();
      });
      try {
        while (!signal.cancelled && await reader.moveNext()) {
          if (!signal.cancelled) bytes.add(reader.current);
          // Um arquivo grande demais não termina de entrar na memória.
          if (maxBytes != null && bytes.length > maxBytes) {
            bytes.clear();
            await reader.cancel();
            return const Err(
              ImportParseFailure(message: 'O arquivo é grande demais.'),
            );
          }
        }
      } finally {
        detach();
        // StreamIterator releases the subscription on done or error.
        // Await only a cancellation initiated while the read was active.
        if (closing != null) await closing;
      }
      if (signal.cancelled) return const Success(null);
      if (bytes.isEmpty) {
        return const Err(
          ImportParseFailure(
            message: 'O arquivo está vazio. Selecione outro arquivo.',
          ),
        );
      }
      return Success(bytes.takeBytes());
    } catch (_) {
      if (signal.cancelled) return const Success(null);
      return const Err(
        ImportParseFailure(
          message: 'Não foi possível ler o arquivo selecionado.',
        ),
      );
    }
  }
}

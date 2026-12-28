import 'dart:typed_data';
import 'dart:ui';

export 'file_drop_stub.dart' if (dart.library.js_interop) 'file_drop_web.dart';

/// Arquivo solto na página. Os bytes só são lidos em [read].
class DroppedFile {
  const DroppedFile({
    required this.name,
    required this.size,
    required this.read,
  });

  final String name;
  final int size;
  final Future<Uint8List> Function() read;
}

/// `contains` diz se o ponto, em pixels lógicos, está sobre a área.
typedef DropArea = bool Function(Offset position);

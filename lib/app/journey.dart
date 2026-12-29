import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/pages/journey_page.dart';
import 'package:flutter/widgets.dart';

/// Liga a Travessia ao contrato de arquivos, que entrega a imagem.
class AppJourneyPage extends StatelessWidget {
  const AppJourneyPage({super.key, this.files = _files});

  final TransferFiles Function() files;

  static TransferFiles _files() => getIt<TransferFiles>();

  @override
  Widget build(BuildContext context) => JourneyPage(share: share);

  /// Fechar a folha do sistema não é erro.
  Future<bool> share(String name, Uint8List png) async {
    final sent = await files().share(TransferDocument(name, 'image/png', png));
    return sent.dataOrNull != null;
  }
}

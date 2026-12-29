import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/pages/journey_page.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Liga a Travessia ao contrato de arquivos, que entrega a imagem, ao endereço
/// das abas e às fontes de cada aba.
class AppJourneyPage extends StatelessWidget {
  const AppJourneyPage({super.key, this.tab, this.files = _files});

  /// Nula sem aba no endereço.
  final JourneyTab? tab;

  final TransferFiles Function() files;

  static TransferFiles _files() => getIt<TransferFiles>();

  @override
  Widget build(BuildContext context) => JourneyPage(
    share: share,
    tab: tab,
    onTabChanged: (tab) => context.go(tab.path),
    onOpenAsset: (ticker) => context.go(
      '${AppDestination.ativos.path}?ticker=${Uri.encodeComponent(ticker)}',
    ),
    sources: _sources,
  );

  /// Ponto único de ligação das abas. Um Cubit entra num provider acima de
  /// [JourneyPage] e a fonte dele o lê com `context.select`.
  static const _sources = JourneySources();

  /// Fechar a folha do sistema não é erro.
  Future<bool> share(String name, Uint8List png) async {
    final sent = await files().share(TransferDocument(name, 'image/png', png));
    return sent.dataOrNull != null;
  }
}

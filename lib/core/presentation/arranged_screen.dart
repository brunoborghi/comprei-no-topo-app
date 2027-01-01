import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';

/// Uma tela organizável e o endereço dela, para a busca e para a Conta.
final class ArrangedScreen {
  const ArrangedScreen({
    required this.surface,
    required this.path,
    this.absent,
  });

  final CntArrangeSurface surface;
  final String path;

  /// Blocos que a configuração da plataforma desliga.
  final Set<String> Function(RemoteSettings settings)? absent;
}

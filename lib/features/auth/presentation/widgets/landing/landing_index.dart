import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:material_ui/material_ui.dart';

/// "Tudo que o app faz", depois da travessia, em rolagem comum. Fica vazio até a
/// onda 2C de `entrada-travessia` (`design.md` D7).
class LandingIndex extends StatelessWidget {
  const LandingIndex({
    super.key,
    required this.showcase,
    required this.busy,
    required this.onSignIn,
  });

  /// De onde vem a miniatura do painel de detalhe.
  final LandingShowcase showcase;

  /// O acesso em andamento, para o botão do rodapé.
  final bool busy;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

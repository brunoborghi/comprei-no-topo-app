import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Caminho de volta das telas de planejamento para a carteira.
class CntPortfolioBackLinks extends StatelessWidget {
  const CntPortfolioBackLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;

    Widget link(String label, String path) {
      return CntPressable(
        borderRadius: BorderRadius.circular(8),
        onTap: () => context.go(path),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Text(
            label,
            style: t.labelSemiBold.copyWith(color: c.primary),
          ),
        ),
      );
    }

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Voltar para', style: t.label),
        link('Visão Geral', AppDestination.visaoGeral.path),
        link('Ativos', AppDestination.ativos.path),
        link('Proventos', AppDestination.proventos.path),
      ],
    );
  }
}

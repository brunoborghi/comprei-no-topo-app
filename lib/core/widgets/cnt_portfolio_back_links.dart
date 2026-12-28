import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Caminho de volta das telas de planejamento para a carteira.
class CntPortfolioBackLinks extends StatelessWidget {
  const CntPortfolioBackLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final prompt = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          LucideIcons.cornerUpLeft,
          size: CntSize.iconSm,
          color: c.textSecondary,
        ),
        const SizedBox(width: 8),
        Flexible(child: Text('Voltar para', style: context.cntText.label)),
      ],
    );
    return FocusTraversalGroup(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width =
              constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1);
          final stacked = width < 460;
          Widget link(String label, AppDestination destination) {
            void open() {
              CntHaptics.light();
              context.go(destination.path);
            }

            if (width < 350) {
              return TextButton(onPressed: open, child: Text(label));
            }
            return TextButton.icon(
              onPressed: open,
              icon: Icon(destination.icon, size: CntSize.iconSm),
              label: Text(label),
            );
          }

          final links = Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              link('Visão geral', AppDestination.visaoGeral),
              link('Ativos', AppDestination.ativos),
              link('Proventos', AppDestination.proventos),
            ],
          );
          return stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [prompt, const SizedBox(height: 4), links],
                )
              : Row(
                  children: [
                    prompt,
                    const SizedBox(width: 8),
                    Expanded(child: links),
                  ],
                );
        },
      ),
    );
  }
}

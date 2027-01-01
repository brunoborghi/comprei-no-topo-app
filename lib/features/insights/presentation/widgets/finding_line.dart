import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/findings_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/finding_card.dart';
import 'package:material_ui/material_ui.dart';

/// Um achado em uma linha, com o caminho para a Bússola.
class FindingLine extends StatelessWidget {
  const FindingLine(this.finding, {super.key, required this.onOpen});

  final Insight finding;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final badge = FindingLevelBadge(finding.level);
    final text = Text(
      FindingsCopy.phrase(finding, playful: CntVoice.of(context).playful),
      style: context.cntText.body,
    );
    final open = CntButton.ghost(
      label: FindingsCopy.openCompass,
      onPressed: onOpen,
    );
    final beside = MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;
    return CntCardSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: CntSpace.x4,
        vertical: CntSpace.x2,
      ),
      child: beside
          ? Row(
              spacing: CntSpace.x4,
              children: [
                badge,
                Expanded(child: text),
                open,
              ],
            )
          : Padding(
              padding: const EdgeInsets.only(top: CntSpace.x2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  badge,
                  const SizedBox(height: CntSpace.x2),
                  text,
                  // O botão alinha o rótulo, e não a área de toque.
                  Transform.translate(
                    offset: const Offset(-CntSpace.x4, 0),
                    child: open,
                  ),
                ],
              ),
            ),
    );
  }
}

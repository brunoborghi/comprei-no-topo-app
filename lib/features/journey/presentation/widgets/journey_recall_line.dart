import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Uma lembrança da Travessia, em uma linha dispensável. Sem movimento: aparece
/// e some direto.
class JourneyRecallLine extends StatelessWidget {
  const JourneyRecallLine(
    this.recall, {
    super.key,
    required this.onOpen,
    required this.onDismiss,
  });

  final JourneyRecallView recall;

  /// Vai para a Travessia.
  final VoidCallback onOpen;

  /// Recebe o [JourneyRecallView.id], que não volta mais.
  final ValueChanged<String> onDismiss;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      recall.text(CntVoice.of(context)),
      style: context.cntText.body,
    );
    final open = CntButton.ghost(label: 'Ver na Travessia', onPressed: onOpen);
    final beside = MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;
    return CntCardSurface(
      padding: const EdgeInsets.fromLTRB(
        CntSpace.x4,
        CntSpace.x2,
        CntSpace.x2,
        CntSpace.x2,
      ),
      child: Row(
        crossAxisAlignment: beside
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: beside ? 0 : CntSpace.x2),
            child: CntJourneyHead(recall.group),
          ),
          const SizedBox(width: CntSpace.x4),
          Expanded(
            child: beside
                ? text
                : Padding(
                    padding: const EdgeInsets.only(top: CntSpace.x2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        text,
                        // O botão alinha o rótulo, e não a área de toque.
                        Transform.translate(
                          offset: const Offset(-CntSpace.x4, 0),
                          child: open,
                        ),
                      ],
                    ),
                  ),
          ),
          if (beside) open,
          CntIconButton(
            icon: LucideIcons.x,
            tooltip: 'Dispensar',
            onPressed: () => onDismiss(recall.id),
          ),
        ],
      ),
    );
  }
}

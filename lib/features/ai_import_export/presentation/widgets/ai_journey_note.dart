import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A seção "Sua travessia" do boletim, no mesmo desenho das outras seções. Só
/// existe com uma nota válida, e é a única do boletim com "Gerado por IA".
class AiJourneyNote extends StatelessWidget {
  const AiJourneyNote(this.note, {super.key});

  final String note;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x1_5,
      children: [
        Text('Sua travessia', style: t.bodyStrong),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x2,
          children: [
            // Na primeira linha do texto, também com ele ampliado.
            SizedBox(
              height: MediaQuery.textScalerOf(context)
                  .scale(t.body.fontSize! * t.body.height!),
              child: Icon(
                LucideIcons.flag,
                size: CntSize.iconSm,
                color: c.focus,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x1,
                children: [
                  Text(note, style: t.body),
                  Text(
                    'Gerado por IA',
                    style: t.caption.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

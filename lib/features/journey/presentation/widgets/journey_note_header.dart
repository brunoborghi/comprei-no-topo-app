import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A nota escrita pela IA e o dia em que foi gerada.
typedef JourneyNote = ({String text, DateTime generatedAt});

/// Um próximo passo, com o texto já na voz escolhida.
typedef JourneyNextStep = ({String text, VoidCallback onTap});

/// Abaixo do nome da página: a nota à esquerda e os próximos passos à direita.
/// Sem um deles, o outro começa na margem. Sem os dois, não ocupa espaço.
class JourneyNoteHeader extends StatelessWidget {
  const JourneyNoteHeader({super.key, this.note, this.steps = const []})
    : assert(steps.length <= 2);

  final JourneyNote? note;

  /// No máximo dois, do mais ao menos importante.
  final List<JourneyNextStep> steps;

  @override
  Widget build(BuildContext context) {
    final left = note == null ? null : _Note(note!);
    final right = steps.isEmpty ? null : _Steps(steps);
    if (left == null && right == null) return const SizedBox.shrink();
    if (left == null || right == null) {
      return CntReadingWidth(child: left ?? right!);
    }
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= CntBreakpoint.tablet.min
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x12,
              children: [
                Expanded(flex: 3, child: CntReadingWidth(child: left)),
                Expanded(flex: 2, child: right),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x6,
              children: [left, right],
            ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.note);

  final JourneyNote note;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsetsDirectional.only(start: CntSpace.x4),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(
              color: context.cnt.primary,
              width: CntNotice.stripe,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x3,
          children: [
            Text(
              note.text,
              textScaler: CntTextStyles.displayScaler(context),
              style: t.lead,
            ),
            Text(
              'Gerado por IA · ${CntFormat.dateBr(note.generatedAt)}',
              style: t.label,
            ),
          ],
        ),
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps(this.steps);

  final List<JourneyNextStep> steps;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: CntSpace.x2),
          child: Semantics(
            header: true,
            child: Text('Próximos passos', style: t.label),
          ),
        ),
        for (final step in steps) ...[
          const CntDivider(),
          MergeSemantics(
            child: Semantics(
              button: true,
              child: CntPressable(
                onTap: step.onTap,
                borderRadius: BorderRadius.zero,
                pressedScale: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: CntSize.touch),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: CntSpace.x3),
                    child: Row(
                      spacing: CntSpace.x3,
                      children: [
                        Expanded(child: Text(step.text, style: t.bodyStrong)),
                        Icon(
                          LucideIcons.arrowRight,
                          size: CntSize.iconMd,
                          color: c.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:material_ui/material_ui.dart';

/// Abaixo do nome da página: a nota à esquerda e os próximos passos à direita.
/// Sem um deles, o outro começa na margem. Sem os dois, não ocupa espaço.
class JourneyNoteHeader extends StatelessWidget {
  const JourneyNoteHeader({super.key, this.note, this.steps = const []})
    : assert(steps.length <= 2);

  final JourneyNote? note;

  /// No máximo dois, do mais ao menos importante.
  final List<JourneyStepLink> steps;

  @override
  Widget build(BuildContext context) {
    final left = note == null ? null : _Note(note!);
    final right = steps.isEmpty
        ? null
        : CntPathList([
            for (final step in steps)
              (text: step.text, target: CntPathTarget.here(step.onTap)),
          ], title: 'Próximos passos');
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

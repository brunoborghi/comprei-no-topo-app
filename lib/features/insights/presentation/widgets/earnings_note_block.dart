import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_ai_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/thesis_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/earnings_note_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_ai_text.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_skeleton.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// O último balanço em linguagem simples, e o peso do ativo na carteira.
class EarningsNoteBlock extends StatelessWidget {
  const EarningsNoteBlock(this.view, {super.key, required this.onAsk});

  final EarningsNoteView view;

  /// Pede o resumo, ou tenta de novo.
  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    final EarningsNoteView(:note, :ai, :weightPct) = view;
    final waiting = note == null && ai.status == InsightAiStatus.loading;
    return CntSectionCard(
      embedded: true,
      title: EarningsCopy.title,
      subtitle: note?.quarter,
      loadingPlaceholder: waiting
          ? const CntReadingWidth(child: CntShapedSkeleton.lines(count: 5))
          : null,
      child: insightStack([
        if (note != null)
          _Note(note)
        else if (ai.status == InsightAiStatus.ready)
          CntReadingWidth(
            child: insightStack([
              Text(EarningsCopy.askMessage, style: context.cntText.body),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: CntButton.secondary(
                  label: EarningsCopy.ask,
                  icon: LucideIcons.sparkles,
                  onPressed: onAsk,
                ),
              ),
            ]),
          ),
        ?InsightAiNotice.optional(
          ai,
          subject: EarningsCopy.subject,
          onRetry: onAsk,
        ),
        // Calculada no app: fica fora da faixa da IA.
        if (note != null)
          if (EarningsCopy.weight(weightPct) case final weight?)
            Text(weight, style: context.cntText.body),
      ]),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.note);

  final EarningsNote note;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    Widget item(Widget mark, String text) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x2,
      children: [
        mark,
        Expanded(child: Text(text)),
      ],
    );
    return InsightAiText(
      signature: InsightAiCopy.signature(note.generatedAt),
      child: insightStack([
        Text(note.headline, style: t.sectionTitle),
        Text(EarningsCopy.changes, style: t.label),
        for (final change in note.changes)
          item(const ExcludeSemantics(child: Text('•')), change),
        Text(EarningsCopy.attention, style: t.label),
        item(
          const CntIcon(
            CntIcons.warning,
            size: CntIconSize.sm,
            tone: CntTone.warning,
          ),
          note.attention,
        ),
      ]),
    );
  }
}

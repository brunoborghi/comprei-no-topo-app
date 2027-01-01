import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/mirror_reading.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_number.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/mirror_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/mirror_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// O histórico de compras em percentuais e contagens. Descreve e não qualifica:
/// nenhum tom de ganho ou de perda.
class MirrorTab extends StatelessWidget {
  const MirrorTab(this.view, {super.key});

  static const minCard = 260.0;

  final MirrorView view;

  @override
  Widget build(BuildContext context) {
    if (view.short) {
      return CntCardSurface(
        child: CntEmptyState(
          kind: CntEmptyKind.unavailable,
          title: MirrorCopy.shortTitle,
          message: MirrorCopy.shortMessage(view.purchases),
        ),
      );
    }
    final t = context.cntText;
    return insightStack(spacing: context.cntDensity.sectionGap, [
      CntLeadLine(MirrorCopy.lead(view.purchases)),
      CntFlowGrid(
        minItemWidth: minCard,
        maxColumns: view.readings.length == 4 ? null : view.readings.length,
        gap: CntSpace.x4,
        rowGap: CntSpace.x4,
        fillLastRow: true,
        children: [for (final reading in view.readings) _Reading(reading)],
      ),
      if (view.skipped > 0)
        CntReadingWidth(
          child: Text(
            MirrorCopy.skipped(view.skipped),
            style: t.caption.copyWith(color: context.cnt.textSecondary),
          ),
        ),
    ]);
  }
}

class _Reading extends StatelessWidget {
  const _Reading(this.reading);

  final MirrorReading reading;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final sample = MirrorCopy.sample(reading);
    return CntCardSurface(
      child: MergeSemantics(
        child: insightStack([
          Text(MirrorCopy.title(reading.id), style: t.label),
          Text(
            insightPct(reading.pct),
            textScaler: CntTextStyles.displayScaler(context),
            style: t.figure,
          ),
          CntProgress.weight(
            reading.pct,
            max: 100,
            text: sample,
            tone: CntTone.neutral,
          ),
          ExcludeSemantics(
            child: Text(
              sample,
              style: t.caption.copyWith(color: context.cnt.textSecondary),
            ),
          ),
          CntReadingWidth(
            child: Text(
              MirrorCopy.phrase(reading, playful: CntVoice.of(context).playful),
              style: t.body,
            ),
          ),
        ]),
      ),
    );
  }
}

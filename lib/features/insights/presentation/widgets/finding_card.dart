import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/findings_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:material_ui/material_ui.dart';

/// Um achado: o nível, o número com o critério e o caminho.
class FindingCard extends StatelessWidget {
  const FindingCard(this.finding, {super.key});

  final FindingView finding;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, insight = finding.insight;
    final open = CntPathOpener.actionOf(context, finding.target);
    return CntCardSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x2,
        children: [
          Wrap(
            spacing: CntSpace.x2,
            runSpacing: CntSpace.x1,
            children: [
              FindingLevelBadge(insight.level),
              if (finding.isNew) CntBadge.status(CntStatus.fresh),
            ],
          ),
          Semantics(
            header: true,
            child: Text(
              FindingsCopy.title(insight.kind),
              style: t.sectionTitle,
            ),
          ),
          CntReadingWidth(
            child: Text(
              FindingsCopy.phrase(
                insight,
                playful: CntVoice.of(context).playful,
              ),
              style: t.body,
            ),
          ),
          if (open != null)
            CntActionLink(label: FindingsCopy.path(insight), onTap: open),
        ],
      ),
    );
  }
}

/// O nível em texto e glifo. A cor só acompanha.
class FindingLevelBadge extends StatelessWidget {
  const FindingLevelBadge(this.level, {super.key});

  final InsightLevel level;

  @override
  Widget build(BuildContext context) => switch (level) {
    InsightLevel.attention => const CntBadge(
      FindingsCopy.attention,
      tone: CntTone.warning,
      icon: CntIcons.warning,
    ),
    InsightLevel.info => const CntBadge(
      FindingsCopy.info,
      tone: CntTone.info,
      icon: CntIcons.info,
    ),
  };
}

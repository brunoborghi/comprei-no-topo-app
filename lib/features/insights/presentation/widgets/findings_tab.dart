import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/findings_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/finding_card.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// Os achados da carteira, na ordem de prioridade.
class FindingsTab extends StatefulWidget {
  const FindingsTab(this.view, {super.key, this.onShown, this.onRetryFunds});

  static const minCard = 320.0;
  static const maxColumns = 4;

  final FindingsView view;

  /// Há achados novos à vista. Chamado uma vez por conjunto.
  final VoidCallback? onShown;
  final VoidCallback? onRetryFunds;

  @override
  State<FindingsTab> createState() => _FindingsTabState();
}

class _FindingsTabState extends State<FindingsTab> {
  final _told = <String>{};

  @override
  void initState() {
    super.initState();
    _tell();
  }

  @override
  void didUpdateWidget(FindingsTab old) {
    super.didUpdateWidget(old);
    _tell();
  }

  void _tell() {
    final fresh = [
      for (final finding in widget.view.findings)
        if (finding.isNew && _told.add(finding.insight.id)) finding,
    ];
    if (fresh.isEmpty || widget.onShown == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onShown?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view, t = context.cntText;
    return insightStack(spacing: context.cntDensity.sectionGap, [
      CntLeadLine(FindingsCopy.lead(view)),
      CntStatStrip(
        maxItemWidth: CntStatStrip.itemMax,
        children: [
          for (final level in InsightLevel.values)
            CntMetric(
              label: FindingsCopy.level(level),
              value: Text('${view.countOf(level)}'),
            ),
        ],
      ),
      CntFlowGrid(
        minItemWidth: FindingsTab.minCard,
        maxColumns: FindingsTab.maxColumns,
        gap: CntSpace.x4,
        rowGap: CntSpace.x4,
        fillLastRow: true,
        children: [
          for (final finding in view.findings)
            FindingCard(finding, key: ValueKey(finding.insight.id)),
        ],
      ),
      if (view.skippedFunds > 0)
        Wrap(
          spacing: CntSpace.x3,
          runSpacing: CntSpace.x1,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              FindingsCopy.skippedFunds(view.skippedFunds),
              style: t.caption.copyWith(color: context.cnt.textSecondary),
            ),
            CntButton.ghost(
              label: 'Tentar de novo',
              size: CntControlSize.sm,
              icon: CntIcons.refresh,
              loading: view.retryingFunds,
              onPressed: widget.onRetryFunds,
            ),
          ],
        ),
    ]);
  }
}

import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/services/asset_class_summary_service.dart';
import 'asset_perspectives.dart';

/// The line of a class. In the table it uses the same grid as its positions.
class AssetClassRow extends StatelessWidget {
  const AssetClassRow({
    super.key,
    required this.group,
    required this.classReturn,
    this.returnNote,
    required this.expanded,
    required this.onToggle,
  });

  /// Bar of the weight, in the table and on a phone.
  static const _bar = 128.0, _barCompact = 54.0;

  /// Width of the name from which the bar fits beside it.
  static const _barRoom = 300.0;

  /// Below this, the balance goes to its own line. Beside the name, it takes at
  /// most this part of the line.
  static const _stackBelow = 292.0, _balanceShare = .46;

  final AssetClassGroupSummary group;
  final double? classReturn;

  /// Quality of [classReturn] or why it is missing, as declared by the API.
  final String? returnNote;
  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final data = group;
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        const inset = CntSpace.x4;
        final width = box.maxWidth / scaler.scale(1);
        final wide = MarketColumns.fits(
          box.maxWidth - inset * 2,
          scaler.scale(1),
        );
        final color = c.assetClassColor(data.assetClass.label);
        final gaps = data.assets.where((a) => a.hasPricingGap).length;
        final unpriced = data.unpricedCount;
        final partial = !data.hasValue
            ? null
            : unpriced > 0
            ? '$unpriced de ${data.assetCount} sem preço'
            : gaps > 0
            ? '$gaps de ${data.assetCount} sem custo'
            : null;
        final dy = data.weightedDy12mPct > 0
            ? 'DY ${CntFormat.percent(data.weightedDy12mPct, decimals: 1)}'
            : null;
        final name = Row(
          children: [
            CntDisclosureArrow(expanded, size: CntIconSize.xs),
            const SizedBox(width: CntSpace.x2),
            Container(
              width: CntSize.dot,
              height: CntSize.dot,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: CntSpace.x3),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: CntSpace.x2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(data.assetClass.label, style: t.bodyStrong),
                      CntCount(data.assetCount),
                    ],
                  ),
                  if (partial != null || dy != null || returnNote != null)
                    Text(
                      [?partial, ?dy, ?returnNote].join(' · '),
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                ],
              ),
            ),
          ],
        );
        final share = CntFormat.percent(data.portfolioWeightPct, decimals: 1);
        Widget bar(double width) => SizedBox(
          width: width,
          child: CntProgress.weight(
            data.portfolioWeightPct,
            max: 100,
            text: '$share da carteira',
            color: color,
            mini: true,
          ),
        );
        final narrow = width < _stackBelow;
        return Semantics(
          expanded: expanded,
          child: CntPressable(
            onTap: onToggle,
            haptic: CntHapticLevel.selection,
            borderRadius: BorderRadius.zero,
            pressedScale: CntPressable.pressScale,
            child: CntDataRow(
              inset: inset,
              divider: false,
              child: wide
                  ? MarketColumns.group(
                      group: data,
                      classReturn: classReturn,
                      heading: LayoutBuilder(
                        builder: (context, cell) => Row(
                          spacing: CntSpace.x4,
                          children: [
                            Expanded(child: name),
                            // The number is in the next column, and it is what is read.
                            if (data.hasValue &&
                                cell.maxWidth >= scaler.scale(_barRoom))
                              ExcludeSemantics(child: bar(_bar)),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: CntSpace.x2,
                      children: [
                        if (narrow) ...[
                          name,
                          ClassBalance(data),
                        ] else
                          Row(
                            spacing: CntSpace.x2,
                            children: [
                              Expanded(child: name),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: box.maxWidth * _balanceShare,
                                ),
                                child: ClassBalance(data),
                              ),
                            ],
                          ),
                        Padding(
                          padding: const EdgeInsets.only(
                            left: CntDataRow.disclosureWidth,
                          ),
                          child: Wrap(
                            spacing: CntSpace.x3,
                            runSpacing: CntSpace.x1,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: CntSpace.x2,
                                children: [
                                  if (data.hasValue)
                                    Flexible(child: bar(_barCompact)),
                                  ExcludeSemantics(
                                    excluding: data.hasValue,
                                    child: Text(
                                      data.hasValue ? share : CntFormat.missing,
                                      style: t.labelStrong.copyWith(
                                        fontFeatures: CntTheme.tabular,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  PositionResult(
                                    CntTerm.resultadoSobreCusto,
                                    data.profitPct,
                                  ),
                                  if (classReturn != null)
                                    PositionResult(
                                      CntTerm.rentabilidade,
                                      classReturn,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

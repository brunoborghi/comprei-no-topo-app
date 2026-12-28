import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/services/asset_class_summary_service.dart';
import 'asset_perspectives.dart';

/// Uses the same column widths for the labels and the class summaries.
class AssetClassRow extends StatelessWidget {
  const AssetClassRow({
    super.key,
    required this.group,
    required this.classReturn,
    this.returnNote,
    required this.expanded,
    required this.onToggle,
  });

  const AssetClassRow.labels({super.key})
    : group = null,
      classReturn = null,
      returnNote = null,
      expanded = false,
      onToggle = null;

  /// Barra do peso, na tabela e no celular, e coluna do percentual.
  static const _bar = 128.0, _barCompact = 54.0, _share = 62.0;

  final AssetClassGroupSummary? group;
  final double? classReturn;

  /// Quality of [classReturn] or why it is missing, as declared by the API.
  final String? returnNote;
  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final data = group;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final wide = width >= 880;
        Widget columns(
          Widget name,
          Widget weight,
          Widget variation,
          Widget profitability,
          Widget balance,
        ) {
          Widget cell(int flex, Widget value, {bool left = false}) => Expanded(
            flex: flex,
            child: Align(
              alignment: left ? Alignment.centerLeft : Alignment.centerRight,
              child: value,
            ),
          );
          return Row(
            spacing: CntSpace.x4,
            children: [
              cell(33, name, left: true),
              cell(23, weight),
              cell(15, variation),
              cell(16, profitability),
              cell(19, balance),
            ],
          );
        }

        const inset = CntSpace.x4;
        if (data == null) {
          if (!wide) return const SizedBox.shrink();
          Widget label(String title) =>
              Text(title, style: CntTableHeader.style(context));
          return CntTableHeader(
            inset: inset,
            child: columns(
              Padding(
                padding: const EdgeInsets.only(
                  left: CntDataRow.disclosureWidth + CntSpace.x5,
                ),
                child: label('Classe de ativo'),
              ),
              label('Peso na carteira'),
              label(CntTerm.resultadoSobreCusto.shortLabel),
              label(CntTerm.rentabilidade.shortLabel),
              label('Saldo'),
            ),
          );
        }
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
            ? 'Rend. 12m ${CntFormat.percent(data.weightedDy12mPct, decimals: 1)}'
            : null;
        final name = Row(
          children: [
            CntDisclosureArrow(expanded, size: CntIconSize.xs),
            const SizedBox(width: CntSpace.x2),
            Container(
              width: CntSpace.x2,
              height: CntSpace.x2,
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
        final balance = data.hasValue
            ? CntAmount(data.totalBalanceBrl, size: CntAmountSize.body)
            : Text('Sem preço', style: t.bodyStrong);
        final share = CntFormat.percent(data.portfolioWeightPct, decimals: 1);
        final weight = Row(
          mainAxisSize: MainAxisSize.min,
          spacing: CntSpace.x2,
          children: [
            if (data.hasValue)
              Flexible(
                child: SizedBox(
                  width: wide ? _bar : _barCompact,
                  child: CntProgress.weight(
                    data.portfolioWeightPct,
                    max: 100,
                    text: '$share da carteira',
                    color: color,
                    mini: true,
                  ),
                ),
              ),
            SizedBox(
              width: wide
                  ? MediaQuery.textScalerOf(context).scale(_share)
                  : null,
              child: ExcludeSemantics(
                excluding: data.hasValue,
                child: Text(
                  data.hasValue ? share : CntFormat.missing,
                  maxLines: 1,
                  style: t.labelStrong.copyWith(fontFeatures: CntTheme.tabular),
                ),
              ),
            ),
          ],
        );
        final narrow = width < 292;
        return Semantics(
          expanded: expanded,
          child: CntPressable(
            onTap: onToggle,
            haptic: CntHapticLevel.selection,
            borderRadius: BorderRadius.zero,
            pressedScale: 1,
            child: Container(
              constraints: BoxConstraints(
                minHeight: context.cntDensity.rowMinHeight,
              ),
              color: expanded ? c.elevated : null,
              padding: const EdgeInsets.symmetric(
                horizontal: inset,
                vertical: CntSpace.x3,
              ),
              child: wide
                  ? columns(
                      name,
                      weight,
                      CntDelta(data.profitPct),
                      CntDelta(classReturn),
                      balance,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: CntSpace.x2,
                      children: [
                        if (narrow) ...[
                          name,
                          balance,
                        ] else
                          Row(
                            spacing: CntSpace.x2,
                            children: [
                              Expanded(child: name),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: box.maxWidth * .46,
                                ),
                                child: balance,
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
                              weight,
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

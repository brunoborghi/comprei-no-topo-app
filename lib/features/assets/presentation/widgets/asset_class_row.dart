import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/services/asset_class_summary_service.dart';

/// Uses the same column widths for the labels and the class summaries.
class AssetClassRow extends StatelessWidget {
  const AssetClassRow({
    super.key,
    required this.group,
    required this.classReturn,
    this.returnNote,
    required this.masked,
    required this.expanded,
    required this.onToggle,
  });

  const AssetClassRow.labels({super.key})
    : group = null,
      classReturn = null,
      returnNote = null,
      masked = false,
      expanded = false,
      onToggle = null;

  final AssetClassGroupSummary? group;
  final double? classReturn;

  /// Quality of [classReturn] or why it is missing, as declared by the API.
  final String? returnNote;
  final bool masked, expanded;
  final VoidCallback? onToggle;

  static IconData _icon(AssetClass type) => switch (type) {
    AssetClass.fiis => LucideIcons.building2,
    AssetClass.acoesBr => LucideIcons.chartCandlestick,
    AssetClass.stocksEua => LucideIcons.badgeDollarSign,
    AssetClass.bdrs => LucideIcons.globe,
    AssetClass.rendaFixa => LucideIcons.scrollText,
    AssetClass.tesouro => LucideIcons.landmark,
    AssetClass.previdenciaOutros => LucideIcons.piggyBank,
    AssetClass.cripto => LucideIcons.bitcoin,
    AssetClass.etfs => LucideIcons.layers,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final data = group;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final wide = width >= 880;
        final chevron = Icon(
          expanded ? LucideIcons.chevronDown : LucideIcons.chevronRight,
          size: 16,
          color: expanded ? c.primary : c.textSecondary,
        );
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
            spacing: 14,
            children: [
              cell(33, name, left: true),
              cell(23, weight),
              cell(15, variation),
              cell(16, profitability),
              cell(19, balance),
              if (data == null) const SizedBox(width: 16) else chevron,
            ],
          );
        }

        final inset = wide ? 20.0 : 14.0;
        if (data == null) {
          if (!wide) return const SizedBox.shrink();
          Widget label(String title) =>
              Text(title, style: CntTableHeader.style(context));
          return CntTableHeader(
            inset: inset,
            child: columns(
              Padding(
                padding: const EdgeInsets.only(left: 47),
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
        final ink = Color.lerp(
          color,
          c.textPrimary,
          c.isDarkPalette ? .16 : .25,
        )!;
        final gaps = data.assets.where((a) => a.hasPricingGap).length;
        final unpriced = data.unpricedCount;
        final partial = !data.hasValue
            ? null
            : unpriced > 0
            ? '$unpriced de ${data.assetCount} sem preço'
            : gaps > 0
            ? '$gaps de ${data.assetCount} sem custo'
            : null;
        final dy = !masked && data.weightedDy12mPct > 0
            ? 'Rend. 12m ${CntFormat.percent(data.weightedDy12mPct, decimals: 1)}'
            : null;
        final name = Row(
          children: [
            Container(
              width: 4,
              height: wide ? 32 : 24,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            if (wide || width >= 480) ...[
              Icon(_icon(data.assetClass), size: 21, color: color),
              const SizedBox(width: 12),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          data.assetClass.label,
                          style: t.bodySemiBold,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Container(
                        decoration: BoxDecoration(
                          color: color.withValues(
                            alpha: c.isDarkPalette ? .18 : .11,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        child: Text(
                          '${data.assetCount}',
                          semanticsLabel: CntFormat.plural(
                            data.assetCount,
                            'ativo',
                            'ativos',
                          ),
                          style: t.micro.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (partial != null || dy != null || returnNote != null)
                    Text(
                      [?partial, ?dy, ?returnNote].join(' · '),
                      style: t.micro,
                    ),
                ],
              ),
            ),
          ],
        );
        final balance = CntMaskedValue(
          data.hasValue ? AppFormatters.brl(data.totalBalanceBrl) : 'Sem preço',
          maxLines: null,
          overflow: TextOverflow.clip,
          style: t.tableValue.copyWith(color: c.textPrimary),
        );
        Widget change(double? value, CntTerm term) {
          final prefix = wide ? '' : '${term.shortLabel} ';
          return CntMaskedValue(
            '$prefix${value == null ? '—' : AppFormatters.percent(value)}',
            placeholder: '$prefix•••',
            maxLines: null,
            overflow: TextOverflow.clip,
            style: t.labelSemiBold.copyWith(
              color: masked || value == null || value == 0
                  ? c.textSecondary
                  : value > 0
                  ? c.positive
                  : c.negative,
            ),
          );
        }

        final variation = change(data.profitPct, CntTerm.resultadoSobreCusto);
        final profitability = change(classReturn, CntTerm.rentabilidade);
        final weight = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!masked && data.hasValue) ...[
              Flexible(
                child: SizedBox(
                  width: wide
                      ? 128
                      : width < 360
                      ? 34
                      : 54,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (data.portfolioWeightPct / 100).clamp(0.0, 1.0),
                      color: color,
                      backgroundColor: color.withValues(
                        alpha: c.isDarkPalette ? .20 : .10,
                      ),
                      minHeight: 5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            SizedBox(
              width: wide ? MediaQuery.textScalerOf(context).scale(62) : null,
              child: Text(
                masked
                    ? '•••%'
                    : !data.hasValue
                    ? '—'
                    : CntFormat.percent(data.portfolioWeightPct, decimals: 1),
                textAlign: TextAlign.end,
                style: t.labelSemiBold.copyWith(fontFeatures: CntTheme.tabular),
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
            child: Container(
              constraints: const BoxConstraints(minHeight: 60),
              color: expanded
                  ? color.withValues(alpha: c.isDarkPalette ? .09 : .045)
                  : null,
              padding: EdgeInsets.symmetric(horizontal: inset, vertical: 12),
              child: wide
                  ? columns(name, weight, variation, profitability, balance)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (narrow) ...[
                          Row(
                            children: [
                              Expanded(child: name),
                              chevron,
                            ],
                          ),
                          const SizedBox(height: 6),
                          balance,
                        ] else
                          Row(
                            children: [
                              Expanded(child: name),
                              const SizedBox(width: 8),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: box.maxWidth * .46,
                                ),
                                child: balance,
                              ),
                              const SizedBox(width: 4),
                              chevron,
                            ],
                          ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            weight,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              spacing: 2,
                              children: [
                                variation,
                                if (classReturn != null) profitability,
                              ],
                            ),
                          ],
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

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_screener.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Keep the comparison selection accessible across searches and pages of results.
class ExploreComparisonSelection extends StatelessWidget {
  const ExploreComparisonSelection({
    super.key,
    required this.tickers,
    required this.onRemove,
    required this.onOpen,
  });

  final List<String> tickers;
  final ValueChanged<String> onRemove;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 6,
              children: [
                for (final ticker in tickers)
                  CntFilterChip(
                    selected: true,
                    label: ticker,
                    removeTooltip: 'Retirar $ticker da comparação',
                    onTap: () => onRemove(ticker),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: TextButton(
            onPressed: onOpen,
            child: Text(
              'Comparar (${tickers.length}/4)',
              style: context.cntText.labelSemiBold.copyWith(color: c.primary),
            ),
          ),
        ),
      ],
    );
  }
}

class ExploreScreenerMobileCard extends StatelessWidget {
  const ExploreScreenerMobileCard({
    super.key,
    required this.sec,
    required this.isCompared,
    required this.onToggleCompare,
    required this.onOpen,
  });
  final Security sec;
  final bool isCompared;
  final VoidCallback? onToggleCompare;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return CntDataRow(
      selected: isCompared,
      inset: 6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntPressable(
            onTap: onOpen,
            borderRadius: CntRadius.controls,
            child: Row(
              children: [
                CntAssetMonogram(
                  ticker: sec.ticker,
                  accentColor: c.primary,
                  size: 32,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sec.ticker,
                        style: t.bodySemiBold.copyWith(color: c.primary),
                      ),
                      Text(
                        sec.fiiSegment ?? sec.name,
                        style: t.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Flexible(child: MarketColumn.price.cell(sec)),
                const Icon(LucideIcons.chevronRight, size: 16),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CntMetricGrid(
            minWidth: 120,
            children: [
              MarketColumn.pvp.cell(sec, mobile: true),
              MarketColumn.dy.cell(sec, mobile: true),
              for (final m in [
                (
                  'Último rendimento',
                  sec.lastDividendBrl == null
                      ? 'N/D'
                      : AppFormatters.brl(sec.lastDividendBrl!),
                ),
                (
                  'Vacância',
                  sec.vacancyPct == null
                      ? 'N/D'
                      : CntFormat.percent(sec.vacancyPct!, showPlusSign: false),
                ),
                (
                  'Cap rate',
                  sec.capRatePct == null
                      ? 'N/D'
                      : CntFormat.percent(sec.capRatePct!, showPlusSign: false),
                ),
                (
                  'Liquidez',
                  sec.dailyLiquidityM == null
                      ? 'N/D'
                      : AppFormatters.brl(sec.dailyLiquidityM! * 1e6),
                ),
              ])
                if (m.$2 != 'N/D' || m.$1 == 'Último rendimento')
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.$1, style: t.micro),
                      Text(
                        m.$2,
                        style: t.tableValue.copyWith(
                          color: m.$2 == 'N/D'
                              ? c.textSecondary
                              : c.textPrimary,
                        ),
                      ),
                    ],
                  ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton(
                onPressed: onToggleCompare,
                child: Text(
                  isCompared
                      ? 'Remover da comparação'
                      : onToggleCompare == null
                      ? 'Limite de 4'
                      : 'Comparar',
                ),
              ),
              TextButton(onPressed: onOpen, child: const Text('Raio-X')),
              IconButton(
                tooltip: 'Lançar na carteira',
                icon: const Icon(LucideIcons.plus, size: 18),
                onPressed: () => QuickComposerSheet.show(
                  context,
                  initialTicker: sec.ticker,
                  initialAssetClass: sec.assetClass,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ExploreCompareMetricSpec {
  const ExploreCompareMetricSpec({
    required this.group,
    required this.label,
    this.higherIsBetter,
    required this.extract,
    required this.format,
  });

  final String group;
  final String label;
  final bool? higherIsBetter;
  final double? Function(ScreenerSecurityEntity) extract;
  final String Function(double) format;
}

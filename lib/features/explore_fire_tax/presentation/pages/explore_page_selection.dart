part of 'explore_page.dart';

/// Keep the selection accessible across searches and pages of results.
class _ComparisonSelection extends StatelessWidget {
  const _ComparisonSelection({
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

class _ScreenerMobileCard extends StatelessWidget {
  const _ScreenerMobileCard({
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
                          color: m.$2 == "N/D"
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
                onPressed: () => context.read<AssetDestinations>().compose(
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

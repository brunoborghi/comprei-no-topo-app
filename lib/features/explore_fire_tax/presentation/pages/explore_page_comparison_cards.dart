part of 'explore_page.dart';

class _ComparisonSkeleton extends StatelessWidget {
  const _ComparisonSkeleton(this.tickers);
  final List<String> tickers;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return CntAreaSkeleton.custom(
      label: 'Carregando comparador',
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final ticker in tickers)
            Container(
              width: MediaQuery.sizeOf(context).width < 1050
                  ? double.infinity
                  : 228,
              decoration: BoxDecoration(
                color: c.elevated,
                borderRadius: CntRadius.panels,
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ticker, style: t.bodySemiBold),
                  const SizedBox(height: 6),
                  const CntBone(.7, 12),
                  const SizedBox(height: 10),
                  const CntBone(.44, 18),
                ],
              ),
            ),
          if (tickers.length < 4)
            const SizedBox(
              width: 228,
              height: 78,
              child: Center(child: CntBone(.7, 36)),
            ),
        ],
      ),
    );
  }
}

class _ComparedAssetCard extends StatelessWidget {
  const _ComparedAssetCard({
    required this.security,
    required this.isMobile,
    required this.wins,
    required this.showHighlights,
    required this.onDetail,
    required this.onRemove,
  });
  final Security security;
  final bool isMobile, showHighlights;
  final int wins;
  final VoidCallback onDetail, onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final classColor = c.assetClassColor(security.assetClass.label);

    final priceStr = security.metric(ScreenerMetric.price) == null
        ? "N/D"
        : security.assetClass == AssetClass.stocksEua
        ? AppFormatters.usd(security.price)
        : AppFormatters.brl(security.price);
    return Container(
      width: isMobile ? double.infinity : 228,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.elevated,
        borderRadius: CntRadius.panels,
        border: c.highContrast ? Border.all(color: c.borderStrong) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CntAssetMonogram(
                ticker: security.ticker,
                accentColor: classColor,
                size: 34,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CntPressable(
                  borderRadius: BorderRadius.circular(6),
                  haptic: CntHapticLevel.light,
                  onTap: onDetail,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        security.ticker,
                        style: t.bodySemiBold.copyWith(color: c.primary),
                      ),
                      Text(
                        security.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.micro.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              CntPressable(
                borderRadius: BorderRadius.circular(6),
                haptic: CntHapticLevel.selection,
                onTap: onRemove,
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Icon(
                    LucideIcons.x,
                    semanticLabel: "Remover ${security.ticker} da comparação",
                    size: 14,
                    color: c.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(priceStr, style: t.tableValue.copyWith(fontSize: 18)),
              if (showHighlights)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: wins > 0 ? c.positiveSoft : c.elevated,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (wins > 0) ...[
                        Icon(LucideIcons.award, size: 11, color: c.positive),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        '$wins ${wins == 1 ? 'destaque' : 'destaques'}',
                        style: t.micro.copyWith(
                          fontWeight: FontWeight.w700,
                          color: wins > 0 ? c.positive : c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddComparisonAsset extends StatelessWidget {
  const _AddComparisonAsset({
    required this.count,
    required this.isMobile,
    required this.onChoose,
  });
  final int count;
  final bool isMobile;
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Container(
      width: isMobile ? double.infinity : 228,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.fieldWell,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('+ Adicionar ativo ($count/4)', style: t.micro),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: onChoose,
            icon: const Icon(LucideIcons.search, size: 16),
            label: Text(
              onChoose == null ? 'Carregando catálogo…' : 'Escolher ticker...',
            ),
          ),
        ],
      ),
    );
  }
}

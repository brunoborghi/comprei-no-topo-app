part of 'security_raiox_pane.dart';

String _formatNative(PortfolioAssetEntity asset, double value) =>
    asset.currency == CurrencyCode.usd
    ? AppFormatters.usd(value)
    : AppFormatters.brl(value);

String _formatCurveBadge(PortfolioAssetEntity asset) {
  final curve = asset.yieldCurve;
  if (curve == null) {
    return asset.manualBalanceBrl != null
        ? 'Saldo manual'
        : 'Sem curva configurada';
  }
  final rateStr = curve.rateValue
      .toStringAsFixed(
        curve.rateValue == curve.rateValue.roundToDouble() ? 0 : 2,
      )
      .replaceAll('.', ',');
  return switch (curve.curveType) {
    YieldCurveType.pctCdi => '$rateStr% CDI',
    YieldCurveType.cdiPlus => 'CDI + $rateStr%',
    YieldCurveType.ipcaPlus => 'IPCA + $rateStr%',
    YieldCurveType.prefixado => '$rateStr% a.a.',
  };
}

class _OwnedPositionStrip extends StatelessWidget {
  const _OwnedPositionStrip(this.asset);
  final PortfolioAssetEntity asset;

  @override
  Widget build(BuildContext context) {
    final profile = asset.effectiveDisplayProfile;

    return CntCardSurface(
      tone: CntCardTone.inset,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width =
              constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1);
          final cols = width >= 560 ? 4 : 2;
          final cells = profile.isFixedIncome
              ? _buildFixedIncomeStripCells(context, asset)
              : profile.isTreasury
              ? _buildTreasuryStripCells(context, asset, cols: cols)
              : _buildListedStripCells(context, asset, cols: cols);

          if (width < 245) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: cells,
            );
          }
          if (cols == 4) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < cells.length; i++) ...[
                  Expanded(child: cells[i]),
                  if (i < cells.length - 1) const SizedBox(width: 14),
                ],
              ],
            );
          }

          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cells[0]),
                  const SizedBox(width: 12),
                  Expanded(child: cells[1]),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cells[2]),
                  const SizedBox(width: 12),
                  Expanded(child: cells[3]),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

part of 'security_raiox_pane.dart';

extension _Bonds on _OwnedPositionStrip {
  List<Widget> _buildFixedIncomeStripCells(
    BuildContext context,
    PortfolioAssetEntity asset,
  ) {
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final grossProfit = asset.grossProfitBrl ?? asset.profitBrl;
    final grossProfitPct = asset.grossProfitPct ?? asset.profitPct;
    final netBalance = asset.netBalanceBrl ?? asset.balanceBrl;
    final netProfit = asset.netProfitBrl ?? grossProfit;
    final netProfitPct = asset.netProfitPct ?? grossProfitPct;
    final irRate = asset.estimatedIrRatePct;
    final irLabel = irRate == null
        ? 'Estimado'
        : irRate <= 0
        ? 'Isento de IR'
        : 'IR est. ${irRate.toStringAsFixed(1).replaceAll('.', ',')}%';

    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Saldo bruto',
            style: context.cntText.label.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: CntMaskedValue(
              AppFormatters.brl(asset.balanceBrl),
              overflow: TextOverflow.visible,
              style: context.cntText.tableValue.copyWith(
                fontSize: 18,
                color: c.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Peso ${isMasked ? '•••%' : CntFormat.percent(asset.weightPct, decimals: 1)} · Líq. ${isMasked ? 'R\$ •••' : AppFormatters.brl(netBalance)}',
            style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Valor investido',
            style: context.cntText.label.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: CntMaskedValue(
              AppFormatters.brl(asset.investedBrl),
              overflow: TextOverflow.visible,
              style: context.cntText.tableValue.copyWith(
                fontSize: 18,
                color: c.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _formatCurveBadge(asset),
            style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rentabilidade',
            style: context.cntText.label.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            asset.observedReturn == null
                ? 'Indisponível${_returnNote(asset)}'
                : '${AppFormatters.percent(asset.observedReturn!)}${_returnNote(asset)}',
            key: const Key('raiox_twr_profitability'),
            style: CntTheme.monoNum(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: asset.observedReturn == null
                  ? c.textSecondary
                  : asset.observedReturn! >= 0
                  ? c.positive
                  : c.negative,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Sobre o custo ${AppFormatters.percent(grossProfitPct)} · ${AppFormatters.brl(grossProfit)}',
            style: CntTheme.monoNum(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: grossProfit >= 0 ? c.positive : c.negative,
            ),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rendimento líquido',
            style: context.cntText.label.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: CntMaskedValue(
              AppFormatters.brl(netProfit),
              overflow: TextOverflow.visible,
              style: context.cntText.tableValue.copyWith(
                fontSize: 18,
                color: netProfit >= 0 ? c.positive : c.negative,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${AppFormatters.percent(netProfitPct)} · $irLabel',
            style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildTreasuryStripCells(
    BuildContext context,
    PortfolioAssetEntity asset, {
    required int cols,
  }) {
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final grossProfit = asset.grossProfitBrl ?? asset.profitBrl;
    final grossProfitPct = asset.grossProfitPct ?? asset.profitPct;
    final netBalance = asset.netBalanceBrl ?? asset.balanceBrl;
    final netProfit = asset.netProfitBrl ?? grossProfit;
    final irRate = asset.estimatedIrRatePct;
    final irLabel = irRate != null && irRate > 0
        ? 'IR est. ${irRate.toStringAsFixed(1).replaceAll('.', ',')}%'
        : 'Estimado';

    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Saldo bruto',
            style: context.cntText.label.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: CntMaskedValue(
              AppFormatters.brl(asset.balanceBrl),
              overflow: TextOverflow.visible,
              style: context.cntText.tableValue.copyWith(
                fontSize: 18,
                color: c.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Peso ${isMasked ? '•••%' : CntFormat.percent(asset.weightPct, decimals: 1)} · Cotas ${isMasked ? '•••' : asset.quantity.toStringAsFixed(2)}',
            style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PU médio e atual',
            style: context.cntText.label.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          if (cols == 2) ...[
            Text(
              'PU Médio ${AppFormatters.brl(asset.avgPrice)}',
              style: CntTheme.monoNum(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
            Text(
              'PU Atual ${AppFormatters.brl(asset.currentPrice)}',
              style: CntTheme.monoNum(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
          ] else
            Text(
              '${AppFormatters.brl(asset.avgPrice)} → ${AppFormatters.brl(asset.currentPrice)}',

              style: CntTheme.monoNum(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          const SizedBox(height: 2),
          Text(
            'Líq. est. ${AppFormatters.brl(netBalance)}',
            style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rentabilidade',
            style: context.cntText.label.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            asset.observedReturn == null
                ? 'Indisponível${_returnNote(asset)}'
                : '${AppFormatters.percent(asset.observedReturn!)}${_returnNote(asset)}',
            key: const Key('raiox_twr_profitability'),
            style: CntTheme.monoNum(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: asset.observedReturn == null
                  ? c.textSecondary
                  : asset.observedReturn! >= 0
                  ? c.positive
                  : c.negative,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Sobre o custo ${AppFormatters.percent(grossProfitPct)} · ${AppFormatters.brl(grossProfit)}',
            style: CntTheme.monoNum(
              fontSize: 12,
              color: grossProfit >= 0 ? c.positive : c.negative,
            ),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Valor investido',
            style: context.cntText.label.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: CntMaskedValue(
              AppFormatters.brl(asset.investedBrl),
              overflow: TextOverflow.visible,
              style: context.cntText.tableValue.copyWith(
                fontSize: 18,
                color: c.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Líq. ${AppFormatters.brl(netProfit)} · $irLabel',
            style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
    ];
  }
}

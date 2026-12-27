part of 'security_raiox_pane.dart';

extension _Listed on _OwnedPositionStrip {
  List<Widget> _buildListedStripCells(
    BuildContext context,
    PortfolioAssetEntity asset, {
    required int cols,
  }) {
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final profile = asset.effectiveDisplayProfile;
    final isUsd = asset.currency == CurrencyCode.usd;

    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Posição na carteira',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          CntMaskedValue(
            AppFormatters.brl(asset.balanceBrl),
            style: CntTheme.monoNum(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          if (isUsd && asset.balanceNative != null) ...[
            const SizedBox(height: 1),
            CntMaskedValue(
              AppFormatters.usd(asset.balanceNative!),
              style: CntTheme.monoNum(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 2),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Peso ${isMasked ? '•••%' : CntFormat.percent(asset.weightPct, decimals: 1)} · Qtd. ',
                style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
              ),
              CntMaskedValue(
                asset.quantity.toStringAsFixed(
                  asset.quantity == asset.quantity.roundToDouble() ? 0 : 2,
                ),
                placeholder: '•••',
                style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
              ),
            ],
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preço médio e atual',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          if (cols == 2) ...[
            Text(
              'PM ${_formatNative(asset, asset.avgPrice)}',
              key: const Key('raiox_pm_value'),
              style: CntTheme.monoNum(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
            Text(
              'Atual ${_formatNative(asset, asset.currentPrice)}',
              key: const Key('raiox_atual_value'),
              style: CntTheme.monoNum(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
          ] else
            Text(
              '${_formatNative(asset, asset.avgPrice)} → ${_formatNative(asset, asset.currentPrice)}',
              key: const Key('raiox_pm_atual_inline'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CntTheme.monoNum(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resultado',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            'Sobre o custo ${AppFormatters.percent(asset.effectiveVariationPct)}',
            style: CntTheme.monoNum(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: asset.effectiveVariationPct >= 0 ? c.positive : c.negative,
            ),
          ),
          const SizedBox(height: 2),
          CntMaskedValue(
            asset.observedReturn == null
                ? 'Rentabilidade indisponível${_returnNote(asset)}'
                : 'Rentabilidade ${AppFormatters.percent(asset.observedReturn!)}${_returnNote(asset)}',
            key: const Key('raiox_twr_profitability'),
            placeholder: 'Rentabilidade •••',
            maxLines: null,
            style: CntTheme.monoNum(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: asset.observedReturn == null
                  ? c.textSecondary
                  : asset.observedReturn! >= 0
                  ? c.positive
                  : c.negative,
            ),
          ),
        ],
      ),
      if (profile.hasDividends)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rendimento sobre o custo',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              asset.yoc12m != null
                  ? CntFormat.percent(asset.yoc12m!, decimals: 2)
                  : 'N/D',
              style: CntTheme.monoNum(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  'Custo: ',
                  style: TextStyle(fontSize: 12, color: c.textSecondary),
                ),
                Flexible(
                  child: CntMaskedValue(
                    AppFormatters.brl(asset.investedBrl),
                    placeholder: 'R\$ •••',
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        )
      else
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Custo total',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
            const SizedBox(height: 4),
            CntMaskedValue(
              AppFormatters.brl(asset.investedBrl),
              placeholder: 'R\$ •••',
              style: CntTheme.monoNum(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            if (isUsd && asset.investedNative != null) ...[
              const SizedBox(height: 2),
              CntMaskedValue(
                AppFormatters.usd(asset.investedNative!),
                style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
              ),
            ],
          ],
        ),
    ];
  }
}

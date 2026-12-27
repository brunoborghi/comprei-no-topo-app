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
            style: context.cntText.bodyStrong.copyWith(color: c.textPrimary),
          ),
          if (isUsd && asset.balanceNative != null) ...[
            const SizedBox(height: 1),
            CntMaskedValue(
              AppFormatters.usd(asset.balanceNative!),
              style: context.cntText.caption.copyWith(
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
                style: context.cntText.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                ),
              ),
              CntMaskedValue(
                asset.quantity.toStringAsFixed(
                  asset.quantity == asset.quantity.roundToDouble() ? 0 : 2,
                ),
                placeholder: '•••',
                style: context.cntText.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                ),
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
              style: context.cntText.caption.copyWith(color: c.textSecondary),
            ),
            Text(
              'Atual ${_formatNative(asset, asset.currentPrice)}',
              key: const Key('raiox_atual_value'),
              style: context.cntText.labelStrong.copyWith(color: c.textPrimary),
            ),
          ] else
            Text(
              '${_formatNative(asset, asset.avgPrice)} → ${_formatNative(asset, asset.currentPrice)}',
              key: const Key('raiox_pm_atual_inline'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.cntText.labelStrong.copyWith(color: c.textPrimary),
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
            style: context.cntText.labelStrong.copyWith(
              color: asset.effectiveVariationPct >= 0 ? c.positive : c.negative,
            ),
          ),
          const SizedBox(height: 2),
          CntMaskedValue(
            asset.observedReturn == null
                ? 'Rentabilidade indisponível'
                : 'Rentabilidade ${AppFormatters.percent(asset.observedReturn!)}',
            key: const Key('raiox_twr_profitability'),
            placeholder: 'Rentabilidade •••',
            maxLines: null,
            style: context.cntText.caption.copyWith(
              fontWeight: FontWeight.w600,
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
              style: context.cntText.bodyStrong.copyWith(color: c.textPrimary),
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
                    style: context.cntText.caption.copyWith(
                      fontWeight: FontWeight.w600,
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
              style: context.cntText.bodyStrong.copyWith(color: c.textPrimary),
            ),
            if (isUsd && asset.investedNative != null) ...[
              const SizedBox(height: 2),
              CntMaskedValue(
                AppFormatters.usd(asset.investedNative!),
                style: context.cntText.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                ),
              ),
            ],
          ],
        ),
    ];
  }
}

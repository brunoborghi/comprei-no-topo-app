part of 'security_raiox_pane.dart';

class _SecurityIndicators extends StatelessWidget {
  const _SecurityIndicators({
    required this.asset,
    required this.isFii,
    required this.hasStatements,
    required this.profile,
    required this.dy,
    required this.pending,
  });
  final PortfolioAssetEntity asset;
  final bool isFii, hasStatements, pending;
  final DynamicAssetProfileEntity? profile;
  final double? dy;

  @override
  Widget build(BuildContext context) {
    final fundamentals = profile?.fundamentals;
    final curve = asset.yieldCurve, volume = fundamentals?.sessionVolumeUnits;

    String multiple(double? value, {int decimals = 2}) =>
        value == null || !value.isFinite
        ? CntFormat.missing
        : CntFormat.multiple(value, decimals: decimals);
    String percent(double? value, {int decimals = 1}) => value == null
        ? CntFormat.missing
        : CntFormat.percent(value, decimals: decimals);

    final multiples = {
      if (!isFii) 'P/L': multiple(fundamentals?.pl, decimals: 1),
      'P/VP': multiple(fundamentals?.pvp),
      // Sem ele no perfil, o ROE vem dos demonstrativos, logo abaixo.
      if (!hasStatements || fundamentals?.roePct != null)
        'ROE': percent(fundamentals?.roePct),
      if (volume != null)
        'Volume da sessão (un.)': CntFormat.decimal(volume, decimals: 0),
      'Rendimento em 12 meses': percent(dy, decimals: 2),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        if (curve != null)
          CntKeyValue(
            label: 'Curva de juros anualizada',
            value: Text(_curveRate(curve)),
          ),
        AssetMetricTiles({
          for (final MapEntry(:key, :value) in multiples.entries)
            key: pending && value == CntFormat.missing ? null : value,
        }),
        // As ações brasileiras trazem os resultados dos demonstrativos da CVM.
        if (!isFii && !hasStatements && !pending)
          const CntEmptyState(
            kind: CntEmptyKind.unavailable,
            size: CntStateSize.inline,
            title: 'Sem histórico de resultados deste ativo',
          ),
      ],
    );
  }
}

class _SecurityIncome extends StatelessWidget {
  const _SecurityIncome({
    required this.asset,
    required this.transactions,
    required this.showDividendChart,
    required this.dpsSeries,
    required this.pending,
  });
  final PortfolioAssetEntity asset;
  final List<PortfolioTransactionEntity> transactions;
  final bool showDividendChart, pending;
  final List<double> dpsSeries;

  static CntTone _tone(TransactionType type) => type.isIncome
      ? CntTone.positive
      : switch (type) {
          TransactionType.compra || TransactionType.aporte => CntTone.brand,
          TransactionType.venda || TransactionType.retirada => CntTone.warning,
          _ => CntTone.neutral,
        };

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final masked =
        transactions.any((tx) => tx.notes.isNotEmpty) &&
        context.select<PrivacyCubit, bool>((c) => c.state);
    final dpsBars = [
      for (var i = 0; i < dpsSeries.length; i++)
        FundamentalBarItem(
          label: '${DateTime.now().year - dpsSeries.length + i + 1}',
          primaryValue: dpsSeries[i],
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x6,
      children: [
        if (showDividendChart)
          if (dpsBars.isEmpty && !pending)
            const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Histórico de proventos indisponível',
            )
          else
            CntSectionCard(
              embedded: true,
              title: 'Proventos por ação ou cota',
              child: CntFundamentalsBarChart(
                data: dpsBars,
                loading: dpsBars.isEmpty,
                primaryLabel: 'Provento (R\$)',
              ),
            ),
        CntSectionCard(
          embedded: true,
          title: 'Movimentações em ${asset.ticker} (${transactions.length})',
          child: transactions.isEmpty
              ? CntEmptyState(
                  title: 'Nenhuma movimentação em ${asset.ticker}',
                  message:
                      'As compras, as vendas e os proventos aparecem aqui.',
                )
              : CntPagedList<PortfolioTransactionEntity>(
                  items: transactions,
                  filterKey: asset.ticker,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, tx, index) => CntDataRow(
                    divider: index < transactions.length - 1,
                    child: CntRecord(
                      title: Wrap(
                        spacing: CntSpace.x2,
                        runSpacing: CntSpace.x1,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          CntBadge(tx.type.label, tone: _tone(tx.type)),
                          Text(CntFormat.dateBr(tx.date), style: t.labelStrong),
                        ],
                      ),
                      subtitle: tx.notes.isEmpty || masked
                          ? null
                          : Text(
                              tx.notes,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                      trailing: CntMaskedValue(
                        CntFormat.brl(tx.totalBrl),
                        maxLines: null,
                        overflow: TextOverflow.clip,
                        style: t.tableValue.copyWith(
                          color: tx.type.isIncome
                              ? context.cnt.positive
                              : context.cnt.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

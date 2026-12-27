part of 'security_raiox_pane.dart';

class _SecurityIndicators extends StatelessWidget {
  const _SecurityIndicators({
    required this.asset,
    required this.isFii,
    required this.profile,
    required this.dy,
    required this.pending,
  });
  final PortfolioAssetEntity asset;
  final bool isFii, pending;
  final DynamicAssetProfileEntity? profile;
  final double? dy;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final fundamentals = profile?.fundamentals;
    final dy = this.dy;

    String multipleOrDash(double? value, {int decimals = 2}) {
      if (value == null || !value.isFinite) return '—';
      return CntFormat.multiple(value, decimals: decimals);
    }

    String percentOrDash(double? value) {
      if (value == null) return '—';
      return CntFormat.percent(value, decimals: 1);
    }

    final multiples = [
      (
        label: 'P/L',
        value: isFii ? '—' : multipleOrDash(fundamentals?.pl, decimals: 1),
      ),
      (label: 'P/VP', value: multipleOrDash(fundamentals?.pvp)),
      (label: 'ROE', value: percentOrDash(fundamentals?.roePct)),
      if (fundamentals?.sessionVolumeUnits != null)
        (
          label: 'Volume da sessão (un.)',
          value: CntFormat.decimal(
            fundamentals!.sessionVolumeUnits!,
            decimals: 0,
          ),
        ),

      (
        label: 'Rend. 12m',
        value: dy == null ? '—' : CntFormat.percent(dy, decimals: 2),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (asset.yieldCurve != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.primarySoft,
              borderRadius: CntRadius.cards,
              border: Border.all(color: c.primary.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.landmark, size: 18, color: c.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Curva de juros anualizada',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${asset.yieldCurve!.curveType.label} · ${asset.yieldCurve!.rateValue.toStringAsFixed(2)}%',
                        style: context.cntText.caption.copyWith(
                          fontWeight: FontWeight.w600,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        LayoutBuilder(
          builder: (context, box) => Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final m in multiples)
                SizedBox(
                  width:
                      box.maxWidth < MediaQuery.textScalerOf(context).scale(250)
                      ? box.maxWidth
                      : (box.maxWidth - 10) / 2,
                  child: CntKpiCard(
                    tone: CntCardTone.inset,
                    label: m.label,
                    value: pending && m.value == '—' ? null : Text(m.value),
                  ),
                ),
            ],
          ),
        ),
        if (!isFii) ...[
          const SizedBox(height: 20),
          Text(
            'Receita e lucro em 5 anos (R\$ bi)',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (pending)
            const CntBone(.8, 14)
          else
            Text(
              'Sem histórico de resultados deste ativo. Os demonstrativos CVM aparecem abaixo quando existirem.',
              style: TextStyle(fontSize: 13, color: c.textSecondary),
            ),
        ],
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

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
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
      children: [
        if (showDividendChart) ...[
          Text(
            'Proventos por ação ou cota em 5 anos',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (pending && dpsBars.isEmpty)
            const CntAreaSkeleton.custom(
              label: 'Carregando histórico de proventos',
              child: CntBone(1, 190),
            )
          else if (dpsBars.isEmpty)
            Text(
              'Histórico de proventos indisponível.',
              style: TextStyle(fontSize: 13, color: c.textSecondary),
            )
          else
            CntFundamentalsBarChart(
              data: dpsBars,
              primaryLabel: 'Por ação ou cota (R\$)',
              height: 190,
            ),
          const SizedBox(height: 20),
        ],
        Text(
          'Movimentações em ${asset.ticker} (${transactions.length})',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        if (transactions.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Nenhuma movimentação registrada para ${asset.ticker}.',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.borderSubtle),
            ),
            child: CntPagedList<PortfolioTransactionEntity>(
              items: transactions,
              filterKey: asset.ticker,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, tx, index) => CntDataRow(
                index: index,
                inset: 12,
                divider: index < transactions.length - 1,
                child: CntRecord(
                  title: Text(
                    '${tx.type.label} · ${CntFormat.dateBr(tx.date)}',
                    style: context.cntText.labelSemiBold,
                  ),
                  subtitle: tx.notes.isEmpty || masked
                      ? null
                      : Text(
                          tx.notes,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                  trailing: CntMaskedValue(
                    AppFormatters.brl(tx.totalBrl),
                    placeholder: 'R\$ •••',
                    maxLines: null,
                    overflow: TextOverflow.clip,
                    style: context.cntText.tableValue.copyWith(
                      color: tx.type.isIncome ? c.positive : c.textPrimary,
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

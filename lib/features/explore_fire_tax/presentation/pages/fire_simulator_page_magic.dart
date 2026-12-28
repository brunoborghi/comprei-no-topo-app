part of 'fire_simulator_page.dart';

class _FireMagicNumbers extends StatelessWidget {
  const _FireMagicNumbers({
    required this.snapshot,
    required this.masked,
    required this.columns,
  });

  final PortfolioSnapshot snapshot;
  final bool masked;
  final int columns;

  static const _service = MagicNumberService();

  @override
  Widget build(BuildContext context) {
    final assets = [
      for (final asset in snapshot.assets)
        if (_service.isEligible(asset, snapshot.transactions)) asset,
    ];
    return CntSectionCard(
      embedded: true,
      title: CntTerm.cotasMaisUma.label,
      action: CntButton.ghost(
        label: 'Como funciona',
        icon: LucideIcons.circleQuestionMark,
        size: CntControlSize.sm,
        onPressed: () => showCntTermHelp(context, CntTerm.cotasMaisUma),
      ),
      child: masked
          ? Text('Valores ocultos', style: context.cntText.body)
          : assets.isEmpty
          ? Text(
              'Faltam ativos com proventos. O cálculo precisa de um histórico de pagamento ou do rendimento em 12 meses.',
              style: context.cntText.body,
            )
          : Column(
              spacing: CntSpace.x3,
              children: [
                for (var i = 0; i < assets.length; i += columns)
                  CntEqualHeightRow(
                    gap: CntSpace.x3,
                    children: [
                      for (var j = i; j < i + columns; j++)
                        j < assets.length
                            ? _MagicCard(assets[j], snapshot.transactions)
                            : const SizedBox.shrink(),
                    ],
                  ),
              ],
            ),
    );
  }
}

class _MagicCard extends StatelessWidget {
  const _MagicCard(this.asset, this.transactions);

  final PortfolioAssetEntity asset;
  final List<PortfolioTransactionEntity> transactions;

  @override
  Widget build(BuildContext context) {
    const service = _FireMagicNumbers._service;
    final t = context.cntText;
    final a = asset;
    final units = service.magicUnits(a, transactions);
    final known = units > 0;
    final missing = (units - a.quantity).ceil();
    final yearly =
        service.monthlyIncomePerUnit(a, transactions) * a.quantity * 12;
    return CntCardSurface(
      tone: CntCardTone.inset,
      padding: const EdgeInsets.all(CntSpace.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          Row(
            spacing: CntSpace.x2,
            children: [
              Expanded(
                child: CntAssetCell(
                  ticker: a.ticker,
                  name: a.name == a.ticker ? null : a.name,
                  brandCode: a.brandCode,
                  accentColor: context.cnt.assetClassColor(a.assetClass.label),
                ),
              ),
              if (known)
                CntBadge(
                  missing <= 0
                      ? 'Alcançado'
                      : '${missing == 1 ? 'Falta' : 'Faltam'} ${CntFormat.plural(missing, 'cota', 'cotas')}',
                  tone: missing <= 0 ? CntTone.positive : CntTone.neutral,
                ),
            ],
          ),
          if (known)
            CntProgress(
              a.quantity / units,
              label:
                  '${CntFormat.plural(a.quantity.floor(), 'cota', 'cotas')} de $units',
              detail: Text(
                CntFormat.percent(
                  a.quantity / units * 100,
                  decimals: 0,
                  showPlusSign: false,
                ),
              ),
              tone: missing <= 0 ? CntTone.positive : CntTone.brand,
            ),
          Text(
            known
                ? [
                    'Rende ${CntFormat.percent(a.dy12m!)} em 12 meses',
                    'cerca de ${CntFormat.brl(yearly)} por ano',
                    if (a.pricing?['asOf'] case final Object day)
                      'preço de ${CntFormat.dateBr(day)}',
                  ].join(' · ')
                : 'Rendimento ou preço indisponível',
            style: t.caption,
          ),
          if (!known)
            Text(
              'Falta o período dos proventos para calcular',
              style: t.caption,
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: CntButton.ghost(
              label: 'Registrar compra',
              icon: LucideIcons.plus,
              size: CntControlSize.sm,
              onPressed: () => context.read<AssetDestinations>().compose(
                context,
                initialTicker: a.ticker,
                initialAssetClass: a.assetClass,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

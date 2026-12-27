part of 'dados_de_mercado_widgets.dart';

String _sourceTime(String source, String time) => source == 'reference'
    ? 'Dados ilustrativos · série de referência, sem cotação atual'
    : '${formatMarketSourceLabel(source)} · ${DateTime.tryParse(time) == null ? 'Atualização não informada' : CntFormat.dateTimeBr(time)}';

enum TreasuryFlowSection { treasury, flow }

String _flowSubtitle(InvestorFlowEntity flow) {
  final unit = const {
    'session': 'pregão',
    'month': 'mês',
    'year': 'ano',
  }[flow.frequency];
  return [
    if (flow.retained) 'Leitura anterior',
    flow.complete ? 'Janela completa' : 'Janela parcial',
    if (flow.sessionCount > 0)
      flow.sessionCount == 1 ? '1 pregão' : '${flow.sessionCount} pregões',
    if (flow.referenceDate.isNotEmpty)
      'Até ${CntFormat.dateBr(flow.referenceDate)}',
    if (unit != null) 'Por $unit',
    _sourceTime(flow.source, flow.updatedAt),
  ].join(' · ');
}

/// Sub-abas `Tesouro` e `Fluxo B3` dentro de Notícias.
class TreasuryAndInvestorFlowTab extends StatefulWidget {
  const TreasuryAndInvestorFlowTab({
    super.key,
    this.section = TreasuryFlowSection.treasury,
  });

  final TreasuryFlowSection section;

  @override
  State<TreasuryAndInvestorFlowTab> createState() =>
      _TreasuryAndInvestorFlowTabState();
}

class _TreasuryAndInvestorFlowTabState
    extends State<TreasuryAndInvestorFlowTab> {
  static const _categories = [
    'Todos',
    'Selic',
    'IPCA+',
    'Prefixado',
    'Renda+',
    'Educa+',
  ];

  String _selectedCategory = 'Todos';

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final isWide = width >= 730;
        final useTable = width >= 960;
        return BlocBuilder<MarketIntelligenceCubit, MarketIntelligenceState>(
          builder: (context, state) {
            final treasury = state.treasury;
            final flow = state.investorFlow;

            final filteredBonds =
                (treasury?.bonds ?? const <TreasuryBondEntity>[])
                    .where(
                      (b) =>
                          _selectedCategory == 'Todos' ||
                          b.category.toLowerCase() ==
                              _selectedCategory.toLowerCase(),
                    )
                    .toList(growable: false);

            final isTreasury = widget.section == TreasuryFlowSection.treasury;
            final pending = state.waitingFor(
              isTreasury ? MarketSection.treasury : MarketSection.flow,
            );
            final failed = isTreasury ? state.treasuryFailed : state.flowFailed;
            final hasData = isTreasury
                ? treasury != null
                : flow?.range == state.flowRange;
            Future<void> retry() =>
                context.read<MarketIntelligenceCubit>().loadAll();
            if (isTreasury && !pending && failed && !hasData) {
              return CntLoadFailure(
                subject: isTreasury ? 'os títulos do Tesouro' : 'o fluxo B3',
                onRetry: retry,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (pending && hasData)
                  const CntRefreshMark()
                else if (failed && hasData)
                  CntLoadFailure(
                    subject: isTreasury
                        ? 'os títulos do Tesouro'
                        : 'o fluxo B3',
                    stale: true,
                    onRetry: retry,
                  ),
                if (widget.section == TreasuryFlowSection.treasury)
                  CntSectionCard(
                    embedded: true,
                    action: TextButton.icon(
                      onPressed: pending
                          ? null
                          : () => context
                                .read<MarketIntelligenceCubit>()
                                .loadAll(),
                      icon: const Icon(LucideIcons.refreshCw, size: 14),
                      label: const Text('Atualizar'),
                    ),
                    title: 'Tesouro Direto',
                    subtitle: treasury != null
                        ? _sourceTime(treasury.source, treasury.updatedAt)
                        : 'Taxas e preços unitários do Tesouro Transparente Gov.BR',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CntUnderlineTabs<String>.labels(
                          items: [
                            for (final cat in _categories)
                              (id: cat, label: cat),
                          ],
                          selected: _selectedCategory,
                          onChanged: (cat) =>
                              setState(() => _selectedCategory = cat),
                        ),
                        const SizedBox(height: 14),
                        if (pending && treasury == null)
                          CntAreaSkeleton.custom(
                            label: 'Carregando Tesouro',
                            child: Column(
                              children: [
                                for (var i = 0; i < 5; i++) ...[
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CntBone(.72, 18),
                                              SizedBox(height: 4),
                                              CntBone(.54, 12),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              CntBone(.75, 18),
                                              SizedBox(height: 4),
                                              CntBone(.6, 12),
                                              SizedBox(height: 4),
                                              CntBone(.72, 22),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Divider(height: 1, color: c.borderSubtle),
                                ],
                              ],
                            ),
                          )
                        else if (filteredBonds.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Text(
                              'Nenhum título disponível para a categoria $_selectedCategory.',
                              style: t.label.copyWith(color: c.textSecondary),
                            ),
                          )
                        else
                          Column(
                            children: [
                              if (useTable)
                                CntTableHeader(
                                  inset: 10,
                                  child: _BondColumns(
                                    title: const Text('Título'),
                                    rate: const Text('Taxa anual'),
                                    maturity: const Text('Vencimento'),
                                    minimum: const Text('Mínimo'),
                                    price: const Text('Preço unitário'),
                                    action: treasury?.source == 'reference'
                                        ? null
                                        : const SizedBox.shrink(),
                                  ),
                                ),
                              for (
                                var i = 0;
                                i < filteredBonds.length;
                                i++
                              ) ...[
                                _TreasuryBondRow(
                                  bond: filteredBonds[i],
                                  useTable: useTable,
                                  illustrative: treasury?.source == "reference",
                                ),
                                if (i < filteredBonds.length - 1)
                                  Divider(height: 1, color: c.borderSubtle),
                              ],
                            ],
                          ),
                      ],
                    ),
                  ),
                if (widget.section == TreasuryFlowSection.flow)
                  CntSectionCard(
                    embedded: true,
                    title: 'Fluxo de Investidores B3 (R\$ Milhões)',
                    subtitle:
                        flow != null &&
                            flow.range == state.flowRange &&
                            flow.series.isNotEmpty
                        ? _flowSubtitle(flow)
                        : 'Saldo líquido por perfil de investidor na B3',
                    action: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CntSegmentedTabs<String>(
                          selected: state.flowRange,
                          onChanged: (r) => context
                              .read<MarketIntelligenceCubit>()
                              .changeFlowRange(r),
                          items: const [
                            (id: '30d', label: '30D'),
                            (id: '12m', label: '12M'),
                            (id: '5y', label: '5A'),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: pending
                              ? null
                              : () => context
                                    .read<MarketIntelligenceCubit>()
                                    .loadAll(),
                          icon: const Icon(LucideIcons.refreshCw, size: 14),
                          label: const Text('Atualizar'),
                        ),
                      ],
                    ),
                    child:
                        flow == null ||
                            flow.range != state.flowRange ||
                            flow.series.isEmpty
                        ? Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: pending ? 0 : 24,
                            ),
                            child: pending
                                ? CntAreaSkeleton.custom(
                                    label: 'Carregando fluxo B3',
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        if (isWide)
                                          CntEqualHeightRow(
                                            gap: 12,
                                            children: _buildFlowTotalTiles(
                                              context,
                                              null,
                                            ),
                                          )
                                        else
                                          for (final tile
                                              in _buildFlowTotalTiles(
                                                context,
                                                null,
                                              )) ...[
                                            tile,
                                            const SizedBox(height: 8),
                                          ],
                                        const SizedBox(height: 14),
                                        const CntBone(1, 248),
                                      ],
                                    ),
                                  )
                                : failed
                                ? CntLoadFailure(
                                    subject: 'o fluxo B3',
                                    onRetry: retry,
                                  )
                                : Text(
                                    'Dados de fluxo B3 indisponíveis no momento.',
                                    style: t.label.copyWith(
                                      color: c.textSecondary,
                                    ),
                                  ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (isWide)
                                CntEqualHeightRow(
                                  gap: 12,
                                  children: _buildFlowTotalTiles(context, flow),
                                )
                              else
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (final tile in _buildFlowTotalTiles(
                                      context,
                                      flow,
                                    )) ...[tile, const SizedBox(height: 8)],
                                  ],
                                ),
                              if (flow.series.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                CntInvestorFlowChart(
                                  data: [
                                    for (final point in flow.series)
                                      (
                                        date: point.date.length == 10
                                            ? CntFormat.dateBr(point.date)
                                            : point.date.length == 7
                                            ? '${point.date.substring(5)}/${point.date.substring(0, 4)}'
                                            : point.date,
                                        foreign: point.foreignMn,
                                        institutional: point.institutionalMn,
                                        individual: point.individualMn,
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  List<Widget> _buildFlowTotalTiles(
    BuildContext context,
    InvestorFlowEntity? flow,
  ) {
    final c = context.cnt;
    final totals = {
      'Estrangeiro': flow?.totalsMn.foreignMn,
      'Institucional': flow?.totalsMn.institutionalMn,
      'Pessoa Física': flow?.totalsMn.individualMn,
    };
    final insights = {
      if (flow != null)
        for (final insight in InvestorFlowInsights.fromSeries(
          flow.series,
          fullPeriod: true,
        ))
          insight.profile: insight,
    };
    String money(double v) =>
        '${v >= 0 ? '+' : ''}R\$ ${CntFormat.decimal(v, decimals: 1)} mi';
    return [
      for (final entry in totals.entries)
        CntMetric(
          label: entry.key,
          value: entry.value == null ? null : Text(money(entry.value!)),
          valueColor: switch (entry.value) {
            null || 0 => c.textPrimary,
            > 0 => c.positive,
            _ => c.negative,
          },
          caption: switch (insights[entry.key]) {
            null => null,
            final insight => Text(
              [
                if (insight.streakDays == 0)
                  'Último saldo neutro'
                else if (insight.streakDays == 1)
                  'Último registro de ${insight.streakInflow ? 'entrada' : 'saída'}'
                else
                  '${insight.streakDays} registros seguidos de ${insight.streakInflow ? 'entrada' : 'saída'}',
                if (money(insight.netMn) != money(entry.value!))
                  'Saldo da série ${money(insight.netMn)}',
                if (insight.deltaVsPreviousMn != null)
                  'vs. anterior ${money(insight.deltaVsPreviousMn!)}',
              ].join(' · '),
            ),
          },
        ),
    ];
  }
}

class _BondColumns extends StatelessWidget {
  const _BondColumns({
    required this.title,
    required this.rate,
    required this.maturity,
    required this.minimum,
    required this.price,
    this.action,
  });
  final Widget title, rate, maturity, minimum, price;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Row(
    spacing: 14,
    children: [
      Expanded(flex: 4, child: title),
      for (final cell in [maturity, minimum, price, rate])
        Expanded(
          flex: 2,
          child: Align(alignment: Alignment.centerRight, child: cell),
        ),
      if (action != null)
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(110),
          child: action,
        ),
    ],
  );
}

class _TreasuryBondRow extends StatelessWidget {
  const _TreasuryBondRow({
    required this.bond,
    required this.illustrative,
    required this.useTable,
  });
  final bool useTable;
  final bool illustrative;

  final TreasuryBondEntity bond;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final title = CntPressable(
      onTap: () => showCntRightDrawer<void>(
        context: context,
        title: bond.name,
        closeLabel: 'Fechar detalhes',
        useRootNavigator: false,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (illustrative)
              const Text('Dados ilustrativos · série de referência'),
            const Divider(height: 28),
            for (final line in [
              '${bond.priceKind == 'buy'
                  ? 'Compra'
                  : bond.priceKind == 'reference'
                  ? 'Referência'
                  : 'Natureza não informada'} · ${bond.provenance['referenceDate'] ?? 'Sem data'} · Vencimento · ${CntFormat.dateBr(bond.maturityDate)}',
              'Preço unitário · ${AppFormatters.brl(bond.unitPriceBrl)}',
              'Aplicação mínima · ${AppFormatters.brl(bond.minInvestmentBrl)}',
              if (bond.annualRateLabel.isNotEmpty)
                'Taxa · ${bond.annualRateLabel}',
              if (bond.indexer.isNotEmpty) 'Indexador · ${bond.indexer}',
              if (bond.liquidity.isNotEmpty) 'Liquidez · ${bond.liquidity}',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(line),
              ),
          ],
        ),
      ),
      child: Row(
        children: [
          Flexible(
            child: Text(
              bond.name,
              style: t.bodySemiBold.copyWith(color: c.primary),
            ),
          ),
          Icon(LucideIcons.chevronRight, size: 16, color: c.primary),
        ],
      ),
    );
    final rate = Text(
      bond.annualRateLabel.isNotEmpty
          ? bond.annualRateLabel
          : '${CntFormat.decimal(bond.annualRatePct, decimals: 2)}% a.a.',
      textAlign: TextAlign.end,
      style: t.tableValue.copyWith(color: c.positive),
    );
    final action = illustrative
        ? null
        : TextButton(
            onPressed: () => MarketActions.of(context).compose(
              context,
              initialTicker: bond.id.toUpperCase(),
              initialAssetClass: AssetClass.tesouro,
            ),
            child: const Text('+ Aportar'),
          );
    final maturity = CntFormat.dateBr(bond.maturityDate);
    final minimum = AppFormatters.brl(bond.minInvestmentBrl);
    final price = AppFormatters.brl(bond.unitPriceBrl);
    final kind = bond.priceKind == 'buy' ? 'de compra' : 'indicativo';
    return CntDataRow(
      divider: false,
      inset: useTable ? 10 : 0,
      child: useTable
          ? _BondColumns(
              title: title,
              rate: rate,
              maturity: Text(maturity, style: t.label),
              minimum: Text(minimum, style: t.tableValue),
              price: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(price, style: t.tableValue),
                  Text('PU $kind', style: t.micro),
                ],
              ),
              action: action,
            )
          : CntRecord(
              title: title,
              subtitle: Text(
                'Venc. $maturity · Mín. $minimum · PU $kind $price',
                style: t.label,
              ),
              trailing: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [rate, ?action],
              ),
            ),
    );
  }
}

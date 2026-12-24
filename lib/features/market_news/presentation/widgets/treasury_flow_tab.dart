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
    final isWide = MediaQuery.sizeOf(context).width >= 820;

    return BlocBuilder<MarketIntelligenceCubit, MarketIntelligenceState>(
      builder: (context, state) {
        final treasury = state.treasury;
        final flow = state.investorFlow;

        final filteredBonds = (treasury?.bonds ?? const <TreasuryBondEntity>[])
            .where(
              (b) =>
                  _selectedCategory == 'Todos' ||
                  b.category.toLowerCase() == _selectedCategory.toLowerCase(),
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
                subject: isTreasury ? 'os títulos do Tesouro' : 'o fluxo B3',
                stale: true,
                onRetry: retry,
              ),
            if (widget.section == TreasuryFlowSection.treasury)
              CntSectionCard(
                action: OutlinedButton.icon(
                  onPressed: pending
                      ? null
                      : () => context.read<MarketIntelligenceCubit>().loadAll(),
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
                    Wrap(
                      runSpacing: 8,
                      spacing: 6,
                      children: [
                        for (final cat in _categories) ...[
                          CntPressable(
                            borderRadius: BorderRadius.circular(8),
                            haptic: CntHapticLevel.selection,
                            onTap: () =>
                                setState(() => _selectedCategory = cat),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedCategory == cat
                                    ? c.primarySoft
                                    : c.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _selectedCategory == cat
                                      ? c.primary.withValues(alpha: 0.45)
                                      : c.borderSubtle,
                                ),
                              ),
                              child: Text(
                                cat,
                                style: t.micro.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: _selectedCategory == cat
                                      ? c.accent
                                      : c.textSecondary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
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
                          for (var i = 0; i < filteredBonds.length; i++) ...[
                            _TreasuryBondRow(
                              bond: filteredBonds[i],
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
                    OutlinedButton.icon(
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
                                      for (final tile in _buildFlowTotalTiles(
                                        context,
                                        null,
                                      )) ...[tile, const SizedBox(height: 8)],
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
                                style: t.label.copyWith(color: c.textSecondary),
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
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final tile in _buildFlowTotalTiles(
                                  context,
                                  flow,
                                )) ...[tile, const SizedBox(height: 8)],
                              ],
                            ),
                          ..._buildFlowInsights(context, state),
                          if (flow.series.isNotEmpty) ...[
                            const SizedBox(height: 14),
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
  }

  List<Widget> _buildFlowInsights(
    BuildContext context,
    MarketIntelligenceState state,
  ) {
    final flow = state.investorFlow;
    if (flow == null || flow.series.isEmpty) return const [];
    final insights = InvestorFlowInsights.fromSeries(
      flow.series,
      fullPeriod: true,
    );
    if (insights.isEmpty) return const [];
    final c = context.cnt;
    final t = context.cntText;
    String fmtMn(double v) {
      final sign = v >= 0 ? '+' : '';
      return '${sign}R\$ ${CntFormat.decimal(v, decimals: 1)} mi';
    }

    return [
      const SizedBox(height: 14),
      Text('Leitura do período', style: t.labelSemiBold),
      const SizedBox(height: 8),
      for (final insight in insights) ...[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(insight.profile, style: t.labelSemiBold),
              const SizedBox(height: 2),
              Text(
                'Saldo ${fmtMn(insight.netMn)} · '
                '${insight.streakDays == 0 ? 'último saldo neutro' : '${insight.streakDays} registros seguidos de ${insight.streakInflow ? 'entrada' : 'saída'}'}'
                '${insight.deltaVsPreviousMn == null ? '' : ' · vs anterior ${fmtMn(insight.deltaVsPreviousMn!)}'}',
                style: t.label.copyWith(
                  color: insight.netMn >= 0 ? c.positive : c.negative,
                ),
              ),
            ],
          ),
        ),
      ],
    ];
  }

  List<Widget> _buildFlowTotalTiles(
    BuildContext context,
    InvestorFlowEntity? flow,
  ) {
    final c = context.cnt;
    if (flow == null) {
      return [
        for (final label in ['Estrangeiro', 'Institucional', 'Pessoa Física'])
          _MacroRateTile(label: label, value: null, accent: c.primary),
      ];
    }
    String fmtMn(double v) {
      final sign = v >= 0 ? '+' : '';
      return '${sign}R\$ ${CntFormat.decimal(v, decimals: 1)} Mi';
    }

    return [
      _MacroRateTile(
        label: 'Estrangeiro',
        value: fmtMn(flow.totalsMn.foreignMn),
        accent: flow.totalsMn.foreignMn >= 0 ? c.positive : c.negative,
      ),
      _MacroRateTile(
        label: 'Institucional',
        value: fmtMn(flow.totalsMn.institutionalMn),
        accent: flow.totalsMn.institutionalMn >= 0 ? c.positive : c.negative,
      ),
      _MacroRateTile(
        label: 'Pessoa Física',
        value: fmtMn(flow.totalsMn.individualMn),
        accent: flow.totalsMn.individualMn >= 0 ? c.positive : c.negative,
      ),
    ];
  }
}

class _TreasuryBondRow extends StatelessWidget {
  const _TreasuryBondRow({required this.bond, required this.illustrative});
  final bool illustrative;

  final TreasuryBondEntity bond;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CntPressable(
                  onTap: () => showCntRightDrawer<void>(
                    context: context,
                    title: bond.name,
                    closeLabel: 'Fechar detalhes',
                    useRootNavigator: false,
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (illustrative)
                          const Text(
                            'Dados ilustrativos · série de referência',
                          ),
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
                          if (bond.indexer.isNotEmpty)
                            'Indexador · ${bond.indexer}',
                          if (bond.liquidity.isNotEmpty)
                            'Liquidez · ${bond.liquidity}',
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
                      Icon(
                        LucideIcons.chevronRight,
                        size: 16,
                        color: c.primary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Venc. ${CntFormat.dateBr(bond.maturityDate)} · Mín. ${AppFormatters.brl(bond.minInvestmentBrl)} · PU ${bond.priceKind == "buy" ? "de compra" : "indicativo"} ${AppFormatters.brl(bond.unitPriceBrl)}',
                  style: t.micro.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                bond.annualRateLabel.isNotEmpty
                    ? bond.annualRateLabel
                    : '${CntFormat.decimal(bond.annualRatePct, decimals: 2)}% a.a.',
                style: CntTheme.monoNum(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: c.positive,
                ),
              ),
              const SizedBox(height: 4),
              if (!illustrative)
                CntPressable(
                  borderRadius: BorderRadius.circular(8),
                  haptic: CntHapticLevel.light,
                  onTap: () => QuickComposerSheet.show(
                    context,
                    initialTicker: bond.id.toUpperCase(),
                    initialAssetClass: AssetClass.tesouro,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: c.primarySoft,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: c.primary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      '+ Aportar',
                      style: t.micro.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.accent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

part of 'dados_de_mercado_widgets.dart';

enum TreasuryFlowSection { treasury, flow }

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

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.section == TreasuryFlowSection.treasury)
            CntSectionCard(
              action: OutlinedButton.icon(
                onPressed: () =>
                    context.read<MarketIntelligenceCubit>().loadAll(),
                icon: const Icon(LucideIcons.refreshCw, size: 14),
                label: const Text('Atualizar'),
              ),
              title: 'Tesouro Direto Oficial',
              subtitle: treasury != null
                  ? '${formatMarketSourceLabel(treasury.source)} · ${CntFormat.dateTimeBr(treasury.updatedAt)}'
                  : 'Taxas e preços unitários do Tesouro Transparente Gov.BR',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final cat in _categories) ...[
                          CntPressable(
                            borderRadius: BorderRadius.circular(999),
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
                                borderRadius: BorderRadius.circular(999),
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
                  ),
                  const SizedBox(height: 14),
                  if (state.loading && treasury == null)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: CntListSkeleton(label: 'Carregando Tesouro'),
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
                          _TreasuryBondRow(bond: filteredBonds[i]),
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
              subtitle: flow != null
                  ? '${formatMarketSourceLabel(flow.source)} · ${CntFormat.dateTimeBr(flow.updatedAt)}'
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
                    onPressed: () =>
                        context.read<MarketIntelligenceCubit>().loadAll(),
                    icon: const Icon(LucideIcons.refreshCw, size: 14),
                    label: const Text('Atualizar'),
                  ),
                ],
              ),
              child: flow == null ||
                      (state.loading && flow.range != state.flowRange)
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: state.loading
                          ? const CntListSkeleton(
                              rows: 4,
                              label: 'Carregando fluxo B3',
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
                            children: [
                              for (final tile
                                  in _buildFlowTotalTiles(context, flow)) ...[
                                tile,
                                const SizedBox(height: 8),
                              ],
                            ],
                          ),
                        ..._buildFlowInsights(context, state),
                        if (flow.series.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          RepaintBoundary(
                            child: SizedBox(
                              height: 220,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  top: 10,
                                  right: 8,
                                ),
                                child: BarChart(
                                  BarChartData(
                                    borderData: FlBorderData(show: false),
                                    gridData: FlGridData(
                                      show: true,
                                      drawVerticalLine: false,
                                      getDrawingHorizontalLine: (_) => FlLine(
                                        color: c.borderSubtle,
                                        strokeWidth: 1,
                                        dashArray: const [3, 4],
                                      ),
                                    ),
                                    titlesData: FlTitlesData(
                                      topTitles: const AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false),
                                      ),
                                      rightTitles: const AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false),
                                      ),
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 46,
                                          getTitlesWidget: (v, _) => Text(
                                            v.toStringAsFixed(0),
                                            style: CntTheme.monoNum(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                              color: c.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 22,
                                          getTitlesWidget: (v, _) {
                                            final idx = v.round();
                                            final step =
                                                (flow.series.length / 5).ceil();
                                            if (idx < 0 ||
                                                idx >= flow.series.length ||
                                                (step > 1 && idx % step != 0)) {
                                              return const SizedBox.shrink();
                                            }
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 5),
                                              child: Text(
                                                flow.series[idx].date,
                                                style: t.micro.copyWith(
                                                  color: c.textSecondary,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    barGroups: [
                                      for (var i = 0;
                                          i < flow.series.length;
                                          i++)
                                        BarChartGroupData(
                                          x: i,
                                          barsSpace: 2,
                                          barRods: [
                                            BarChartRodData(
                                              toY: flow.series[i].foreignMn,
                                              color: c.primary,
                                              width: 6,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                            BarChartRodData(
                                              toY:
                                                  flow.series[i].institutionalMn,
                                              color: c.benchmarkColor('cdi'),
                                              width: 6,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                            BarChartRodData(
                                              toY: flow.series[i].individualMn,
                                              color: c.benchmarkColor('ipca'),
                                              width: 6,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                  duration: Duration.zero,
                                ),
                              ),
                            ),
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
      history: state.flowHistory,
    );
    if (insights.isEmpty) return const [];
    final c = context.cnt;
    final t = context.cntText;
    String fmtMn(double v) {
      final sign = v >= 0 ? '+' : '';
      return '${sign}R\$ ${v.toStringAsFixed(0)} Mi';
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
                '${insight.streakDays} pregões de ${insight.streakInflow ? 'entrada' : 'saída'}'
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
    InvestorFlowEntity flow,
  ) {
    final c = context.cnt;
    String fmtMn(double v) {
      final sign = v >= 0 ? '+' : '';
      return '${sign}R\$ ${v.toStringAsFixed(0)} Mi';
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
  const _TreasuryBondRow({required this.bond});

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
                Text(
                  bond.name,
                  style: t.bodySemiBold.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  'Venc. ${bond.maturityDate} · Mín. ${AppFormatters.brl(bond.minInvestmentBrl)} · PU ${AppFormatters.brl(bond.unitPriceBrl)}',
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
                    : '${bond.annualRatePct.toStringAsFixed(2)}% a.a.',
                style: CntTheme.monoNum(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: c.positive,
                ),
              ),
              const SizedBox(height: 4),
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


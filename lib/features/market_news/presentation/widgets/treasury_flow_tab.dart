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
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final useTable = width >= 960;
        return BlocBuilder<MarketSeriesBloc, MarketSeriesState>(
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
            void retry() => context.read<MarketSeriesBloc>().add(
              MarketSeriesRequested(
                isTreasury ? MarketSection.treasury : MarketSection.flow,
              ),
            );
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
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: context.cntDensity.titleGap,
                    ),
                    child: CntLoadFailure(
                      subject: isTreasury
                          ? 'os títulos do Tesouro'
                          : 'o fluxo B3',
                      stale: true,
                      staleSince: marketReadAt(
                        (isTreasury ? treasury?.updatedAt : flow?.updatedAt) ??
                            '',
                      ),
                      onRetry: retry,
                    ),
                  ),
                if (widget.section == TreasuryFlowSection.treasury)
                  CntSectionCard(
                    embedded: true,
                    action: CntButton.ghost(
                      label: 'Atualizar',
                      icon: CntIcons.refresh,
                      size: CntControlSize.sm,
                      onPressed: pending ? null : retry,
                    ),
                    title: 'Tesouro Direto',
                    child: MarketSourceLine(
                      treasury != null
                          ? _sourceTime(treasury.source, treasury.updatedAt)
                          : 'Taxas e preços unitários do Tesouro Transparente',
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
                          const SizedBox(height: CntSpace.x3),
                          if (pending && treasury == null)
                            CntAreaSkeleton.custom(
                              label: 'Carregando Tesouro',
                              child: Column(
                                children: [
                                  for (var i = 0; i < 5; i++) ...[
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: CntSpace.x3,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                CntBone(.72, 18),
                                                SizedBox(height: CntSpace.x1),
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
                                                SizedBox(height: CntSpace.x1),
                                                CntBone(.6, 12),
                                                SizedBox(height: CntSpace.x1),
                                                CntBone(.72, 22),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const CntDivider(),
                                  ],
                                ],
                              ),
                            )
                          else if (treasury == null || treasury.bonds.isEmpty)
                            CntEmptyState(
                              kind: CntEmptyKind.unavailable,
                              title: 'Sem títulos agora',
                              message: 'A fonte não trouxe títulos do Tesouro Direto.',
                              actionLabel: 'Tentar de novo',
                              onAction: retry,
                            )
                          else if (filteredBonds.isEmpty)
                            CntEmptyState(
                              kind: CntEmptyKind.filtered,
                              title: 'Sem títulos nesta categoria',
                              message:
                                  'Nenhum título disponível para a categoria $_selectedCategory.',
                              onAction: () =>
                                  setState(() => _selectedCategory = 'Todos'),
                              actionLabel: 'Ver todas',
                            )
                          else
                            CntPagedList<TreasuryBondEntity>(
                              items: filteredBonds,
                              filterKey: _selectedCategory,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              header: useTable
                                  ? CntTableHeader(
                                      inset: CntSpace.x3,
                                      child: _BondColumns(
                                        title: const Text('Título'),
                                        rate: const Text('Taxa anual'),
                                        maturity: const Text('Vencimento'),
                                        minimum: const Text('Mínimo'),
                                        price: const Text('Preço unitário'),
                                        action: treasury.source == 'reference'
                                            ? null
                                            : const SizedBox.shrink(),
                                      ),
                                    )
                                  : null,
                              itemBuilder: (_, bond, i) => _TreasuryBondRow(
                                bond: bond,
                                useTable: useTable,
                                divider: i < filteredBonds.length - 1,
                                illustrative: treasury.source == 'reference',
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (widget.section == TreasuryFlowSection.flow)
                  CntSectionCard(
                    embedded: true,
                    title: 'Fluxo de investidores na B3',
                    action: Wrap(
                      spacing: CntSpace.x2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CntSegmentedTabs<String>(
                          selected: state.flowRange,
                          onChanged: (r) => context
                              .read<MarketSeriesBloc>()
                              .add(MarketSeriesRequested.flow(r)),
                          items: const [
                            (id: '30d', label: '30D'),
                            (id: '12m', label: '12M'),
                            (id: '5y', label: '5A'),
                          ],
                        ),
                        CntButton.ghost(
                          label: 'Atualizar',
                          icon: CntIcons.refresh,
                          size: CntControlSize.sm,
                          onPressed: pending ? null : retry,
                        ),
                      ],
                    ),
                    child: MarketSourceLine(
                      flow != null &&
                              flow.range == state.flowRange &&
                              flow.series.isNotEmpty
                          ? _flowSubtitle(flow)
                          : 'Saldo líquido por perfil de investidor na B3',
                      child:
                          flow == null ||
                              flow.range != state.flowRange ||
                              flow.series.isEmpty
                          ? pending
                                ? CntAreaSkeleton.custom(
                                    label: 'Carregando fluxo B3',
                                    child: PanoramaSplit(
                                      supportFirst: true,
                                      support: _flowTotals(null),
                                      main: const CntBone(1, 248),
                                    ),
                                  )
                                : failed
                                ? CntLoadFailure(
                                    subject: 'o fluxo B3',
                                    onRetry: retry,
                                  )
                                : CntEmptyState(
                                    kind: CntEmptyKind.unavailable,
                                    title: 'Fluxo indisponível',
                                    message: 'Dados de fluxo B3 indisponíveis no momento.',
                                    actionLabel: 'Tentar de novo',
                                    onAction: retry,
                                  )
                          : PanoramaSplit(
                              supportFirst: true,
                              support: _flowTotals(flow),
                              main: CntInvestorFlowChart(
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
                            ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _flowTotals(InvestorFlowEntity? flow) {
    final totals = {
      'Estrangeiro': flow?.totalsMn.foreignMn,
      'Institucional': flow?.totalsMn.institutionalMn,
      'Pessoa física': flow?.totalsMn.individualMn,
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
        '${v > 0
            ? '+'
            : v < 0
            ? CntFormat.minus
            : ''}R\$ '
        '${CntFormat.decimal(v.abs(), decimals: 1)} mi';
    return CntStatStrip(
      // Ao lado do gráfico, um embaixo do outro.
      minItemWidth: PanoramaSplit.besideOf(context)
          ? CntStatStrip.itemMax
          : 200,
      maxItemWidth: CntStatStrip.itemMax,
      children: [
        for (final (i, entry) in totals.entries.indexed)
          CntMetric(
            label: entry.key,
            value: entry.value == null
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: CntSpace.x2,
                    children: [_FlowMark(i), Text(money(entry.value!))],
                  ),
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
      ],
    );
  }
}

/// A marca da série no gráfico ao lado. Entrar ou sair não é ganho nem perda: a
/// direção é o sinal, e a cor é a do investidor, na ordem de
/// [CntInvestorFlowChart].
class _FlowMark extends StatelessWidget {
  const _FlowMark(this.index);
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final color = index == 0 ? c.primary : c.assetClass.values.elementAt(index);
    return CustomPaint(
      size: CntLegendMarkPainter.sizeOf(CntLegendMark.square),
      painter: CntLegendMarkPainter(
        CntLegendItem(
          label: '',
          color: color,
          mark: CntLegendMark.square,
          pattern: CntChartTheme.classPattern.values.elementAt(index),
          patternInk: c.highContrast ? context.cntChart.inkOn(color) : null,
        ),
      ),
    );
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
  static const _actionWidth = 136.0;

  @override
  Widget build(BuildContext context) => Row(
    spacing: CntSpace.x4,
    children: [
      Expanded(flex: 4, child: title),
      for (final cell in [rate, maturity, minimum, price])
        Expanded(
          flex: 2,
          child: Align(alignment: Alignment.centerRight, child: cell),
        ),
      if (action != null)
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(_actionWidth),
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
    required this.divider,
  });
  final bool useTable, divider;
  final bool illustrative;

  final TreasuryBondEntity bond;

  String get _rate => '${CntFormat.percent(bond.annualRatePct)} a.a.';

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final title = CntPressable(
      borderRadius: CntRadius.controls,
      // No registro, o apoio vem logo abaixo do nome.
      bleed: EdgeInsets.symmetric(
        horizontal: CntSpace.x2,
        vertical: useTable ? CntSpace.x2 : 0,
      ),
      onTap: () => showCntRightDrawer<void>(
        context: context,
        title: bond.name,
        closeLabel: 'Fechar detalhes',
        useRootNavigator: false,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (illustrative)
              Padding(
                padding: const EdgeInsets.only(bottom: CntSpace.x2),
                child: Text(
                  'Dados ilustrativos · série de referência',
                  style: t.caption.copyWith(color: c.textSecondary),
                ),
              ),
            CntKeyValueList(
              children: [
                for (final (name, value) in [
                  (
                    'Taxa',
                    bond.annualRateLabel.isNotEmpty
                        ? bond.annualRateLabel
                        : _rate,
                  ),
                  ('Vencimento', CntFormat.dateBr(bond.maturityDate)),
                  ('Preço unitário', AppFormatters.brl(bond.unitPriceBrl)),
                  (
                    'Natureza do preço',
                    switch (bond.priceKind) {
                      'buy' => 'Compra',
                      'reference' => 'Referência',
                      _ => 'Não informada',
                    },
                  ),
                  (
                    'Data do preço',
                    bond.provenance['referenceDate'] == null
                        ? 'Sem data'
                        : CntFormat.dateBr(bond.provenance['referenceDate']),
                  ),
                  (
                    'Aplicação mínima',
                    AppFormatters.brl(bond.minInvestmentBrl),
                  ),
                  if (bond.indexer.isNotEmpty) ('Indexador', bond.indexer),
                  if (bond.liquidity.isNotEmpty) ('Liquidez', bond.liquidity),
                ])
                  CntKeyValue(label: name, value: Text(value)),
              ],
            ),
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: useTable ? 0 : CntSpace.x2),
        child: Row(
          spacing: CntSpace.x2,
          children: [
            Flexible(child: Text(bond.name, style: t.bodyStrong)),
            Icon(CntIcons.expand, size: CntSize.iconSm, color: c.textSecondary),
          ],
        ),
      ),
    );
    final rate = Text(
      bond.annualRateLabel.isNotEmpty ? bond.annualRateLabel : _rate,
      textAlign: TextAlign.end,
      style: useTable ? t.bodyStrong : t.kpiSm,
    );
    final action = illustrative
        ? null
        : CntButton.ghost(
            label: 'Registrar compra',
            size: CntControlSize.sm,
            onPressed: () => MarketActions.of(context).compose(
              context,
              initialTicker: bond.id.toUpperCase(),
              initialAssetClass: AssetClass.tesouro,
            ),
          );
    final maturity = CntFormat.dateBr(bond.maturityDate);
    final minimum = AppFormatters.brl(bond.minInvestmentBrl);
    final price = AppFormatters.brl(bond.unitPriceBrl);
    final kind = bond.priceKind == 'buy' ? 'de compra' : 'indicativo';
    return CntDataRow(
      divider: divider,
      inset: useTable ? CntSpace.x3 : 0,
      child: useTable
          ? _BondColumns(
              title: title,
              rate: rate,
              maturity: Text(maturity, style: t.body),
              minimum: Text(minimum, style: t.body),
              price: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(price, style: t.body),
                  Text(
                    'PU $kind',
                    style: t.caption.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
              action: action,
            )
          : CntRecord(
              title: title,
              subtitle: Text(
                'Venc. $maturity · Mín. $minimum · PU $kind $price',
                style: t.caption.copyWith(color: c.textSecondary),
              ),
              trailing: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [rate, ?action],
              ),
            ),
    );
  }
}

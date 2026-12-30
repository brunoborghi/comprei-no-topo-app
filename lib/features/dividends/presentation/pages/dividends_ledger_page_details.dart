part of 'dividends_ledger_page.dart';

extension _Details on _DividendsLedgerViewState {
  Widget _buildClassIncomeCard(
    BuildContext context,
    DividendsSummaryEntity? summary,
  ) {
    final c = context.cnt;
    final masked = context.select((PrivacyCubit c) => c.state);
    final shares = summary?.classShares;
    final entries = shares?.entries ?? const <IncomeShare>[];
    final total = shares?.total ?? 0.0;
    final slices = [
      for (final e in entries)
        AllocationSlice(
          label: e.key.label,
          valueBrl: e.value,
          percentage: e.percentage,
          color: c.assetClassColor(e.key.label),
        ),
    ];
    final selected = entries.indexWhere((e) => e.key == _payerClassFilter);
    void filter(int? i) => _updateView(() {
      _payerClassFilter = i == null ? null : entries[i].key;
    });

    return CntSectionCard(
      title: 'Proventos por classe',
      subtitle: 'Recebido · $_year',
      loadingPlaceholder: summary == null
          ? const CntShapedSkeleton.ring(height: 208)
          : null,
      child: entries.isEmpty
          ? const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Nenhuma renda recebida neste ano',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x4,
              children: [
                Center(
                  child: LayoutBuilder(
                    builder: (context, box) => CntAllocationDonutChart(
                      slices: slices,
                      totalBrl: total,
                      size: math.min(208, box.maxWidth),
                      selectedIndex: selected < 0 ? null : selected,
                      onSliceTapped: filter,
                    ),
                  ),
                ),
                CntLegend(
                  layout: CntLegendLayout.list,
                  isolated: selected < 0 ? null : selected,
                  onIsolate: filter,
                  items: [
                    for (final (i, slice) in slices.indexed)
                      CntLegendItem(
                        label: slice.label,
                        color: slice.color,
                        value: masked
                            ? 'R\$ •••••'
                            : AppFormatters.brl(slice.valueBrl),
                        percent: CntFormat.percent(
                          slice.percentage,
                          decimals: 1,
                        ),
                        masked: masked,
                        hint: selected == i
                            ? 'Mostrar pagadores de todas as classes'
                            : 'Filtrar pagadores de ${slice.label}',
                      ),
                  ],
                ),
              ],
            ),
    );
  }

  void _payerDetail(
    BuildContext context,
    DividendPayerRank payer,
    List<PortfolioTransactionEntity> events,
  ) {
    final t = context.cntText;
    final announced = _announcedPayers;
    showCntRightDrawer<void>(
      context: context,
      title: payer.ticker,
      subtitle:
          '${announced ? 'Anunciado' : 'Recebido'} · $_year · ${payer.assetClass.label}',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntAmount(payer.totalBrl, size: CntAmountSize.kpi),
          const SizedBox(height: CntSpace.x5),
          Text(
            CntFormat.plural(events.length, 'registro', 'registros'),
            style: t.labelStrong,
          ),
          const SizedBox(height: CntSpace.x2),
          for (final (i, tx) in events.indexed)
            CntDataRow(
              divider: i < events.length - 1,
              onTap: () => _transactionDetail(context, tx, nested: true),
              child: StatementRecord(tx: tx),
            ),
        ],
      ),
    );
  }

  void _showAsset(
    BuildContext context,
    PortfolioAssetEntity asset, {
    bool nested = false,
  }) {
    final desktop = MediaQuery.sizeOf(context).width >= 768;
    final nav = Navigator.of(context, rootNavigator: true);
    final ticker = Uri.encodeComponent(asset.ticker);
    void leave(String destination) {
      final router = GoRouter.of(context);
      // Dismiss only the asset, transaction and optional parent audit routes.
      for (var i = 0; i < (nested ? 3 : 2) && nav.canPop(); i++) {
        nav.pop();
      }
      router.go(destination);
    }

    final pane = context.read<AssetDestinations>().details(
      asset: asset,
      marketOnly: false,
      embedInDrawer: desktop,
      showBackHeader: !desktop,
      onChart: () => leave('${AppDestination.mercado.path}?symbol=$ticker'),
      onAlert: () =>
          leave('${AppDestination.explorar.path}?tab=alertas&ticker=$ticker'),
    );
    if (desktop) {
      showCntRightDrawer<void>(
        context: context,
        title: asset.ticker,
        subtitle: asset.assetClass.label,
        scrollBody: false,
        body: pane,
      );
    } else {
      nav.push(
        MaterialPageRoute<void>(
          builder: (ctx) => Scaffold(
            backgroundColor: ctx.cnt.canvas,
            body: SafeArea(child: pane),
          ),
        ),
      );
    }
  }

  void _transactionDetail(
    BuildContext context,
    PortfolioTransactionEntity tx, {
    bool nested = false,
  }) {
    final t = context.cntText;
    final masked = context.read<PrivacyCubit>().state;
    final ticker = tx.ticker;
    final report = context.read<DividendsLedgerBloc>().state.report;
    final right = report?.rightFor(tx);
    String native(double? n) {
      if (masked) return '•••••';
      if (n == null) return 'N/D';
      final currency = right?.currency?.toUpperCase() ?? tx.currency.code;
      return currency == 'BRL'
          ? AppFormatters.brl(n.toDouble())
          : '$currency ${CntFormat.decimal(n.toDouble())}';
    }

    String precision(double value, {bool money = false}) {
      final raw = CntFormat.decimal(value, decimals: 6);
      return money
          ? raw.replaceFirst(RegExp(r'0{1,4}$'), '')
          : raw
                .replaceFirst(RegExp(r'0+$'), '')
                .replaceFirst(RegExp(r',$'), '');
    }

    final entry = report?.entryFor(tx);
    final asset = report?.assetFor(ticker);
    // Um provento calculado aparece no extrato sem ter uma linha no livro.
    final inLedger = context
        .read<PortfolioFeed>()
        .state
        .snapshot
        .transactions
        .any((row) => row.id == tx.id);
    showCntRightDrawer<void>(
      context: context,
      title: tx.type.label,
      subtitle: [
        if (ticker != null && ticker.isNotEmpty) ticker,
        CntFormat.dateBr(tx.date),
      ].join(' · '),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Valor do registro', style: t.caption),
          const SizedBox(height: CntSpace.x1),
          CntAmount(tx.totalBrl, size: CntAmountSize.kpi),
          const SizedBox(height: CntSpace.x5),
          CntKeyValueList(
            children: [
              for (final entry in <String, String>{
                'Grupo': tx.group.label,
                'Classe': tx.assetClass.label,
                if (tx.status.trim().isNotEmpty)
                  'Situação': statementStatus(tx.status),
                if (entry != null && entry.exDate.isNotEmpty)
                  'Data ex': CntFormat.dateBr(entry.exDate),
                if (right != null) ...{
                  if (right.recordDate case final date?)
                    'Data de direito': CntFormat.dateBr(date),
                  if (right.installment != null)
                    'Parcela': right.installment.toString(),
                  'Bruto': native(right.grossNative),
                  right.estimatedTax == true
                      ? 'Retenção estimada'
                      : 'Retenção informada': native(
                    right.withholdingNative,
                  ),
                  'Outros descontos': native(right.feesNative),
                  'Líquido na moeda de origem': native(right.netNative),
                  if (right.fxSource != null)
                    'Referência cambial':
                        "${right.fxSource} · ${right.fxMonth}",
                },
                if (entry != null && entry.source.isNotEmpty)
                  'Origem': entry.source.toLowerCase() == 'b3'
                      ? 'B3'
                      : entry.source,
                if (entry != null &&
                    entry.currency.toUpperCase() == 'USD' &&
                    entry.fxRate > 0 &&
                    entry.fxRate != 1)
                  'Câmbio USD/BRL': CntFormat.decimal(
                    entry.fxRate,
                    decimals: 4,
                  ),
                if (tx.quantity != null && (entry == null || tx.quantity != 0))
                  'Quantidade': masked ? '•••••' : precision(tx.quantity!),
                if (tx.unitPrice != null &&
                    (entry == null || tx.unitPrice != 0))
                  'Valor unitário': masked
                      ? '•••••'
                      : '${tx.currency == CurrencyCode.brl ? 'R\$' : tx.currency.code} ${precision(tx.unitPrice!, money: true)}',
                if (tx.feesBrl != 0)
                  'Taxas': masked ? '•••••' : AppFormatters.brl(tx.feesBrl),
                if (tx.notes.isNotEmpty)
                  'Observações': masked ? '•••••' : tx.notes,
              }.entries)
                CntKeyValue(label: entry.key, value: Text(entry.value)),
            ],
          ),
        ],
      ),
      footer: !inLedger && asset == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x3,
              children: [
                if (inLedger)
                  context.read<AssetDestinations>().amend(transactionId: tx.id),
                if (asset != null)
                  CntButton.ghost(
                    label: 'Abrir Raio-X de $ticker',
                    icon: LucideIcons.search,
                    onPressed: () => _showAsset(context, asset, nested: nested),
                  ),
              ],
            ),
    );
  }
}

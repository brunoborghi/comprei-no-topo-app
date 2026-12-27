part of 'dividends_ledger_page.dart';

extension _Details on _DividendsLedgerViewState {
  Widget _buildClassIncomeCard(
    BuildContext context,
    DividendsSummaryEntity? summary,
  ) {
    final c = context.cnt, t = context.cntText;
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
      embedded: true,
      title: 'Proventos por Classe',
      subtitle: 'Renda recebida no ano selecionado',
      loadingPlaceholder: summary == null ? const CntBone(1, 150) : null,
      child: entries.isEmpty
          ? Text('Nenhuma renda recebida neste ano.', style: t.label)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!masked) ...[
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
                  const SizedBox(height: 12),
                ],
                for (final (i, slice) in slices.indexed)
                  Tooltip(
                    message: selected == i
                        ? 'Mostrar pagadores de todas as classes'
                        : 'Filtrar pagadores de ${slice.label}',
                    child: CntPressable(
                      selected: selected == i,
                      onTap: () => filter(selected == i ? null : i),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 46),
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 4,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 4,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 8,
                                children: [
                                  CircleAvatar(
                                    radius: 5,
                                    backgroundColor: slice.color,
                                  ),
                                  Flexible(
                                    child: Text(
                                      slice.label,
                                      style: t.labelSemiBold,
                                    ),
                                  ),
                                  if (selected == i)
                                    Icon(
                                      LucideIcons.check,
                                      size: 15,
                                      color: c.accent,
                                    ),
                                ],
                              ),
                              Wrap(
                                spacing: 12,
                                children: [
                                  CntMaskedValue(
                                    AppFormatters.brl(slice.valueBrl),
                                    style: t.labelSemiBold,
                                  ),
                                  CntMaskedValue(
                                    CntFormat.percent(
                                      slice.percentage,
                                      decimals: 0,
                                    ),
                                    placeholder: '•••%',
                                    style: t.label,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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
          CntMaskedValue(
            AppFormatters.brl(payer.totalBrl),
            style: t.kpiValueSm,
          ),
          const SizedBox(height: 18),
          Text(
            CntFormat.plural(events.length, 'lançamento', 'lançamentos'),
            style: t.labelSemiBold,
          ),
          for (final tx in events) ...[
            const Divider(height: 24),
            CntPressable(
              onTap: () => _transactionDetail(context, tx, nested: true),
              child: StatementRecord(tx: tx),
            ),
          ],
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
        width: 520,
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
      if (masked) return '•••';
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
    showCntRightDrawer<void>(
      context: context,
      title: tx.type.label,
      useCardSurface: true,
      width: 540,
      subtitle: [
        if (ticker != null && ticker.isNotEmpty) ticker,
        CntFormat.dateBr(tx.date),
      ].join(' · '),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Valor do lançamento', style: t.micro),
          CntMaskedValue(AppFormatters.brl(tx.totalBrl), style: t.kpiValueSm),
          const SizedBox(height: 12),
          Divider(height: 16, color: context.cnt.borderSubtle),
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
                'Referência cambial': "${right.fxSource} · ${right.fxMonth}",
            },
            if (entry != null && entry.source.isNotEmpty)
              'Origem': entry.source.toLowerCase() == 'b3'
                  ? 'B3'
                  : entry.source,
            if (entry != null &&
                entry.currency.toUpperCase() == 'USD' &&
                entry.fxRate > 0 &&
                entry.fxRate != 1)
              'Câmbio USD/BRL': CntFormat.decimal(entry.fxRate, decimals: 4),
            if (tx.quantity != null && (entry == null || tx.quantity != 0))
              'Quantidade': masked ? '•••' : precision(tx.quantity!),
            if (tx.unitPrice != null && (entry == null || tx.unitPrice != 0))
              'Valor unitário': masked
                  ? '•••'
                  : '${tx.currency == CurrencyCode.brl ? 'R\$' : tx.currency.code} ${precision(tx.unitPrice!, money: true)}',
            if (tx.feesBrl != 0)
              'Taxas': masked ? '•••' : AppFormatters.brl(tx.feesBrl),
            if (tx.notes.isNotEmpty) 'Observações': masked ? '•••' : tx.notes,
          }.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 4,
                children: [
                  Text(entry.key, style: t.label),
                  Text(entry.value, style: t.labelSemiBold),
                ],
              ),
            ),
        ],
      ),
      footer: asset == null
          ? null
          : OutlinedButton(
              onPressed: () => _showAsset(context, asset, nested: nested),
              child: Text('Abrir Raio-X de $ticker'),
            ),
    );
  }
}

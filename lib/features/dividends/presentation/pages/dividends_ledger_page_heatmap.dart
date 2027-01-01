part of 'dividends_ledger_page.dart';

extension _Heatmap on _DividendsLedgerViewState {
  IncomeByPosition _mapReport(
    DividendsSummaryEntity? summary,
    List<PortfolioAssetEntity> assets, {
    required bool masked,
  }) => IncomeByPosition(
    summary: summary,
    assets: assets,
    year: _year,
    query: _mapSearch.text,
    onlyHeld: _onlyHeld,
    frequencyFirst: _frequencyFirst && !masked,
    now: widget.today,
  );

  List<Widget> _mapLead(
    DividendsSummaryEntity? summary,
    List<PortfolioAssetEntity> assets,
    DividendsLedgerState state,
  ) => [
    if (summary == null || assets.isNotEmpty || summary.mapRows.isNotEmpty)
      PositionIncomeSummary(
        report: _mapReport(summary, assets, masked: false),
        year: _year,
        loading: summary == null,
        complete: state.coverage.canConfirmAbsence,
        filtered: _onlyHeld || _mapSearch.text.trim().isNotEmpty,
      ),
  ];

  Widget _buildHeatmapTab(
    BuildContext context, {
    required DividendsSummaryEntity? summary,
    required List<PortfolioAssetEntity> assets,
    required DividendCoverage coverage,
    required bool isMasked,
  }) {
    final t = context.cntText;
    final report = _mapReport(summary, assets, masked: isMasked);
    final allRows = report.rows;
    final usePager =
        MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;
    final pageSize = watchPageSize(context);
    final totalPages = allRows.isEmpty
        ? 0
        : ((allRows.length + pageSize - 1) ~/ pageSize);
    final safePage = _heatmapPage.clamp(1, totalPages == 0 ? 1 : totalPages);
    final rows = usePager
        ? allRows.skip((safePage - 1) * pageSize).take(pageSize).toList()
        : allRows.take(_heatmapLots * pageSize).toList();
    final assetByTicker = {for (final a in assets) a.ticker.toUpperCase(): a};
    final searching = _mapSearch.text.trim().isNotEmpty;
    return CntSectionCard(
      title: 'Proventos por ativo e mês · $_year',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x5,
        children: [
          _mapControls(context, masked: isMasked),
          CntPending(
            loading: summary == null,
            label: 'Carregando mapa de recebimentos',
            placeholder: CntShapedSkeleton.grid(rows: 6, height: 320),
            child: summary == null
                ? const SizedBox.shrink()
                : rows.isEmpty
                ? CntEmptyState(
                    kind: searching || _onlyHeld
                        ? CntEmptyKind.filtered
                        : CntEmptyKind.unavailable,
                    title: searching || _onlyHeld
                        ? 'Nenhum ativo encontrado'
                        : 'Sem recebimentos confirmados neste ano',
                    message: searching || _onlyHeld
                        ? 'Confira a busca ou mostre todas as posições.'
                        : 'Não há dados suficientes para confirmar os recebimentos deste ano.',
                    onAction: searching || _onlyHeld
                        ? () {
                            _mapSearch.clear();
                            _updateView(() => _onlyHeld = false);
                            _changeMapQuery('');
                          }
                        : null,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: CntSpace.x3,
                    children: [
                      IncomeHeatmap(
                        summary: summary,
                        report: report,
                        rows: rows,
                        classes: {
                          for (final p in summary.topPayers)
                            p.ticker: p.assetClass,
                          for (final a in assets)
                            a.ticker.toUpperCase(): a.assetClass,
                        },
                        byAsset: _heatmapScale == _HeatmapScale.row,
                        masked: isMasked,
                        complete: coverage.canConfirmAbsence,
                        currentMonth: _year == _today.year
                            ? _today.month - 1
                            : null,
                        onOpen: (row, i, income) => _openHeatmapCellAudit(
                          context,
                          ticker: row.ticker,
                          asset: assetByTicker[row.ticker],
                          monthIdx: i,
                          amountBrl: row.monthlyValues[i],
                          annualTotalBrl: row.annualTotalBrl,
                          income: income,
                          coverage: coverage,
                        ),
                      ),
                      CntReadingWidth(
                        child: Text(
                          isMasked
                              ? 'Valores ocultos. A intensidade das cores também está oculta.'
                              : 'Valores em reais, arredondados. Selecione um mês para ver os registros. ${coverage.canConfirmAbsence ? 'O traço indica um mês sem registros.' : 'O traço indica um mês sem registros ou com cobertura incompleta.'}',
                          style: t.caption,
                        ),
                      ),
                      if (usePager && totalPages > 0)
                        CntPager(
                          page: safePage,
                          totalPages: totalPages,
                          totalItems: allRows.length,
                          pageSize: pageSize,
                          onPageSizeChanged: (size) {
                            context.read<PageSizeCubit?>()?.setPageSize(size);
                            _updateView(_resetMapPage);
                          },
                          onPageChanged: (page) =>
                              _updateView(() => _heatmapPage = page),
                        )
                      else if (rows.length < allRows.length)
                        CntButton.ghost(
                          label: 'Carregar mais',
                          expand: true,
                          onPressed: () => _updateView(() => _heatmapLots++),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _openHeatmapCellAudit(
    BuildContext context, {
    required String ticker,
    required PortfolioAssetEntity? asset,
    required int monthIdx,
    required double amountBrl,
    required double annualTotalBrl,

    required IncomeMonth income,
    required DividendCoverage coverage,
  }) {
    final t = context.cntText;
    final period = _period(monthIdx);
    showCntRightDrawer<void>(
      context: context,
      title: 'Proventos do mês',
      subtitle: asset?.name,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MonthlyIncomeSummary(
            ticker: ticker,
            period: period,
            receivedBrl: amountBrl,
            receivedCount: income.received.length,
            expectedBrl: income.expectedBrl,
            expectedCount: income.expected.length,
            coverage: coverage,
            yearShare: annualTotalBrl > 0 && income.received.isNotEmpty
                ? amountBrl / annualTotalBrl * 100
                : null,
            onOpenLedger: () {
              Navigator.of(context, rootNavigator: true).pop();
              _openLedger(monthIndex: monthIdx, ticker: ticker);
            },
          ),
          for (final (label, events) in [
            ('Recebidos', income.received),
            ('A receber', income.expected),
          ])
            if (events.isNotEmpty) ...[
              const SizedBox(height: CntSpace.x5),
              Text('$label (${events.length})', style: t.labelStrong),
              for (final (i, ev) in events.indexed)
                CntDataRow(
                  divider: i < events.length - 1,
                  onTap: () => _transactionDetail(context, ev, nested: true),
                  child: CntRecord(
                    title: Text(ev.type.label),
                    subtitle: Text(CntFormat.dateBr(ev.date)),
                    trailing: CntAmount(ev.totalBrl, size: CntAmountSize.body),
                  ),
                ),
            ],
        ],
      ),
      footer: asset == null
          ? null
          : CntButton.secondary(
              label: 'Abrir Raio-X de $ticker',
              icon: LucideIcons.search,
              onPressed: () => _showAsset(context, asset),
            ),
    );
  }

  List<MonthlyDividendBarPoint> _buildMonthlyBars(
    DividendsSummaryEntity summary,
  ) => [
    for (final m in summary.monthlyComparison)
      MonthlyDividendBarPoint(
        monthLabel: IncomeHeatmap.months[m.month - 1],
        received: m.currentYearBrl,
        prevYear: m.previousYearBrl,
        announced: summary.announcedByMonth[m.month - 1],
        estimated: 0,
      ),
  ];
}

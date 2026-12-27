part of 'dividends_ledger_page.dart';

extension _Heatmap on _DividendsLedgerViewState {
  Widget _buildHeatmapTab(
    BuildContext context, {
    required DividendsSummaryEntity? summary,
    required List<PortfolioAssetEntity> assets,
    required DividendCoverage coverage,
    required bool isMasked,
  }) {
    final c = context.cnt;
    final t = context.cntText;

    final report = IncomeByPosition(
      summary: summary,
      assets: assets,
      year: _year,
      query: _mapSearch.text,
      onlyHeld: _onlyHeld,
      frequencyFirst: _frequencyFirst && !isMasked,
    );
    final allRows = report.rows;
    final usePager = MediaQuery.sizeOf(context).width >= 768;
    final pageSize = watchPageSize(context);
    final totalPages = allRows.isEmpty
        ? 0
        : ((allRows.length + pageSize - 1) ~/ pageSize);
    final safePage = _heatmapPage.clamp(1, totalPages == 0 ? 1 : totalPages);
    final rows = usePager
        ? allRows.skip((safePage - 1) * pageSize).take(pageSize).toList()
        : allRows.take(_heatmapLots * pageSize).toList();
    final assetByTicker = {for (final a in assets) a.ticker.toUpperCase(): a};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (summary != null &&
            !isMasked &&
            (assets.isNotEmpty || summary.mapRows.isNotEmpty)) ...[
          PositionIncomeSummary(
            report: report,
            year: _year,
            complete: coverage.canConfirmAbsence,
            filtered: _onlyHeld || _mapSearch.text.trim().isNotEmpty,
          ),
          _sectionBreak(context),
        ],
        _mapControls(context, masked: isMasked),
        const SizedBox(height: 20),
        if (summary == null)
          CntAreaSkeleton.custom(
            label: 'Carregando mapa de recebimentos',
            child: const Column(
              spacing: 8,
              children: [
                CntBone(1, 44),
                CntBone(1, 44),
                CntBone(1, 44),
                CntBone(1, 44),
              ],
            ),
          )
        else if (rows.isEmpty)
          Text(
            _mapSearch.text.isEmpty
                ? 'Não há dados suficientes para confirmar os recebimentos deste ano.'
                : 'Nenhum ativo encontrado.',
            style: t.label,
          )
        else ...[
          IncomeHeatmap(
            summary: summary,
            report: report,
            rows: rows,
            classes: {
              for (final p in summary.topPayers) p.ticker: p.assetClass,
              for (final a in assets) a.ticker.toUpperCase(): a.assetClass,
            },
            byAsset: _heatmapScale == _HeatmapScale.row,
            masked: isMasked,
            complete: coverage.canConfirmAbsence,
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
          const SizedBox(height: 12),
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
              onPageChanged: (page) => _updateView(() => _heatmapPage = page),
            )
          else if (rows.length < allRows.length)
            TextButton(
              onPressed: () => _updateView(() => _heatmapLots++),
              child: const Text('Carregar mais'),
            ),
          const SizedBox(height: 14),
          if (isMasked)
            Text(
              'Modo privacidade ativo. Valores e intensidade das cores estão ocultos.',
              style: t.micro,
            )
          else ...[
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Text('Menor', style: t.micro),
                    for (final color in c.heatLevels.skip(1))
                      Container(
                        width: 17,
                        height: 12,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    Text('Maior', style: t.micro),
                  ],
                ),
                Text(
                  _heatmapScale == _HeatmapScale.global
                      ? 'A cor compara todos os ativos da seleção.'
                      : 'A cor compara os meses de cada ativo.',
                  style: t.micro,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Valores em reais, arredondados. Selecione um mês para ver os lançamentos. Prev. indica previsão e * indica previsão além do recebido. O traço indica um mês sem lançamentos. N/D indica cobertura incompleta ou não confirmada.',
              style: t.micro,
            ),
          ],
        ],
      ],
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
    final period = '${_DividendsLedgerViewState._months[monthIdx]}/$_year';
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
            onOpenLedger: () {
              Navigator.of(context, rootNavigator: true).pop();
              _openLedger(monthIndex: monthIdx, ticker: ticker);
            },
          ),
          if (annualTotalBrl > 0 && income.received.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Peso no ano do ativo', style: t.label),
            CntMaskedValue(
              CntFormat.percent(
                amountBrl / annualTotalBrl * 100,
                decimals: 1,
                showPlusSign: false,
              ),
              style: t.tableValue,
            ),
          ],
          for (final (label, events) in [
            ('Recebidos', income.received),
            ('Previstos', income.expected),
          ])
            if (events.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text('$label (${events.length})', style: t.labelSemiBold),
              for (final ev in events)
                CntPressable(
                  onTap: () => _transactionDetail(context, ev, nested: true),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Text(
                          '${ev.type.label} · ${CntFormat.dateBr(ev.date)}',
                          style: t.label,
                        ),
                        CntMaskedValue(
                          AppFormatters.brl(ev.totalBrl),
                          style: t.tableValue,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
        ],
      ),
      footer: asset == null
          ? null
          : Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showAsset(context, asset),
                    icon: const Icon(LucideIcons.search, size: 15),
                    label: Text('Abrir Raio-X de $ticker'),
                  ),
                ),
              ],
            ),
    );
  }

  List<MonthlyDividendBarPoint> _buildMonthlyBars(
    DividendsSummaryEntity summary,
  ) => [
    for (final m in summary.monthlyComparison)
      MonthlyDividendBarPoint(
        monthLabel: _DividendsLedgerViewState._months[m.month - 1],
        received: m.currentYearBrl,
        prevYear: m.previousYearBrl,
        announced: summary.announcedByMonth[m.month - 1],
        estimated: 0,
      ),
  ];
}

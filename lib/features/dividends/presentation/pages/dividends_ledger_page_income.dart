part of 'dividends_ledger_page.dart';

class _DividendMetrics extends StatelessWidget {
  const _DividendMetrics({
    required this.year,
    required this.compareYear,
    required this.summary,
    required this.bestMonth,
    required this.fireCoveragePct,
    required this.goal,
    required this.width,
    required this.masked,
    this.eventsFailed = false,
  });
  final bool eventsFailed;
  final int year, compareYear;
  final DividendsSummaryEntity? summary;
  final MonthlyDividendBarPoint? bestMonth;
  final double fireCoveragePct, width;
  final FireGoal goal;
  final bool masked;

  @override
  Widget build(BuildContext context) {
    final summary = this.summary;
    final bestMonth = this.bestMonth;
    final c = context.cnt;
    final isMobile = width < 680;
    final gap = eventsFailed
        ? AnnualComparisonGap.partialIncome
        : summary?.comparisonGap;
    final growth = gap == null ? summary?.yoyGrowthPct : null;
    final through = summary?.comparedThrough;
    final since = summary?.recordsFrom;
    final comparison = masked
        ? 'Comparação com $compareYear'
        : switch (gap) {
            AnnualComparisonGap.recordsStartLater =>
              since == null
                  ? 'Sem registros anteriores'
                  : 'Registros desde ${CntFormat.month(since)}',
            AnnualComparisonGap.partialIncome =>
              'Dados de proventos incompletos',
            AnnualComparisonGap.noPreviousIncome =>
              'Sem proventos no período de $compareYear',
            null when through != null =>
              'Mesmo período de $compareYear, até ${CntFormat.dateBr(through).substring(0, 5)}',
            null => 'Comparação com $compareYear',
          };
    final note = CntMetric.captionStyle(context)
        .copyWith(fontWeight: FontWeight.w600);
    final cards = [
      DividendKpiCard(
        featured: true,
        icon: LucideIcons.wallet,
        topLeft: isMobile ? 'Recebido ($year)' : 'Recebido em $year',
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                AppFormatters.brl(summary.receivedYearBrl),
                overflow: TextOverflow.visible,
              ),
        topRight: summary == null
            ? null
            : CntMetricChange(
                change: masked ? null : growth,
                child: CntMaskedValue(
                  growth == null
                      ? 'Sem comparação'
                      : isMobile || compareYear != year - 1
                      ? AppFormatters.percent(growth, decimals: 1)
                      : '${AppFormatters.percent(growth)} vs. ${year - 1}',
                  placeholder: '•••% vs. ${year - 1}',
                  maxLines: null,
                  overflow: TextOverflow.visible,
                ),
              ),
        bottomWidget: Text(comparison),
      ),
      DividendKpiCard(
        icon: LucideIcons.calendarClock,
        topLeft: 'A receber em $year',
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                AppFormatters.brl(summary.announcedYearBrl),
                placeholder: 'R\$ •••',
                overflow: TextOverflow.visible,
              ),
        topRight: Text('Anunciado', style: note.copyWith(color: c.info)),
        bottomWidget: const Text('Fora do total recebido'),
      ),
      DividendKpiCard(
        icon: LucideIcons.calendarDays,
        topLeft: 'Média mensal',
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                AppFormatters.brl(summary.averagePerMonthBrl),
                overflow: TextOverflow.visible,
              ),
        topRight: const Text('12 meses'),
        bottomWidget: CntMaskedValue(
          bestMonth == null || bestMonth.received <= 0
              ? 'Melhor mês · —'
              : 'Recorde em ${bestMonth.monthLabel.toLowerCase()} · ${AppFormatters.brl(bestMonth.received)}',
          placeholder: 'Melhor mês · R\$ •••',
          maxLines: null,
          overflow: TextOverflow.visible,
          style: note,
        ),
      ),
      DividendKpiCard(
        icon: LucideIcons.chartLine,
        term: CntTerm.rendimentoSobreCusto,
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                CntFormat.percent(summary.averageYocPct, decimals: 2),
                placeholder: '•••%',
                overflow: TextOverflow.visible,
              ),
        topRight: summary == null
            ? null
            : CntMaskedValue(
                '${CntFormat.percent(summary.averageDyPct, decimals: 2)} do preço atual',
                placeholder: '•••% do preço atual',
                style: note,
                maxLines: null,
                overflow: TextOverflow.visible,
              ),
        bottomWidget: const Text('Últimos 12 meses'),
      ),
      DividendKpiCard(
        icon: LucideIcons.coins,
        topLeft: isMobile ? 'Renda diária' : 'Renda diária média',
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                '${AppFormatters.brl(summary.averagePerDayBrl)}/dia',
                placeholder: 'R\$ ••/dia',
                overflow: TextOverflow.visible,
              ),
        topRight: CntMaskedValue(
          isMobile
              ? 'FIRE · ${CntFormat.percent(fireCoveragePct, decimals: 1)}'
              : '${CntFormat.percent(fireCoveragePct, decimals: 1)} · Progresso FIRE',
          placeholder: '•••% · Progresso FIRE',
          style: note.copyWith(color: c.accent),
          maxLines: null,
          overflow: TextOverflow.visible,
        ),
        bottomWidget: CntMaskedValue(
          '${goal.revision == null ? 'Meta padrão' : 'Meta da carteira'} · ${CntFormat.brlCompact(goal.capital)}',
          placeholder: 'Meta · R\$ •••',
          maxLines: null,
          overflow: TextOverflow.visible,
        ),
      ),
    ];
    return _dividendGrid(context, cards, width);
  }

  Widget _dividendGrid(
    BuildContext context,
    List<Widget> metrics,
    double width,
  ) {
    final c = context.cnt;
    final rule = c.borderSubtle.withValues(alpha: c.borderSubtle.a * .65);
    Widget line(List<Widget> items) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, metric) in items.indexed) ...[
          if (index != 0)
            Container(
              width: 1,
              height: 80,
              color: rule,
              margin: EdgeInsets.symmetric(
                horizontal: width >= 680 ? 16 : 10,
                vertical: 8,
              ),
            ),
          Expanded(child: metric),
        ],
      ],
    );
    if (width >= 1160) return line(metrics);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        if (width >= 680) ...[
          line(metrics.take(3).toList()),
          line(metrics.skip(3).toList()),
        ] else if (width >= 280) ...[
          metrics.first,
          line(metrics.sublist(1, 3)),
          line(metrics.sublist(3)),
        ] else
          ...metrics,
      ],
    );
  }
}

class _MonthlyIncomeChart extends StatelessWidget {
  const _MonthlyIncomeChart({
    required this.year,
    required this.loading,
    required this.monthlyBars,
    required this.isMasked,
    required this.selectedMonth,
    required this.onMonthTapped,
  });
  final int year;
  final bool loading, isMasked;
  final List<MonthlyDividendBarPoint> monthlyBars;
  final int? selectedMonth;
  final ValueChanged<int?> onMonthTapped;

  @override
  Widget build(BuildContext context) {
    return CntSectionCard(
      embedded: true,
      loadingPlaceholder: loading ? const CntBone(1, 255) : null,
      title: 'Evolução mensal dos proventos · $year',
      subtitle: 'Selecione um mês para conferir os registros.',
      child: CntStackedDividendsChart(
        data: monthlyBars,
        isMasked: isMasked,
        selectedMonthIndex: selectedMonth,
        onMonthTapped: onMonthTapped,
        height: 255,
      ),
    );
  }
}

extension _Income on _DividendsLedgerViewState {
  Widget _buildAnalysisTab(
    BuildContext context, {
    required DividendsSummaryEntity? summary,
    required List<PortfolioAssetEntity> assets,
    required List<MonthlyDividendBarPoint> monthlyBars,
    required bool isMasked,
    required bool isDesktop,
  }) {
    final annualSeries = [
      for (final y in ([_year, _compareYear]..sort()))
        if (summary?.annualByClass[y] case final entry?)
          AnnualDividendBarPoint(
            yearLabel: '$y',
            acoesBr: entry.acoes,
            fiis: entry.fiis,
            stocksEua: entry.stocks,
          ),
    ];
    final yoyCard = CntSectionCard(
      embedded: true,
      loadingPlaceholder: summary == null ? const CntBone(1, 250) : null,
      title: _yoyMode == _YoyChartMode.anual
          ? 'Evolução anual dos proventos'
          : 'Comparativo mensal · $_year',
      subtitle: _yoyMode == _YoyChartMode.anual
          ? 'Valores recebidos por classe em $_compareYear e $_year.'
          : 'Recebimentos mensais em $_compareYear e $_year.',
      action: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          CntUnderlineTabs<_YoyChartMode>.labels(
            selected: _yoyMode,
            onChanged: (m) => _updateView(() => _yoyMode = m),
            items: const [
              (id: _YoyChartMode.anual, label: 'Anual'),
              (id: _YoyChartMode.mensal, label: 'Mensal'),
            ],
          ),
          _yearSelector(context, comparison: true),
        ],
      ),
      child: Column(
        children: [
          if (_yoyMode == _YoyChartMode.anual)
            CntAnnualDividendsChart(
              data: annualSeries,
              otherLabel: "Outras classes",
              isMasked: isMasked,
              height: 250,
            )
          else
            CntMonthlyComparisonBarChart(
              previousLabel: '$_compareYear',
              currentLabel: '$_year',
              data: monthlyBars,
              isMasked: isMasked,
              height: 250,
            ),
        ],
      ),
    );

    final classBreakdownCard = _buildClassIncomeCard(context, summary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: yoyCard),
              const SizedBox(width: 44),
              Expanded(child: classBreakdownCard),
            ],
          )
        else ...[
          yoyCard,
          _sectionBreak(context),
          classBreakdownCard,
        ],
        _sectionBreak(context),
        DividendPayersCard(
          year: _year,
          summary: summary,
          assets: assets,
          assetClass: _payerClassFilter,
          announced: _announcedPayers,
          sort: _payerSort,
          ascending: _ascendingPayers,
          onClassChanged: (value) =>
              _updateView(() => _payerClassFilter = value),
          onStatusChanged: (value) =>
              _updateView(() => _announcedPayers = value),
          onSort: (value) => _updateView(() {
            _ascendingPayers = value == _payerSort && !_ascendingPayers;
            _payerSort = value;
          }),
          onOpen: (payer, events) => _payerDetail(context, payer, events),
        ),
      ],
    );
  }
}

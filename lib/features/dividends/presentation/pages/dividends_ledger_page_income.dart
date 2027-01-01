part of 'dividends_ledger_page.dart';

class _DividendMetrics extends StatelessWidget {
  const _DividendMetrics({
    required this.year,
    required this.compareYear,
    required this.summary,
    required this.bestMonth,
    required this.nextPaymentDay,
    required this.masked,
    this.eventsFailed = false,
  });
  final bool eventsFailed;
  final int year, compareYear;
  final DividendsSummaryEntity? summary;
  final MonthlyDividendBarPoint? bestMonth;
  final String? nextPaymentDay;
  final bool masked;

  @override
  Widget build(BuildContext context) {
    final summary = this.summary;
    final bestMonth = this.bestMonth;
    final next = nextPaymentDay;
    final gap = eventsFailed
        ? AnnualComparisonGap.partialIncome
        : summary?.comparisonGap;
    final growth = gap == null ? summary?.yoyGrowthPct : null;
    final through = summary?.comparedThrough;
    final since = summary?.recordsFrom;
    final comparison = switch (gap) {
      AnnualComparisonGap.recordsStartLater =>
        since == null
            ? 'Sem registros anteriores'
            : 'Registros desde ${CntFormat.month(since)}',
      AnnualComparisonGap.partialIncome => 'Dados de proventos incompletos',
      AnnualComparisonGap.noPreviousIncome =>
        'Sem proventos no período de $compareYear',
      null when through != null =>
        'Mesmo período de $compareYear, até ${CntFormat.dateBr(through).substring(0, 5)}',
      null => 'Comparação com $compareYear',
    };
    final hero = CntArrangeInert(
      child: CntMetric.hero(
        loadingArea: SkeletonArea.ledger,
        label: 'Recebido em $year',
        value: summary == null ? null : CntAmount(summary.receivedYearBrl),
        change: growth == null
            ? null
            : CntDelta(
                growth,
                variant: CntDeltaVariant.pill,
                period: 'vs. $compareYear',
              ),
        caption: Text(comparison),
      ),
    );
    final strip = CntArrangedStrip(
      surface: incomeKpis,
      maxItemWidth: CntStatStrip.itemMax,
      items: {
        'receivable': CntMetric(
          loadingArea: SkeletonArea.ledger,
          label: 'A receber em $year',
          value: summary == null ? null : CntAmount(summary.announcedYearBrl),
          caption: summary == null
              ? null
              : Text(
                  [
                    if (next != null)
                      'Próximo em ${next.startsWith('$year-') ? CntFormat.dateBr(next).substring(0, 5) : CntFormat.dateBr(next)}'
                    else if (summary.announcedYearBrl == 0)
                      'Nenhum pagamento a receber',
                    if (summary.announcedYearBrl != 0)
                      next == null ? 'Fora do recebido' : 'fora do recebido',
                  ].join(' · '),
                ),
        ),
        'average': CntMetric(
          loadingArea: SkeletonArea.ledger,
          label: 'Média mensal',
          value: summary == null ? null : CntAmount(summary.averagePerMonthBrl),
          caption: CntMaskedValue(
            bestMonth == null || bestMonth.received <= 0
                ? 'Em 12 meses · melhor mês —'
                : 'Em 12 meses · recorde em ${bestMonth.monthLabel.toLowerCase()}, ${AppFormatters.brl(bestMonth.received)}',
            placeholder: 'Em 12 meses · melhor mês R\$ •••',
            maxLines: null,
            overflow: TextOverflow.visible,
          ),
        ),
        'yield-on-cost': CntMetric(
          loadingArea: SkeletonArea.ledger,
          term: CntTerm.rendimentoSobreCusto,
          value: summary == null
              ? null
              : Text(CntFormat.percent(summary.averageYocPct, decimals: 2)),
          caption: summary == null
              ? null
              : Text(
                  'DY ${CntFormat.percent(summary.averageDyPct, decimals: 2)} · 12 meses',
                ),
        ),
      },
    );
    final least = MediaQuery.textScalerOf(context).scale(_inlineWidth);
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < least
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.cntDensity.sectionGap,
              children: [hero, strip],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: CntSpace.x12,
              children: [
                Expanded(child: hero),
                Expanded(flex: 2, child: strip),
              ],
            ),
    );
  }

  /// Área em que o valor e a faixa cabem lado a lado, em 4 + 8.
  static const _inlineWidth = 960.0;
}

class _MonthlyIncomeChart extends StatelessWidget {
  const _MonthlyIncomeChart({
    required this.year,
    required this.loading,
    required this.monthlyBars,
    required this.isMasked,
    required this.selectedMonth,
    required this.onMonthTapped,
    this.averageBrl,
    this.currentMonth,
  });
  final int year;
  final bool loading, isMasked;
  final List<MonthlyDividendBarPoint> monthlyBars;
  final int? selectedMonth, currentMonth;
  final double? averageBrl;
  final ValueChanged<int?> onMonthTapped;

  /// Altura do esqueleto de um gráfico de barras desta tela.
  static const _chartSkeleton = 320.0;

  @override
  Widget build(BuildContext context) {
    return CntSectionCard(
      loadingPlaceholder: loading
          ? const CntShapedSkeleton.columns(height: _chartSkeleton)
          : null,
      title: 'Proventos mensais · $year',
      child: CntStackedDividendsChart(
        data: monthlyBars,
        isMasked: isMasked,
        selectedMonthIndex: selectedMonth,
        onMonthTapped: onMonthTapped,
        tapLabel: (i) =>
            'Abrir extrato de ${spokenPeriod(monthlyBars[i].monthLabel)}',
        averageBrl: averageBrl,
        currentMonthIndex: currentMonth,
        totalLabel: 'Total de $year',
      ),
    );
  }
}

extension _Income on _DividendsLedgerViewState {
  Widget _annualCard(
    BuildContext context, {
    required DividendsSummaryEntity? summary,
    required List<MonthlyDividendBarPoint> monthlyBars,
    required bool isMasked,
  }) {
    final annualSeries = [
      for (final y in ([_year, _compareYear]..sort()))
        if (summary?.annualByClass[y] case final entry?)
          AnnualDividendBarPoint(
            yearLabel: '$y',
            acoesBr: entry.acoes,
            fiis: entry.fiis,
            stocksEua: entry.stocks,
            expected: y == _year ? summary!.announcedYearBrl : 0,
            partial: y == _today.year,
          ),
    ];
    return CntSectionCard(
      loadingPlaceholder: summary == null
          ? const CntShapedSkeleton.columns(
              height: _MonthlyIncomeChart._chartSkeleton,
            )
          : null,
      title: _yoyMode == _YoyChartMode.anual
          ? 'Proventos anuais'
          : 'Comparativo mensal · $_year',
      subtitle: 'Recebido · $_compareYear e $_year',
      action: Wrap(
        spacing: CntSpace.x2,
        runSpacing: CntSpace.x2,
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
      child: _yoyMode == _YoyChartMode.anual
          ? CntAnnualDividendsChart(
              data: annualSeries,
              otherLabel: "Outras classes",
              isMasked: isMasked,
            )
          : CntMonthlyComparisonBarChart(
              previousLabel: '$_compareYear',
              currentLabel: '$_year',
              data: monthlyBars,
              isMasked: isMasked,
            ),
    );
  }

  Widget _payersCard(
    BuildContext context, {
    required DividendsSummaryEntity? summary,
    required List<PortfolioAssetEntity> assets,
  }) => DividendPayersCard(
    year: _year,
    summary: summary,
    assets: assets,
    assetClass: _payerClassFilter,
    announced: _announcedPayers,
    sort: _payerSort,
    ascending: _ascendingPayers,
    onClassChanged: (value) => _updateView(() => _payerClassFilter = value),
    onStatusChanged: (value) => _updateView(() => _announcedPayers = value),
    onSort: (value) => _updateView(() {
      _ascendingPayers = value == _payerSort && !_ascendingPayers;
      _payerSort = value;
    }),
    onOpen: (payer, events) => _payerDetail(context, payer, events),
  );
}

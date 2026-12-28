part of 'dividends_ledger_page.dart';

extension _Layout on _DividendsLedgerViewState {
  Widget _content(BuildContext context) {
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final portfolioState = context.select(
      (PortfolioFeed b) => (
        status: b.state.status,
        unavailable: b.state.unavailable,
        pending: b.state.pending,
      ),
    );

    return BlocBuilder<DividendsLedgerBloc, DividendsLedgerState>(
      builder: (context, state) {
        final source = state.summary;
        final bloc = context.read<DividendsLedgerBloc>();
        final report = state.report;
        final allTransactions =
            report?.ledger ?? const <PortfolioTransactionEntity>[];
        final assets = report?.assets ?? const <PortfolioAssetEntity>[];
        final noData = report?.hasData != true;
        final statement = _subTab == _DividendsSubTab.extrato;
        final refreshing =
            portfolioState.status == PortfolioLoadStatus.refreshing;
        final unavailable = portfolioState.unavailable && !refreshing;
        if ((source == null || noData) && unavailable) {
          const failure = SingleChildScrollView(child: PortfolioReadFailure());
          return ColoredBox(color: context.cnt.card, child: failure);
        }
        final summary =
            noData &&
                (portfolioState.pending || refreshing || state.isLoadingEvents)
            ? null
            : source;
        final loading = summary == null;
        final empty =
            !statement &&
            !loading &&
            !unavailable &&
            !refreshing &&
            !portfolioState.pending &&
            !state.isLoadingEvents &&
            assets.isEmpty &&
            allTransactions.isEmpty;
        if (empty) {
          return ColoredBox(
            color: context.cnt.card,
            child: const CntEmptyPortfolioState(
              title: 'Seus proventos aparecem aqui',
              message: 'Registre suas compras ou importe seu histórico para acompanhar o que recebeu e o que vai receber.',
            ),
          );
        }
        final monthlyBars = loading
            ? const <MonthlyDividendBarPoint>[]
            : _buildMonthlyBars(summary);
        final bestMonthIndex = summary?.bestMonthIndex;
        final bestMonth = bestMonthIndex == null
            ? null
            : monthlyBars[bestMonthIndex];
        final monthFilteredTx = _selectedMonthIdx == null
            ? state.filteredTransactions
            : state.filteredTransactions.where((tx) {
                if (_incomeTicker != null &&
                    (!(tx.type.isIncome ||
                            tx.group == TransactionGroup.renda) ||
                        (tx.ticker ?? 'OUTROS').toUpperCase() !=
                            _incomeTicker)) {
                  return false;
                }
                final parts = tx.date.split('-');
                if (parts.length < 2) return false;
                final m = int.tryParse(parts[1]);
                return int.tryParse(parts.first) == _year &&
                    m == (_selectedMonthIdx! + 1);
              }).toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 680;
            final pad = isTablet ? 24.0 : 16.0;
            final width =
                (constraints.maxWidth - 2 * pad) /
                MediaQuery.textScalerOf(context).scale(1);
            final isDesktop = width >= 1040;
            final page = SingleChildScrollView(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(pad, 12, pad, pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (unavailable) const PortfolioReadFailure(stale: true),
                  if (state.isLoadingEvents)
                    const CntRefreshMark(label: 'Atualizando proventos'),
                  if (state.eventsFailure != null && !state.isLoadingEvents)
                    CntLoadFailure(
                      subject: 'todos os eventos de proventos',
                      onRetry: () => bloc.add(const DividendEventsRetried()),
                      stale: true,
                    ),
                  if (statement)
                    _statementHeader(
                      context,
                      count: loading ? null : monthFilteredTx.length,
                    )
                  else
                    _navigation(context),
                  if (report?.partialBook == true)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.info,
                            size: 16,
                            color: context.cnt.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              statement
                                  ? 'Cobertura parcial de proventos. Os totais incluem os pagamentos disponíveis e podem mudar.'
                                  : 'Cobertura parcial. Os totais incluem os pagamentos disponíveis e podem mudar.',
                              style: context.cntText.label,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),

                  if (_subTab == _DividendsSubTab.analise) ...[
                    _DividendMetrics(
                      year: _year,
                      compareYear: _compareYear,
                      eventsFailed: state.eventsFailure != null,
                      masked: isMasked,
                      summary: summary,
                      bestMonth: bestMonth,
                      nextPaymentDay: report?.nextPaymentDay,
                      width: width,
                    ),
                    if (!isMasked && report != null && report.lines.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: PaymentReconciliationCard(
                          key: ValueKey(_year),
                          lines: report.lines,
                          year: _year,
                          through: report.through,
                        ),
                      ),
                    _sectionBreak(context),

                    _MonthlyIncomeChart(
                      year: _year,
                      selectedMonth: _selectedMonthIdx,
                      onMonthTapped: (idx) => _openLedger(monthIndex: idx),
                      loading: loading,
                      monthlyBars: monthlyBars,
                      averageBrl: summary?.averagePerMonthBrl,
                      currentMonth: _year == _today.year
                          ? _today.month - 1
                          : null,
                      isMasked: isMasked,
                    ),
                    _sectionBreak(context),
                    _buildAnalysisTab(
                      context,
                      summary: summary,
                      assets: assets,
                      monthlyBars: monthlyBars,
                      isMasked: isMasked,
                      isDesktop: isDesktop,
                    ),
                    if (!isMasked && report?.stock != null) ...[
                      _sectionBreak(context),
                      StockIncomeCard(summary: report?.stock, masked: isMasked),
                    ],
                  ] else if (_subTab == _DividendsSubTab.extrato)
                    _buildExtratoTab(
                      context,
                      ledgerState: state,
                      allTransactions: allTransactions,
                      filteredTransactions: monthFilteredTx,
                      // Events still on their way: the statement is not
                      // known to be empty yet.
                      loading:
                          loading ||
                          (allTransactions.isEmpty && state.isLoadingEvents),
                    )
                  else ...[
                    _buildHeatmapTab(
                      context,
                      summary: summary,
                      assets: assets,
                      coverage: state.coverage,
                      isMasked: isMasked,
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            );
            return ColoredBox(color: context.cnt.card, child: page);
          },
        );
      },
    );
  }
}

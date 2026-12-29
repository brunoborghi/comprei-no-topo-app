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
          return const CntPageScaffold(
            status: CntPageStatus.error,
            error: PortfolioReadFailure(),
            body: [],
          );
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
          return const CntEmptyPortfolioState(
            title: 'Seus proventos aparecem aqui',
            message: 'Registre suas compras ou importe seu histórico para acompanhar o que recebeu e o que vai receber.',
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

        final refresh = state.isLoadingEvents
            ? const CntRefreshMark(label: 'Atualizando proventos')
            : null;
        return CntPageScaffold(
          controller: _scroll,
          tabs: statement
              ? null
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [?refresh, _pageTabs()],
                ),
          controls: statement
              ? null
              : LayoutBuilder(
                  builder: (context, box) => Align(
                    alignment: box.maxWidth.isFinite
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: _yearSelector(
                      context,
                      compact:
                          MediaQuery.sizeOf(context).width <
                          MediaQuery.textScalerOf(context).scale(680),
                    ),
                  ),
                ),
          lead: [
            if (unavailable) const PortfolioReadFailure(stale: true),
            if (state.eventsFailure != null && !state.isLoadingEvents)
              CntLoadFailure(
                subject: 'todos os eventos de proventos',
                onRetry: () => bloc.add(const DividendEventsRetried()),
                stale: true,
              ),
            if (statement)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?refresh,
                  _statementHeader(
                    context,
                    count: loading ? null : monthFilteredTx.length,
                  ),
                ],
              ),
            if (report?.partialBook == true)
              CntNotice(
                type: CntNoticeType.info,
                message: statement
                    ? 'Cobertura parcial de proventos. Os totais incluem os pagamentos disponíveis e podem mudar.'
                    : 'Cobertura parcial. Os totais incluem os pagamentos disponíveis e podem mudar.',
              ),
            if (_subTab == _DividendsSubTab.analise)
              // Juntos: vazio, o espaço não deixa um vão entre as seções.
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DividendMetrics(
                    year: _year,
                    compareYear: _compareYear,
                    eventsFailed: state.eventsFailure != null,
                    masked: isMasked,
                    summary: summary,
                    bestMonth: bestMonth,
                    nextPaymentDay: report?.nextPaymentDay,
                  ),
                  ?widget.nextStep,
                ],
              )
            else if (_subTab == _DividendsSubTab.mapa)
              ..._mapLead(summary, assets, state.coverage),
          ],
          body: switch (_subTab) {
            _DividendsSubTab.analise => [
              if (!isMasked && report != null && report.lines.isNotEmpty)
                PaymentReconciliationCard(
                  key: ValueKey(_year),
                  lines: report.lines,
                  year: _year,
                  through: report.through,
                ),
              _MonthlyIncomeChart(
                year: _year,
                selectedMonth: _selectedMonthIdx,
                onMonthTapped: (idx) => _openLedger(monthIndex: idx),
                loading: loading,
                monthlyBars: monthlyBars,
                averageBrl: summary?.averagePerMonthBrl,
                currentMonth: _year == _today.year ? _today.month - 1 : null,
                isMasked: isMasked,
              ),
              _yearAndClasses(
                context,
                summary: summary,
                monthlyBars: monthlyBars,
                isMasked: isMasked,
              ),
              _payersCard(context, summary: summary, assets: assets),
              if (!isMasked && report?.stock != null)
                StockIncomeCard(summary: report?.stock, masked: isMasked),
            ],
            _DividendsSubTab.extrato => [
              _buildExtratoTab(
                context,
                ledgerState: state,
                allTransactions: allTransactions,
                filteredTransactions: monthFilteredTx,
                // Events still on their way: the statement is not known to be
                // empty yet.
                loading:
                    loading ||
                    (allTransactions.isEmpty && state.isLoadingEvents),
              ),
            ],
            _DividendsSubTab.mapa => [
              _buildHeatmapTab(
                context,
                summary: summary,
                assets: assets,
                coverage: state.coverage,
                isMasked: isMasked,
              ),
            ],
          },
        );
      },
    );
  }
}

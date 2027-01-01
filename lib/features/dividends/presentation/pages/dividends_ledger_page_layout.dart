part of 'dividends_ledger_page.dart';

/// Área, medida no tamanho do texto, em que o resumo do extrato e o que falta
/// receber dividem a linha, em 8 + 4.
const _statementPair = 1200.0;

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

    final window = MediaQuery.sizeOf(context).width;
    return LayoutBuilder(
      builder: (context, box) =>
          BlocBuilder<DividendsLedgerBloc, DividendsLedgerState>(
            builder: (context, state) {
              final area =
                  (box.maxWidth - 2 * CntPageScaffold.marginFor(window)) /
                  MediaQuery.textScalerOf(context).scale(1);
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
                return CntPageScaffold(
                  tabs: statement ? null : _pageTabs(),
                  controls: statement ? null : _pageYear(),
                  status: CntPageStatus.error,
                  error: PortfolioReadFailure(
                    // Em Proventos as abas continuam à vista.
                    size: statement ? CntStateSize.page : CntStateSize.section,
                  ),
                  body: const [],
                );
              }
              final summary =
                  noData &&
                      (portfolioState.pending ||
                          refreshing ||
                          state.isLoadingEvents)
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

              final statementTotals =
                  (statement ? report?.statement(monthFilteredTx) : null) ??
                  const StatementTotals();
              final income = _subTab == _DividendsSubTab.analise && !loading;
              final opening = income
                  ? incomeOpening(
                      report,
                      complete:
                          state.eventsFailure == null && !state.isLoadingEvents,
                      voice: CntVoice.of(context),
                    )
                  : CntReadout.none;
              final refresh = state.isLoadingEvents
                  ? const CntRefreshMark(label: 'Atualizando proventos')
                  : null;
              // Events still on their way: the statement is not known to be
              // empty yet.
              final waiting =
                  loading || (allTransactions.isEmpty && state.isLoadingEvents);
              // Sem realizados, a lista do que falta receber é o conteúdo da
              // tela.
              final arranged = statementSurface(
                beside:
                    area >= _statementPair &&
                    !waiting &&
                    statementTotals.upcoming.isNotEmpty &&
                    statementTotals.settled.isNotEmpty,
              );
              // O andaime desliga o topo das telas que se organizam. O Extrato
              // tem a busca entre o topo e os blocos, e desliga o dele aqui.
              List<Widget> fixed(List<Widget> sections) => statement
                  ? [
                      for (final section in sections)
                        CntArrangeInert(child: section),
                    ]
                  : sections;
              final analysis = _subTab == _DividendsSubTab.analise;
              final page = CntPageScaffold(
                arrange: analysis
                    ? incomeSurface(IncomeGrid.forArea(area))
                    : null,
                notice: PortfolioReadNotice(failed: unavailable),
                controller: _scroll,
                tabs: statement
                    ? null
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [?refresh, _pageTabs()],
                      ),
                controls: statement ? null : _pageYear(),
                lead: fixed([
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
                          lead: loading
                              ? null
                              : statementOpening(
                                  statementTotals,
                                  filtered: _statementFiltered(state),
                                ),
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
                  if (analysis) ...[
                    if (opening.isEmpty && (loading || state.isLoadingEvents))
                      CntLeadLine.waiting()
                    else
                      ?CntLeadLine.optional(opening),
                    // Juntos: vazio, o espaço não deixa um vão entre as seções.
                    CntArrangeLive(
                      child: Column(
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
                          if (widget.nextStep case final step?)
                            CntArrangeInert(child: step),
                        ],
                      ),
                    ),
                  ] else if (_subTab == _DividendsSubTab.mapa)
                    ..._mapLead(summary, assets, state),
                ]),
                blocks: !analysis
                    ? const {}
                    : {
                        IncomeBlock.paths: ?_wayOut(
                          income
                              ? CntPathList.optional(context, [
                                  ?incomeInsightPath(
                                    CntInsightSignals.of(context),
                                  ),
                                  ...incomePaths(
                                    report,
                                    onClasses: () => _revealBlock(
                                      incomeSurface(IncomeGrid.single).id,
                                      IncomeBlock.classes,
                                      _classesKey,
                                    ),
                                  ),
                                ])
                              : null,
                        ),
                        IncomeBlock.monthly: _MonthlyIncomeChart(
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
                        IncomeBlock.annual: _annualCard(
                          context,
                          summary: summary,
                          monthlyBars: monthlyBars,
                          isMasked: isMasked,
                        ),
                        IncomeBlock.classes: KeyedSubtree(
                          key: _classesKey,
                          child: _buildClassIncomeCard(context, summary),
                        ),
                        IncomeBlock.payers: _payersCard(
                          context,
                          summary: summary,
                          assets: assets,
                        ),
                        if (report != null && report.lines.isNotEmpty)
                          IncomeBlock.reconciliation: PaymentReconciliationCard(
                            key: ValueKey(_year),
                            lines: report.lines,
                            year: _year,
                            through: report.through,
                            masked: isMasked,
                          ),
                        if (report?.stock case final stock?)
                          IncomeBlock.stocks: StockIncomeCard(
                            summary: stock,
                            masked: isMasked,
                          ),
                      },
                body: switch (_subTab) {
                  _DividendsSubTab.analise => const [],
                  _DividendsSubTab.extrato => [
                    _buildExtratoTab(
                      context,
                      surface: arranged,
                      ledgerState: state,
                      allTransactions: allTransactions,
                      filteredTransactions: monthFilteredTx,
                      totals: statementTotals,
                      loading: waiting,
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
              return statement
                  ? CntArrangeHost(surface: arranged, child: page)
                  : page;
            },
          ),
    );
  }

  Widget _pageYear() => LayoutBuilder(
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
  );

  /// Os caminhos na largura de leitura.
  Widget? _wayOut(Widget? paths) =>
      paths == null ? null : CntReadingWidth(child: paths);
}

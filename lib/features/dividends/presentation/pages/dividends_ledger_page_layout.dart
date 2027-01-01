part of 'dividends_ledger_page.dart';

/// Áreas a partir das quais os blocos dividem a linha. Crescem com o texto.
abstract final class _Reflow {
  /// Comparativo anual ao lado das classes, em 8 + 4.
  static const pair = 1040.0;

  /// Mensais e anuais em 6 + 6, classes e pagadores em 4 + 8. É a área em que
  /// oito colunas ainda guardam a tabela de pagadores completa.
  static const full =
      (DividendPayersCard.tableMax + CntSpace.x10) * 3 / 2 + CntSpace.x6;

  /// Resumo do extrato ao lado do que falta receber, em 8 + 4.
  static const statement = 1200.0;

  /// Bloco recolhível com texto e selo, em metade da linha.
  static const half = 560.0;
}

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
              return CntPageScaffold(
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
                lead: [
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
                  if (_subTab == _DividendsSubTab.analise)
                    _opened(
                      context,
                      opening.isEmpty && (loading || state.isLoadingEvents)
                          ? CntLeadLine.waiting()
                          : CntLeadLine.optional(opening),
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
                      ),
                    )
                  else if (_subTab == _DividendsSubTab.mapa)
                    ..._mapLead(summary, assets, state),
                ],
                body: switch (_subTab) {
                  _DividendsSubTab.analise => [
                    ..._analysis(
                      context,
                      area: area,
                      paths: income
                          ? CntPathList.optional(context, [
                              ?incomeInsightPath(CntInsightSignals.of(context)),
                              ...incomePaths(
                                report,
                                onClasses: () => _reveal(_classesKey),
                              ),
                            ])
                          : null,
                      monthly: _MonthlyIncomeChart(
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
                      annual: _annualCard(
                        context,
                        summary: summary,
                        monthlyBars: monthlyBars,
                        isMasked: isMasked,
                      ),
                      classes: KeyedSubtree(
                        key: _classesKey,
                        child: _buildClassIncomeCard(context, summary),
                      ),
                      payers: _payersCard(
                        context,
                        summary: summary,
                        assets: assets,
                      ),
                    ),
                    if (report != null &&
                        (report.lines.isNotEmpty || report.stock != null))
                      CntFlowGrid(
                        minItemWidth: _Reflow.half,
                        maxColumns: 2,
                        fillLastRow: true,
                        children: [
                          if (report.lines.isNotEmpty)
                            PaymentReconciliationCard(
                              key: ValueKey(_year),
                              lines: report.lines,
                              year: _year,
                              through: report.through,
                              masked: isMasked,
                            ),
                          if (report.stock case final stock?)
                            StockIncomeCard(
                              key: const ValueKey('stocks'),
                              summary: stock,
                              masked: isMasked,
                            ),
                        ],
                      ),
                  ],
                  _DividendsSubTab.extrato => [
                    _buildExtratoTab(
                      context,
                      area: area,
                      ledgerState: state,
                      allTransactions: allTransactions,
                      filteredTransactions: monthFilteredTx,
                      totals: statementTotals,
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

  /// A frase e os caminhos entram e saem conforme a leitura. No mesmo item da
  /// seção seguinte, eles não mudam a posição das que vêm depois, e a
  /// conferência aberta continua aberta.
  Widget _opened(BuildContext context, Widget? opening, Widget section) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.cntDensity.sectionGap,
        children: [
          ?opening,
          KeyedSubtree(key: const ValueKey('seção'), child: section),
        ],
      );

  /// A ordem de leitura é a mesma em toda largura.
  List<Widget> _analysis(
    BuildContext context, {
    required double area,
    required Widget? paths,
    required Widget monthly,
    required Widget annual,
    required Widget classes,
    required Widget payers,
  }) {
    Widget pair(List<int> flexes, Widget first, Widget second) =>
        CntEqualHeightRow(
          gap: CntSpace.x6,
          flexes: flexes,
          children: [first, second],
        );
    final wayOut = paths == null ? null : CntReadingWidth(child: paths);
    if (area >= _Reflow.full) {
      return [
        _opened(context, wayOut, pair(const [6, 6], monthly, annual)),
        pair(const [4, 8], classes, payers),
      ];
    }
    return [
      _opened(context, wayOut, monthly),
      if (area >= _Reflow.pair)
        pair(const [8, 4], annual, classes)
      else ...[
        annual,
        classes,
      ],
      payers,
    ];
  }
}

part of 'dividends_ledger_page.dart';

extension _Navigation on _DividendsLedgerViewState {
  /// Largura em que o botão do histórico mostra o nome.
  static const _historyLabel = 540.0;

  bool _statementFiltered(DividendsLedgerState state) =>
      state.selectedGroup != null ||
      state.searchQuery.isNotEmpty ||
      _selectedMonthIdx != null;

  /// [lead] é nula durante a carga.
  Widget _statementHeader(BuildContext context, {required CntReadout? lead}) {
    final createLedger = widget.createLedger;
    final hasHistory =
        createLedger != null &&
        const bool.fromEnvironment('LEDGER_TRANSACTIONS', defaultValue: true);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        return Row(
          spacing: CntSpace.x3,
          children: [
            Expanded(
              child: lead == null
                  ? Semantics(
                      header: true,
                      child: Text(
                        'Carregando extrato',
                        style: context.cntText.sectionTitle,
                      ),
                    )
                  : CntLeadLine(lead),
            ),
            if (hasHistory)
              LedgerPanel(
                createBloc: createLedger,
                initialView: LedgerView.transactions,
                year: _selectedMonthIdx == null ? null : _year,
                month: _selectedMonthIdx == null
                    ? null
                    : _selectedMonthIdx! + 1,
                instrument: _incomeTicker,
                compact: width < _historyLabel,
              ),
          ],
        );
      },
    );
  }

  Widget _pageTabs() => CntUnderlineTabs<_DividendsSubTab>.labels(
    key: _tabsKey,
    order: (surface: incomeTabs, idOf: (tab) => tab.name),
    selected: _subTab,
    onChanged: _showIncome,
    items: const [
      (id: _DividendsSubTab.analise, label: 'Análise'),
      (id: _DividendsSubTab.mapa, label: 'Mapa anual'),
    ],
  );

  void _showIncome(_DividendsSubTab tab) {
    if (_subTab == tab) return;
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      // A primeira da ordem é a do endereço sem aba, menos o Mapa, que sempre
      // teve o próprio.
      router.go(
        tab == _DividendsSubTab.analise && tab == _firstTab
            ? AppDestination.proventos.path
            : incomeTabPath(tab.name),
      );
    } else {
      _updateView(() => _subTab = tab);
    }
  }
}

part of 'dividends_ledger_page.dart';

extension _Navigation on _DividendsLedgerViewState {
  Widget _statementHeader(BuildContext context, {required int? count}) {
    final period = _selectedMonthIdx == null
        ? 'Todos os períodos'
        : '${_DividendsLedgerViewState._months[_selectedMonthIdx!]}/$_year';
    final t = context.cntText;
    final createLedger = widget.createLedger;
    final hasHistory =
        createLedger != null &&
        const bool.fromEnvironment('LEDGER_TRANSACTIONS', defaultValue: true);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final stacked = width < (hasHistory ? 348 : 285);
        return Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text.rich(
                  TextSpan(
                    text: count == null
                        ? 'Carregando extrato'
                        : statementCount(
                            count,
                            'movimentação',
                            'movimentações',
                          ),
                    style: t.sectionTitle,
                    children: [
                      if (count != null)
                        TextSpan(
                          text: stacked ? '\n$period' : ' · $period',
                          style: t.label,
                        ),
                    ],
                  ),
                ),
              ),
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
                compact: width < 540,
              ),
          ],
        );
      },
    );
  }

  Widget _pageTabs() => CntUnderlineTabs<_DividendsSubTab>.labels(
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
      final path = AppDestination.proventos.path;
      router.go(tab == _DividendsSubTab.mapa ? '$path?tab=mapa' : path);
    } else {
      _updateView(() => _subTab = tab);
    }
  }
}

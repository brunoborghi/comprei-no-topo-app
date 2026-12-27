part of 'dividends_ledger_page.dart';

extension _Statement on _DividendsLedgerViewState {
  Widget _buildExtratoTab(
    BuildContext context, {
    required DividendsLedgerState ledgerState,
    required List<PortfolioTransactionEntity> allTransactions,
    required List<PortfolioTransactionEntity> filteredTransactions,
    bool loading = false,
  }) {
    final bloc = context.read<DividendsLedgerBloc>();
    final totals =
        ledgerState.report?.statement(filteredTransactions) ??
        const StatementTotals();
    final filterKey =
        '${ledgerState.selectedGroup?.name}|${ledgerState.searchQuery}|$_selectedMonthIdx|$_year|$_incomeTicker';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntSearchRegion(
          query: ledgerState.searchQuery,
          children: [
            StatementFilters(
              controller: _searchCtrl,
              group: ledgerState.selectedGroup,
              onSearch: (query) {
                bloc.add(DividendSearchChanged(query));
                if (query.isEmpty && widget.initialSearch != null) {
                  GoRouter.maybeOf(context)
                      ?.go(_ledgerPath(_selectedMonthIdx, _incomeTicker));
                }
              },
              onGroup: (group) => bloc.add(DividendGroupChanged(group)),
            ),
            if (_selectedMonthIdx != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_incomeTicker != null)
                      CntFilterChip(
                        label: 'Proventos · $_incomeTicker',
                        selected: true,
                        removeTooltip: 'Remover filtro de pagador',
                        onTap: () => _removeLedgerFilter(clearMonth: false),
                      ),
                    if (ledgerState.selectedGroup != null)
                      CntFilterChip(
                        label:
                            '${_DividendsLedgerViewState._months[_selectedMonthIdx!]}/$_year',
                        selected: true,
                        removeTooltip: 'Remover mês',
                        onTap: () => _removeLedgerFilter(clearMonth: true),
                      ),
                    TextButton.icon(
                      onPressed: () {
                        bloc.add(const DividendGroupChanged(null));
                        _removeLedgerFilter(clearMonth: true);
                      },
                      icon: const Icon(LucideIcons.x, size: 15),
                      label: const Text('Limpar filtros'),
                    ),
                  ],
                ),
              ),
            // Below the search, so an empty result never moves the field.
            if (loading || filteredTransactions.isNotEmpty) ...[
              const SizedBox(height: 20),
              StatementSummary(
                summary: totals,
                payerOnly: _incomeTicker != null && _selectedMonthIdx != null,
                loading: loading,
              ),
              _sectionBreak(context),
            ],
            if (loading)
              const CntAreaSkeleton.custom(
                area: SkeletonArea.ledger,
                label: 'Carregando extrato',
                child: Column(
                  spacing: 18,
                  children: [
                    CntBone(1, 44),
                    CntBone(1, 44),
                    CntBone(1, 44),
                    CntBone(1, 44),
                  ],
                ),
              )
            else if (filteredTransactions.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Text(
                  allTransactions.isEmpty
                      ? 'Seu extrato ainda não tem movimentações.'
                      : 'Nenhuma movimentação corresponde aos filtros selecionados.',
                  textAlign: TextAlign.center,
                  style: context.cntText.label,
                ),
              )
            else ...[
              if (totals.upcoming.isNotEmpty)
                StatementForecasts(
                  key: ValueKey(filterKey),
                  summary: totals,
                  filterKey: filterKey,
                  onOpen: (tx) => _transactionDetail(context, tx),
                ),
              if (totals.settled.isNotEmpty) ...[
                if (totals.upcoming.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 24, 6, 8),
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Realizados',
                        style: context.cntText.bodySemiBold,
                      ),
                    ),
                  ),
                StatementList(
                  items: totals.settled,
                  filterKey: filterKey,
                  onOpen: (tx) => _transactionDetail(context, tx),
                ),
              ],
            ],
          ],
        ),
      ],
    );
  }

  Widget _mapControls(BuildContext context, {required bool masked}) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final compact = width < 620;
        final search = TextField(
          controller: _mapSearch,
          onChanged: _changeMapQuery,
          decoration: cntSearchDecoration(
            context,
            hintText: 'Buscar ativo ou empresa',
            suffixIcon: _mapSearch.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar busca',
                    onPressed: () {
                      _mapSearch.clear();
                      _changeMapQuery('');
                    },
                    icon: const Icon(LucideIcons.x, size: 17),
                  ),
          ),
        );
        final positions = CntFilterMenu<bool>(
          tooltip: 'Filtrar posições',
          compact: compact,
          icon: compact ? null : LucideIcons.wallet,
          options: width < 320
              ? const {false: 'Todas', true: 'Só atuais'}
              : const {false: 'Todas as posições', true: 'Só posições atuais'},
          selected: _onlyHeld,
          active: _onlyHeld,
          onSelected: (value) => _updateView(() {
            _onlyHeld = value;
            _resetMapPage();
          }),
        );
        final sort = CntFilterMenu<bool>(
          tooltip: 'Ordenar pagamentos',
          compact: compact,
          icon: compact ? null : LucideIcons.arrowDown,
          options: {
            false: 'Maior renda',
            true: width < 320 ? 'Frequência' : 'Mais frequentes',
          },
          selected: _frequencyFirst,
          active: _frequencyFirst,
          onSelected: (value) => _updateView(() {
            _frequencyFirst = value;
            _resetMapPage();
          }),
        );
        final colors = CntSegmentedTabs<_HeatmapScale>(
          expand: compact,
          selected: _heatmapScale,
          onChanged: (value) => _updateView(() => _heatmapScale = value),
          items: const [
            (id: _HeatmapScale.global, label: 'Escala geral'),
            (id: _HeatmapScale.row, label: 'Por ativo'),
          ],
        );
        if (width >= 930 || (masked && !compact)) {
          return Row(
            spacing: 12,
            children: [
              Expanded(child: search),
              positions,
              if (!masked) ...[sort, colors],
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            search,
            if (compact && width >= 255 && !masked) ...[
              Row(
                spacing: 8,
                children: [
                  Expanded(child: positions),
                  Expanded(child: sort),
                ],
              ),
              colors,
            ] else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  positions,
                  if (!masked) ...[sort, colors],
                ],
              ),
          ],
        );
      },
    );
  }
}

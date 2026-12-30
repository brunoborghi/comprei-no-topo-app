part of 'dividends_ledger_page.dart';

extension _Statement on _DividendsLedgerViewState {
  /// Larguras dos controles do mapa: tudo numa linha, menus com texto inteiro,
  /// nomes curtos e dois menus por linha.
  static const _mapInline = 930.0,
      _mapFull = 620.0,
      _mapShort = 320.0,
      _mapPair = 255.0;

  Widget _buildExtratoTab(
    BuildContext context, {
    required DividendsLedgerState ledgerState,
    required List<PortfolioTransactionEntity> allTransactions,
    required List<PortfolioTransactionEntity> filteredTransactions,
    required StatementTotals totals,
    required double area,
    bool loading = false,
  }) {
    final bloc = context.read<DividendsLedgerBloc>();
    final filterKey =
        '${ledgerState.selectedGroup?.name}|${ledgerState.searchQuery}|$_selectedMonthIdx|$_year|$_incomeTicker';
    final filtered = _statementFiltered(ledgerState);
    void clear() {
      _searchCtrl.clear();
      bloc
        ..add(const DividendGroupChanged(null))
        ..add(const DividendSearchChanged(''));
      _removeLedgerFilter(clearMonth: true);
    }

    final gap = SizedBox(height: context.cntDensity.sectionGap);
    final statement = StatementSummary(
      summary: totals,
      payerOnly: _incomeTicker != null && _selectedMonthIdx != null,
      loading: loading,
    );
    final open = _receivablesFilter == filterKey;
    final forecasts = loading || totals.upcoming.isEmpty
        ? null
        : StatementForecasts(
            key: ValueKey((filterKey, open ? _receivablesAsked : 0)),
            summary: totals,
            filterKey: filterKey,
            expanded: open,
            onOpen: (tx) => _transactionDetail(context, tx),
          );
    void showReceivables() {
      _updateView(() {
        _receivablesFilter = filterKey;
        _receivablesAsked++;
      });
      _reveal(_receivablesKey);
    }

    if (_receivablesPending &&
        !loading &&
        (forecasts != null || !ledgerState.isLoadingEvents) &&
        ledgerState.selectedGroup == null &&
        ledgerState.searchQuery == _searchCtrl.text.trim()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_receivablesPending) return;
        _receivablesPending = false;
        if (forecasts != null) showReceivables();
        _clearReceivablesAddress();
      });
    }
    final receivables = forecasts == null
        ? null
        : KeyedSubtree(key: _receivablesKey, child: forecasts);
    final paths = CntPathList.optional(context, [
      ?receivablesPath(loading ? 0 : totals.forecasts, onOpen: showReceivables),
    ]);
    // Sem realizados, a lista do que falta receber é o conteúdo da tela.
    final beside =
        receivables != null &&
        totals.settled.isNotEmpty &&
        area >= _Reflow.statement;
    return CntSearchRegion(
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
        if (_selectedMonthIdx case final month?)
          Padding(
            padding: const EdgeInsets.only(top: CntSpace.x2),
            child: Wrap(
              spacing: CntSpace.x2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (_incomeTicker != null)
                  CntFilterChip(
                    label: 'Proventos · $_incomeTicker',
                    selected: true,
                    removeTooltip: 'Remover filtro de pagador',
                    onTap: () => _removeLedgerFilter(clearMonth: false),
                  ),
                CntFilterChip(
                  label: _period(month),
                  selected: true,
                  removeTooltip: 'Remover mês',
                  onTap: () => _removeLedgerFilter(clearMonth: true),
                ),
                CntButton.ghost(
                  label: 'Limpar filtros',
                  icon: LucideIcons.x,
                  size: CntControlSize.sm,
                  onPressed: clear,
                ),
              ],
            ),
          ),
        // Abaixo da busca: um resultado vazio nunca move o campo.
        if (paths != null) ...[const SizedBox(height: CntSpace.x6), paths],
        if (loading || filteredTransactions.isNotEmpty) ...[
          const SizedBox(height: CntSpace.x6),
          if (beside)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x6,
              children: [
                Expanded(flex: 2, child: statement),
                Expanded(child: receivables),
              ],
            )
          else
            statement,
        ],
        gap,
        CntPending(
          loading: loading,
          area: SkeletonArea.ledger,
          label: 'Carregando extrato',
          placeholder: const CntSectionCard(
            child: CntShapedSkeleton.table(columns: [3, 3, 2, 2], rows: 6),
          ),
          child: loading
              ? const SizedBox.shrink()
              : filteredTransactions.isEmpty
              ? filtered && allTransactions.isNotEmpty
                    ? CntEmptyState(
                        kind: CntEmptyKind.filtered,
                        title: 'Nenhuma movimentação corresponde aos filtros',
                        message: 'Confira a busca, o grupo e o mês escolhidos.',
                        actionLabel: 'Mostrar todas',
                        onAction: clear,
                      )
                    : CntEmptyState(
                        title: 'Seu extrato ainda não tem movimentações',
                        message: 'Registre uma compra ou importe seu histórico para começar.',
                        actionLabel: 'Registrar movimentação',
                        onAction: () =>
                            PortfolioEntryActions.of(context).compose(context),
                        secondaryLabel: 'Importar histórico',
                        onSecondary: () =>
                            PortfolioEntryActions.of(context)
                                .importData(context),
                      )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: context.cntDensity.sectionGap,
                  children: [
                    if (!beside) ?receivables,
                    if (totals.settled.isNotEmpty)
                      CntSectionCard(
                        title: 'Realizados',
                        child: StatementList(
                          items: totals.settled,
                          filterKey: filterKey,
                          footer: statementTotal(totals),
                          onOpen: (tx) => _transactionDetail(context, tx),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _mapControls(BuildContext context, {required bool masked}) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final compact = width < _mapFull;
        final search = CntSearchField(
          controller: _mapSearch,
          hint: 'Buscar ativo ou empresa',
          onChanged: _changeMapQuery,
        );
        final positions = CntFilterMenu<bool>(
          tooltip: 'Filtrar posições',
          compact: compact,
          icon: compact ? null : LucideIcons.wallet,
          options: width < _mapShort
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
            true: width < _mapShort ? 'Frequência' : 'Mais frequentes',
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
        if (width >= _mapInline || (masked && !compact)) {
          return Row(
            spacing: CntSpace.x3,
            children: [
              Flexible(child: statementSearchBox(context, search)),
              positions,
              if (!masked) ...[sort, colors],
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x2,
          children: [
            search,
            if (compact && width >= _mapPair && !masked) ...[
              Row(
                spacing: CntSpace.x2,
                children: [
                  Expanded(child: positions),
                  Expanded(child: sort),
                ],
              ),
              colors,
            ] else
              Wrap(
                spacing: CntSpace.x2,
                runSpacing: CntSpace.x2,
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

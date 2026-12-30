part of 'explore_page.dart';

extension _Funds on _ExploreViewState {
  Map<ExploreAction, VoidCallback> _otherActions(Security asset) => {
    ExploreAction.details: () => _detail(asset),
    ExploreAction.chart: () => _openChart(asset),
    ExploreAction.alert: () => _prepareAlert(asset.ticker),
    ExploreAction.record: () => context.read<AssetDestinations>().compose(
      context,
      initialTicker: asset.ticker,
      initialAssetClass: asset.assetClass,
    ),
  };

  void _searchFunds(String value) {
    final catalog = context.read<ExploreCatalogBloc>();
    _updateView(() => _fundQuery = value);
    cancelFilter();
    if (value.trim().isEmpty) {
      catalog.add(const FundsRequested(search: ''));
    } else {
      debounceFilter(CntMotion.debounce, () {
        if (mounted) catalog.add(FundsRequested(search: value));
      });
    }
  }

  void _clearFunds() {
    _fundSearch.clear();
    _fiiSegmentFilter = 'Todos';
    _searchFunds('');
  }

  List<ExploreColumn> _fundColumns(List<Security> funds) {
    ExploreColumn percent(
      String label,
      CntTerm term,
      double? Function(Security) read,
    ) => ExploreColumn(
      label: label,
      term: term,
      cell: (fund, {mobile = false}) => ExploreValue(
        label: label,
        value: read(fund),
        unit: CntMarketUnit.percent,
        decimals: 1,
        showLabel: mobile,
      ),
    );
    return [
      ExploreColumn.market(MarketColumn.price),
      ExploreColumn.market(MarketColumn.pvp),
      ExploreColumn.market(MarketColumn.dy, flex: 4),
      // A fonte ainda não preenche estes para todos os fundos.
      if (funds.any((s) => s.vacancyPct != null))
        percent('Vacância', CntTerm.vacancia, (s) => s.vacancyPct),
      if (funds.any((s) => s.capRatePct != null))
        percent('Cap rate', CntTerm.rendaImoveis, (s) => s.capRatePct),
      ExploreColumn(
        label: 'Último rendimento',
        cell: (fund, {mobile = false}) => ExploreValue(
          label: 'Último rendimento',
          value: fund.lastDividendBrl,
          unit: CntMarketUnit.brl,
          showLabel: mobile,
        ),
      ),
      ExploreColumn(
        label: 'Liquidez',
        cell: (fund, {mobile = false}) => _FundLiquidity(fund, mobile: mobile),
      ),
    ];
  }

  Widget _buildFiisTab(
    BuildContext context,
    ExploreState state,
    List<String> tickers,
  ) {
    final catalog = context.read<ExploreCatalogBloc>();
    final all = state.fiiItems;
    final segments =
        all
            .map((s) => s.fiiSegment)
            .whereType<String>()
            .where((s) => s.isNotEmpty && s != 'Todos')
            .toSet()
            .toList()
          ..sort();
    final selected = segments.contains(_fiiSegmentFilter)
        ? _fiiSegmentFilter
        : 'Todos';
    final q = _fundQuery.trim().toLowerCase();
    final funds =
        all
            .where(
              (s) =>
                  (selected == 'Todos' || s.fiiSegment == selected) &&
                  [
                    s.ticker,
                    s.name,
                    s.sector,
                  ].any((v) => v.toLowerCase().contains(q)),
            )
            .toList()
          ..sort((a, b) => _sort.compare(a, b, _sortAsc));
    final filtered = q.isNotEmpty || selected != 'Todos';
    final waiting = state.loadingFiis && all.isEmpty;
    final partial = state.fiiStatus == 'partial';
    final expired = state.fiiStatus == 'expired';
    // Incompleta ou vencida, a contagem é só do que já veio.
    final whole = state.fiiStatus == 'end';
    CntReadout lead(int count, int total) => fundsLead(
      count: count,
      total: whole ? total : null,
      sortedBy: _sort.inSentence,
    );
    final card = CntSectionCard(
      embedded: true,
      title: 'Fundos imobiliários (FIIs)',
      subtitle: waiting
          ? 'Buscando fundos…'
          : state.failedFiis && all.isEmpty
          ? 'Consulta indisponível'
          : state.fiiStatus != 'end'
          ? 'Consulta parcial'
          : state.fiiUnknown > 0
          ? 'Classificação desconhecida: ${state.fiiUnknown}'
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          CntSearchField(
            controller: _fundSearch,
            hint: 'Código ou nome do fundo',
            onChanged: _searchFunds,
          ),
          Row(
            spacing: CntSpace.x2,
            children: [
              if (segments.isNotEmpty)
                Flexible(
                  child: CntFilterMenu<String>(
                    tooltip: 'Filtrar por setor',
                    icon: LucideIcons.layers,
                    active: selected != 'Todos',
                    selected: selected,
                    options: {
                      'Todos': 'Todos os setores',
                      for (final segment in segments) segment: segment,
                    },
                    onSelected: (value) =>
                        _updateView(() => _fiiSegmentFilter = value),
                  ),
                ),
              CntIconButton(
                tooltip: 'Atualizar fundos',
                icon: LucideIcons.refreshCw,
                onPressed: state.loadingFiis
                    ? null
                    : () => catalog.add(const FundsRequested()),
              ),
            ],
          ),
          if (all.isNotEmpty && (partial || expired))
            CntNotice(
              type: CntNoticeType.warning,
              size: CntNoticeSize.sm,
              message: partial
                  ? 'Lista incompleta. Refine a busca.'
                  : 'A lista de fundos mudou desde a consulta.',
              action: partial
                  ? null
                  : CntButton.ghost(
                      label: 'Atualizar lista',
                      size: CntControlSize.sm,
                      onPressed: state.loadingFiis
                          ? null
                          : () => catalog.add(const FundsRequested()),
                    ),
            ),
          // Com a lista vencida à vista, o aviso acima já diz o que houve.
          if (state.failedFiis && (all.isEmpty || !expired))
            CntLoadFailure(
              subject: 'os fundos',
              cause: expired ? 'A lista mudou durante a consulta.' : null,
              stale: all.isNotEmpty,
              onRetry: () => catalog.add(const FundsRequested()),
            ),
          if (state.loadingFiis && all.isNotEmpty) const CntRefreshMark(),
          if (all.isEmpty && state.failedFiis)
            const SizedBox.shrink()
          else
            CntCardSurface(
              child: funds.isEmpty && !waiting
                  ? _noFunds(state, filtered: filtered)
                  : ExploreAssetList(
                      items: funds,
                      columns: _fundColumns(all),
                      tableMinWidth: 1000,
                      metricMinWidth: 120,
                      sort: _sort,
                      ascending: _sortAsc,
                      onSort: _toggleSort,
                      filterKey: '$selected|$q',
                      loading: waiting,
                      loadingLabel: 'Carregando FIIs',
                      compared: tickers,
                      onCompare: (fund) => _toggle(fund.ticker),
                      onOpen: _detail,
                      aboutFor: (fund) => [
                        ?fund.fiiSegment,
                        if (fund.name != fund.ticker) fund.name,
                      ].join(' · '),
                      onVisible: (visible) => catalog.add(
                        VisibleProfilesRequested(visible, funds: true),
                      ),
                      actionsFor: _otherActions,
                    ),
            ),
          if (state.fiiStatus == 'continue')
            Center(
              child: CntButton.ghost(
                label: 'Carregar mais fundos',
                onPressed: state.loadingFiis
                    ? null
                    : () => catalog.add(const FundsRequested(append: true)),
              ),
            ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OpeningLine(
          waiting || state.failedFiis || funds.isEmpty && !filtered
              ? CntReadout.none
              : lead(funds.length, all.length),
          loading: waiting,
          tallest: lead(998, 999),
        ),
        card,
      ],
    );
  }

  Widget _noFunds(
    ExploreState state, {
    required bool filtered,
  }) => CntEmptyState(
    kind: filtered ? CntEmptyKind.filtered : CntEmptyKind.unavailable,
    title: filtered
        ? 'Nenhum fundo atende a esses critérios'
        : 'Nenhum fundo disponível',
    message: switch (state.fiiStatus) {
      'partial' =>
        'A consulta veio incompleta. Refine a busca para ver outros fundos.',
      'continue' => 'Há mais fundos para carregar.',
      _ => null,
    },
    actionLabel: filtered ? null : 'Atualizar lista',
    onAction: filtered
        ? _clearFunds
        : () => context.read<ExploreCatalogBloc>().add(const FundsRequested()),
  );
}

/// Volume médio por dia, na forma curta.
class _FundLiquidity extends StatelessWidget {
  const _FundLiquidity(this.fund, {required this.mobile});
  final Security fund;
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final millions = fund.dailyLiquidityM;
    if (millions == null) {
      return ExploreValue(
        label: 'Liquidez',
        value: null,
        unit: CntMarketUnit.brl,
        showLabel: mobile,
      );
    }
    final t = context.cntText;
    return Column(
      crossAxisAlignment: mobile
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      spacing: CntSpace.x0_5,
      children: [
        if (mobile) Text('Liquidez', style: t.caption),
        Text(CntFormat.brlCompact(millions * 1e6), style: t.bodyStrong),
      ],
    );
  }
}

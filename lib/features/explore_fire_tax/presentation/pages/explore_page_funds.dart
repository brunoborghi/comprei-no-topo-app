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

  Widget _buildFiisTab(
    BuildContext context,
    ExploreState state,
    List<String> tickers,
    bool isDesktopTable,
  ) {
    final c = context.cnt;
    final t = context.cntText;
    final catalog = context.read<ExploreCatalogBloc>();
    final allFiis = state.fiiItems;
    final hasVacancy = allFiis.any((s) => s.vacancyPct != null);
    final hasCapRate = allFiis.any((s) => s.capRatePct != null);
    final segments =
        allFiis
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
    final fiis = _sorted(
      allFiis
          .where(
            (s) =>
                (selected == 'Todos' || s.fiiSegment == selected) &&
                [
                  s.ticker,
                  s.name,
                  s.sector,
                ].any((v) => v.toLowerCase().contains(q)),
          )
          .toList(),
    );
    return CntSectionCard(
      embedded: true,
      title: 'Fundos imobiliários (FIIs)',
      subtitle: state.loadingFiis && allFiis.isEmpty
          ? 'Buscando fundos…'
          : state.failedFiis && allFiis.isEmpty
          ? 'Consulta indisponível'
          : '${fiis.length == allFiis.length ? "FIIs carregados: ${allFiis.length}" : "${fiis.length} resultados entre ${allFiis.length} FIIs carregados"}${state.fiiStatus == "end" ? " · classificação desconhecida: ${state.fiiUnknown}" : " · consulta parcial"} · N/D indica dado indisponível.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _fundSearch,
            onChanged: (value) {
              _updateView(() => _fundQuery = value);
              debounceFilter(const Duration(milliseconds: 350), () {
                if (mounted) catalog.add(FundsRequested(search: value));
              });
            },
            decoration: cntSearchDecoration(
              context,
              hintText: 'Ticker ou nome do fundo',
              suffixIcon: q.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpar busca',
                      onPressed: () {
                        cancelFilter();
                        _fundSearch.clear();
                        catalog.add(FundsRequested(search: ''));
                        _updateView(() => _fundQuery = '');
                      },
                      icon: const Icon(LucideIcons.x, size: 18),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (segments.isNotEmpty)
                CntFilterMenu<String>(
                  tooltip: 'Filtrar por setor',
                  icon: LucideIcons.layers,
                  active: selected != 'Todos',
                  selected: selected,
                  options: {
                    'Todos': 'Todos os setores',
                    for (final seg in segments) seg: seg,
                  },
                  onSelected: (value) =>
                      _updateView(() => _fiiSegmentFilter = value),
                ),
              if (!isDesktopTable) ...[
                CntFilterMenu<_SortColumn>(
                  tooltip: 'Ordenar fundos',
                  selected: _sortColumn,
                  options: {
                    for (final col in _SortColumn.values)
                      col: ['Ativo', 'Preço', 'P/VP', 'Rend. 12m'][col.index],
                  },
                  onSelected: (col) {
                    if (col != _sortColumn) _toggleSort(col);
                  },
                ),
                IconButton(
                  tooltip: _sortAsc ? 'Ordem crescente' : 'Ordem decrescente',
                  onPressed: () => _toggleSort(_sortColumn),
                  icon: Icon(
                    _sortAsc ? LucideIcons.arrowUp : LucideIcons.arrowDown,
                    size: 18,
                  ),
                ),
                IconButton(
                  tooltip: 'Entenda os indicadores',
                  onPressed: () => showCntTermsHelp(context, 'Indicadores', [
                    CntTerm.precoPatrimonio,
                    CntTerm.rendimento12m,
                    if (hasVacancy) CntTerm.vacancia,
                    if (hasCapRate) CntTerm.rendaImoveis,
                  ]),
                  icon: const Icon(LucideIcons.circleQuestionMark, size: 18),
                ),
              ],
              IconButton(
                tooltip: 'Atualizar fundos',
                onPressed: state.loadingFiis
                    ? null
                    : () => catalog.add(const FundsRequested()),
                icon: const Icon(LucideIcons.refreshCw, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (state.fiiStatus == "expired")
            const Text("A revisão expirou. Atualize os fundos."),
          if (state.failedFiis)
            CntLoadFailure(
              subject: 'os fundos',
              stale: allFiis.isNotEmpty,
              onRetry: () => catalog.add(const FundsRequested()),
            ),
          if (state.loadingFiis && allFiis.isNotEmpty) const CntRefreshMark(),
          if (state.loadingFiis && allFiis.isEmpty && !isDesktopTable)
            const CntAreaSkeleton(
              rows: 3,
              area: SkeletonArea.explore,
              label: 'Carregando FIIs',
            )
          else if (allFiis.isEmpty && state.failedFiis)
            const SizedBox.shrink()
          else if (fiis.isEmpty && state.fiiStatus == "partial")
            const Text(
              "Consulta parcial. Refine a busca para verificar outros fundos.",
            )
          else if (fiis.isEmpty && state.fiiStatus == "continue")
            const Text(
              "Sem correspondência no recorte carregado. Há mais páginas.",
            )
          else if (fiis.isEmpty && !state.loadingFiis)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Text(
                    allFiis.isEmpty
                        ? 'Nenhum fundo disponível.'
                        : 'Nenhum fundo corresponde à pesquisa.',
                    style: t.bodySemiBold,
                  ),
                  if (allFiis.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        cancelFilter();
                        _fundSearch.clear();
                        catalog.add(FundsRequested(search: ''));
                        _updateView(() {
                          _fiiSegmentFilter = 'Todos';
                          _fundQuery = '';
                        });
                      },
                      child: const Text('Mostrar todos'),
                    ),
                ],
              ),
            )
          else if (isDesktopTable) ...[
            _buildTableHeader(
              context,
              columns: [
                (
                  flex: 4,
                  label: 'Fundo / segmento',
                  alignRight: false,
                  sort: _SortColumn.ticker,
                  term: null,
                ),
                (
                  flex: 3,
                  label: 'Cotação',
                  alignRight: true,
                  sort: _SortColumn.price,
                  term: null,
                ),
                (
                  flex: 2,
                  label: 'P/VP',
                  alignRight: true,
                  sort: _SortColumn.pvp,
                  term: CntTerm.precoPatrimonio,
                ),
                (
                  flex: 2,
                  label: 'Rend. 12m',
                  alignRight: true,
                  sort: _SortColumn.dy,
                  term: CntTerm.rendimento12m,
                ),
                if (hasVacancy)
                  (
                    flex: 2,
                    label: 'Vacância',
                    alignRight: true,
                    sort: null,
                    term: CntTerm.vacancia,
                  ),
                if (hasCapRate)
                  (
                    flex: 2,
                    label: 'Cap rate',
                    alignRight: true,
                    sort: null,
                    term: CntTerm.rendaImoveis,
                  ),
                (
                  flex: 3,
                  label: 'Último rendimento',
                  alignRight: true,
                  sort: null,
                  term: null,
                ),
                (
                  flex: 3,
                  label: 'Liquidez',
                  alignRight: true,
                  sort: null,
                  term: null,
                ),
              ],
              trailingWidth: 188,
            ),
            if (state.loadingFiis && allFiis.isEmpty)
              CntAreaSkeleton.custom(
                label: 'Carregando FIIs',
                area: SkeletonArea.explore,
                child: Column(
                  children: [
                    for (var i = 0; i < 6; i++)
                      Container(
                        height: 72,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: c.borderSubtle),
                          ),
                        ),
                        child: Row(
                          children: [
                            for (final flex in [
                              4,
                              3,
                              2,
                              2,
                              if (hasVacancy) 2,
                              if (hasCapRate) 2,
                              3,
                              3,
                            ])
                              Expanded(
                                flex: flex,
                                child: const CntBone(.75, 14),
                              ),
                            const SizedBox(width: 188, child: CntBone(.85, 36)),
                          ],
                        ),
                      ),
                  ],
                ),
              )
            else
              CntPagedList<ScreenerSecurityEntity>(
                items: fiis,
                filterKey: (selected, q, _sortColumn, _sortAsc).toString(),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                onVisibleItems: (visible) =>
                    catalog.add(VisibleProfilesRequested(visible, funds: true)),
                itemBuilder: (_, fii, i) {
                  final compared = tickers.contains(fii.ticker);
                  Widget number(String value, {int flex = 2}) => Expanded(
                    flex: flex,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: t.tableValue,
                      ),
                    ),
                  );
                  return CntDataRow(
                    index: i,
                    selected: compared,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: CntPressable(
                            onTap: () => _detail(fii),
                            borderRadius: CntRadius.controls,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Row(
                                children: [
                                  CntAssetMonogram(
                                    ticker: fii.ticker,
                                    accentColor: c.info,
                                    size: 32,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          fii.ticker,
                                          style: t.bodySemiBold.copyWith(
                                            color: c.primary,
                                          ),
                                        ),
                                        Tooltip(
                                          message: fii.name,
                                          child: Text(
                                            fii.fiiSegment ?? fii.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: t.micro,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        number(
                          fii.metric(ScreenerMetric.price) == null
                              ? 'N/D'
                              : AppFormatters.brl(fii.price),
                          flex: 3,
                        ),
                        number(
                          fii.metric(ScreenerMetric.pvp) == null
                              ? 'N/D'
                              : CntFormat.multiple(fii.pvp),
                        ),
                        number(
                          fii.metric(ScreenerMetric.dy) == null
                              ? 'N/D'
                              : CntFormat.percent(
                                  fii.dyPct,
                                  decimals: 1,
                                  showPlusSign: false,
                                ),
                        ),
                        if (hasVacancy)
                          number(
                            fii.vacancyPct == null
                                ? 'N/D'
                                : CntFormat.percent(
                                    fii.vacancyPct!,
                                    decimals: 1,
                                    showPlusSign: false,
                                  ),
                          ),
                        if (hasCapRate)
                          number(
                            fii.capRatePct == null
                                ? 'N/D'
                                : CntFormat.percent(
                                    fii.capRatePct!,
                                    decimals: 1,
                                    showPlusSign: false,
                                  ),
                          ),
                        number(
                          fii.lastDividendBrl == null
                              ? 'N/D'
                              : AppFormatters.brl(fii.lastDividendBrl!),
                          flex: 3,
                        ),
                        number(
                          fii.dailyLiquidityM == null
                              ? 'N/D'
                              : CntFormat.brlCompact(
                                  fii.dailyLiquidityM! * 1e6,
                                ),
                          flex: 3,
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 188,
                          child: ExploreAssetActions(
                            ticker: fii.ticker,
                            compared: compared,
                            alignment: WrapAlignment.center,
                            onCompare: !compared && tickers.length >= 4
                                ? null
                                : () => _toggle(fii.ticker),
                            others: _otherActions(fii),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ] else
            CntPagedList<ScreenerSecurityEntity>(
              items: fiis,
              filterKey: (selected, q, _sortColumn, _sortAsc).toString(),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onVisibleItems: (visible) =>
                  catalog.add(VisibleProfilesRequested(visible, funds: true)),
              itemBuilder: (_, fii, i) => _ScreenerMobileCard(
                sec: fii,
                isCompared: tickers.contains(fii.ticker),
                onOpen: () => _detail(fii),
                others: _otherActions(fii),
                onToggleCompare:
                    tickers.length >= 4 && !tickers.contains(fii.ticker)
                    ? null
                    : () => _toggle(fii.ticker),
              ),
            ),
          if (state.fiiStatus == "continue")
            TextButton(
              onPressed: state.loadingFiis
                  ? null
                  : () => catalog.add(FundsRequested(append: true)),
              child: const Text("Carregar mais fundos"),
            ),
        ],
      ),
    );
  }
}

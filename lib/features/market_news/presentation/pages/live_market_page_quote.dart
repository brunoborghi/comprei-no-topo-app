part of 'live_market_page.dart';

extension _Quote on _LiveMarketViewState {
  Widget _buildSearch(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _searchCtrl,
          builder: (context, value, _) => TextField(
            controller: _searchCtrl,
            textInputAction: TextInputAction.search,
            textCapitalization: TextCapitalization.characters,
            decoration: cntSearchDecoration(
              context,
              hintText: 'Buscar ativo na B3 ou global',
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpar busca',
                      icon: Icon(
                        LucideIcons.x,
                        size: 15,
                        color: c.textSecondary,
                      ),
                      onPressed: () {
                        _searchCtrl.clear();
                        context.read<MarketSearchBloc>().add(
                          const MarketSearchCleared(),
                        );
                      },
                    ),
            ),
            onChanged: (query) => context.read<MarketSearchBloc>().add(
              MarketSearchQueryChanged(query),
            ),
            onSubmitted: (query) => _selectSymbol(context, query),
          ),
        ),
        BlocBuilder<MarketSearchBloc, MarketSearchState>(
          builder: (context, searchState) {
            if (searchState.query != _searchCtrl.text.trim() ||
                searchState.query.length < 2) {
              return const SizedBox.shrink();
            }
            if (searchState.status == MarketSearchStatus.searching) {
              return const CntRefreshMark(label: 'Buscando ativos');
            }
            if (searchState.results.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  searchState.status == MarketSearchStatus.failure
                      ? 'Busca indisponível. Tente novamente ou confirme o ticker.'
                      : 'Nenhum ativo encontrado para esta busca.',
                  style: t.label,
                ),
              );
            }
            return Container(
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.borderSubtle),
              ),
              child: Column(
                children: [
                  for (final item in searchState.results.take(6))
                    ListTile(
                      dense: true,
                      leading: CntAssetMonogram(
                        ticker: item.displayTicker,
                        size: 28,
                      ),
                      title: Text(
                        item.displayTicker,
                        style: t.tableValue.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        '${item.name} • ${item.exchange}',
                        style: t.micro,
                      ),
                      trailing: Icon(
                        LucideIcons.arrowUpRight,
                        size: 14,
                        color: c.textSecondary,
                      ),
                      onTap: () => _selectSymbol(context, item.symbol),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildChartHeaderRow(
    BuildContext context,
    LiveMarketState state,
    bool isMobile,
  ) => Builder(builder: (context) => _quoteHeader(context, state, isMobile));

  Widget _quoteHeader(
    BuildContext context,
    LiveMarketState state,
    bool isMobile,
  ) {
    final t = context.cntText;
    final series = _visibleSeries(state);
    final liveQuote = context.select<PortfolioFeed, LiveQuoteEntity?>((feed) {
      final quotes = feed.state.liveQuotes;
      final quote =
          quotes[state.symbol] ??
          quotes[state.displayTicker] ??
          quotes['${state.displayTicker}.SA'];
      if (quote == null ||
          quote.ticker.toUpperCase().replaceFirst(RegExp(r'\.SA$'), '') !=
              state.displayTicker.toUpperCase()) {
        return null;
      }
      return quote;
    });
    final livePrice = liveQuote?.price;
    final seriesPrice = series?.regularMarketPrice;
    final liveTime = QuoteValidity.fromClock(
      liveQuote?.clock,
      received: liveQuote?.updatedAt,
    );
    final seriesTime = QuoteValidity.fromClock(
      series?.clock,
      received: series?.fetchedAt,
    );
    final now = time_source.clock.now();
    final hasSeries =
        seriesPrice != null &&
        seriesPrice.isFinite &&
        CntFormat.isPlausibleMarketPrice(state.symbol, seriesPrice);
    final useLive =
        livePrice != null &&
        livePrice.isFinite &&
        CntFormat.isPlausibleMarketPrice(state.symbol, livePrice) &&
        !(hasSeries &&
            seriesTime.at(now) == QuoteCondition.current &&
            liveTime.at(now) != QuoteCondition.current);
    final price = useLive ? livePrice : (hasSeries ? seriesPrice : null);
    final validity = useLive ? liveTime : seriesTime;
    void openDetails() {
      final ticker = state.displayTicker;
      final position = context
          .read<PortfolioFeed>()
          .state
          .snapshot
          .assets
          .where((a) => a.ticker.toUpperCase() == ticker.toUpperCase())
          .firstOrNull;
      MarketActions.of(context).openDetails(
        context,
        ticker: ticker,
        position: position,
        price: validity.at(time_source.clock.now()) == QuoteCondition.expired
            ? null
            : price,
      );
    }

    final clock = useLive ? liveQuote?.clock : series?.clock;
    final traded = clock?['tradedAt']?.toString();
    final source =
        clock?['source']?.toString().trim() ??
        (useLive ? liveQuote?.source : null);
    final stamp = [
      if (source != null && source.isNotEmpty && source != 'undefined') source,
      if (traded != null && DateTime.tryParse(traded) != null)
        'Negócio em ${CntFormat.dateTimeBr(traded)}',
    ].map((part) => ' · $part').join();
    final change = useLive ? liveQuote?.changePct : series?.changePct;
    final isLoading = state.status == LiveMarketStatus.loading;

    return Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CntAssetMonogram(ticker: state.displayTicker, size: 34),
                Text(
                  BrazilReference.bySymbol[state.symbol]?.name ??
                      state.displayTicker,
                  style: t.kpiValueSm.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${[if (series != null && series.exchange.trim().isNotEmpty) series.exchange, state.timeframe.label].join(' · ')}$stamp',
                  style: t.label,
                ),
              ],
            ),
            if (isLoading && series != null && series.bars.isNotEmpty)
              const CntRefreshMark(label: 'Atualizando gráfico'),
            if (state.status == LiveMarketStatus.failure &&
                series != null &&
                series.bars.isNotEmpty)
              Text(
                'Falha ao atualizar o gráfico · exibindo a série anterior',
                style: t.label.copyWith(color: context.cnt.warning),
              ),
            if (state.isSymbolSwitching ||
                (price == null &&
                    (isLoading ||
                        state.status == LiveMarketStatus.initial))) ...[
              const SizedBox(height: 4),
              const SizedBox(
                width: 212,
                child: Row(
                  children: [
                    Expanded(flex: 2, child: CntBone(.9, 26)),
                    Expanded(child: CntBone(1, 18)),
                  ],
                ),
              ),
            ] else if (price != null) ...[
              const SizedBox(height: 4),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    BrazilReference.bySymbol[state.symbol]?.format(price) ??
                        ((useLive ? liveQuote?.currency : series?.currency) ==
                                'USD'
                            ? AppFormatters.usd(price)
                            : CntLiveMarketHelpers.formatBenchmarkPrice(
                                state.symbol,
                                price,
                              )),
                    style: t.kpiValue.copyWith(
                      fontSize: isMobile ? 24 : 28,
                      letterSpacing: -.6,
                    ),
                  ),
                  if (change != null) ...[
                    CntMetricChange(
                      change: change,
                      child: Text(AppFormatters.percent(change)),
                    ),
                  ],
                  QuoteStatusText(
                    validity,
                    key: const Key('live-quote-validity'),
                  ),
                  Text(
                    useLive
                        ? "Cotação consultada em ${DateFormat('dd/MM HH:mm', 'pt_BR').format(liveQuote!.updatedAt.toLocal())} local"
                        : "Série consultada em ${DateFormat('dd/MM HH:mm', 'pt_BR').format(series!.fetchedAt.toLocal())} local",
                    style: t.label,
                  ),
                ],
              ),
              if (series != null && series.bars.isNotEmpty)
                Text(
                  'Último fechamento do gráfico · ${BrazilReference.bySymbol[state.symbol]?.format(series.bars.last.close) ?? (series.currency == 'USD' ? AppFormatters.usd(series.bars.last.close) : CntLiveMarketHelpers.formatBenchmarkPrice(state.symbol, series.bars.last.close))}'
                  ' · ${_barTimeLabel(series)}',
                  style: t.micro,
                ),
            ],
          ],
        ),
        if (isMobile)
          LayoutBuilder(
            builder: (context, box) {
              final details = OutlinedButton.icon(
                onPressed: () {
                  CntHaptics.light();
                  openDetails();
                },
                icon: const Icon(LucideIcons.scanSearch),
                label: const Text('Raio-X'),
              );
              final launch = FilledButton.icon(
                onPressed: () =>
                    _openComposerGuarded(context, state.displayTicker),
                icon: const Icon(LucideIcons.plus),
                label: const Text('Registrar'),
              );
              final more = IconButton(
                tooltip: 'Mais opções do gráfico',
                style: CntActionStyles.of(context, CntActionKind.secondary)
                    .copyWith(
                      padding: const WidgetStatePropertyAll(EdgeInsets.all(10)),
                    ),
                onPressed: () => _openMobileChartOptionsSheet(
                  context,
                  context.read<LiveMarketBloc>(),
                  state,
                ),
                icon: const Icon(LucideIcons.ellipsis),
              );
              if (box.maxWidth < MediaQuery.textScalerOf(context).scale(310)) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Row(
                      spacing: 8,
                      children: [
                        Expanded(child: details),
                        more,
                      ],
                    ),
                    launch,
                  ],
                );
              }
              return Row(
                spacing: 8,
                children: [
                  Expanded(child: details),
                  Expanded(child: launch),
                  more,
                ],
              );
            },
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (_isFullscreen) ...[_cadenceSelector(), _countdown(context)],
              TextButton.icon(
                onPressed: isLoading
                    ? null
                    : () => context.read<LiveMarketBloc>().add(
                        LiveMarketSymbolRequested(
                          symbol: state.symbol,
                          timeframe: state.timeframe,
                        ),
                      ),
                icon: const Icon(LucideIcons.refreshCw, size: 14),
                label: Text(isLoading ? 'Atualizando...' : 'Atualizar'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  CntHaptics.light();
                  openDetails();
                },
                icon: const Icon(LucideIcons.scanSearch, size: 14),
                label: const Text('Raio-X'),
              ),
              FilledButton.icon(
                onPressed: () =>
                    _openComposerGuarded(context, state.displayTicker),
                icon: const Icon(LucideIcons.plus, size: 15),
                label: const Text('Registrar'),
              ),
              TextButton.icon(
                onPressed: () =>
                    _updateView(() => _isFullscreen = !_isFullscreen),
                icon: Icon(
                  _isFullscreen ? LucideIcons.minimize2 : LucideIcons.maximize2,
                  size: 14,
                ),
                label: Text(_isFullscreen ? 'Sair' : 'Tela cheia'),
              ),
            ],
          ),
      ],
    );
  }
}

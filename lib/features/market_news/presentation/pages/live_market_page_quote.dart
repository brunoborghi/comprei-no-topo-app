part of 'live_market_page.dart';

/// Lugar da cotação enquanto carrega.
const _quoteBone = 212.0;

/// Preço na unidade do ativo: pontos, dólares ou reais.
String _amount(String symbol, double value, {required bool usd}) =>
    BrazilReference.bySymbol[symbol]?.format(value) ??
    (usd
        ? CntFormat.usd(value)
        : CntLiveMarketHelpers.formatBenchmarkPrice(symbol, value));

extension _Quote on _LiveMarketViewState {
  Widget _buildSearch(BuildContext context) =>
      BlocBuilder<MarketSearchBloc, MarketSearchState>(
        builder: (context, search) => ValueListenableBuilder(
          valueListenable: _searchCtrl,
          builder: (context, value, _) {
            if (!identical(search.results, _suggestedFrom)) {
              _suggestedFrom = search.results;
              _suggestions = [
                for (final item in search.results.take(6))
                  CntSuggestion(
                    value: item.symbol,
                    title: item.displayTicker,
                    subtitle: '${item.name} · ${item.exchange}',
                  ),
              ];
            }
            final text = value.text.trim();
            return CntCombobox<String>(
              label: 'Buscar ativo',
              labelVisible: false,
              hint: 'Buscar ativo na B3 ou global',
              controller: _searchCtrl,
              suggestions: _suggestions,
              status: text.length < 2
                  ? CntSuggestionStatus.ready
                  : search.query != text ||
                        search.status == MarketSearchStatus.idle ||
                        (search.status == MarketSearchStatus.searching &&
                            search.results.isEmpty)
                  ? CntSuggestionStatus.loading
                  : search.status == MarketSearchStatus.failure
                  ? CntSuggestionStatus.failed
                  : CntSuggestionStatus.ready,
              // O bloco já espera a digitação parar: ver [_onSearchText].
              onSearch: (_) {},
              onRetry: () => context.read<MarketSearchBloc>().add(
                MarketSearchQueryChanged(text),
              ),
              emptyAction: 'Abrir o código digitado',
              onEmptyAction: (code) => _selectSymbol(context, code),
              onSubmitted: (code) => _selectSymbol(context, code),
              onSelected: (symbol) => _selectSymbol(context, symbol),
              onOpenChanged: (open) => _updateView(() => _searchOpen = open),
            );
          },
        ),
      );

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
    final c = context.cnt, t = context.cntText;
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
    final tradedAt = DateTime.tryParse(traded ?? '');
    final fetchedAt = useLive ? liveQuote?.updatedAt : series?.fetchedAt;
    final exchange = series?.exchange.trim() ?? '';
    String amount(double value, {required bool usd}) =>
        _amount(state.symbol, value, usd: usd);
    // The header keeps one time. Everything else about the origin is here.
    void openOptions() => _openChartOptions(context, state, [
      if (source != null && source.isNotEmpty && source != 'undefined')
        ('Fonte', source),
      if (tradedAt != null) ('Último negócio', CntFormat.dateTimeBr(traded)),
      if (fetchedAt != null)
        ('Consulta', CntFormat.dateTimeBr(fetchedAt.toIso8601String())),
      if (series != null && series.bars.isNotEmpty)
        (
          'Última vela',
          '${amount(series.bars.last.close, usd: series.currency == 'USD')} · ${_barTimeLabel(series)}',
        ),
      ('Intervalo das velas', state.timeframe.detail),
    ]);
    final change = useLive ? liveQuote?.changePct : series?.changePct;
    final isLoading = state.status == LiveMarketStatus.loading;

    final hasBars = series != null && series.bars.isNotEmpty;
    final reference = BrazilReference.bySymbol[state.symbol];
    final usd = (useLive ? liveQuote?.currency : series?.currency) == 'USD';
    final waiting =
        state.isSymbolSwitching ||
        (price == null &&
            (isLoading || state.status == LiveMarketStatus.initial));

    final title = liveMarketTitle(state, series: series);
    Widget identity = CntAssetCell(
      ticker: reference == null || title.contains(' ')
          ? title
          : '$title · Brasil',
      name: exchange,
      size: CntAssetCellSize.lg,
    );
    // O nome de um índice não é código, e procurar o logotipo dele traria o de
    // outro ativo. Sem o escopo, a marca fica com as iniciais.
    if (title != state.displayTicker) {
      identity = AssetLogoScope(logos: null, sessionKey: null, child: identity);
    }
    final quote = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CntPending(
          loading: waiting,
          label: 'Carregando cotação',
          placeholder: const SizedBox(
            width: _quoteBone,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x1_5,
              children: [CntBone(.9, CntSpace.x10), CntBone(.7, CntSpace.x4)],
            ),
          ),
          child: price == null
              ? Text(
                  'Cotação indisponível',
                  style: t.body.copyWith(color: c.textTertiary),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CntSpace.x1,
                  children: [
                    Wrap(
                      spacing: CntSpace.x3,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        MediaQuery(
                          data: MediaQuery.of(context).copyWith(
                            textScaler: CntTextStyles.displayScaler(context),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: CntRollingNumber(
                              price,
                              // Outro ativo não é uma variação deste.
                              key: ValueKey(state.symbol),
                              format: (value) => amount(value, usd: usd),
                              style: t.hero.atSize(CntSpace.x8 + CntSpace.x1),
                            ),
                          ),
                        ),
                        if (change != null) CntDelta(change),
                      ],
                    ),
                    QuoteFreshness(
                      validity,
                      key: const Key('live-quote-validity'),
                      at: tradedAt ?? fetchedAt,
                      traded: tradedAt != null,
                    ),
                  ],
                ),
        ),
        if (isLoading && hasBars)
          const CntRefreshMark(label: 'Atualizando gráfico'),
      ],
    );
    final launch = CntButton(
      label: 'Registrar',
      icon: CntIcons.register,
      expand: isMobile,
      onPressed: () => _openComposerGuarded(context, state.displayTicker),
    );
    final details = CntButton.secondary(
      label: 'Raio-X',
      icon: LucideIcons.scanSearch,
      expand: isMobile,
      onPressed: openDetails,
    );
    final more = CntIconButton(
      icon: LucideIcons.settings2,
      tooltip: 'Opções do gráfico',
      kind: CntIconButtonKind.outlined,
      onPressed: openOptions,
    );
    final stale = state.status == LiveMarketStatus.failure && hasBars
        ? CntNotice(
            type: CntNoticeType.warning,
            size: CntNoticeSize.sm,
            message: 'Falha ao atualizar o gráfico · exibindo a série anterior',
            action: CntButton.ghost(
              label: 'Tentar de novo',
              size: CntControlSize.sm,
              onPressed: () => context.read<LiveMarketBloc>().add(
                LiveMarketSymbolRequested(
                  symbol: state.symbol,
                  timeframe: state.timeframe,
                ),
              ),
            ),
          )
        : null;

    if (isMobile && _isFullscreen) {
      // Só o ativo e o preço: a altura é das velas.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [
          identity,
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: CntSpace.x2,
            runSpacing: CntSpace.x1,
            children: [quote, _countdown(context)],
          ),
          ?stale,
        ],
      );
    }
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [
          identity,
          quote,
          LayoutBuilder(
            builder: (context, box) =>
                box.maxWidth < MediaQuery.textScalerOf(context).scale(310)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: CntSpace.x2,
                    children: [
                      launch,
                      Row(
                        spacing: CntSpace.x2,
                        children: [
                          Expanded(child: details),
                          more,
                        ],
                      ),
                    ],
                  )
                : Row(
                    spacing: CntSpace.x2,
                    children: [
                      Expanded(child: launch),
                      Expanded(child: details),
                      more,
                    ],
                  ),
          ),
          ?stale,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x4,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x2,
                children: [identity, quote],
              ),
            ),
            Expanded(
              child: Wrap(
                spacing: CntSpace.x2,
                runSpacing: CntSpace.x2,
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (_isFullscreen) _countdown(context),
                  details,
                  launch,
                  more,
                ],
              ),
            ),
          ],
        ),
        ?stale,
      ],
    );
  }
}

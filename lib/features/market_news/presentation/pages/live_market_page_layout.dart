part of 'live_market_page.dart';

extension _Layout on _LiveMarketViewState {
  Widget _content(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final isDark = context.select<ThemeCubit, bool>((th) => th.isDark);
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < AppLayoutTokens.tabletMinWidth;

    final hasSearchDropdown = context.select<MarketSearchBloc, bool>(
      (b) =>
          b.state.results.isNotEmpty &&
          b.state.query == _searchCtrl.text.trim(),
    );
    final disableIframePointers =
        hasSearchDropdown ||
        _modalOverlayOpen ||
        ShellOverlayScope.coveredOf(context) ||
        ModalRoute.isCurrentOf(context) == false;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        if (_isFullscreen)
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              _updateView(() => _isFullscreen = false),
      },
      child: Focus(
        autofocus: _isFullscreen,
        child: BlocBuilder<LiveMarketBloc, LiveMarketState>(
          buildWhen: (previous, next) =>
              previous.status != next.status ||
              previous.symbol != next.symbol ||
              previous.timeframe != next.timeframe ||
              previous.chartStyle != next.chartStyle ||
              previous.indicators != next.indicators ||
              previous.series != next.series ||
              previous.drawTool != next.drawTool ||
              previous.pendingTrendStart != next.pendingTrendStart ||
              previous.drawingsBySymbol != next.drawingsBySymbol ||
              previous.errorMessage != next.errorMessage,
          builder: (context, state) {
            if (_isFullscreen) {
              return _buildFullscreenChart(
                context,
                state,
                isDark: isDark,
                isMobile: isMobile,
                disablePointerEvents: disableIframePointers,
              );
            }

            final chart = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildChartHeaderRow(context, state, isMobile),
                if (!isMobile) ...[
                  const SizedBox(height: 12),
                  _buildToolbarRow(context, state, isMobile),
                  const SizedBox(height: 10),
                  _MarketIndicators(state.indicators),
                  const SizedBox(height: 10),
                  _OhlcvStrip(
                    series: _visibleSeries(state),
                    hoveredBar: _hoveredBarNotifier,
                  ),
                ],
                if (state.drawTool != CntTvDrawTool.cursor) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: c.primarySoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      state.drawTool == CntTvDrawTool.horizontal
                          ? 'Clique no gráfico para traçar linha horizontal de Suporte/Resistência.'
                          : (state.pendingTrendStart == null
                                ? 'Clique no 1º ponto da linha de tendência.'
                                : '1º ponto marcado em ${state.pendingTrendStart!.price.toStringAsFixed(2)}. Clique no 2º ponto.'),
                      style: t.label.copyWith(color: c.textPrimary),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                KeyedSubtree(
                  key: const ValueKey<String>('live-market-candlestick'),
                  child: _buildTradingViewCanvas(
                    context,
                    state,
                    isDark: isDark,
                    isMobile: isMobile,
                    disablePointerEvents: disableIframePointers,
                  ),
                ),
                if (isMobile) ...[
                  const SizedBox(height: 10),
                  _buildToolbarRow(context, state, isMobile),
                  const SizedBox(height: 10),
                  _OhlcvStrip(
                    series: _visibleSeries(state),
                    hoveredBar: _hoveredBarNotifier,
                  ),
                ],
              ],
            );
            final search = _buildSearch(context);
            final references = LiveMarketMacroStrip(
              selectedSymbol: state.symbol,
              search: isMobile
                  ? null
                  : LayoutBuilder(
                      builder: (context, box) {
                        final refresh = Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [_cadenceSelector(), _countdown(context)],
                        );
                        if (box.maxWidth <
                            MediaQuery.textScalerOf(context).scale(560)) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 8,
                            children: [search, refresh],
                          );
                        }
                        return Row(
                          spacing: 16,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: search),
                            refresh,
                          ],
                        );
                      },
                    ),
              isMobile: isMobile,
              onSelectSymbol: (symbol) => _selectSymbol(context, symbol),
              onPickerVisibilityChanged: (open) {
                if (mounted) _updateView(() => _modalOverlayOpen = open);
              },
            );
            final abroad = BrazilMarketStrip(
              createReference: ScreenFactory.marketReferenceBloc,
              selected: state.symbol,
              onSelect: (symbol) {
                _selectSymbol(context, symbol);
                if (isMobile && _marketScroll.hasClients) {
                  if (MediaQuery.disableAnimationsOf(context)) {
                    _marketScroll.jumpTo(0);
                  } else {
                    _marketScroll.animateTo(
                      0,
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOut,
                    );
                  }
                }
              },
              paused: _isAutoRefreshPaused || _modalOverlayOpen,
              seconds: _refreshIntervalSec,
            );
            final watchlist = LiveMarketPortfolioChips(
              chart: isMobile ? null : chart,
              selectedSymbol: state.displayTicker,
              onSelectSymbol: (symbol) => _selectSymbol(context, symbol),
            );
            final pad = isMobile ? 16.0 : 24.0;
            return SingleChildScrollView(
              controller: _marketScroll,
              padding: EdgeInsets.fromLTRB(pad, 16, pad, pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isMobile) ...[
                    chart,
                    Divider(height: 36, color: c.borderSubtle),
                    search,
                    const SizedBox(height: 16),
                    watchlist,
                    const SizedBox(height: 16),
                    references,
                    const SizedBox(height: 12),
                    abroad,
                  ] else ...[
                    references,
                    const SizedBox(height: 12),
                    abroad,
                    Divider(height: 32, color: c.borderSubtle),
                    watchlist,
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

part of 'live_market_page.dart';

extension _Layout on _LiveMarketViewState {
  Widget _content(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < CntBreakpoint.tablet.min;

    final disableIframePointers =
        _searchOpen ||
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
                isMobile: isMobile,
                disablePointerEvents: disableIframePointers,
              );
            }

            final chart = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildChartHeaderRow(context, state, isMobile),
                if (!isMobile) ...[
                  const SizedBox(height: CntSpace.x4),
                  _buildToolbarRow(context, state),
                  const SizedBox(height: CntSpace.x3),
                  _ohlcv(state),
                ],
                if (state.drawTool != CntTvDrawTool.cursor) ...[
                  const SizedBox(height: CntSpace.x2),
                  CntNotice(
                    type: CntNoticeType.info,
                    size: CntNoticeSize.sm,
                    message: state.drawTool == CntTvDrawTool.horizontal
                        ? 'Clique no gráfico para traçar uma linha horizontal.'
                        : state.pendingTrendStart == null
                        ? 'Clique no 1º ponto da linha de tendência.'
                        : '1º ponto marcado em ${CntFormat.decimal(state.pendingTrendStart!.price)}. Clique no 2º ponto.',
                  ),
                ],
                const SizedBox(height: CntSpace.x3),
                KeyedSubtree(
                  key: const ValueKey<String>('live-market-candlestick'),
                  child: _buildTradingViewCanvas(
                    context,
                    state,
                    isMobile: isMobile,
                    disablePointerEvents: disableIframePointers,
                  ),
                ),
                if (isMobile) ...[
                  const SizedBox(height: CntSpace.x2),
                  _buildToolbarRow(context, state),
                  const SizedBox(height: CntSpace.x3),
                  _ohlcv(state),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _countdown(context),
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
                        final refresh = _countdown(context);
                        if (box.maxWidth <
                            MediaQuery.textScalerOf(context).scale(560)) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: CntSpace.x2,
                            children: [
                              search,
                              Align(
                                alignment: Alignment.centerLeft,
                                child: refresh,
                              ),
                            ],
                          );
                        }
                        return Row(
                          spacing: CntSpace.x4,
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
                      duration: CntMotion.of(context).deliberate,
                      curve: CntMotion.enter,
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
            final pad = isMobile ? CntSpace.x4 : CntSpace.x6;
            final gap = context.cntDensity.sectionGap;
            return SingleChildScrollView(
              controller: _marketScroll,
              padding: EdgeInsets.fromLTRB(pad, CntSpace.x4, pad, pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isMobile) ...[
                    chart,
                    const CntDivider(gap: CntSpace.x6),
                    search,
                    SizedBox(height: gap),
                    watchlist,
                    SizedBox(height: gap),
                    references,
                    SizedBox(height: gap),
                    abroad,
                  ] else ...[
                    references,
                    const SizedBox(height: CntSpace.x4),
                    abroad,
                    const CntDivider(gap: CntSpace.x6),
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

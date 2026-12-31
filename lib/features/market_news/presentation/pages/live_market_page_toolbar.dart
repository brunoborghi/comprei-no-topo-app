part of 'live_market_page.dart';

extension _Toolbar on _LiveMarketViewState {
  Widget _countdown(BuildContext context) {
    final live = context.read<LiveMarketBloc>().state;
    final series = _visibleSeries(live);
    final market = _marketOf(live);
    final traded = DateTime.tryParse('${series?.clock['tradedAt']}');
    final condition = liveRefreshCondition(
      paused: _isAutoRefreshPaused || _modalOverlayOpen,
      failed: live.refreshFailed,
      hasSeries: series != null && series.bars.isNotEmpty,
      quote: QuoteValidity.fromClock(
        series?.clock,
        received: series?.fetchedAt,
      ).at(time_source.clock.now()),
    );
    return CntIsolatedLiveCountdown(
      condition: condition,
      reference: condition == LiveRefreshCondition.stale
          ? series?.fetchedAt
          : traded,
      onRetry: () => context.read<LiveMarketBloc>().add(
        LiveMarketSymbolRequested(
          symbol: live.symbol,
          timeframe: live.timeframe,
        ),
      ),
      market: market,
      intervalSeconds: _refreshSeconds(market),
      isPaused: _isAutoRefreshPaused || _modalOverlayOpen,
      onTogglePause: () =>
          _updateView(() => _isAutoRefreshPaused = !_isAutoRefreshPaused),
      onRefreshTick: () {
        if (!mounted) return;
        final bloc = context.read<LiveMarketBloc>();
        final state = bloc.state;
        if (bloc.isClosed || state.status == LiveMarketStatus.loading) return;
        bloc.add(
          LiveMarketSymbolRequested(
            symbol: state.symbol,
            timeframe: state.timeframe,
          ),
        );
      },
    );
  }

  /// Uma linha só. Sem largura, ela rola para o lado.
  Widget _buildToolbarRow(BuildContext context, LiveMarketState state) {
    final bloc = context.read<LiveMarketBloc>();
    Widget draw(CntTvDrawTool tool, String label, IconData icon) =>
        CntIconButton(
          icon: icon,
          tooltip: label,
          size: CntControlSize.sm,
          selected: state.drawTool == tool,
          onPressed: () => bloc.add(
            LiveMarketDrawToolChanged(
              state.drawTool == tool ? CntTvDrawTool.cursor : tool,
            ),
          ),
        );
    final controls = ScrollConfiguration(
      // O mouse não tem roda lateral: arrastar vale para ele também.
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
        scrollbars: false,
      ),
      child: SingleChildScrollView(
        key: const Key('live-market-controls'),
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            CntSegmentedTabs<CntTvTimeframe>(
              items: [
                for (final tf in CntTvTimeframe.values)
                  (id: tf, label: tf.label),
              ],
              selected: state.timeframe,
              onChanged: (tf) => bloc.add(
                LiveMarketSymbolRequested(symbol: state.symbol, timeframe: tf),
              ),
            ),
            const SizedBox(width: CntSpace.x2),
            CntSegmentedTabs<CntTvChartStyle>(
              items: [
                for (final s in CntTvChartStyle.values) (id: s, label: s.label),
              ],
              selected: state.chartStyle,
              onChanged: (style) => bloc.add(LiveMarketStyleChanged(style)),
            ),
            const SizedBox(width: CntSpace.x2),
            CntButton.secondary(
              label: 'Indicadores',
              icon: LucideIcons.activity,
              size: CntControlSize.sm,
              trailing: CntCount(state.indicators.activeCount),
              onPressed: () => _openIndicators(context, bloc),
            ),
            draw(
              CntTvDrawTool.horizontal,
              'Linha horizontal',
              LucideIcons.minus,
            ),
            draw(
              CntTvDrawTool.trendline,
              'Linha de tendência',
              LucideIcons.trendingUp,
            ),
            if (state.activeDrawings.isNotEmpty)
              CntIconButton(
                icon: CntIcons.delete,
                tooltip: 'Limpar desenhos (${state.activeDrawings.length})',
                size: CntControlSize.sm,
                badge: CntCount(state.activeDrawings.length),
                onPressed: () => bloc.add(const LiveMarketDrawingsCleared()),
              ),
            CntIconButton(
              icon: LucideIcons.rotateCcw,
              tooltip: 'Restaurar escala',
              size: CntControlSize.sm,
              onPressed: _visibleSeries(state)?.bars.isNotEmpty == true
                  ? _chartController.resetScale
                  : null,
            ),
          ],
        ),
      ),
    );
    return Row(
      children: [
        Flexible(child: controls),
        // Fora da rolagem: na tela cheia, é a saída.
        CntIconButton(
          icon: _isFullscreen ? LucideIcons.minimize2 : LucideIcons.maximize2,
          tooltip: _isFullscreen ? 'Sair da tela cheia' : 'Tela cheia',
          size: CntControlSize.sm,
          onPressed: () => _setFullscreen(!_isFullscreen),
        ),
      ],
    );
  }
}

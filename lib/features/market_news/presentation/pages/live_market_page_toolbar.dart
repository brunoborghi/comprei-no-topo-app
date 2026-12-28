part of 'live_market_page.dart';

extension _Toolbar on _LiveMarketViewState {
  Widget _countdown(BuildContext context) {
    final live = context.read<LiveMarketBloc>().state;
    final series = _visibleSeries(live);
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
      intervalSeconds: _refreshIntervalSec,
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

  Widget _resetScaleButton(LiveMarketState state) => CntIconButton(
    icon: LucideIcons.rotateCcw,
    tooltip: 'Restaurar escala',
    onPressed: _visibleSeries(state)?.bars.isNotEmpty == true
        ? _chartController.resetScale
        : null,
  );

  Widget _buildToolbarRow(
    BuildContext context,
    LiveMarketState state,
    bool isMobile,
  ) {
    final bloc = context.read<LiveMarketBloc>();

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntSegmentedTabs<CntTvTimeframe>(
            expand: true,
            items: [
              for (final tf in CntTvTimeframe.values) (id: tf, label: tf.label),
            ],
            selected: state.timeframe,
            onChanged: (tf) => bloc.add(
              LiveMarketSymbolRequested(symbol: state.symbol, timeframe: tf),
            ),
          ),
          const SizedBox(height: 8),
          CntUnderlineTabs<CntTvChartStyle>.labels(
            expand: true,
            items: [
              for (final s in CntTvChartStyle.values) (id: s, label: s.label),
            ],
            selected: state.chartStyle,
            onChanged: (style) => bloc.add(LiveMarketStyleChanged(style)),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              CntFilterChip(
                label: 'Indicadores (${state.indicators.activeCount})',
                icon: LucideIcons.activity,
                selected: state.indicators.activeCount > 0,
                onTap: () => _openIndicators(context, bloc),
              ),
              _resetScaleButton(state),
              _countdown(context),
            ],
          ),
        ],
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        CntSegmentedTabs<CntTvTimeframe>(
          items: [
            for (final tf in CntTvTimeframe.values) (id: tf, label: tf.label),
          ],
          selected: state.timeframe,
          onChanged: (tf) => bloc.add(
            LiveMarketSymbolRequested(symbol: state.symbol, timeframe: tf),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CntUnderlineTabs<CntTvChartStyle>.labels(
              items: [
                for (final s in CntTvChartStyle.values) (id: s, label: s.label),
              ],
              selected: state.chartStyle,
              onChanged: (style) => bloc.add(LiveMarketStyleChanged(style)),
            ),
            CntFilterChip(
              label: 'Indicadores (${state.indicators.activeCount})',
              icon: LucideIcons.activity,
              selected: state.indicators.activeCount > 0,
              onTap: () => _openIndicators(context, bloc),
            ),
            CntFilterChip(
              label: 'Linha horizontal',
              icon: LucideIcons.minus,
              selected: state.drawTool == CntTvDrawTool.horizontal,
              onTap: () => bloc.add(
                LiveMarketDrawToolChanged(
                  state.drawTool == CntTvDrawTool.horizontal
                      ? CntTvDrawTool.cursor
                      : CntTvDrawTool.horizontal,
                ),
              ),
            ),
            CntFilterChip(
              label: 'Linha de tendência',
              icon: LucideIcons.trendingUp,
              selected: state.drawTool == CntTvDrawTool.trendline,
              onTap: () => bloc.add(
                LiveMarketDrawToolChanged(
                  state.drawTool == CntTvDrawTool.trendline
                      ? CntTvDrawTool.cursor
                      : CntTvDrawTool.trendline,
                ),
              ),
            ),
            if (state.activeDrawings.isNotEmpty)
              CntFilterChip(
                label: 'Limpar (${state.activeDrawings.length})',
                icon: LucideIcons.trash2,
                selected: false,
                onTap: () => bloc.add(const LiveMarketDrawingsCleared()),
              ),
            _resetScaleButton(state),
          ],
        ),
      ],
    );
  }
}

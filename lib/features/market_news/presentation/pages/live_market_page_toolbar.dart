part of 'live_market_page.dart';

extension _Toolbar on _LiveMarketViewState {
  Widget _cadenceSelector() => CntSegmentedTabs<int>(
    selected: _refreshIntervalSec,
    items: const [(id: 15, label: '15s'), (id: 30, label: '30s')],
    onChanged: (sec) => _updateView(() => _refreshIntervalSec = sec),
  );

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

  Future<void> _openMobileChartOptionsSheet(
    BuildContext context,
    LiveMarketBloc bloc,
    LiveMarketState state,
  ) async {
    _updateView(() => _modalOverlayOpen = true);
    try {
      await showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        useSafeArea: true,
        backgroundColor: context.cnt.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetCtx) => CntBottomSheetContainer(
          minBottomPadding: 12,
          child: StatefulBuilder(
            builder: (ctx, setSheetState) {
              final c = ctx.cnt;
              final t = ctx.cntText;
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Opções do Gráfico', style: t.sectionTitle),
                        IconButton(
                          onPressed: () => Navigator.of(sheetCtx).pop(),
                          icon: Icon(
                            LucideIcons.x,
                            size: 18,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Atualização automática', style: t.label),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        CntSegmentedTabs<int>(
                          selected: _refreshIntervalSec,
                          items: const [
                            (id: 15, label: '15s'),
                            (id: 30, label: '30s'),
                          ],
                          onChanged: (sec) {
                            _updateView(() => _refreshIntervalSec = sec);
                            setSheetState(() {});
                          },
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              _updateView(
                                () => _isAutoRefreshPaused =
                                    !_isAutoRefreshPaused,
                              );
                              setSheetState(() {});
                            },
                            icon: Icon(
                              _isAutoRefreshPaused
                                  ? LucideIcons.play
                                  : LucideIcons.pause,
                              size: 14,
                            ),
                            label: Text(
                              _isAutoRefreshPaused ? 'Retomar' : 'Pausar',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            bloc.add(
                              LiveMarketSymbolRequested(
                                symbol: state.symbol,
                                timeframe: state.timeframe,
                              ),
                            );
                            Navigator.of(sheetCtx).pop();
                          },
                          icon: const Icon(LucideIcons.refreshCw, size: 14),
                          label: const Text('Atualizar agora'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            _openMobileDrawingsSheet(context, bloc);
                          },
                          icon: const Icon(LucideIcons.pencil, size: 14),
                          label: Text(
                            state.activeDrawings.isEmpty
                                ? 'Desenho'
                                : 'Desenho (${state.activeDrawings.length})',
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            _updateView(() => _isFullscreen = !_isFullscreen);
                            Navigator.of(sheetCtx).pop();
                          },
                          icon: Icon(
                            _isFullscreen
                                ? LucideIcons.minimize2
                                : LucideIcons.maximize2,
                            size: 14,
                          ),
                          label: Text(
                            _isFullscreen ? 'Sair da tela cheia' : 'Tela cheia',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    } finally {
      if (mounted) _updateView(() => _modalOverlayOpen = false);
    }
  }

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
                onTap: () => _openMobileIndicatorsSheet(context, bloc),
              ),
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
              label: 'Suporte / Resist.',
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
              label: 'Tendência',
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
          ],
        ),
      ],
    );
  }
}

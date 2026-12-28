part of 'live_market_page.dart';

bool _isIndicatorActive(CntTvIndicatorFlags flags, String key) => switch (key) {
  'volume' => flags.volume,
  'ema9' => flags.ema9,
  'ema21' => flags.ema21,
  'sma50' => flags.sma50,
  'sma200' => flags.sma200,
  'bollinger' => flags.bollinger,
  'rsi' => flags.rsi,
  'macd' => flags.macd,
  _ => false,
};

// A symbol change can leave the previous series in memory while fetching
// or after a failed request. Never show those candles under a new symbol.
CandleSeriesEntity? _visibleSeries(LiveMarketState state) {
  final series = state.series;
  if (series == null || state.status == LiveMarketStatus.ready) return series;
  final ticker = state.displayTicker.toUpperCase();
  return [series.symbol, series.resolvedSymbol].any(
        (symbol) =>
            symbol.toUpperCase().replaceFirst(RegExp(r'\.SA$'), '') == ticker,
      )
      ? series
      : null;
}

/// Hovering a candle updates the readout independently of TradingView.
class _OhlcvStrip extends StatelessWidget {
  const _OhlcvStrip({
    required this.series,
    required this.hoveredBar,
    this.countdown,
  });

  final CandleSeriesEntity? series;
  final ValueNotifier<CandleBarEntity?> hoveredBar;

  /// Fora do construtor do cursor: mover sobre as velas não o refaz.
  final Widget? countdown;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final series = this.series;
    if (series == null) return const SizedBox.shrink();
    final bars = series.bars;
    final isIntraday = series.isIntraday;
    final timeFmt = isIntraday
        ? DateFormat('dd/MM HH:mm', 'pt_BR')
        : DateFormat('dd/MM/yyyy', 'pt_BR');

    return ValueListenableBuilder<CandleBarEntity?>(
      valueListenable: hoveredBar,
      child: countdown,
      builder: (_, hovered, countdown) {
        final bar = hovered ?? (bars.isNotEmpty ? bars.last : null);
        if (bar == null) return const SizedBox.shrink();

        final dt = DateTime.fromMillisecondsSinceEpoch(bar.time * 1000);
        final changePct = bar.open == 0
            ? null
            : ((bar.close - bar.open) / bar.open) * 100;
        final rsi14 = CntLiveMarketHelpers.computeRsi14(
          bars,
          upToTime: bar.time,
        );
        final rsiColor = rsi14 == null
            ? c.textSecondary
            : (rsi14 >= 70
                  ? c.negative
                  : (rsi14 <= 30 ? c.positive : c.accent));

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: c.elevated.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                "${hovered == null ? 'Última vela' : 'Vela selecionada'} · ${timeFmt.format(isIntraday ? dt : dt.toUtc())}${isIntraday ? ' local' : ''}",
                style: t.micro.copyWith(fontWeight: FontWeight.w600),
              ),
              _OhlcvToken('Abertura', CntFormat.decimal(bar.open, decimals: 2)),
              _OhlcvToken(
                'Máxima',
                CntFormat.decimal(bar.high, decimals: 2),
                color: c.positive,
              ),
              _OhlcvToken(
                'Mínima',
                CntFormat.decimal(bar.low, decimals: 2),
                color: c.negative,
              ),
              _OhlcvToken(
                'Fechamento',
                CntFormat.decimal(bar.close, decimals: 2),
              ),
              Text(
                changePct == null ? '—' : AppFormatters.percent(changePct),
                style: t.micro.copyWith(
                  fontWeight: FontWeight.w700,
                  color: changePct == null || changePct == 0
                      ? c.textSecondary
                      : changePct > 0
                      ? c.positive
                      : c.negative,
                ),
              ),
              _OhlcvToken(
                'Volume',
                NumberFormat.compact(locale: 'pt_BR').format(bar.volume),
              ),
              if (rsi14 != null)
                _OhlcvToken(
                  'Força relativa',
                  CntFormat.decimal(rsi14, decimals: 1),
                  color: rsiColor,
                ),
              ?countdown,
            ],
          ),
        );
      },
    );
  }
}

extension _Chart on _LiveMarketViewState {
  Widget _ohlcv(LiveMarketState state) => _OhlcvStrip(
    series: _visibleSeries(state),
    hoveredBar: _hoveredBarNotifier,
    countdown: state.chartStyle == CntTvChartStyle.candlestick
        ? CntCandleCountdown(
            label: CntLiveMarketHelpers.candleLabel(state.timeframe.label),
            intervalSeconds: CntLiveMarketHelpers.timeframeIntervalSeconds(
              state.timeframe.label,
            ),
          )
        : null,
  );

  Widget _buildTradingViewCanvas(
    BuildContext context,
    LiveMarketState state, {
    required bool isMobile,
    required bool disablePointerEvents,
    double? overrideHeight,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    final bloc = context.read<LiveMarketBloc>();
    final series = _visibleSeries(state);
    final chartHeight =
        overrideHeight ??
        (isMobile
            ? 380.0
            : (state.indicators.rsi || state.indicators.macd ? 540.0 : 460.0));

    return Container(
      height: chartHeight,
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: CntRadius.controls,
      ),
      clipBehavior: Clip.antiAlias,
      child: series == null || series.bars.isEmpty
          ? Center(
              child:
                  state.status == LiveMarketStatus.loading ||
                      state.status == LiveMarketStatus.initial
                  ? const MarketChartLoadingLayout()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.errorMessage ??
                                'Sem velas para este período.',
                            style: t.label,
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            icon: const Icon(LucideIcons.refreshCw, size: 16),
                            label: const Text('Tentar novamente'),
                            onPressed: () => bloc.add(
                              LiveMarketSymbolRequested(
                                symbol: state.symbol,
                                timeframe: state.timeframe,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            )
          : CntTradingViewChart(
              bars: series.bars,
              chartStyle: state.chartStyle,
              indicators: state.indicators,
              isIntraday: series.isIntraday,
              seriesKey: '${series.symbol}|${series.range}|${series.interval}',
              controller: _chartController,
              drawings: state.activeDrawings,
              disablePointerEvents: disablePointerEvents,
              onHoverBar: (bar) => _hoveredBarNotifier.value = bar,
              onChartClick: (pt) => bloc.add(LiveMarketChartClicked(pt)),
            ),
    );
  }

  Widget _buildFullscreenChart(
    BuildContext context,
    LiveMarketState state, {
    required bool isMobile,
    required bool disablePointerEvents,
  }) {
    final c = context.cnt;

    return Container(
      color: c.canvas,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildChartHeaderRow(context, state, isMobile),
          const SizedBox(height: 10),
          _buildToolbarRow(context, state, isMobile),
          const SizedBox(height: 8),
          _ohlcv(state),
          const SizedBox(height: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (ctx, box) => _buildTradingViewCanvas(
                ctx,
                state,
                isMobile: isMobile,
                disablePointerEvents: disablePointerEvents,
                overrideHeight: box.maxHeight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

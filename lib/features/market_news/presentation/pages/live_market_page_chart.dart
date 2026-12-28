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

  /// Largura de um indicador, com o recuo da faixa.
  static const _itemWidth = 128.0;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final series = this.series;
    if (series == null) return const SizedBox.shrink();
    final bars = series.bars;
    final isIntraday = series.isIntraday;
    final timeFmt = isIntraday
        ? DateFormat('dd/MM HH:mm', 'pt_BR')
        : DateFormat('dd/MM/yyyy', 'pt_BR');
    Widget metric(
      String label,
      String value, {
      CntTone? tone,
      Widget? change,
    }) => CntMetric(
      tone: CntCardTone.inset,
      label: label,
      value: Text(value),
      valueTone: tone,
      change: change,
    );

    return ValueListenableBuilder<CandleBarEntity?>(
      valueListenable: hoveredBar,
      child: countdown,
      builder: (context, hovered, countdown) {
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
        final prices = [
          metric('Abertura', CntFormat.decimal(bar.open)),
          metric('Máxima', CntFormat.decimal(bar.high)),
          metric('Mínima', CntFormat.decimal(bar.low)),
          metric(
            'Fechamento',
            CntFormat.decimal(bar.close),
            change: changePct == null ? null : CntDelta(changePct),
          ),
        ];
        final rest = [
          metric(
            'Volume',
            NumberFormat.compact(locale: 'pt_BR').format(bar.volume),
          ),
          if (rsi14 != null)
            metric(
              'Força relativa',
              CntFormat.decimal(rsi14, decimals: 1),
              tone: rsi14 >= 70
                  ? CntTone.negative
                  : rsi14 <= 30
                  ? CntTone.positive
                  : null,
            ),
          ?countdown,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x2,
          children: [
            Text(
              "${hovered == null ? 'Última vela' : 'Vela selecionada'} · ${timeFmt.format(isIntraday ? dt : dt.toUtc())}${isIntraday ? ' local' : ''}",
              style: context.cntText.caption.copyWith(color: c.textSecondary),
            ),
            LayoutBuilder(
              builder: (context, box) {
                final item = MediaQuery.textScalerOf(context).scale(_itemWidth);
                final all = [...prices, ...rest];
                // No tablet os quatro preços ficam juntos, sem cair para duas
                // colunas.
                return box.maxWidth >= item * all.length ||
                        box.maxWidth < item * prices.length
                    ? CntStatStrip(minItemWidth: _itemWidth, children: all)
                    : Column(
                        spacing: CntSpace.x3,
                        children: [
                          CntStatStrip(
                            minItemWidth: _itemWidth,
                            children: prices,
                          ),
                          CntStatStrip(
                            minItemWidth: _itemWidth,
                            children: rest,
                          ),
                        ],
                      );
              },
            ),
          ],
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
        ? CntMetric(
            tone: CntCardTone.inset,
            label: CntLiveMarketHelpers.candleLabel(state.timeframe.label),
            value: CntCandleCountdown(
              intervalSeconds: CntLiveMarketHelpers.timeframeIntervalSeconds(
                state.timeframe.label,
              ),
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
                      child: CntEmptyState(
                        kind: CntEmptyKind.unavailable,
                        size: CntStateSize.section,
                        title: 'Gráfico indisponível',
                        message:
                            state.errorMessage ??
                            'Sem velas para este período.',
                        actionLabel: 'Tentar de novo',
                        onAction: () => bloc.add(
                          LiveMarketSymbolRequested(
                            symbol: state.symbol,
                            timeframe: state.timeframe,
                          ),
                        ),
                      ),
                    ),
            )
          : _withTrades(
              context,
              series.symbol,
              (context, trades, averagePrice, label) => CntTradingViewChart(
                bars: series.bars,
                chartStyle: state.chartStyle,
                indicators: state.indicators,
                isIntraday: series.isIntraday,
                seriesKey:
                    '${series.symbol}|${series.range}|${series.interval}',
                controller: _chartController,
                drawings: state.activeDrawings,
                disablePointerEvents: disablePointerEvents,
                onHoverBar: (bar) => _hoveredBarNotifier.value = bar,
                onChartClick: (pt) => bloc.add(LiveMarketChartClicked(pt)),
                trades: trades,
                averagePrice: averagePrice,
                tradeLabel: label,
              ),
            ),
    );
  }

  /// Quem conhece a carteira entrega os movimentos do titular.
  Widget _withTrades(
    BuildContext context,
    String symbol,
    TradesBuilder builder,
  ) =>
      MarketActions.of(context).trades
          ?.call(symbol: symbol, builder: builder) ??
      builder(context, const [], null, null);

  Widget _buildFullscreenChart(
    BuildContext context,
    LiveMarketState state, {
    required bool isMobile,
    required bool disablePointerEvents,
  }) {
    return Container(
      color: context.cnt.canvas,
      padding: const EdgeInsets.all(CntSpace.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildChartHeaderRow(context, state, isMobile),
          const SizedBox(height: CntSpace.x3),
          _buildToolbarRow(context, state),
          const SizedBox(height: CntSpace.x2),
          _ohlcv(state),
          const SizedBox(height: CntSpace.x3),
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

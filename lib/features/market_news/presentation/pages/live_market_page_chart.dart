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
    final timeFmt = DateFormat('dd/MM HH:mm', 'pt_BR');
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
              "${hovered == null ? 'Última vela' : 'Vela selecionada'} · ${isIntraday ? '${timeFmt.format(dt)} local' : CntFormat.dateBr(dt.toUtc())}",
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
                    ? CntStatStrip(
                        minItemWidth: _itemWidth,
                        maxItemWidth: CntStatStrip.itemMax,
                        children: all,
                      )
                    : Column(
                        spacing: CntSpace.x3,
                        children: [
                          CntStatStrip(
                            minItemWidth: _itemWidth,
                            maxItemWidth: CntStatStrip.itemMax,
                            children: prices,
                          ),
                          CntStatStrip(
                            minItemWidth: _itemWidth,
                            maxItemWidth: CntStatStrip.itemMax,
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

  /// Menor altura das velas. Acima de 768 px elas crescem até o fim da janela, e
  /// RSI e MACD, que abrem painéis abaixo delas, pedem mais.
  static const _minHeight = 460.0,
      _panelsMinHeight = 540.0,
      _mobileHeight = 380.0;

  /// [fixed] é a altura do celular também na tela larga, para as velas que não
  /// fecham a primeira dobra. [covered] tira delas o ponteiro.
  Widget _buildTradingViewCanvas(
    BuildContext context,
    LiveMarketState state, {
    bool covered = false,
    bool fixed = false,
  }) {
    final c = context.cnt;
    final bloc = context.read<LiveMarketBloc>();
    final series = _visibleSeries(state);
    final least = fixed || _isMobile(context)
        ? _mobileHeight
        : state.indicators.rsi || state.indicators.macd
        ? _panelsMinHeight
        : _minHeight;
    // Nada do Flutter sobre o quadro recebe o ponteiro na Web.
    final blocked =
        covered ||
        _searchOpen ||
        _modalOverlayOpen ||
        ShellOverlayScope.coveredOf(context) ||
        ModalRoute.isCurrentOf(context) == false;
    final content = series == null || series.bars.isEmpty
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
                          state.errorMessage ?? 'Sem velas para este período.',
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
              seriesKey: '${series.symbol}|${series.range}|${series.interval}',
              name: liveMarketTitle(state, series: series),
              format: (value) =>
                  _amount(state.symbol, value, usd: series.currency == 'USD'),
              controller: _chartController,
              drawings: state.activeDrawings,
              disablePointerEvents: blocked,
              onHoverBar: (bar) => _hoveredBarNotifier.value = bar,
              onChartClick: (pt) => bloc.add(LiveMarketChartClicked(pt)),
              onEscape: () => _setFullscreen(false),
              trades: trades,
              averagePrice: averagePrice,
              tradeLabel: label,
            ),
          );

    return KeyedSubtree(
      key: _canvas,
      child: LayoutBuilder(
        builder: (context, box) => Container(
          key: const ValueKey<String>('live-market-candlestick'),
          height: math.max(least, box.minHeight),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: CntRadius.controls,
          ),
          clipBehavior: Clip.antiAlias,
          child: content,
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

  /// Cobre a janela inteira, com a moldura do app. As velas ficam com o que
  /// sobra e nunca com menos do que têm fora daqui: sem altura, ela rola.
  Widget _buildFullscreenChart(BuildContext context, LiveMarketState state) {
    final isMobile = _isMobile(context);
    // A moldura já descontou o recorte da tela, e aqui ela não está em volta.
    final safe = MediaQueryData.fromView(View.of(context)).padding;
    const pad = CntSpace.x4;
    final hint = _drawingHint(state);
    return BlockSemantics(
      child: FocusScope(
        node: _fullscreenFocus,
        child: Material(
          color: context.cnt.canvas,
          child: Padding(
            padding: safe,
            // Camada própria: as dicas de botão não podem abrir embaixo desta.
            child: Overlay.wrap(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  padding: const EdgeInsets.all(pad),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: math.max(0, box.maxHeight - pad * 2),
                        ),
                        child: MarketFillColumn(
                          above: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildChartHeaderRow(context, state, isMobile),
                              const SizedBox(height: CntSpace.x3),
                              _buildToolbarRow(context, state),
                              if (!isMobile) ...[
                                const SizedBox(height: CntSpace.x2),
                                _ohlcv(state),
                              ],
                              ?hint,
                              const SizedBox(height: CntSpace.x3),
                            ],
                          ),
                          fill: _buildTradingViewCanvas(context, state),
                        ),
                      ),
                      // No celular a leitura da vela não toma altura do gráfico.
                      if (isMobile) ...[
                        const SizedBox(height: CntSpace.x3),
                        _ohlcv(state),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

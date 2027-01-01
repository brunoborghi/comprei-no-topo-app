part of 'live_market_page.dart';

extension _Layout on _LiveMarketViewState {
  Widget _content(BuildContext context) => PopScope(
    canPop: !_isFullscreen,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) _setFullscreen(false);
    },
    child: CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        if (_isFullscreen)
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              _setFullscreen(false),
      },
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
        // A tela cheia fica acima da moldura do app, e continua a ler os blocos
        // e as medidas daqui. Ao voltar, a página é refeita.
        builder: (context, state) => OverlayPortal(
          controller: _fullscreen,
          overlayLocation: OverlayChildLocation.rootOverlay,
          overlayChildBuilder: (context) => _isFullscreen
              ? _buildFullscreenChart(context, state)
              : const SizedBox.shrink(),
          child: _isFullscreen
              ? const SizedBox.expand()
              : _page(context, state),
        ),
      ),
    ),
  );

  Widget _page(BuildContext context, LiveMarketState state) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = _isMobile(context);
    final arranging = context.arranging;
    final layout = context.arranged(marketSurface);
    final standard = marketSurface.resolve(
      context.arrangeLens,
      context.arrangeForm,
      null,
    );
    // Sem o gráfico, vale o estado de falha, sem frase. Uma nova tentativa não a
    // traz de volta: a página pularia a cada atualização.
    final failed = state.refreshFailed && _visibleSeries(state) == null;
    final ticker = failed ? null : state.displayTicker;
    final beside = !isMobile && MarketAssetPath.fitsBesideSearch(context);
    final paths = beside ? null : MarketAssetPath.listOf(context, ticker);
    // Sem ativo de bolsa, a carteira é um bloco vazio: só guarda o lugar dela.
    final showsWallet =
        isMobile &&
        (LiveMarketPortfolioChips.hasContent(context) ||
            !arranging && !layout.hidden.contains(MarketBlock.watchlist));
    final order = layout.visible({
      MarketBlock.chart,
      MarketBlock.search,
      if (showsWallet) MarketBlock.watchlist,
      MarketBlock.references,
      if (paths != null) MarketBlock.paths,
      MarketBlock.abroad,
    });
    final fills = chartEndsFold(order);
    final canvas = _buildTradingViewCanvas(
      context,
      state,
      covered: arranging,
      fixed: !fills,
    );

    final chart = isMobile
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildChartHeaderRow(context, state, isMobile),
              ?_drawingHint(state),
              const SizedBox(height: CntSpace.x3),
              canvas,
              const SizedBox(height: CntSpace.x2),
              _buildToolbarRow(context, state),
              const SizedBox(height: CntSpace.x3),
              _ohlcv(state),
              Align(
                alignment: Alignment.centerLeft,
                child: _countdown(context),
              ),
            ],
          )
        : MarketFillColumn(
            above: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildChartHeaderRow(context, state, isMobile),
                const SizedBox(height: CntSpace.x4),
                _buildToolbarRow(context, state),
                const SizedBox(height: CntSpace.x3),
                _ohlcv(state),
                ?_drawingHint(state),
                const SizedBox(height: CntSpace.x3),
              ],
            ),
            fill: canvas,
          );
    final search = _buildSearch(context);
    final references = LiveMarketMacroStrip(
      selectedSymbol: state.symbol,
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
        _returnToChart(context, asToday: layout == standard);
      },
      paused: _isAutoRefreshPaused || _modalOverlayOpen,
    );
    final watchlist = LiveMarketPortfolioChips(
      chart: isMobile ? null : chart,
      selectedSymbol: state.displayTicker,
      onSelectSymbol: (symbol) => _selectSymbol(context, symbol),
    );
    final margin = CntPageScaffold.marginFor(width);

    // Uma linha separa a busca das velas quando as duas são vizinhas.
    bool divided(String id, String previous) {
      final at = order.indexOf(id);
      return !arranging && at > 0 && order[at - 1] == previous;
    }

    final blocks = {
      MarketBlock.chart: MarketDivided(
        divided: divided(MarketBlock.chart, MarketBlock.search),
        child: MarketFoldEnd(
          fills: !isMobile && fills,
          child: isMobile ? chart : watchlist,
        ),
      ),
      MarketBlock.search: MarketDivided(
        // Dividindo a linha com outro bloco, ela desalinharia a busca.
        divided:
            (layout.spans[MarketBlock.search] ?? CntSpan.full) ==
                CntSpan.full &&
            divided(MarketBlock.search, MarketBlock.chart),
        child: isMobile
            ? search
            : _searchRow(
                search,
                beside ? MarketAssetPath.inline(ticker) : null,
              ),
      ),
      if (showsWallet) MarketBlock.watchlist: watchlist,
      MarketBlock.references: references,
      MarketBlock.paths: ?paths,
      MarketBlock.abroad: abroad,
    };
    return LayoutBuilder(
      builder: (context, box) => CustomScrollView(
        controller: _marketScroll,
        slivers: [
          CntNoticeSliver(
            padding: EdgeInsets.fromLTRB(margin, CntSpace.x4, margin, 0),
            child: CntOfflineNotice(
              onRetry: () => context.read<LiveMarketBloc>().add(
                LiveMarketSymbolRequested(
                  symbol: state.symbol,
                  timeframe: state.timeframe,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(margin, CntSpace.x4, margin, margin),
            // Uma caixa só: uma lista sob demanda descartaria as velas que
            // saem da tela e perderia a ampliação.
            sliver: SliverToBoxAdapter(
              child: MarketFold(
                height: arranging
                    ? null
                    : math.max(0, box.maxHeight - CntSpace.x4 - margin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CntArrangeInert(child: MarketAssetLead(ticker)),
                    CntArrangeBlocks(surface: marketSurface, blocks: blocks),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// A referência escolhida abre nas velas, que podem estar fora da vista. Na
  /// ordem padrão elas ficam no alto da página.
  void _returnToChart(BuildContext context, {required bool asToday}) {
    final chart = _canvas.currentContext?.findRenderObject();
    if (!_marketScroll.hasClients || chart == null) return;
    final scroll = _marketScroll.position;
    final to = asToday
        ? 0.0
        : math.max(
            0.0,
            math.min(
              RenderAbstractViewport.of(chart)
                  .getOffsetToReveal(chart, .5)
                  .offset,
              scroll.maxScrollExtent,
            ),
          );
    if (MediaQuery.disableAnimationsOf(context)) {
      scroll.jumpTo(to);
    } else {
      scroll.animateTo(
        to,
        duration: CntMotion.of(context).slow,
        curve: CntMotion.enter,
      );
    }
  }

  /// A busca, o caminho do ativo e a atualização, na mesma linha se couberem.
  Widget _searchRow(Widget search, Widget? path) => LayoutBuilder(
    builder: (context, box) {
      final refresh = _countdown(context);
      if (box.maxWidth < MediaQuery.textScalerOf(context).scale(560)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x2,
          children: [
            search,
            Align(alignment: Alignment.centerLeft, child: refresh),
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: search),
          ?path,
          const SizedBox(width: CntSpace.x4),
          refresh,
        ],
      );
    },
  );

  /// A instrução de desenho, também em tela cheia.
  Widget? _drawingHint(LiveMarketState state) =>
      state.drawTool == CntTvDrawTool.cursor
      ? null
      : Padding(
          padding: const EdgeInsets.only(top: CntSpace.x2),
          child: CntNotice(
            type: CntNoticeType.info,
            size: CntNoticeSize.sm,
            message: state.drawTool == CntTvDrawTool.horizontal
                ? 'Clique no gráfico para traçar uma linha horizontal.'
                : state.pendingTrendStart == null
                ? 'Clique no 1º ponto da linha de tendência.'
                : '1º ponto marcado em ${CntFormat.decimal(state.pendingTrendStart!.price)}. Clique no 2º ponto.',
          ),
        );
}

import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/open_portfolio_position.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_macro_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_portfolio_chips.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_quote_pulse.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

String _barTimeLabel(CandleSeriesEntity series) {
  final time = DateTime.fromMillisecondsSinceEpoch(
    series.bars.last.time * 1000,
    isUtc: true,
  );
  if (!series.isIntraday) return DateFormat('dd/MM/yyyy', 'pt_BR').format(time);
  return "${DateFormat('dd/MM HH:mm', 'pt_BR').format(time.toLocal())} local";
}

/// Route symbol wins. Otherwise the listed wallet weight, or `^BVSP` when empty.
String resolveLiveMarketStartSymbol({
  required String? routeSymbol,
  required List<PortfolioAssetEntity> assets,
}) {
  final routed = routeSymbol?.trim().toUpperCase();
  if (routed != null && routed.isNotEmpty) return routed;

  PortfolioAssetEntity? best;
  for (final asset in assets) {
    if (!CntLiveMarketHelpers.isExchangeTradedAsset(
      ticker: asset.ticker,
      assetClass: asset.assetClass.label,
    )) {
      continue;
    }
    if (best == null || asset.weightPct > best.weightPct) {
      best = asset;
    }
  }
  return best?.ticker.toUpperCase() ?? '^BVSP';
}

/// 1:1 Flutter parity with `openspec/_web_ref/src/views/LiveMarketView.tsx` (Onda 2):
/// - 5 Global Indices strip (`IBOV`, `S&P 500`, `Dólar`, `IFIX`, `BTC`) via `CntLiveMarketHelpers.formatBenchmarkPrice`
/// - Instant live autocomplete search (zero manual "Carregar" button) + Web Overlay Guard (`disablePointerEvents`)
/// - Exchange-only `Carteira:` quick chips (`CntLiveMarketHelpers.isExchangeTradedAsset`)
/// - Isolated `15s | 30s` live countdown (`CntIsolatedLiveCountdown`) that NEVER rebuilds the chart
/// - Ticker actions: `Atualizar`, `Raio-X`, `+ Lançar`, `Tela cheia` (with ESC support)
/// - 8 Indicators with exact colored dots (`CntColors.tvIndicatorDotColors`)
/// - Isolated `ValueNotifier<CandleBarEntity?>` OHLCV + timestamp + `RSI(14)` hover readout
/// - Interactive Drawings (`Suporte / Resist.`, `Tendência`, `Limpar (N)`)
/// - Mobile (`< 768px`) Bottom Sheets (`24px` radius) for Indicators & Drawings
class LiveMarketPage extends StatelessWidget {
  const LiveMarketPage({super.key, this.initialSymbol});

  final String? initialSymbol;

  @override
  Widget build(BuildContext context) {
    final startSymbol = resolveLiveMarketStartSymbol(
      routeSymbol: initialSymbol,
      assets: context.read<PortfolioBloc>().state.snapshot.assets,
    );
    return PortfolioQuotePulse(
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LiveMarketBloc>(
            create: (_) =>
                getIt<LiveMarketBloc>()
                  ..add(LiveMarketStarted(initialSymbol: startSymbol)),
          ),
          BlocProvider<MarketSearchBloc>(
            create: (_) => getIt<MarketSearchBloc>(),
          ),
        ],
        child: _LiveMarketView(initialSymbol: initialSymbol),
      ),
    );
  }
}

class MarketChartLoadingLayout extends StatelessWidget {
  const MarketChartLoadingLayout({super.key});
  @override
  Widget build(BuildContext context) => const CntAreaSkeleton.custom(
    label: 'Carregando gráfico',
    child: Padding(
      padding: EdgeInsets.all(12),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: SizedBox.expand(child: CntBone(1, double.infinity)),
                ),
                SizedBox(width: 12),
                SizedBox(
                  width: 44,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [CntBone(1, 10), CntBone(1, 10), CntBone(1, 10)],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(width: 42, child: CntBone(1, 10)),
              SizedBox(width: 42, child: CntBone(1, 10)),
              SizedBox(width: 42, child: CntBone(1, 10)),
            ],
          ),
        ],
      ),
    ),
  );
}

class _LiveMarketView extends StatefulWidget {
  const _LiveMarketView({this.initialSymbol});

  final String? initialSymbol;

  @override
  State<_LiveMarketView> createState() => _LiveMarketViewState();
}

class _LiveMarketViewState extends State<_LiveMarketView> {
  final TextEditingController _searchCtrl = TextEditingController();
  final ValueNotifier<CandleBarEntity?> _hoveredBarNotifier =
      ValueNotifier<CandleBarEntity?>(null);

  bool _isFullscreen = false;
  int _refreshIntervalSec = 15;
  bool _isAutoRefreshPaused = false;
  bool _modalOverlayOpen = false;

  static const List<({String key, String label})> _indicatorDefs = [
    (key: 'volume', label: 'Vol'),
    (key: 'ema9', label: 'EMA 9'),
    (key: 'ema21', label: 'EMA 21'),
    (key: 'sma50', label: 'SMA 50'),
    (key: 'sma200', label: 'SMA 200'),
    (key: 'bollinger', label: 'BB'),
    (key: 'rsi', label: 'RSI'),
    (key: 'macd', label: 'MACD'),
  ];

  @override
  void didUpdateWidget(covariant _LiveMarketView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.initialSymbol?.trim().toUpperCase();
    final prev = oldWidget.initialSymbol?.trim().toUpperCase();
    if (next != null && next.isNotEmpty && next != prev) {
      _selectSymbol(context, next);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _hoveredBarNotifier.dispose();
    super.dispose();
  }

  void _selectSymbol(BuildContext context, String raw) {
    final clean = raw.trim().toUpperCase();
    if (clean.isEmpty) return;
    _searchCtrl.clear();
    _hoveredBarNotifier.value = null;
    context.read<MarketSearchBloc>().add(const MarketSearchCleared());
    context.read<LiveMarketBloc>().add(
      LiveMarketSymbolRequested(symbol: clean),
    );
  }

  Future<void> _openComposerGuarded(BuildContext context, String ticker) async {
    setState(() => _modalOverlayOpen = true);
    try {
      await QuickComposerSheet.show(context, initialTicker: ticker);
    } finally {
      if (mounted) setState(() => _modalOverlayOpen = false);
    }
  }

  Future<void> _openMobileIndicatorsSheet(
    BuildContext context,
    LiveMarketBloc bloc,
  ) async {
    setState(() => _modalOverlayOpen = true);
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
          child: BlocProvider.value(
            value: bloc,
            child: BlocBuilder<LiveMarketBloc, LiveMarketState>(
              builder: (ctx, st) {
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
                          Text('Indicadores Técnicos', style: t.sectionTitle),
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final def in _indicatorDefs)
                            _IndicatorChip(
                              label: def.label,
                              dotColor:
                                  CntColors.tvIndicatorDotColors[def.key] ??
                                  c.primary,
                              selected: _isIndicatorActive(
                                st.indicators,
                                def.key,
                              ),
                              onTap: () =>
                                  bloc.add(LiveMarketIndicatorToggled(def.key)),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _modalOverlayOpen = false);
    }
  }

  Future<void> _openMobileDrawingsSheet(
    BuildContext context,
    LiveMarketBloc bloc,
  ) async {
    setState(() => _modalOverlayOpen = true);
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
          child: BlocProvider.value(
            value: bloc,
            child: BlocBuilder<LiveMarketBloc, LiveMarketState>(
              builder: (ctx, st) {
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
                          Text('Ferramentas de Desenho', style: t.sectionTitle),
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _FlatChip(
                            label: 'Suporte / Resist.',
                            icon: LucideIcons.minus,
                            selected: st.drawTool == CntTvDrawTool.horizontal,
                            onTap: () {
                              bloc.add(
                                LiveMarketDrawToolChanged(
                                  st.drawTool == CntTvDrawTool.horizontal
                                      ? CntTvDrawTool.cursor
                                      : CntTvDrawTool.horizontal,
                                ),
                              );
                              Navigator.of(sheetCtx).pop();
                            },
                          ),
                          _FlatChip(
                            label: 'Tendência',
                            icon: LucideIcons.trendingUp,
                            selected: st.drawTool == CntTvDrawTool.trendline,
                            onTap: () {
                              bloc.add(
                                LiveMarketDrawToolChanged(
                                  st.drawTool == CntTvDrawTool.trendline
                                      ? CntTvDrawTool.cursor
                                      : CntTvDrawTool.trendline,
                                ),
                              );
                              Navigator.of(sheetCtx).pop();
                            },
                          ),
                          if (st.activeDrawings.isNotEmpty)
                            _FlatChip(
                              label: 'Limpar (${st.activeDrawings.length})',
                              icon: LucideIcons.trash2,
                              selected: false,
                              onTap: () {
                                bloc.add(const LiveMarketDrawingsCleared());
                                Navigator.of(sheetCtx).pop();
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _modalOverlayOpen = false);
    }
  }

  bool _isIndicatorActive(CntTvIndicatorFlags flags, String key) =>
      switch (key) {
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

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final isDark = context.select<ThemeCubit, bool>((th) => th.isDark);
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < AppLayoutTokens.tabletMinWidth;

    final hasSearchDropdown = context.select<MarketSearchBloc, bool>(
      (b) => b.state.results.isNotEmpty,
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
              setState(() => _isFullscreen = false),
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
              previous.hoveredBar != next.hoveredBar ||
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

            final chartCard = CntSectionCard(
              padding: EdgeInsets.all(isMobile ? 10 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildChartHeaderRow(context, state, isMobile),
                  if (!isMobile) ...[
                    const SizedBox(height: 12),
                    _buildToolbarRow(context, state, isMobile),
                    const SizedBox(height: 10),
                    _buildIndicatorsRow(context, state),
                    const SizedBox(height: 10),
                    _buildIsolatedOhlcvStrip(context, state),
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
                        border: Border.all(
                          color: c.primary.withValues(alpha: 0.35),
                        ),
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
                    _buildIsolatedOhlcvStrip(context, state),
                  ],
                ],
              ),
            );

            final secondaryChrome = <Widget>[
              LiveMarketMacroStrip(
                isMobile: isMobile,
                onSelectSymbol: (symbol) => _selectSymbol(context, symbol),
                onPickerVisibilityChanged: (open) {
                  if (!mounted) return;
                  setState(() => _modalOverlayOpen = open);
                },
              ),
              const SizedBox(height: 16),
              _buildSearchAndQuickChips(context, state),
              const SizedBox(height: 10),
              LiveMarketPortfolioChips(
                selectedSymbol: state.displayTicker,
                onSelectSymbol: (symbol) => _selectSymbol(context, symbol),
              ),
            ];

            return SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 12 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isMobile) ...[
                    chartCard,
                    const SizedBox(height: 16),
                    ...secondaryChrome,
                  ] else ...[
                    ...secondaryChrome,
                    const SizedBox(height: 16),
                    chartCard,
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchAndQuickChips(
    BuildContext context,
    LiveMarketState state,
  ) {
    final c = context.cnt;
    final t = context.cntText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Instant Autocomplete Search Bar (ZERO manual "Carregar" button)
        TextField(
          controller: _searchCtrl,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            hintText: 'Buscar ativo na B3 ou global (ex: PETR4, VALE3, HGLG11, NVDA, AAPL)...',
            prefixIcon: Icon(
              LucideIcons.search,
              size: 16,
              color: c.textSecondary,
            ),
            suffixIcon: _searchCtrl.text.isNotEmpty
                ? IconButton(
                    icon: Icon(LucideIcons.x, size: 15, color: c.textSecondary),
                    onPressed: () {
                      _searchCtrl.clear();
                      context.read<MarketSearchBloc>().add(
                        const MarketSearchCleared(),
                      );
                      setState(() {});
                    },
                  )
                : null,
          ),
          onChanged: (value) {
            setState(() {});
            context.read<MarketSearchBloc>().add(
              MarketSearchQueryChanged(value),
            );
          },
          onSubmitted: (value) => _selectSymbol(context, value),
        ),
        BlocBuilder<MarketSearchBloc, MarketSearchState>(
          builder: (context, searchState) {
            if (searchState.results.isEmpty) return const SizedBox.shrink();
            return Container(
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.borderStrong),
              ),
              child: Column(
                children: [
                  for (final item in searchState.results.take(6))
                    ListTile(
                      dense: true,
                      leading: CntAssetMonogram(
                        ticker: item.displayTicker,
                        size: 28,
                      ),
                      title: Text(
                        item.displayTicker,
                        style: t.tableValue.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        '${item.name} • ${item.exchange}',
                        style: t.micro,
                      ),
                      trailing: Icon(
                        LucideIcons.arrowUpRight,
                        size: 14,
                        color: c.textSecondary,
                      ),
                      onTap: () => _selectSymbol(context, item.symbol),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildChartHeaderRow(
    BuildContext context,
    LiveMarketState state,
    bool isMobile,
  ) {
    final c = context.cnt;
    final t = context.cntText;
    final series = state.series;
    final live = context.read<PortfolioBloc>().state.liveQuotes;
    final isIfix =
        state.symbol.toUpperCase().contains('IFIX') ||
        state.displayTicker.toUpperCase().contains('IFIX');
    final liveQuote =
        live[state.symbol] ??
        live[state.displayTicker] ??
        live['${state.displayTicker}.SA'] ??
        (isIfix ? (live['IFIX.SA'] ?? live['IFIX']) : null);
    final livePrice = liveQuote?.price;
    final seriesPrice = series?.regularMarketPrice;
    final useLive =
        livePrice != null &&
        CntFormat.isPlausibleMarketPrice(state.symbol, livePrice);
    final price = useLive
        ? livePrice
        : (seriesPrice != null &&
                  CntFormat.isPlausibleMarketPrice(state.symbol, seriesPrice)
              ? seriesPrice
              : null);
    void openDetails() {
      final ticker = state.displayTicker;
      final position = context
          .read<PortfolioBloc>()
          .state
          .snapshot
          .assets
          .where((a) => a.ticker.toUpperCase() == ticker.toUpperCase())
          .firstOrNull;
      openPortfolioPosition(
        context,
        position ?? marketReferenceAsset(ticker, price: price),
      );
    }

    final clock = useLive ? liveQuote?.clock : series?.clock;
    final traded = clock?['tradedAt']?.toString();
    final source =
        clock?['source']?.toString().trim() ??
        (useLive ? liveQuote?.source : null);
    final stamp = [
      if (source != null && source.isNotEmpty && source != 'undefined') source,
      if (traded != null && DateTime.tryParse(traded) != null)
        'Negócio em ${CntFormat.dateTimeBr(traded)}',
    ].map((part) => ' · $part').join();
    final change = useLive ? liveQuote?.changePct : series?.changePct;
    final isLoading = state.status == LiveMarketStatus.loading;

    return Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CntAssetMonogram(ticker: state.displayTicker, size: 34),
                Text(
                  state.displayTicker,
                  style: t.kpiValueSm.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${series?.exchange ?? 'TradingView v5'} · ${state.timeframe.label}$stamp',
                  style: t.label,
                ),
              ],
            ),
            if (isLoading && series != null && series.bars.isNotEmpty)
              const CntRefreshMark(label: 'Atualizando gráfico'),
            if (state.isSymbolSwitching ||
                (price == null &&
                    (isLoading ||
                        state.status == LiveMarketStatus.initial))) ...[
              const SizedBox(height: 4),
              const SizedBox(
                width: 212,
                child: Row(
                  children: [
                    Expanded(flex: 2, child: CntBone(.9, 26)),
                    Expanded(child: CntBone(1, 18)),
                  ],
                ),
              ),
            ] else if (price != null) ...[
              const SizedBox(height: 4),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    (useLive ? liveQuote?.currency : series?.currency) == 'USD'
                        ? AppFormatters.usd(price)
                        : CntLiveMarketHelpers.formatBenchmarkPrice(
                            state.symbol,
                            price,
                          ),
                    style: t.kpiValue.copyWith(fontSize: 22),
                  ),
                  if (change != null) ...[
                    Text(
                      AppFormatters.percent(change),
                      style: t.tableValue.copyWith(
                        color: change == 0
                            ? c.textSecondary
                            : change > 0
                            ? c.positive
                            : c.negative,
                      ),
                    ),
                  ],
                  Text(
                    useLive
                        ? "Cotação atualizada em ${DateFormat('dd/MM HH:mm', 'pt_BR').format(liveQuote!.updatedAt.toLocal())} local"
                        : "Série consultada em ${DateFormat('dd/MM HH:mm', 'pt_BR').format(series!.fetchedAt.toLocal())} local",
                    style: t.label,
                  ),
                ],
              ),
              if (series != null && series.bars.isNotEmpty)
                Text(
                  'Último fechamento do gráfico · ${series.currency == 'USD' ? AppFormatters.usd(series.bars.last.close) : CntLiveMarketHelpers.formatBenchmarkPrice(state.symbol, series.bars.last.close)}'
                  ' · ${_barTimeLabel(series)}',
                  style: t.micro,
                ),
            ],
          ],
        ),
        if (isMobile)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    CntHaptics.light();
                    openDetails();
                  },
                  icon: const Icon(LucideIcons.scanSearch, size: 14),
                  label: const Text('Raio-X'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () =>
                      _openComposerGuarded(context, state.displayTicker),
                  icon: const Icon(LucideIcons.plus, size: 15),
                  label: const Text('Lançar'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _openMobileChartOptionsSheet(
                  context,
                  context.read<LiveMarketBloc>(),
                  state,
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(44, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: const Icon(LucideIcons.ellipsis, size: 16),
              ),
            ],
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Isolated 15s / 30s cadence selector + live countdown
              CntSegmentedTabs<int>(
                selected: _refreshIntervalSec,
                items: const [(id: 15, label: '15s'), (id: 30, label: '30s')],
                onChanged: (sec) => setState(() => _refreshIntervalSec = sec),
              ),
              CntIsolatedLiveCountdown(
                intervalSeconds: _refreshIntervalSec,
                isPaused: _isAutoRefreshPaused,
                onTogglePause: () => setState(
                  () => _isAutoRefreshPaused = !_isAutoRefreshPaused,
                ),
                onRefreshTick: () {
                  if (!mounted) return;
                  context.read<LiveMarketBloc>().add(
                    LiveMarketSymbolRequested(
                      symbol: state.symbol,
                      timeframe: state.timeframe,
                    ),
                  );
                },
              ),
              OutlinedButton.icon(
                onPressed: isLoading
                    ? null
                    : () => context.read<LiveMarketBloc>().add(
                        LiveMarketSymbolRequested(
                          symbol: state.symbol,
                          timeframe: state.timeframe,
                        ),
                      ),
                icon: const Icon(LucideIcons.refreshCw, size: 14),
                label: Text(isLoading ? 'Atualizando...' : 'Atualizar'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  CntHaptics.light();
                  openDetails();
                },
                icon: const Icon(LucideIcons.scanSearch, size: 14),
                label: const Text('Raio-X'),
              ),
              FilledButton.icon(
                onPressed: () =>
                    _openComposerGuarded(context, state.displayTicker),
                icon: const Icon(LucideIcons.plus, size: 15),
                label: const Text('Lançar'),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(() => _isFullscreen = !_isFullscreen),
                icon: Icon(
                  _isFullscreen ? LucideIcons.minimize2 : LucideIcons.maximize2,
                  size: 14,
                ),
                label: Text(_isFullscreen ? 'Sair' : 'Tela cheia'),
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _openMobileChartOptionsSheet(
    BuildContext context,
    LiveMarketBloc bloc,
    LiveMarketState state,
  ) async {
    setState(() => _modalOverlayOpen = true);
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
                            setState(() => _refreshIntervalSec = sec);
                            setSheetState(() {});
                          },
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(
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
                            setState(() => _isFullscreen = !_isFullscreen);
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
      if (mounted) setState(() => _modalOverlayOpen = false);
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
          CntSegmentedTabs<CntTvChartStyle>(
            expand: true,
            items: [
              for (final s in CntTvChartStyle.values) (id: s, label: s.label),
            ],
            selected: state.chartStyle,
            onChanged: (style) => bloc.add(LiveMarketStyleChanged(style)),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: _FlatChip(
              label: 'Indicadores (${state.indicators.activeCount})',
              icon: LucideIcons.activity,
              selected: state.indicators.activeCount > 0,
              onTap: () => _openMobileIndicatorsSheet(context, bloc),
            ),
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
            CntSegmentedTabs<CntTvChartStyle>(
              items: [
                for (final s in CntTvChartStyle.values) (id: s, label: s.label),
              ],
              selected: state.chartStyle,
              onChanged: (style) => bloc.add(LiveMarketStyleChanged(style)),
            ),
            if (isMobile) ...[
              _FlatChip(
                label: 'Indicadores (${state.indicators.activeCount})',
                icon: LucideIcons.activity,
                selected: state.indicators.activeCount > 0,
                onTap: () => _openMobileIndicatorsSheet(context, bloc),
              ),
              _FlatChip(
                label: state.activeDrawings.isEmpty
                    ? 'Desenho'
                    : 'Desenho (${state.activeDrawings.length})',
                icon: LucideIcons.pencil,
                selected: state.drawTool != CntTvDrawTool.cursor,
                onTap: () => _openMobileDrawingsSheet(context, bloc),
              ),
            ] else ...[
              _FlatChip(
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
              _FlatChip(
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
                _FlatChip(
                  label: 'Limpar (${state.activeDrawings.length})',
                  icon: LucideIcons.trash2,
                  selected: false,
                  onTap: () => bloc.add(const LiveMarketDrawingsCleared()),
                ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildIndicatorsRow(BuildContext context, LiveMarketState state) {
    final c = context.cnt;
    final t = context.cntText;
    final bloc = context.read<LiveMarketBloc>();

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Indicadores:', style: t.micro),
        for (final def in _indicatorDefs)
          _IndicatorChip(
            label: def.label,
            dotColor: CntColors.tvIndicatorDotColors[def.key] ?? c.primary,
            selected: _isIndicatorActive(state.indicators, def.key),
            onTap: () => bloc.add(LiveMarketIndicatorToggled(def.key)),
          ),
      ],
    );
  }

  /// Isolated OHLCV + timestamp + RSI(14) readout driven by `_hoveredBarNotifier`.
  /// Hovering over TradingView candles NEVER rebuilds the chart or page!
  Widget _buildIsolatedOhlcvStrip(BuildContext context, LiveMarketState state) {
    final c = context.cnt;
    final t = context.cntText;
    final bars = state.series?.bars ?? const <CandleBarEntity>[];
    final isIntraday = state.series?.isIntraday ?? false;
    final timeFmt = isIntraday
        ? DateFormat('dd/MM HH:mm', 'pt_BR')
        : DateFormat('dd/MM/yyyy', 'pt_BR');

    return ValueListenableBuilder<CandleBarEntity?>(
      valueListenable: _hoveredBarNotifier,
      builder: (_, hovered, _) {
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
            border: Border.all(color: c.borderSubtle),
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
              _OhlcvToken('A', CntFormat.decimal(bar.open, decimals: 2)),
              _OhlcvToken(
                'Máx',
                CntFormat.decimal(bar.high, decimals: 2),
                color: c.positive,
              ),
              _OhlcvToken(
                'Mín',
                CntFormat.decimal(bar.low, decimals: 2),
                color: c.negative,
              ),
              _OhlcvToken('F', CntFormat.decimal(bar.close, decimals: 2)),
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
                'Vol',
                NumberFormat.compact(locale: 'pt_BR').format(bar.volume),
              ),
              if (rsi14 != null)
                _OhlcvToken(
                  'RSI(14)',
                  CntFormat.decimal(rsi14, decimals: 1),
                  color: rsiColor,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTradingViewCanvas(
    BuildContext context,
    LiveMarketState state, {
    required bool isDark,
    required bool isMobile,
    required bool disablePointerEvents,
    double? overrideHeight,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    final bloc = context.read<LiveMarketBloc>();
    final series = state.series;
    final chartHeight =
        overrideHeight ??
        (isMobile
            ? 380.0
            : (state.indicators.rsi || state.indicators.macd ? 540.0 : 460.0));

    return Container(
      height: chartHeight,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderSubtle),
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
                            state.errorMessage ?? 'Sem candles disponíveis.',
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
              isDark: isDark,
              chartStyle: state.chartStyle,
              indicators: state.indicators,
              isIntraday: series.isIntraday,
              intervalSeconds: CntLiveMarketHelpers.timeframeIntervalSeconds(
                state.timeframe.label,
              ),
              intervalLabel: CntLiveMarketHelpers.timeframeIntervalLabel(
                state.timeframe.label,
              ),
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
    required bool isDark,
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
          _buildIsolatedOhlcvStrip(context, state),
          const SizedBox(height: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (ctx, box) => _buildTradingViewCanvas(
                ctx,
                state,
                isDark: isDark,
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

class _OhlcvToken extends StatelessWidget {
  const _OhlcvToken(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label ', style: t.micro),
        Text(
          value,
          style: t.micro.copyWith(
            fontWeight: FontWeight.w700,
            color: color ?? c.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _IndicatorChip extends StatelessWidget {
  const _IndicatorChip({
    required this.label,
    required this.dotColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color dotColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;

    return CntPressable(
      borderRadius: BorderRadius.circular(8),
      haptic: CntHapticLevel.selection,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.elevated : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? c.borderStrong : c.borderSubtle,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor.withValues(alpha: selected ? 1.0 : 0.35),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: t.micro.copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? c.textPrimary : c.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlatChip extends StatelessWidget {
  const _FlatChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;

    return CntPressable(
      borderRadius: BorderRadius.circular(8),
      haptic: CntHapticLevel.selection,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.primarySoft : c.elevated.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? c.primary : c.borderSubtle,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: selected ? c.primary : c.textSecondary,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: t.micro.copyWith(
                fontWeight: FontWeight.w600,
                color: selected ? c.primary : c.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

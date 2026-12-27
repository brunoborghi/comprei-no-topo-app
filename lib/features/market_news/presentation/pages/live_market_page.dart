import 'package:clock/clock.dart' as time_source;
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_validity.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/brazil_reference.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_reference_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/brazil_market_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_macro_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_portfolio_chips.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_actions.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/quote_status_text.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_quote_pulse.dart';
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
      assets: context.read<PortfolioFeed>().state.snapshot.assets,
    );
    return PortfolioQuotePulse(
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LiveMarketBloc>(
            create: (_) =>
                getIt<LiveMarketBloc>()
                  ..add(LiveMarketSymbolRequested(symbol: startSymbol)),
          ),
          BlocProvider<MarketIndicesBloc>(
            create: (_) =>
                getIt<MarketIndicesBloc>()..add(const MarketIndicesStarted()),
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

class _LiveMarketViewState extends VisibleScreenState<_LiveMarketView> {
  @override
  void visibilityChanged() {
    context.read<MarketSearchBloc?>()?.add(
      MarketSearchVisibilityChanged(screenVisible),
    );
  }

  final _marketScroll = ScrollController();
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
    _marketScroll.dispose();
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
      LiveMarketSymbolRequested(
        symbol: clean,
        timeframe: BrazilReference.bySymbol.containsKey(clean)
            ? CntTvTimeframe.d5
            : null,
      ),
    );
  }

  Future<void> _openComposerGuarded(BuildContext context, String ticker) async {
    setState(() => _modalOverlayOpen = true);
    try {
      await MarketActions.of(context).compose(context, initialTicker: ticker);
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
                            CntFilterChip(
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
                          CntFilterChip(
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
                          CntFilterChip(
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
                            CntFilterChip(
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

            final chart = Column(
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
                if (mounted) setState(() => _modalOverlayOpen = open);
              },
            );
            final abroad = BrazilMarketStrip(
              createReference: () => getIt<MarketReferenceBloc>(),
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

  Widget _buildSearch(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _searchCtrl,
          builder: (context, value, _) => TextField(
            controller: _searchCtrl,
            textInputAction: TextInputAction.search,
            textCapitalization: TextCapitalization.characters,
            decoration: cntSearchDecoration(
              context,
              hintText: 'Buscar ativo na B3 ou global',
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpar busca',
                      icon: Icon(
                        LucideIcons.x,
                        size: 15,
                        color: c.textSecondary,
                      ),
                      onPressed: () {
                        _searchCtrl.clear();
                        context.read<MarketSearchBloc>().add(
                          const MarketSearchCleared(),
                        );
                      },
                    ),
            ),
            onChanged: (query) => context.read<MarketSearchBloc>().add(
              MarketSearchQueryChanged(query),
            ),
            onSubmitted: (query) => _selectSymbol(context, query),
          ),
        ),
        BlocBuilder<MarketSearchBloc, MarketSearchState>(
          builder: (context, searchState) {
            if (searchState.query != _searchCtrl.text.trim() ||
                searchState.query.length < 2) {
              return const SizedBox.shrink();
            }
            if (searchState.status == MarketSearchStatus.searching) {
              return const CntRefreshMark(label: 'Buscando ativos');
            }
            if (searchState.results.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  searchState.status == MarketSearchStatus.failure
                      ? 'Busca indisponível. Tente novamente ou confirme o ticker.'
                      : 'Nenhum ativo encontrado para esta busca.',
                  style: t.label,
                ),
              );
            }
            return Container(
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.borderSubtle),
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

  Widget _buildChartHeaderRow(
    BuildContext context,
    LiveMarketState state,
    bool isMobile,
  ) => Builder(builder: (context) => _quoteHeader(context, state, isMobile));

  Widget _quoteHeader(
    BuildContext context,
    LiveMarketState state,
    bool isMobile,
  ) {
    final t = context.cntText;
    final series = _visibleSeries(state);
    final liveQuote = context.select<PortfolioFeed, LiveQuoteEntity?>((feed) {
      final quotes = feed.state.liveQuotes;
      final quote =
          quotes[state.symbol] ??
          quotes[state.displayTicker] ??
          quotes['${state.displayTicker}.SA'];
      if (quote == null ||
          quote.ticker.toUpperCase().replaceFirst(RegExp(r'\.SA$'), '') !=
              state.displayTicker.toUpperCase()) {
        return null;
      }
      return quote;
    });
    final livePrice = liveQuote?.price;
    final seriesPrice = series?.regularMarketPrice;
    final liveTime = QuoteValidity.fromClock(
      liveQuote?.clock,
      received: liveQuote?.updatedAt,
    );
    final seriesTime = QuoteValidity.fromClock(
      series?.clock,
      received: series?.fetchedAt,
    );
    final now = time_source.clock.now();
    final hasSeries =
        seriesPrice != null &&
        seriesPrice.isFinite &&
        CntFormat.isPlausibleMarketPrice(state.symbol, seriesPrice);
    final useLive =
        livePrice != null &&
        livePrice.isFinite &&
        CntFormat.isPlausibleMarketPrice(state.symbol, livePrice) &&
        !(hasSeries &&
            seriesTime.at(now) == QuoteCondition.current &&
            liveTime.at(now) != QuoteCondition.current);
    final price = useLive ? livePrice : (hasSeries ? seriesPrice : null);
    final validity = useLive ? liveTime : seriesTime;
    void openDetails() {
      final ticker = state.displayTicker;
      final position = context
          .read<PortfolioFeed>()
          .state
          .snapshot
          .assets
          .where((a) => a.ticker.toUpperCase() == ticker.toUpperCase())
          .firstOrNull;
      MarketActions.of(context).openDetails(
        context,
        ticker: ticker,
        position: position,
        price: validity.at(time_source.clock.now()) == QuoteCondition.expired
            ? null
            : price,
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
                  BrazilReference.bySymbol[state.symbol]?.name ??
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
            if (state.status == LiveMarketStatus.failure &&
                series != null &&
                series.bars.isNotEmpty)
              Text(
                'Falha ao atualizar o gráfico · exibindo a série anterior',
                style: t.label.copyWith(color: context.cnt.warning),
              ),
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
                    BrazilReference.bySymbol[state.symbol]?.format(price) ??
                        ((useLive ? liveQuote?.currency : series?.currency) ==
                                'USD'
                            ? AppFormatters.usd(price)
                            : CntLiveMarketHelpers.formatBenchmarkPrice(
                                state.symbol,
                                price,
                              )),
                    style: t.kpiValue.copyWith(
                      fontSize: isMobile ? 24 : 28,
                      letterSpacing: -.6,
                    ),
                  ),
                  if (change != null) ...[
                    CntMetricChange(
                      change: change,
                      child: Text(AppFormatters.percent(change)),
                    ),
                  ],
                  QuoteStatusText(
                    validity,
                    key: const Key('live-quote-validity'),
                  ),
                  Text(
                    useLive
                        ? "Cotação consultada em ${DateFormat('dd/MM HH:mm', 'pt_BR').format(liveQuote!.updatedAt.toLocal())} local"
                        : "Série consultada em ${DateFormat('dd/MM HH:mm', 'pt_BR').format(series!.fetchedAt.toLocal())} local",
                    style: t.label,
                  ),
                ],
              ),
              if (series != null && series.bars.isNotEmpty)
                Text(
                  'Último fechamento do gráfico · ${BrazilReference.bySymbol[state.symbol]?.format(series.bars.last.close) ?? (series.currency == 'USD' ? AppFormatters.usd(series.bars.last.close) : CntLiveMarketHelpers.formatBenchmarkPrice(state.symbol, series.bars.last.close))}'
                  ' · ${_barTimeLabel(series)}',
                  style: t.micro,
                ),
            ],
          ],
        ),
        if (isMobile)
          LayoutBuilder(
            builder: (context, box) {
              final details = OutlinedButton.icon(
                onPressed: () {
                  CntHaptics.light();
                  openDetails();
                },
                icon: const Icon(LucideIcons.scanSearch),
                label: const Text('Raio-X'),
              );
              final launch = FilledButton.icon(
                onPressed: () =>
                    _openComposerGuarded(context, state.displayTicker),
                icon: const Icon(LucideIcons.plus),
                label: const Text('Lançar'),
              );
              final more = IconButton(
                tooltip: 'Mais opções do gráfico',
                style: CntActionStyles.of(context, CntActionKind.secondary)
                    .copyWith(
                      padding: const WidgetStatePropertyAll(EdgeInsets.all(10)),
                    ),
                onPressed: () => _openMobileChartOptionsSheet(
                  context,
                  context.read<LiveMarketBloc>(),
                  state,
                ),
                icon: const Icon(LucideIcons.ellipsis),
              );
              if (box.maxWidth < MediaQuery.textScalerOf(context).scale(310)) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Row(
                      spacing: 8,
                      children: [
                        Expanded(child: details),
                        more,
                      ],
                    ),
                    launch,
                  ],
                );
              }
              return Row(
                spacing: 8,
                children: [
                  Expanded(child: details),
                  Expanded(child: launch),
                  more,
                ],
              );
            },
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (_isFullscreen) ...[_cadenceSelector(), _countdown(context)],
              TextButton.icon(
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
              TextButton.icon(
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

  Widget _cadenceSelector() => CntSegmentedTabs<int>(
    selected: _refreshIntervalSec,
    items: const [(id: 15, label: '15s'), (id: 30, label: '30s')],
    onChanged: (sec) => setState(() => _refreshIntervalSec = sec),
  );

  Widget _countdown(BuildContext context) {
    return CntIsolatedLiveCountdown(
      intervalSeconds: _refreshIntervalSec,
      isPaused: _isAutoRefreshPaused || _modalOverlayOpen,
      onTogglePause: () =>
          setState(() => _isAutoRefreshPaused = !_isAutoRefreshPaused),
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

  Widget _buildIndicatorsRow(BuildContext context, LiveMarketState state) {
    final c = context.cnt;
    final t = context.cntText;
    final bloc = context.read<LiveMarketBloc>();

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Indicadores', style: t.label),
        for (final def in _indicatorDefs)
          CntPressable(
            selected: _isIndicatorActive(state.indicators, def.key),
            borderRadius: CntRadius.controls,
            haptic: CntHapticLevel.selection,
            onTap: () => bloc.add(LiveMarketIndicatorToggled(def.key)),
            child: _IndicatorLabel(
              label: def.label,
              active: _isIndicatorActive(state.indicators, def.key),
              color: CntColors.tvIndicatorDotColors[def.key] ?? c.primary,
            ),
          ),
      ],
    );
  }

  /// Isolated OHLCV + timestamp + RSI(14) readout driven by `_hoveredBarNotifier`.
  /// Hovering over TradingView candles NEVER rebuilds the chart or page!
  Widget _buildIsolatedOhlcvStrip(BuildContext context, LiveMarketState state) {
    final c = context.cnt;
    final t = context.cntText;
    final series = _visibleSeries(state);
    if (series == null) return const SizedBox.shrink();
    final bars = series.bars;
    final isIntraday = series.isIntraday;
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

class _IndicatorLabel extends StatelessWidget {
  const _IndicatorLabel({
    required this.label,
    required this.active,
    required this.color,
  });
  final String label;
  final bool active;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      constraints: const BoxConstraints(minHeight: 34),
      decoration: BoxDecoration(
        color: active ? c.primarySoft : null,
        borderRadius: CntRadius.controls,
        border: c.highContrast
            ? Border.all(color: active ? c.primary : c.borderStrong)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? color : null,
              border: active ? null : Border.all(color: color, width: 1.5),
            ),
            child: const SizedBox.square(dimension: 8),
          ),
          Text(
            label,
            style: context.cntText.labelSemiBold.copyWith(
              color: active ? c.accent : c.textSecondary,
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

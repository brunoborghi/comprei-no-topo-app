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
import 'package:comprei_no_topo_app/features/market_news/domain/services/live_refresh_status.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_validity.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/brazil_reference.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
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

part 'live_market_page_mobile.dart';
part 'live_market_page_layout.dart';
part 'live_market_page_quote.dart';
part 'live_market_page_toolbar.dart';
part 'live_market_page_chart.dart';
part 'live_market_page_tokens.dart';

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
/// - Ticker actions: `Atualizar`, `Raio-X`, `Registrar`, `Tela cheia` (with ESC support)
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
                ScreenFactory.liveMarketBloc()
                  ..add(LiveMarketSymbolRequested(symbol: startSymbol)),
          ),
          BlocProvider<MarketIndicesBloc>(
            create: (_) =>
                ScreenFactory.marketIndicesBloc()
                  ..add(const MarketIndicesStarted()),
          ),
          BlocProvider<MarketSearchBloc>(
            create: (_) => ScreenFactory.marketSearchBloc(),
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
  void _updateView(VoidCallback update) {
    if (mounted) setState(update);
  }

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

  @override
  Widget build(BuildContext context) => _content(context);
}

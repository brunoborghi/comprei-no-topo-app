import 'dart:math' as math;

import 'package:clock/clock.dart' as time_source;
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_refresh.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_combobox.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/live_refresh_status.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_validity.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/brazil_reference.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/market_news_surfaces.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/brazil_market_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_macro_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_portfolio_chips.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_actions.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_asset_lead.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_fill_column.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_fold.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/quote_freshness.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_candle_countdown.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_quote_pulse.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'live_market_page_panels.dart';
part 'live_market_page_layout.dart';
part 'live_market_page_quote.dart';
part 'live_market_page_toolbar.dart';
part 'live_market_page_chart.dart';

String _barTimeLabel(CandleSeriesEntity series) {
  final time = DateTime.fromMillisecondsSinceEpoch(
    series.bars.last.time * 1000,
    isUtc: true,
  );
  if (!series.isIntraday) return CntFormat.dateBr(time);
  return "${DateFormat('dd/MM HH:mm', 'pt_BR').format(time.toLocal())} local";
}

/// O nome do ativo ou do índice. O símbolo da fonte ("^BVSP", "USDBRL=X") só
/// serve à consulta.
String liveMarketTitle(LiveMarketState state, {CandleSeriesEntity? series}) {
  final reference = BrazilReference.bySymbol[state.symbol]?.name;
  if (reference != null) return reference;
  final ticker = state.displayTicker;
  if (!_sourceSymbol.hasMatch(ticker)) return ticker;
  final friendly = CntFormat.friendlyTicker(ticker);
  if (friendly != ticker.toUpperCase()) return friendly;
  final listed = GlobalIndexSpec.bySymbol(state.symbol)?.shortLabel;
  if (listed != null) return listed;
  final name = series?.name.trim() ?? '';
  return name.isNotEmpty && !_sourceSymbol.hasMatch(name)
      ? name
      : ticker.replaceAll(RegExp(r'\^|=.*$'), '');
}

final _sourceSymbol = RegExp(r'[\^=]');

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

/// Mercado ao vivo:
/// - Blocks in the order of the person (`marketSurface`). Each layout form has its own default
/// - Opening sentence and path about the selected asset (`MarketAssetLead`, `MarketAssetPath`),
///   isolated from quote ticks. From 1200 px the path sits beside the search
/// - 5 Global Indices strip (`IBOV`, `S&P 500`, `Dólar`, `IFIX`, `BTC`) via `CntLiveMarketHelpers.formatBenchmarkPrice`
/// - `CntCombobox` search. Its list is an overlay, so it takes the chart's pointer on the Web (`disablePointerEvents`)
/// - Exchange-only `Carteira:` quick chips (`CntLiveMarketHelpers.isExchangeTradedAsset`)
/// - Isolated live countdown (`CntIsolatedLiveCountdown`) that NEVER rebuilds the chart
/// - Ticker actions: `Raio-X` and `Registrar`. Source, times and refresh interval stay in
///   `Opções do gráfico`
/// - One row of chart controls (`_buildToolbarRow`), full screen included (with ESC support)
/// - 8 Indicators by full name in one panel (`CntChartTheme.indicators`)
/// - Isolated `ValueNotifier<CandleBarEntity?>` OHLCV + `RSI(14)` hover readout in `CntStatStrip`
/// - Interactive Drawings (`Linha horizontal`, `Linha de tendência`, `Limpar (N)`)
class LiveMarketPage extends StatelessWidget {
  const LiveMarketPage({super.key, this.initialSymbol});

  final String? initialSymbol;

  @override
  Widget build(BuildContext context) {
    final startSymbol = resolveLiveMarketStartSymbol(
      routeSymbol: initialSymbol,
      assets: context.read<PortfolioFeed>().state.snapshot.assets,
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider<LiveMarketBloc>(
          create: (_) =>
              ScreenFactory.liveMarketBloc()
                ..add(LiveMarketSymbolRequested(symbol: startSymbol)),
        ),
        BlocProvider<MarketIndicesBloc>(
          create: (_) => ScreenFactory.marketIndicesBloc()
            ..add(
              MarketIndicesStarted(
                defaults:
                    (context.read<SettingsCubit?>()?.state.settings ??
                            RemoteSettings.defaults)
                        .defaultStrip,
                known: context.read<PortfolioFeed>().state.liveQuotes,
              ),
            ),
        ),
        BlocProvider<MarketSearchBloc>(
          create: (_) => ScreenFactory.marketSearchBloc(),
        ),
      ],
      child: _ReferencePulse(
        child: _LiveMarketView(initialSymbol: initialSymbol),
      ),
    );
  }
}

/// A faixa de referências e a carteira leem as cotações no mesmo pedido.
class _ReferencePulse extends StatelessWidget {
  const _ReferencePulse({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (previous, next) => previous.liveQuotes != next.liveQuotes,
        listener: (context, state) => context.read<MarketIndicesBloc>().add(
          MarketIndicesQuotesShared(state.liveQuotes),
        ),
        child:
            BlocSelector<MarketIndicesBloc, MarketIndicesState, List<String>>(
              selector: (state) => state.macroStripSymbols,
              builder: (_, symbols) =>
                  PortfolioQuotePulse(symbols: symbols, child: child),
            ),
      );
}

class MarketChartLoadingLayout extends StatelessWidget {
  const MarketChartLoadingLayout({super.key});
  @override
  Widget build(BuildContext context) => const CntAreaSkeleton.custom(
    label: 'Carregando gráfico',
    child: Padding(
      padding: EdgeInsets.all(CntSpace.x3),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: SizedBox.expand(child: CntBone(1, double.infinity)),
                ),
                SizedBox(width: CntSpace.x3),
                SizedBox(
                  width: CntSize.touch,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [CntBone(1, 10), CntBone(1, 10), CntBone(1, 10)],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: CntSpace.x3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(width: CntSpace.x10, child: CntBone(1, 10)),
              SizedBox(width: CntSpace.x10, child: CntBone(1, 10)),
              SizedBox(width: CntSpace.x10, child: CntBone(1, 10)),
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

  /// Sempre aberto: quem decide se há tela cheia é [_isFullscreen].
  final _fullscreen = OverlayPortalController()..show();
  final _fullscreenFocus = FocusScopeNode(debugLabel: 'Mercado em tela cheia');

  /// As mesmas velas na página e na tela cheia, ao lado ou acima da carteira.
  final _canvas = GlobalKey();

  bool _isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;

  void _setFullscreen(bool on) {
    if (on == _isFullscreen) return;
    _updateView(() => _isFullscreen = on);
    if (!on) return;
    // Esc e Tab valem dentro dela, e não na moldura que ficou embaixo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isFullscreen) _fullscreenFocus.requestFocus();
    });
  }

  @override
  void initState() {
    super.initState();
    ScreenRefresh.instance.addListener(_refreshIndices);
  }

  void _refreshIndices() {
    if (screenVisible) {
      context.read<MarketIndicesBloc>().add(const LiveMarketIndicesRequested());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final settings = context.watch<SettingsCubit?>()?.state.settings;
    if (settings != null && settings != _settings) {
      _settings = settings;
      context.read<MarketIndicesBloc>().add(
        MarketIndicesDefaultsChanged(settings.defaultStrip),
      );
    }
    // Outra aba do app não pode ficar debaixo da tela cheia desta.
    if (!TickerMode.valuesOf(context).enabled) _isFullscreen = false;
  }

  @override
  void visibilityChanged() {
    context.read<MarketSearchBloc?>()?.add(
      MarketSearchVisibilityChanged(screenVisible),
    );
  }

  final _marketScroll = ScrollController();
  late final TextEditingController _searchCtrl = TextEditingController()
    ..addListener(_onSearchText);
  String _searched = '';
  final ValueNotifier<CandleBarEntity?> _hoveredBarNotifier =
      ValueNotifier<CandleBarEntity?>(null);

  final _chartController = CntTvChartController();

  bool _isFullscreen = false;

  /// A escolha do usuário para o gráfico. Nula, vale o intervalo do mercado.
  int? _chosenSeconds;
  RemoteSettings _settings = RemoteSettings.defaults;

  int _marketSeconds(MarketKind market) => math.max(
    _settings.refreshOf(market).inSeconds,
    _settings.chartMinRefresh.inSeconds,
  );

  /// As opções do gráfico fora da B3, com a do mercado entre elas.
  List<int> _refreshOptions(MarketKind market) => {
    15,
    30,
    60,
    _marketSeconds(market),
  }.where((s) => s >= _settings.chartMinRefresh.inSeconds).toList()..sort();

  /// A fonte da B3 não muda o preço mais rápido que o intervalo dela.
  int _refreshSeconds(MarketKind market) => market == MarketKind.b3
      ? _settings.b3Refresh.inSeconds
      : _refreshOptions(market).contains(_chosenSeconds)
      ? _chosenSeconds!
      : _marketSeconds(market);

  /// O símbolo resolvido pela API distingue `BTC` de uma ação dos EUA.
  MarketKind _marketOf(LiveMarketState state) {
    final resolved = _visibleSeries(state)?.resolvedSymbol ?? '';
    return MarketKind.of(resolved.isEmpty ? state.symbol : resolved);
  }

  bool _isAutoRefreshPaused = false;
  bool _modalOverlayOpen = false;

  /// A lista da busca é uma camada sem rota própria.
  bool _searchOpen = false;

  // A mesma lista enquanto os resultados não mudam: uma nova tira da busca a
  // linha percorrida pelo teclado.
  List<MarketSearchItemEntity>? _suggestedFrom;
  List<CntSuggestion<String>> _suggestions = const [];

  static const List<({String key, String label, String detail})>
  _indicatorDefs = [
    (
      key: 'volume',
      label: 'Volume',
      detail: 'Quanto foi negociado em cada vela',
    ),
    (
      key: 'ema9',
      label: 'Média móvel exponencial de 9 velas (EMA 9)',
      detail: 'Preço médio recente, com mais peso nas últimas velas',
    ),
    (
      key: 'ema21',
      label: 'Média móvel exponencial de 21 velas (EMA 21)',
      detail: 'A mesma média, em um prazo um pouco maior',
    ),
    (
      key: 'sma50',
      label: 'Média móvel simples de 50 velas (SMA 50)',
      detail: 'Preço médio, com o mesmo peso para cada vela',
    ),
    (
      key: 'sma200',
      label: 'Média móvel simples de 200 velas (SMA 200)',
      detail: 'Direção do preço em um prazo longo',
    ),
    (
      key: 'bollinger',
      label: 'Bandas de Bollinger (BB)',
      detail: 'Faixa em que o preço costuma variar em torno da média',
    ),
    (
      key: 'rsi',
      label: 'Força relativa (RSI)',
      detail: 'De 0 a 100, compara a força das altas e das quedas recentes',
    ),
    (
      key: 'macd',
      label: 'Convergência de médias (MACD)',
      detail: 'Diferença entre duas médias móveis do preço',
    ),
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
    ScreenRefresh.instance.removeListener(_refreshIndices);
    _marketScroll.dispose();
    _searchCtrl.dispose();
    _hoveredBarNotifier.dispose();
    _chartController.dispose();
    _fullscreenFocus.dispose();
    super.dispose();
  }

  void _onSearchText() {
    final text = _searchCtrl.text.trim();
    if (!mounted || text == _searched) return;
    _searched = text;
    context.read<MarketSearchBloc>().add(
      text.isEmpty
          ? const MarketSearchCleared()
          : MarketSearchQueryChanged(text),
    );
  }

  void _selectSymbol(BuildContext context, String raw) {
    final clean = raw.trim().toUpperCase();
    if (clean.isEmpty) return;
    _searchCtrl.clear();
    _hoveredBarNotifier.value = null;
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
  Widget build(BuildContext context) =>
      CntArrangeHost(surface: marketSurface, child: _content(context));
}

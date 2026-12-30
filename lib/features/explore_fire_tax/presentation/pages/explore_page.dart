import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_combobox.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_market_data.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_route.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_range_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_listings.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/compare_securities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/asset_comparison.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_filters.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_screener.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/opening_line.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/technical_indicators_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'explore_page_screener.dart';
part 'explore_page_funds.dart';
part 'explore_page_catalog_field.dart';
part 'explore_page_comparison.dart';
part 'explore_page_comparison_cards.dart';
part 'explore_page_comparison_metrics.dart';
part 'explore_page_alerts.dart';
part 'explore_page_headers.dart';
part 'explore_page_selection.dart';

enum _ExploreSubTab { buscador, fiis, comparador, alertas }

/// Explorar ativos: busca e filtros, fundos imobiliários, comparador e alertas
/// de preço, com as abas presas ao topo.
class ExplorePage extends StatelessWidget {
  const ExplorePage({
    super.key,
    this.initialTab,
    this.initialTicker,
    this.createCatalog = ScreenFactory.exploreCatalogBloc,
    this.createComparison = ScreenFactory.exploreComparisonBloc,
  });

  final String? initialTab;
  final String? initialTicker;

  /// O catálogo de componentes passa os seus, sem rede.
  final ExploreCatalogBloc Function() createCatalog;
  final ExploreComparisonBloc Function() createComparison;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => createCatalog()),
        BlocProvider(
          create: (context) => createComparison()
            ..add(
              ComparisonCatalogChanged(
                context.read<ExploreCatalogBloc>().state.allCatalogItems,
              ),
            ),
        ),
      ],
      child: BlocListener<ExploreCatalogBloc, ExploreState>(
        listenWhen: (before, after) =>
            !identical(before.allCatalogItems, after.allCatalogItems),
        listener: (context, state) => context.read<ExploreComparisonBloc>().add(
          ComparisonCatalogChanged(state.allCatalogItems),
        ),
        child: _ExploreView(
          initialTab: initialTab,
          initialTicker: initialTicker,
        ),
      ),
    );
  }
}

class _ExploreView extends StatefulWidget {
  const _ExploreView({this.initialTab, this.initialTicker});

  final String? initialTab;
  final String? initialTicker;

  @override
  State<_ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends VisibleFilterState<_ExploreView> {
  void _updateView(VoidCallback update) {
    if (mounted) setState(update);
  }

  String? _selectedMetric;
  bool _showMissing = false;
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _alertTickerCtrl = TextEditingController();
  double? _alertPrice;

  _ExploreSubTab _tab = _ExploreSubTab.buscador;
  AlertRuleType _alertRuleType = AlertRuleType.belowPrice;
  String _fiiSegmentFilter = 'Todos';
  MarketColumn _sort = MarketColumn.dy;
  bool _sortAsc = false;

  final _alertTickerFocus = FocusNode();
  final _alertPriceFocus = FocusNode();
  bool _showAlertErrors = false;

  /// De onde veio o erro dos alertas. Nenhum dos dois é falha de carga.
  bool _saveFailed = false, _deleteFailed = false;
  String? _deletingAlert;

  bool get _invalidTicker {
    final value = _alertTickerCtrl.text.trim();
    return value.isEmpty || value.contains(RegExp(r'\s'));
  }

  String? _pendingAlert;
  String _fundQuery = '';
  final _fundSearch = TextEditingController();
  final _scroll = ScrollController();
  final _offsets = <_ExploreSubTab, double>{};
  @override
  bool get filterVisible => screenVisible && _tab == _ExploreSubTab.fiis;

  void _switchTab(_ExploreSubTab next) {
    FocusScope.of(context).unfocus();
    if (_scroll.hasClients) _offsets[_tab] = _scroll.offset;
    setState(() => _tab = next);
    visibilityChanged();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients || _tab != next) return;
      _scroll.jumpTo(
        (_offsets[next] ?? 0.0).clamp(0.0, _scroll.position.maxScrollExtent),
      );
    });
  }

  void _prepareAlert(String ticker) {
    _alertTickerCtrl.text = ticker;
    _alertPrice = null;
    setState(() {
      _showAlertErrors = false;
      _offsets.remove(_ExploreSubTab.alertas);
    });
    _switchTab(_ExploreSubTab.alertas);
  }

  void _detail(Security s) {
    final owned = context
        .read<PortfolioFeed>()
        .state
        .snapshot
        .assets
        .where(
          (a) =>
              a.ticker.toUpperCase() == s.ticker.toUpperCase() &&
              a.assetClass == s.assetClass,
        )
        .firstOrNull;
    final now = DateTime.now();
    final asset =
        owned ??
        PortfolioAssetEntity(
          id: 'explore_${s.ticker}',
          ownerId: 'explore',
          ticker: s.ticker,
          name: s.name,
          assetClass: s.assetClass,
          sector: s.sector,
          currency: s.assetClass == AssetClass.stocksEua
              ? CurrencyCode.usd
              : CurrencyCode.brl,
          quantity: 0,
          avgPrice: 0,
          currentPrice: s.metric(ScreenerMetric.price) ?? 0,
          fxRate: 0,
          balanceBrl: 0,
          investedBrl: 0,
          dy12m: s.metric(ScreenerMetric.dy),
          createdAt: now,
          updatedAt: now,
        );
    final desktop =
        MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;
    final pane = Builder(
      builder: (inner) => inner.read<AssetDestinations>().details(
        asset: asset,
        marketOnly: owned == null,
        embedInDrawer: desktop,
        showBackHeader: !desktop,
        onAlert: () {
          Navigator.pop(inner);
          _prepareAlert(s.ticker);
        },
        onChart: () {
          Navigator.pop(inner);
          context.go(
            '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(s.ticker)}',
          );
        },
      ),
    );
    if (desktop) {
      showCntRightDrawer<void>(
        context: context,
        title: s.ticker,
        subtitle: s.name == s.ticker ? s.assetClass.label : s.name,
        scrollBody: false,
        body: pane,
      );
    } else {
      Navigator.push(
        context,
        CntPageRoute<void>(
          builder: (ctx) => Scaffold(
            backgroundColor: ctx.cnt.canvas,
            body: SafeArea(child: pane),
          ),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _applyQueryParams(widget.initialTab, widget.initialTicker, initial: true);
  }

  @override
  void didUpdateWidget(covariant _ExploreView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab ||
        oldWidget.initialTicker != widget.initialTicker) {
      _applyQueryParams(widget.initialTab, widget.initialTicker);
    }
  }

  void _applyQueryParams(
    String? rawTab,
    String? rawTicker, {
    bool initial = false,
  }) {
    final tabKey = rawTab?.trim().toLowerCase();
    final ticker = rawTicker?.trim().toUpperCase();

    void apply() {
      if (tabKey != null) {
        _tab = switch (tabKey) {
          'alertas' => _ExploreSubTab.alertas,
          'comparador' => _ExploreSubTab.comparador,
          'fiis' => _ExploreSubTab.fiis,
          'buscador' => _ExploreSubTab.buscador,
          _ => _tab,
        };
      }
      if (ticker != null && ticker.isNotEmpty) {
        if (_tab == _ExploreSubTab.alertas) {
          _alertTickerCtrl.text = ticker;
        } else if (_tab == _ExploreSubTab.buscador) {
          _searchCtrl.text = ticker;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _searchCtrl.text == ticker) {
              context.read<ExploreCatalogBloc>().add(
                CatalogRequested(query: ticker),
              );
            }
          });
        }
      }
    }

    if (initial) {
      apply();
    } else {
      setState(apply);
    }

    if (_tab == _ExploreSubTab.fiis) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<ExploreCatalogBloc>().add(FundsRequested());
      });
    }

    if (ticker != null &&
        ticker.isNotEmpty &&
        _tab == _ExploreSubTab.comparador) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (!context
            .read<ExploreComparisonBloc>()
            .state
            .compareTickers
            .contains(ticker)) {
          _toggle(ticker);
        }
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _fundSearch.dispose();
    _searchCtrl.dispose();
    _alertTickerCtrl.dispose();
    _alertTickerFocus.dispose();
    _alertPriceFocus.dispose();
    super.dispose();
  }

  void _toggleSort(MarketColumn column) => setState(() {
    _sortAsc = _sort == column ? !_sortAsc : column.startsAscending;
    _sort = column;
  });

  /// O que o catálogo carregado não tem, uma nova busca pode trazer.
  void _searchCatalog(String text) {
    _searchCtrl.text = text;
    context.read<ExploreCatalogBloc>().add(CatalogRequested(query: text));
    _switchTab(_ExploreSubTab.buscador);
  }

  /// Repete a consulta da aba aberta.
  void _retry() {
    final catalog = context.read<ExploreCatalogBloc>();
    switch (_tab) {
      case _ExploreSubTab.buscador || _ExploreSubTab.comparador:
        catalog.add(const CatalogRequested());
      case _ExploreSubTab.fiis:
        catalog.add(const FundsRequested());
      case _ExploreSubTab.alertas:
        _reloadAlerts();
    }
  }

  Widget _page(BuildContext context, ExploreState state) =>
      BlocBuilder<ExploreComparisonBloc, ComparisonState>(
        builder: (context, comparison) {
          final tickers = comparison.compareTickers;
          final listing =
              _tab == _ExploreSubTab.buscador || _tab == _ExploreSubTab.fiis;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: CntPageScaffold(
                  controller: _scroll,
                  notice: CntOfflineNotice(onRetry: _retry),
                  tabs: _ExploreTabs(
                    selected: _tab,
                    onChanged: _switchTab,
                    comparedCount: tickers.length,
                  ),
                  body: [_section(context, state, comparison)],
                ),
              ),
              if (listing && tickers.isNotEmpty)
                _ComparisonTray(
                  comparison: comparison,
                  onClear: () => context.read<ExploreComparisonBloc>().add(
                    ComparisonSelectionChanged(const []),
                  ),
                  onOpen: () => _switchTab(_ExploreSubTab.comparador),
                ),
            ],
          );
        },
      );

  /// As duas listas continuam montadas: a página e a ordem não se perdem ao
  /// trocar de aba.
  Widget _section(
    BuildContext context,
    ExploreState state,
    ComparisonState comparison,
  ) {
    final tickers = comparison.compareTickers;
    Widget kept(_ExploreSubTab tab, Widget child) => Offstage(
      offstage: _tab != tab,
      child: TickerMode(enabled: _tab == tab, child: child),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        kept(
          _ExploreSubTab.buscador,
          _buildScreenerTab(context, state, tickers),
        ),
        if (_tab == _ExploreSubTab.fiis || state.fiiItems.isNotEmpty)
          kept(_ExploreSubTab.fiis, _buildFiisTab(context, state, tickers)),
        if (_tab == _ExploreSubTab.comparador)
          _ComparisonTab(
            state: state,
            comparison: comparison,
            showMissing: _showMissing,
            onToggleMissing: () =>
                _updateView(() => _showMissing = !_showMissing),
            initialMetric: _selectedMetric,
            onMetricChanged: (label) => _selectedMetric = label,
            onToggle: _toggle,
            onDetail: _detail,
            onSearchCatalog: _searchCatalog,
          ),
        if (_tab == _ExploreSubTab.alertas)
          BlocBuilder<PriceAlertsBloc, PriceAlertsState>(
            builder: (context, alerts) =>
                _buildAlertsTab(context, state, alerts),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<PriceAlertsBloc, PriceAlertsState>(
        listenWhen: (prev, next) => prev.saving && !next.saving,
        listener: (ctx, next) {
          if (_pendingAlert == null) return;
          if (next.savedId == _pendingAlert) {
            _alertTickerCtrl.clear();
            _alertPrice = null;
            ScaffoldMessenger.of(ctx).showSnackBar(
              cntSnackBar('Alerta salvo.', type: CntNoticeType.success),
            );
          }
          setState(() {
            _saveFailed = next.savedId != _pendingAlert;
            _pendingAlert = null;
          });
        },
        child: BlocListener<PriceAlertsBloc, PriceAlertsState>(
          listenWhen: (prev, next) =>
              prev.errorMessage != next.errorMessage ||
              prev.alerts != next.alerts,
          listener: (_, next) => _traceAlertError(next),
          child: BlocBuilder<ExploreCatalogBloc, ExploreState>(builder: _page),
        ),
      );
}

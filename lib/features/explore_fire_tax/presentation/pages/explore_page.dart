import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import '../widgets/asset_comparison.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/overview_targets.dart'
    show parseContribution;
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';

import '../widgets/explore_filters.dart';

import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_screener.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'explore_page_screener.dart';
part 'explore_page_funds.dart';
part 'explore_page_asset_picker.dart';
part 'explore_page_comparison.dart';
part 'explore_page_comparison_cards.dart';
part 'explore_page_comparison_metrics.dart';
part 'explore_page_alerts.dart';
part 'explore_page_headers.dart';
part 'explore_page_selection.dart';

enum _ExploreSubTab { buscador, fiis, comparador, alertas }

enum _SortColumn { ticker, price, pvp, dy }

/// Explorar Mercado (`explorar`) aligned 1:1 with `ExplorarView.tsx` (Onda 4):
/// - Full-width left-aligned Screener & FIIs tables with explicit clickable sort headers
/// - Full-width Comparador table + comparative yield/ROE bar chart
/// - Clean Alertas form with fixed labels and zero field truncation
class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key, this.initialTab, this.initialTicker});

  final String? initialTab;
  final String? initialTicker;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ScreenFactory.exploreCatalogBloc()),
        BlocProvider(
          create: (context) => ScreenFactory.exploreComparisonBloc()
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
  final TextEditingController _alertPriceCtrl = TextEditingController();

  _ExploreSubTab _tab = _ExploreSubTab.buscador;
  AlertRuleType _alertRuleType = AlertRuleType.belowPrice;
  String _fiiSegmentFilter = 'Todos';
  _SortColumn _sortColumn = _SortColumn.dy;
  bool _sortAsc = false;

  final _alertTickerFocus = FocusNode();
  final _alertPriceFocus = FocusNode();
  bool _showAlertErrors = false;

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
    _alertPriceCtrl.clear();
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
    final desktop = MediaQuery.sizeOf(context).width >= 768;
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
        width: 520,
        scrollBody: false,
        body: pane,
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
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
    _alertPriceCtrl.dispose();
    super.dispose();
  }

  void _toggleSort(_SortColumn col) {
    setState(() {
      if (_sortColumn == col) {
        _sortAsc = !_sortAsc;
      } else {
        _sortColumn = col;
        _sortAsc = col == _SortColumn.ticker || col == _SortColumn.pvp;
      }
    });
  }

  List<ScreenerSecurityEntity> _sorted(List<ScreenerSecurityEntity> raw) {
    final copy = List<ScreenerSecurityEntity>.from(raw);
    copy.sort((a, b) {
      return [
        MarketColumn.ticker,
        MarketColumn.price,
        MarketColumn.pvp,
        MarketColumn.dy,
      ][_sortColumn.index].compare(a, b, _sortAsc);
    });
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    final tickers = context.select<ExploreComparisonBloc, List<String>>(
      (bloc) => bloc.state.compareTickers,
    );

    return BlocListener<PriceAlertsBloc, PriceAlertsState>(
      listenWhen: (prev, next) => prev.saving && !next.saving,
      listener: (ctx, next) {
        if (_pendingAlert == null) return;
        if (next.savedId == _pendingAlert) {
          _alertTickerCtrl.clear();
          _alertPriceCtrl.clear();
          ScaffoldMessenger.of(ctx).showSnackBar(
            cntSnackBar('Alerta salvo.', type: CntNoticeType.success),
          );
        }
        setState(() => _pendingAlert = null);
      },
      child: BlocBuilder<ExploreCatalogBloc, ExploreState>(
        builder: (context, state) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isDesktopTable =
                  width >= 1100 &&
                  MediaQuery.textScalerOf(context).scale(14) <= 16;
              final pad = width >= 680 ? 24.0 : 16.0;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(pad, 10, pad, 0),
                    child: _ExploreTabs(
                      width: width,
                      selected: _tab,
                      onChanged: _switchTab,
                      comparedCount: tickers.length,
                    ),
                  ),
                  if (tickers.isNotEmpty &&
                      (_tab == _ExploreSubTab.buscador ||
                          _tab == _ExploreSubTab.fiis))
                    Padding(
                      padding: EdgeInsets.fromLTRB(pad, 10, pad, 0),
                      child: _ComparisonSelection(
                        tickers: tickers,
                        onRemove: _toggle,
                        onOpen: () => _switchTab(_ExploreSubTab.comparador),
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scroll,
                      padding: EdgeInsets.all(pad),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Offstage(
                            offstage: _tab != _ExploreSubTab.buscador,
                            child: TickerMode(
                              enabled: _tab == _ExploreSubTab.buscador,
                              child: _buildScreenerTab(context, state, tickers),
                            ),
                          ),
                          if (_tab == _ExploreSubTab.fiis ||
                              state.fiiItems.isNotEmpty)
                            Offstage(
                              offstage: _tab != _ExploreSubTab.fiis,
                              child: TickerMode(
                                enabled: _tab == _ExploreSubTab.fiis,
                                child: _buildFiisTab(
                                  context,
                                  state,
                                  tickers,
                                  isDesktopTable,
                                ),
                              ),
                            ),
                          if (_tab == _ExploreSubTab.comparador)
                            BlocBuilder<ExploreComparisonBloc, ComparisonState>(
                              builder: (context, comparison) => _ComparisonTab(
                                state: state,
                                comparison: comparison,
                                showMissing: _showMissing,
                                onToggleMissing: () => _updateView(
                                  () => _showMissing = !_showMissing,
                                ),
                                initialMetric: _selectedMetric,
                                onMetricChanged: (label) =>
                                    _selectedMetric = label,
                                onToggle: _toggle,
                                onDetail: _detail,
                                onChoose: _chooseAsset,
                              ),
                            ),
                          if (_tab == _ExploreSubTab.alertas)
                            BlocBuilder<PriceAlertsBloc, PriceAlertsState>(
                              builder: _buildAlertsTab,
                            ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

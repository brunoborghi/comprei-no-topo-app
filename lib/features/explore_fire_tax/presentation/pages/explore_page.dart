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

enum _ExploreSubTab { buscador, fiis, comparador, alertas }

enum _SortColumn { ticker, price, pvp, dy }

/// Explorar Mercado (`explorar`) aligned 1:1 with `ExplorarView.tsx` (Onda 4):
/// - Full-width left-aligned Screener & FIIs tables with explicit clickable sort headers
/// - Full-width Comparador table + comparative DY/ROE bar chart
/// - Clean Alertas form with fixed labels and zero field truncation
class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key, this.initialTab, this.initialTicker});

  final String? initialTab;
  final String? initialTicker;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ExploreCatalogBloc>()),
        BlocProvider(
          create: (context) => getIt<ExploreComparisonBloc>()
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
    final alertsState = context.watch<PriceAlertsBloc>().state;
    final alertsBadge = alertsState.triggeredCount > 0
        ? alertsState.triggeredCount
        : alertsState.alerts.length;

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
          final comparison = context.watch<ExploreComparisonBloc>().state;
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
                    child: CntUnderlineTabs<_ExploreSubTab>(
                      expand: false,
                      wrap: false,
                      selected: _tab,
                      onChanged: (t) {
                        _switchTab(t);
                        if (t == _ExploreSubTab.fiis &&
                            state.fiiItems.isEmpty &&
                            state.fiiStatus.isEmpty &&
                            !state.loadingFiis) {
                          context.read<ExploreCatalogBloc>().add(
                            FundsRequested(),
                          );
                        }
                      },
                      items: [
                        (
                          id: _ExploreSubTab.buscador,
                          label: width < 768 ? 'Buscar' : 'Buscar ativos',
                          count: null,
                        ),
                        (
                          id: _ExploreSubTab.fiis,
                          label: width < 768 ? 'FIIs' : 'Fundos Imobiliários',
                          count: null,
                        ),
                        (
                          id: _ExploreSubTab.comparador,
                          label: width < 768 ? 'Comparar' : 'Comparador',
                          count: comparison.compareTickers.length,
                        ),
                        (
                          id: _ExploreSubTab.alertas,
                          label: width < 768 ? 'Alertas' : 'Alertas de Preço',
                          count: alertsBadge,
                        ),
                      ],
                    ),
                  ),
                  if (comparison.compareTickers.isNotEmpty &&
                      (_tab == _ExploreSubTab.buscador ||
                          _tab == _ExploreSubTab.fiis))
                    Padding(
                      padding: EdgeInsets.fromLTRB(pad, 10, pad, 0),
                      child: _ComparisonSelection(
                        tickers: comparison.compareTickers,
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
                              child: _buildScreenerTab(
                                context,
                                state,
                                comparison,
                              ),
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
                                  comparison,
                                  isDesktopTable,
                                ),
                              ),
                            ),
                          if (_tab == _ExploreSubTab.comparador)
                            _buildComparatorTab(context, state, comparison),
                          if (_tab == _ExploreSubTab.alertas)
                            _buildAlertsTab(context, alertsState),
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

  void _toggle(String ticker) =>
      context.read<ExploreComparisonBloc>().add(ComparisonToggled(ticker));

  Widget _buildScreenerTab(
    BuildContext context,
    ExploreState state,
    ComparisonState comparison,
  ) {
    final catalog = context.read<ExploreCatalogBloc>();
    void clear() {
      _searchCtrl.clear();
      catalog.add(
        CatalogRequested(
          clearClass: true,
          query: '',
          minDy: 0,
          maxPvp: 50,
          maxPl: 50,
          minRoe: 0,
        ),
      );
    }

    return ExploreScreener(
      query: state.query,
      items: state.filteredItems,
      loading: state.isLoading,
      failed: state.errorMessage != null,
      filterKey:
          '${state.selectedClass}|${state.query}|${state.minDy}|${state.maxPvp}|${state.maxPl}|${state.minRoe}',
      compared: comparison.compareTickers,
      hasMore: state.catalogStatus == 'continue',
      onLoadMore: () => catalog.add(const CatalogRequested(append: true)),
      onRetry: () => catalog.add(const CatalogRequested()),
      onClear: state.hasCriteria || state.query.isNotEmpty ? clear : null,
      onVisible: (visible) => catalog.add(VisibleProfilesRequested(visible)),
      onDetail: _detail,
      onCompare: (asset) => _toggle(asset.ticker),
      onChart: (asset) => context.go(
        '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(asset.ticker)}',
      ),
      onRecord: (asset) => context.read<AssetDestinations>().compose(
        context,
        initialTicker: asset.ticker,
        initialAssetClass: asset.assetClass,
      ),
      onAlert: (asset) => _prepareAlert(asset.ticker),
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExploreFilters(
            controller: _searchCtrl,
            applied: state,
            onSearch: (q) => catalog.add(CatalogRequested(query: q)),
            onApply: (next) {
              final changed = next.selectedClass != state.selectedClass;
              catalog.add(
                CatalogRequested(
                  assetClass: changed ? next.selectedClass : null,
                  clearClass: changed && next.selectedClass == null,
                  query: next.query == state.query ? null : next.query,
                  minDy: next.minDy,
                  maxPvp: next.maxPvp,
                  maxPl: next.maxPl,
                  minRoe: next.minRoe,
                ),
              );
            },
          ),
          if (state.catalogStatus == "continue")
            const Text('Resultados parciais. Há mais ativos para carregar.'),
          if (state.catalogStatus == "partial")
            const Text("Catálogo parcial · refine a busca"),
          if (state.catalogStatus == "expired")
            const Text("A revisão expirou. Atualize a consulta."),
        ],
      ),
    );
  }

  Widget _buildFiisTab(
    BuildContext context,
    ExploreState state,
    ComparisonState comparison,
    bool isDesktopTable,
  ) {
    final c = context.cnt;
    final t = context.cntText;
    final catalog = context.read<ExploreCatalogBloc>();
    final allFiis = state.fiiItems;
    final hasVacancy = allFiis.any((s) => s.vacancyPct != null);
    final hasCapRate = allFiis.any((s) => s.capRatePct != null);
    final segments =
        allFiis
            .map((s) => s.fiiSegment)
            .whereType<String>()
            .where((s) => s.isNotEmpty && s != 'Todos')
            .toSet()
            .toList()
          ..sort();
    final selected = segments.contains(_fiiSegmentFilter)
        ? _fiiSegmentFilter
        : 'Todos';
    final q = _fundQuery.trim().toLowerCase();
    final fiis = _sorted(
      allFiis
          .where(
            (s) =>
                (selected == 'Todos' || s.fiiSegment == selected) &&
                [
                  s.ticker,
                  s.name,
                  s.sector,
                ].any((v) => v.toLowerCase().contains(q)),
          )
          .toList(),
    );
    return CntSectionCard(
      embedded: true,
      title: 'Radar de Fundos Imobiliários (FIIs)',
      subtitle: state.loadingFiis && allFiis.isEmpty
          ? 'Buscando fundos…'
          : state.failedFiis && allFiis.isEmpty
          ? 'Consulta indisponível'
          : '${fiis.length == allFiis.length ? "FIIs carregados: ${allFiis.length}" : "${fiis.length} resultados entre ${allFiis.length} FIIs carregados"}${state.fiiStatus == "end" ? " · classificação desconhecida: ${state.fiiUnknown}" : " · consulta parcial"} · N/D indica dado indisponível.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _fundSearch,
            onChanged: (value) {
              setState(() => _fundQuery = value);
              debounceFilter(const Duration(milliseconds: 350), () {
                if (mounted) catalog.add(FundsRequested(search: value));
              });
            },
            decoration: cntSearchDecoration(
              context,
              hintText: 'Ticker ou nome do fundo',
              suffixIcon: q.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpar busca',
                      onPressed: () {
                        cancelFilter();
                        _fundSearch.clear();
                        catalog.add(FundsRequested(search: ''));
                        setState(() => _fundQuery = '');
                      },
                      icon: const Icon(LucideIcons.x, size: 18),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (segments.isNotEmpty)
                CntFilterMenu<String>(
                  tooltip: 'Filtrar por setor',
                  icon: LucideIcons.layers,
                  active: selected != 'Todos',
                  selected: selected,
                  options: {
                    'Todos': 'Todos os setores',
                    for (final seg in segments) seg: seg,
                  },
                  onSelected: (value) =>
                      setState(() => _fiiSegmentFilter = value),
                ),
              if (!isDesktopTable) ...[
                CntFilterMenu<_SortColumn>(
                  tooltip: 'Ordenar fundos',
                  selected: _sortColumn,
                  options: {
                    for (final col in _SortColumn.values)
                      col: ['Ativo', 'Preço', 'P/VP', 'DY 12M'][col.index],
                  },
                  onSelected: (col) {
                    if (col != _sortColumn) _toggleSort(col);
                  },
                ),
                IconButton(
                  tooltip: _sortAsc ? 'Ordem crescente' : 'Ordem decrescente',
                  onPressed: () => _toggleSort(_sortColumn),
                  icon: Icon(
                    _sortAsc ? LucideIcons.arrowUp : LucideIcons.arrowDown,
                    size: 18,
                  ),
                ),
              ],
              IconButton(
                tooltip: 'Atualizar fundos',
                onPressed: state.loadingFiis
                    ? null
                    : () => catalog.add(const FundsRequested()),
                icon: const Icon(LucideIcons.refreshCw, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (state.fiiStatus == "expired")
            const Text("A revisão expirou. Atualize os fundos."),
          if (state.failedFiis)
            CntLoadFailure(
              subject: 'os fundos',
              stale: allFiis.isNotEmpty,
              onRetry: () => catalog.add(const FundsRequested()),
            ),
          if (state.loadingFiis && allFiis.isNotEmpty) const CntRefreshMark(),
          if (state.loadingFiis && allFiis.isEmpty && !isDesktopTable)
            const CntAreaSkeleton(
              rows: 3,
              area: SkeletonArea.explore,
              label: 'Carregando FIIs',
            )
          else if (allFiis.isEmpty && state.failedFiis)
            const SizedBox.shrink()
          else if (fiis.isEmpty && state.fiiStatus == "partial")
            const Text(
              "Consulta parcial. Refine a busca para verificar outros fundos.",
            )
          else if (fiis.isEmpty && state.fiiStatus == "continue")
            const Text(
              "Sem correspondência no recorte carregado. Há mais páginas.",
            )
          else if (fiis.isEmpty && !state.loadingFiis)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Text(
                    allFiis.isEmpty
                        ? 'Nenhum fundo disponível.'
                        : 'Nenhum fundo corresponde à pesquisa.',
                    style: t.bodySemiBold,
                  ),
                  if (allFiis.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        cancelFilter();
                        _fundSearch.clear();
                        catalog.add(FundsRequested(search: ''));
                        setState(() {
                          _fiiSegmentFilter = 'Todos';
                          _fundQuery = '';
                        });
                      },
                      child: const Text('Mostrar todos'),
                    ),
                ],
              ),
            )
          else if (isDesktopTable) ...[
            _buildTableHeader(
              context,
              columns: [
                (
                  flex: 4,
                  label: 'Fundo / segmento',
                  alignRight: false,
                  sort: _SortColumn.ticker,
                ),
                (
                  flex: 3,
                  label: 'Cotação',
                  alignRight: true,
                  sort: _SortColumn.price,
                ),
                (
                  flex: 2,
                  label: 'P/VP',
                  alignRight: true,
                  sort: _SortColumn.pvp,
                ),
                (
                  flex: 2,
                  label: 'DY 12M',
                  alignRight: true,
                  sort: _SortColumn.dy,
                ),
                if (hasVacancy)
                  (flex: 2, label: 'VACÂNCIA', alignRight: true, sort: null),
                if (hasCapRate)
                  (flex: 2, label: 'CAP RATE', alignRight: true, sort: null),
                (flex: 3, label: 'Últ. rend.', alignRight: true, sort: null),
                (flex: 3, label: 'Liquidez', alignRight: true, sort: null),
              ],
              trailingWidth: 196,
            ),
            if (state.loadingFiis && allFiis.isEmpty)
              CntAreaSkeleton.custom(
                label: 'Carregando FIIs',
                area: SkeletonArea.explore,
                child: Column(
                  children: [
                    for (var i = 0; i < 6; i++)
                      Container(
                        height: 72,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: c.borderSubtle),
                          ),
                        ),
                        child: Row(
                          children: [
                            for (final flex in [
                              4,
                              3,
                              2,
                              2,
                              if (hasVacancy) 2,
                              if (hasCapRate) 2,
                              3,
                              3,
                            ])
                              Expanded(
                                flex: flex,
                                child: const CntBone(.75, 14),
                              ),
                            const SizedBox(width: 196, child: CntBone(.85, 36)),
                          ],
                        ),
                      ),
                  ],
                ),
              )
            else
              CntPagedList<ScreenerSecurityEntity>(
                items: fiis,
                filterKey: (selected, q, _sortColumn, _sortAsc).toString(),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                onVisibleItems: (visible) =>
                    catalog.add(VisibleProfilesRequested(visible, funds: true)),
                itemBuilder: (_, fii, i) {
                  final compared = comparison.compareTickers.contains(
                    fii.ticker,
                  );
                  Widget number(String value, {int flex = 2}) => Expanded(
                    flex: flex,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: t.tableValue,
                      ),
                    ),
                  );
                  return CntDataRow(
                    index: i,
                    selected: compared,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: CntPressable(
                            onTap: () => _detail(fii),
                            borderRadius: CntRadius.controls,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Row(
                                children: [
                                  CntAssetMonogram(
                                    ticker: fii.ticker,
                                    accentColor: c.info,
                                    size: 32,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          fii.ticker,
                                          style: t.bodySemiBold.copyWith(
                                            color: c.primary,
                                          ),
                                        ),
                                        Tooltip(
                                          message: fii.name,
                                          child: Text(
                                            fii.fiiSegment ?? fii.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: t.micro,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        number(
                          fii.metric(ScreenerMetric.price) == null
                              ? 'N/D'
                              : AppFormatters.brl(fii.price),
                          flex: 3,
                        ),
                        number(
                          fii.metric(ScreenerMetric.pvp) == null
                              ? 'N/D'
                              : CntFormat.multiple(fii.pvp),
                        ),
                        number(
                          fii.metric(ScreenerMetric.dy) == null
                              ? 'N/D'
                              : CntFormat.percent(
                                  fii.dyPct,
                                  decimals: 1,
                                  showPlusSign: false,
                                ),
                        ),
                        if (hasVacancy)
                          number(
                            fii.vacancyPct == null
                                ? 'N/D'
                                : CntFormat.percent(
                                    fii.vacancyPct!,
                                    decimals: 1,
                                    showPlusSign: false,
                                  ),
                          ),
                        if (hasCapRate)
                          number(
                            fii.capRatePct == null
                                ? 'N/D'
                                : CntFormat.percent(
                                    fii.capRatePct!,
                                    decimals: 1,
                                    showPlusSign: false,
                                  ),
                          ),
                        number(
                          fii.lastDividendBrl == null
                              ? 'N/D'
                              : AppFormatters.brl(fii.lastDividendBrl!),
                          flex: 3,
                        ),
                        number(
                          fii.dailyLiquidityM == null
                              ? 'N/D'
                              : CntFormat.brlCompact(
                                  fii.dailyLiquidityM! * 1e6,
                                ),
                          flex: 3,
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 196,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              OutlinedButton(
                                onPressed:
                                    !compared &&
                                        comparison.compareTickers.length >= 4
                                    ? null
                                    : () => _toggle(fii.ticker),
                                child: Text(compared ? 'Remover' : 'Comparar'),
                              ),
                              IconButton(
                                tooltip: 'Lançar na carteira',
                                onPressed: () =>
                                    context.read<AssetDestinations>().compose(
                                      context,
                                      initialTicker: fii.ticker,
                                      initialAssetClass: fii.assetClass,
                                    ),
                                style: CntActionStyles.of(
                                  context,
                                  CntActionKind.shortcut,
                                ),
                                icon: const Icon(LucideIcons.plus),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ] else
            CntPagedList<ScreenerSecurityEntity>(
              items: fiis,
              filterKey: (selected, q, _sortColumn, _sortAsc).toString(),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onVisibleItems: (visible) =>
                  catalog.add(VisibleProfilesRequested(visible, funds: true)),
              itemBuilder: (_, fii, i) => _ScreenerMobileCard(
                sec: fii,
                isCompared: comparison.compareTickers.contains(fii.ticker),
                onOpen: () => _detail(fii),
                onToggleCompare:
                    comparison.compareTickers.length >= 4 &&
                        !comparison.compareTickers.contains(fii.ticker)
                    ? null
                    : () => _toggle(fii.ticker),
              ),
            ),
          if (state.fiiStatus == "continue")
            TextButton(
              onPressed: state.loadingFiis
                  ? null
                  : () => catalog.add(FundsRequested(append: true)),
              child: const Text("Carregar mais fundos"),
            ),
        ],
      ),
    );
  }

  Future<void> _chooseAsset(List<Security> pool) async {
    var search = '';
    final ticker = await showDialog<String>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (ctx, update) {
          final results = pool
              .where(
                (s) => [
                  s.ticker,
                  s.name,
                  s.sector,
                ].any((v) => v.toLowerCase().contains(search)),
              )
              .toList();
          return Dialog(
            insetPadding: const EdgeInsets.all(16),
            backgroundColor: ctx.cnt.card,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520, maxHeight: 570),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Adicionar à comparação',
                            style: ctx.cntText.sectionTitle,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Fechar',
                          onPressed: () => Navigator.pop(dialog),
                          icon: const Icon(LucideIcons.x, size: 18),
                        ),
                      ],
                    ),
                    TextField(
                      autofocus: true,
                      onChanged: (v) =>
                          update(() => search = v.trim().toLowerCase()),
                      decoration: cntSearchDecoration(
                        ctx,
                        hintText: 'Ticker, nome ou setor',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${results.length} disponíveis no catálogo carregado',
                      style: ctx.cntText.label,
                    ),
                    if (results.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'Tente outro ticker ou pesquise no Buscador.',
                        ),
                      ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: results.length,
                        itemBuilder: (_, i) {
                          final s = results[i];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(s.ticker),
                            subtitle: Text(
                              s.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(LucideIcons.plus, size: 18),
                            onTap: () => Navigator.pop(dialog, s.ticker),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    if (mounted && ticker != null) {
      _toggle(ticker);
    }
  }

  Widget _buildComparatorTab(
    BuildContext context,
    ExploreState state,
    ComparisonState comparison,
  ) {
    final c = context.cnt;
    final t = context.cntText;
    final catalog = context.read<ExploreCatalogBloc>();
    final items = comparison.compareSecurities;
    double? roe(ScreenerSecurityEntity s) =>
        comparison.ratios[s.ticker]?.roePct ?? s.metric(ScreenerMetric.roe);
    final sameCurrency =
        items.map((s) => s.assetClass == AssetClass.stocksEua).toSet().length ==
        1;
    String money(double v) => items.first.assetClass == AssetClass.stocksEua
        ? AppFormatters.usd(v)
        : AppFormatters.brl(v);
    final waitingForCatalog = state.isLoading && state.allCatalogItems.isEmpty;
    if (state.errorMessage != null && state.allCatalogItems.isEmpty) {
      return CntLoadFailure(
        subject: 'os ativos para comparação',
        onRetry: () => catalog.add(const CatalogRequested()),
      );
    }
    final chartItems = items
        .where((s) => s.metric(ScreenerMetric.dy) != null && roe(s) != null)
        .toList();
    final isMobile =
        MediaQuery.sizeOf(context).width < 1050 ||
        MediaQuery.textScalerOf(context).scale(14) > 16;

    final allMetrics = <_CompareMetricSpec>[
      _CompareMetricSpec(
        group: 'Mercado',
        label: 'Variação diária',
        extract: (s) => s.change,
        format: (v) => CntFormat.percent(v, showPlusSign: true),
      ),
      if (sameCurrency) ...[
        if (items.every(
          (s) =>
              s.assetClass == AssetClass.acoesBr ||
              s.assetClass == AssetClass.fiis,
        )) ...[
          _CompareMetricSpec(
            group: 'Mercado',
            label: 'Valor de mercado',
            extract: (s) => s.marketCapBi,
            format: (v) => 'R\$ ${CntFormat.decimal(v)} bi',
          ),
          _CompareMetricSpec(
            group: 'Mercado',
            label: 'Liquidez média financeira',
            extract: (s) => s.dailyLiquidityM,
            format: (v) => CntFormat.brlCompact(v * 1e6),
          ),
          _CompareMetricSpec(
            group: 'Proventos',
            label: 'Último provento por papel',
            extract: (s) => s.lastDividendBrl,
            format: (v) => AppFormatters.brl(v),
          ),
        ],
        _CompareMetricSpec(
          group: 'Mercado',
          label: 'Mínima em 52 semanas',
          extract: (s) => s.low52,
          format: money,
        ),
        _CompareMetricSpec(
          group: 'Mercado',
          label: 'Máxima em 52 semanas',
          extract: (s) => s.high52,
          format: money,
        ),
        _CompareMetricSpec(
          group: 'Fundamentos',
          label: 'Lucro por ação',
          extract: (s) => s.lpa,
          format: money,
        ),
        _CompareMetricSpec(
          group: 'Fundamentos',
          label: 'Valor patrimonial por ação',
          extract: (s) => s.vpa,
          format: money,
        ),
      ],
      _CompareMetricSpec(
        group: 'CVM',
        label: 'Margem EBITDA',
        extract: (s) => comparison.ratios[s.ticker]?.ebitdaMarginPct,
        format: (v) => CntFormat.percent(v, showPlusSign: false),
      ),
      _CompareMetricSpec(
        group: 'CVM',
        label: 'Liquidez corrente',
        extract: (s) => comparison.ratios[s.ticker]?.currentLiquidity,
        format: (v) => CntFormat.decimal(v),
      ),
      _CompareMetricSpec(
        group: 'Qualidade & Valuation',
        label: 'Score Fundamentalista (0–100)',
        higherIsBetter: true,
        extract: (s) =>
            [
              ScreenerMetric.pl,
              ScreenerMetric.pvp,
              ScreenerMetric.dy,
              ScreenerMetric.roe,
            ].every((m) => s.metric(m) != null)
            ? s.fundamentalScore?.toDouble()
            : null,
        format: (v) => '${v.round()} pts',
      ),
      _CompareMetricSpec(
        group: 'Qualidade & Valuation',
        label: 'Margem Preço Teto Bazin (6%)',
        higherIsBetter: true,
        extract: (s) => s.bazinMarginPct,
        format: (v) =>
            '${v > 0 ? '+' : ''}${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Qualidade & Valuation',
        label: 'Margem Valor Justo Graham',
        higherIsBetter: true,
        extract: (s) => s.grahamMarginPct,
        format: (v) =>
            '${v > 0 ? '+' : ''}${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Múltiplos',
        label: 'P/L',
        higherIsBetter: false,
        extract: (s) => s.metric(ScreenerMetric.pl),
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}x',
      ),
      _CompareMetricSpec(
        group: 'Múltiplos',
        label: 'P/VP',
        higherIsBetter: false,
        extract: (s) => s.metric(ScreenerMetric.pvp),
        format: (v) => '${CntFormat.decimal(v, decimals: 2)}x',
      ),
      _CompareMetricSpec(
        group: 'Múltiplos',
        label: 'EV / EBITDA',
        higherIsBetter: false,
        extract: (s) => s.evEbitda,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}x',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'Dividend Yield (12m)',
        higherIsBetter: true,
        extract: (s) => s.metric(ScreenerMetric.dy),
        format: (v) => '${CntFormat.decimal(v, decimals: 2)}%',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'ROE',
        higherIsBetter: true,
        extract: roe,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'ROIC',
        higherIsBetter: true,
        extract: (s) => s.roicPct ?? comparison.ratios[s.ticker]?.roicPct,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'Margem Líquida',
        higherIsBetter: true,
        extract: (s) =>
            s.netMarginPct ?? comparison.ratios[s.ticker]?.netMarginPct,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Endividamento & Crescimento',
        label: 'Dívida Líq. / EBITDA',
        higherIsBetter: false,
        extract: (s) =>
            s.debtEbitda ?? comparison.ratios[s.ticker]?.netDebtToEbitda,
        format: (v) => '${CntFormat.decimal(v, decimals: 2)}x',
      ),
      _CompareMetricSpec(
        group: 'Endividamento & Crescimento',
        label: 'CAGR Receitas (5a)',
        higherIsBetter: true,
        extract: (s) =>
            s.cagrRev5yPct ?? comparison.ratios[s.ticker]?.cagrRevenue5yPct,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Endividamento & Crescimento',
        label: 'CAGR Lucros (5a)',
        higherIsBetter: true,
        extract: (s) =>
            s.cagrNet5yPct ?? comparison.ratios[s.ticker]?.cagrNetIncome5yPct,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Risco',
        label: 'Volatilidade Anualizada',
        higherIsBetter: false,
        extract: (s) => null,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Risco',
        label: 'Beta vs IBOV',
        higherIsBetter: false,
        extract: (s) => null,
        format: (v) => CntFormat.decimal(v, decimals: 2),
      ),
    ];

    final available = allMetrics
        .where((m) => items.any((item) => m.extract(item) != null))
        .toSet();
    final metrics = [
      ...available,
      if (_showMissing) ...allMetrics.where((m) => !available.contains(m)),
    ];

    const fiscalLabels = {
      'ROE',
      'ROIC',
      'Margem Líquida',
      'Dívida Líq. / EBITDA',
      'CAGR Receitas (5a)',
      'CAGR Lucros (5a)',
      'Margem EBITDA',
      'Liquidez corrente',
    };
    String? fiscalPeriod(String label, ScreenerSecurityEntity item) {
      final ratios = comparison.ratios[item.ticker];
      // A fiscal year from CVM does not date a separate catalog value.
      final fromCvm = switch (label) {
        'ROE' => ratios?.roePct != null,
        'ROIC' => item.roicPct == null && ratios?.roicPct != null,
        'Margem Líquida' =>
          item.netMarginPct == null && ratios?.netMarginPct != null,
        'Dívida Líq. / EBITDA' =>
          item.debtEbitda == null && ratios?.netDebtToEbitda != null,
        'CAGR Receitas (5a)' =>
          item.cagrRev5yPct == null && ratios?.cagrRevenue5yPct != null,
        'CAGR Lucros (5a)' =>
          item.cagrNet5yPct == null && ratios?.cagrNetIncome5yPct != null,
        'Margem EBITDA' => ratios?.ebitdaMarginPct != null,
        'Liquidez corrente' => ratios?.currentLiquidity != null,
        _ => false,
      };
      return fromCvm && ratios?.fiscalYear != null
          ? 'Exercício ${ratios!.fiscalYear}'
          : null;
    }

    // Automatic win tally per ticker across all metrics
    final winCounts = <String, int>{for (final s in items) s.ticker: 0};
    final metricBestVal = <int, double?>{};
    if (items.length >= 2) {
      for (var mIdx = 0; mIdx < metrics.length; mIdx++) {
        final metric = metrics[mIdx];
        final valid = <({String ticker, double val})>[];
        for (final s in items) {
          final v = metric.extract(s);
          if (v != null &&
              (!(metric.label == "P/L" || metric.label == "P/VP") || v > 0)) {
            valid.add((ticker: s.ticker, val: v));
          }
        }
        final years = items
            .where((item) => metric.extract(item) != null)
            .map((item) => fiscalPeriod(metric.label, item))
            .toSet();
        if (metric.higherIsBetter == null ||
            valid.length < 2 ||
            items.map((e) => e.assetClass).toSet().length != 1 ||
            fiscalLabels.contains(metric.label) &&
                (years.length != 1 || years.contains(null))) {
          metricBestVal[mIdx] = null;
          continue;
        }
        double best = valid.first.val;
        for (final entry in valid.skip(1)) {
          if (metric.higherIsBetter! ? entry.val > best : entry.val < best) {
            best = entry.val;
          }
        }
        metricBestVal[mIdx] = best;
        for (final entry in valid) {
          if (entry.val == best) {
            winCounts[entry.ticker] = (winCounts[entry.ticker] ?? 0) + 1;
          }
        }
      }
    }

    final availableToAdd = state.allCatalogItems
        .where((s) => !comparison.compareTickers.contains(s.ticker))
        .toList(growable: false);

    ComparisonRow comparisonRow(int index) {
      final metric = metrics[index];
      final values = items.map(metric.extract).toList();
      return ComparisonRow(
        group: metric.group,
        label: metric.label,
        values: [
          for (final raw in values) raw == null ? 'N/D' : metric.format(raw),
        ],
        highlights: [
          for (final raw in values) raw != null && raw == metricBestVal[index],
        ],
        highlightLabel: metric.higherIsBetter == true ? 'Maior' : 'Menor',
        periods: [for (final item in items) fiscalPeriod(metric.label, item)],
      );
    }

    return CntSectionCard(
      embedded: true,
      title: 'Comparar até 4 ativos',
      subtitle: 'Destaques comparam valores da mesma classe. N/D indica dado indisponível. Sem data confirmada, o período fica em branco.',
      child: waitingForCatalog
          ? CntAreaSkeleton.custom(
              label: 'Carregando comparador',
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final ticker in comparison.compareTickers)
                    Container(
                      width: MediaQuery.sizeOf(context).width < 1050
                          ? double.infinity
                          : 228,
                      decoration: BoxDecoration(
                        color: c.elevated,
                        borderRadius: CntRadius.panels,
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ticker, style: t.bodySemiBold),
                          const SizedBox(height: 6),
                          const CntBone(.7, 12),
                          const SizedBox(height: 10),
                          const CntBone(.44, 18),
                        ],
                      ),
                    ),
                  if (comparison.compareTickers.length < 4)
                    const SizedBox(
                      width: 228,
                      height: 78,
                      child: Center(child: CntBone(.7, 36)),
                    ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final ticker in comparison.compareTickers.where(
                  (t) => !items.any((s) => s.ticker == t),
                ))
                  TextButton(
                    onPressed: () => _toggle(ticker),
                    child: Text('$ticker indisponível · Remover'),
                  ),
                if (state.isLoading) const CntRefreshMark(),
                if (state.errorMessage != null)
                  CntLoadFailure(
                    subject: 'o catálogo',
                    stale: true,
                    onRetry: () => catalog.add(const CatalogRequested()),
                  ),
                // Selected Asset Cards (Logo + Clickable Ticker + Win Counter + Remove X) + Add Picker
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final s in items)
                      () {
                        final classColor = c.assetClassColor(
                          s.assetClass.label,
                        );
                        final wins = winCounts[s.ticker] ?? 0;
                        final priceStr = s.metric(ScreenerMetric.price) == null
                            ? "N/D"
                            : s.assetClass == AssetClass.stocksEua
                            ? AppFormatters.usd(s.price)
                            : AppFormatters.brl(s.price);
                        return Container(
                          width: isMobile ? double.infinity : 228,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: c.elevated,
                            borderRadius: CntRadius.panels,
                            border: c.highContrast
                                ? Border.all(color: c.borderStrong)
                                : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CntAssetMonogram(
                                    ticker: s.ticker,
                                    accentColor: classColor,
                                    size: 34,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: CntPressable(
                                      borderRadius: BorderRadius.circular(6),
                                      haptic: CntHapticLevel.light,
                                      onTap: () => _detail(s),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            s.ticker,
                                            style: t.bodySemiBold.copyWith(
                                              color: c.primary,
                                            ),
                                          ),
                                          Text(
                                            s.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: t.micro,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  CntPressable(
                                    borderRadius: BorderRadius.circular(6),
                                    haptic: CntHapticLevel.selection,
                                    onTap: () => _toggle(s.ticker),
                                    child: Padding(
                                      padding: const EdgeInsets.all(15),
                                      child: Icon(
                                        LucideIcons.x,
                                        semanticLabel:
                                            "Remover ${s.ticker} da comparação",
                                        size: 14,
                                        color: c.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                children: [
                                  Text(
                                    priceStr,
                                    style: t.tableValue.copyWith(fontSize: 18),
                                  ),
                                  if (metricBestVal.values.any(
                                    (v) => v != null,
                                  ))
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: wins > 0
                                            ? c.positiveSoft
                                            : c.elevated,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (wins > 0) ...[
                                            Icon(
                                              LucideIcons.award,
                                              size: 11,
                                              color: c.positive,
                                            ),
                                            const SizedBox(width: 4),
                                          ],
                                          Text(
                                            '$wins ${wins == 1 ? 'destaque' : 'destaques'}',
                                            style: t.micro.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: wins > 0
                                                  ? c.positive
                                                  : c.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }(),
                    if (comparison.compareTickers.length < 4 &&
                        availableToAdd.isNotEmpty)
                      Container(
                        width: isMobile ? double.infinity : 228,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: c.fieldWell,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: c.borderSubtle),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '+ Adicionar ativo (${items.length}/4)',
                              style: t.micro,
                            ),
                            const SizedBox(height: 6),
                            OutlinedButton.icon(
                              onPressed: state.isLoading
                                  ? null
                                  : () => _chooseAsset(availableToAdd),
                              icon: const Icon(LucideIcons.search, size: 16),
                              label: Text(
                                state.isLoading
                                    ? 'Carregando catálogo…'
                                    : 'Escolher ticker...',
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                if (items.isEmpty)
                  Text(
                    'Adicione de 1 a 4 ativos para comparar. Pesquise por ticker, nome ou setor.',
                    style: t.label,
                  )
                else ...[
                  if (comparison.comparing) const CntRefreshMark(),
                  Text(
                    '${available.length} de ${allMetrics.length} indicadores com dados',
                    style: t.bodySemiBold,
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (available.length < allMetrics.length)
                        TextButton(
                          onPressed: () =>
                              setState(() => _showMissing = !_showMissing),
                          child: Text(
                            _showMissing
                                ? 'Ocultar indisponíveis'
                                : 'Mostrar indisponíveis',
                          ),
                        ),
                      TextButton(
                        onPressed: comparison.comparing
                            ? null
                            : () => context.read<ExploreComparisonBloc>().add(
                                const ComparisonRefreshed(),
                              ),
                        child: const Text('Atualizar indicadores'),
                      ),
                    ],
                  ),
                  if (!sameCurrency)
                    Text(
                      'Moedas diferentes. A comparação omite valores monetários.',
                      style: t.label,
                    ),
                  if (metrics.isNotEmpty)
                    AssetComparison(
                      tickers: [for (final item in items) item.ticker],
                      rows: [
                        for (var i = 0; i < metrics.length; i++)
                          comparisonRow(i),
                      ],
                      initialMetric: _selectedMetric,
                      onMetricChanged: (label) => _selectedMetric = label,
                    ),
                  const SizedBox(height: 20),
                  Text(
                    'Comparativo Visual — DY 12m vs ROE (%)',
                    style: t.bodySemiBold,
                  ),
                  const SizedBox(height: 8),
                  if (chartItems.length < 2 ||
                      chartItems.length != items.length)
                    Text(
                      'O gráfico exige pelo menos dois ativos com DY e ROE disponíveis.',
                      style: t.label,
                    ),
                  if (chartItems.length >= 2)
                    CntFundamentalsBarChart(
                      data: [
                        for (final s in chartItems)
                          FundamentalBarItem(
                            label: s.ticker,
                            primaryValue: s.dyPct,
                            secondaryValue: roe(s)!,
                          ),
                      ],
                      primaryLabel: 'DY 12m',
                      secondaryLabel: 'ROE',
                      valueSuffix: '%',
                      height: 200,
                    ),
                ],
              ],
            ),
    );
  }

  Widget _buildAlertsTab(BuildContext context, PriceAlertsState alertsState) {
    final c = context.cnt;
    final t = context.cntText;
    final bloc = context.read<PriceAlertsBloc>();
    final waitingForAlerts = alertsState.loading && alertsState.alerts.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntSectionCard(
          embedded: true,
          title: 'Criar alerta de preço',
          subtitle: 'Informe o ticker, a condição e o preço-alvo. O alerta não executa operações.',
          child: LayoutBuilder(
            builder: (ctx, box) {
              final isCompact =
                  box.maxWidth < MediaQuery.textScalerOf(context).scale(810);
              final tickerField = SizedBox(
                width: isCompact ? double.infinity : 170,
                child: CntFieldWell(
                  label: 'Ticker',
                  enabled: !alertsState.saving,
                  errorText: _showAlertErrors && _invalidTicker
                      ? 'Informe um ticker sem espaços.'
                      : null,
                  child: TextField(
                    focusNode: _alertTickerFocus,
                    textInputAction: TextInputAction.next,
                    controller: _alertTickerCtrl,
                    onChanged: (_) {
                      if (_showAlertErrors) setState(() {});
                    },
                    enabled: !alertsState.saving,
                    textCapitalization: TextCapitalization.characters,
                    style: t.bodySemiBold,
                    decoration: CntFieldWell.innerDecoration(
                      context,
                      hintText: 'Ex.: ITUB4',
                    ),
                  ),
                ),
              );
              final ruleField = SizedBox(
                width: isCompact ? double.infinity : 250,
                child: CntFieldWell(
                  label: 'Condição do gatilho',
                  padding: EdgeInsets.zero,
                  child: CntDropdown<AlertRuleType>(
                    value: _alertRuleType,
                    items: const [
                      DropdownMenuItem(
                        value: AlertRuleType.belowPrice,
                        child: Text('Preço cair para ou abaixo de'),
                      ),
                      DropdownMenuItem(
                        value: AlertRuleType.abovePrice,
                        child: Text('Preço subir para ou acima de'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        CntHaptics.selection();
                        setState(() => _alertRuleType = v);
                      }
                    },
                  ),
                ),
              );
              final priceField = SizedBox(
                width: isCompact ? double.infinity : 200,
                child: CntFieldWell(
                  label: 'Preço-alvo',
                  enabled: !alertsState.saving,
                  errorText:
                      _showAlertErrors &&
                          (parseContribution(_alertPriceCtrl.text.trim()) ??
                                  0) <=
                              0
                      ? 'Informe um preço maior que zero, como 30,50.'
                      : null,
                  prefixText: 'R\$',
                  child: TextField(
                    controller: _alertPriceCtrl,
                    focusNode: _alertPriceFocus,
                    onChanged: (_) {
                      if (_showAlertErrors) setState(() {});
                    },
                    enabled: !alertsState.saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    style: t.tableValue,
                    decoration: CntFieldWell.innerDecoration(
                      context,
                      hintText: '30,00',
                    ),
                  ),
                ),
              );
              final submitBtn = FilledButton.icon(
                onPressed: alertsState.saving
                    ? null
                    : () {
                        final ticker = _alertTickerCtrl.text
                            .trim()
                            .toUpperCase();
                        final target = parseContribution(
                          _alertPriceCtrl.text.trim(),
                        );
                        if (_invalidTicker || target == null || target <= 0) {
                          setState(() => _showAlertErrors = true);
                          focusInvalidField(
                            _invalidTicker
                                ? _alertTickerFocus
                                : _alertPriceFocus,
                          );
                          return;
                        }
                        setState(() => _showAlertErrors = false);
                        CntHaptics.medium();
                        final now = DateTime.now();
                        _pendingAlert = 'alert-${now.microsecondsSinceEpoch}';
                        bloc.add(
                          PriceAlertSaved(
                            PriceAlertEntity(
                              id: _pendingAlert!,
                              ownerId: alertsState.ownerId,
                              ticker: ticker,
                              ruleType: _alertRuleType,
                              targetValue: target,
                              note: '',
                              active: true,
                              createdAt: now,
                              updatedAt: now,
                            ),
                          ),
                        );
                      },
                icon: const Icon(LucideIcons.bellPlus, size: 15),
                label: Text(alertsState.saving ? 'Salvando…' : 'Criar alerta'),
              );
              if (isCompact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    tickerField,
                    const SizedBox(height: 12),
                    ruleField,
                    const SizedBox(height: 12),
                    priceField,
                    const SizedBox(height: 14),
                    submitBtn,
                  ],
                );
              }
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  tickerField,
                  ruleField,
                  priceField,
                  Padding(
                    padding: EdgeInsets.only(
                      top: MediaQuery.textScalerOf(context).scale(26),
                    ),
                    child: submitBtn,
                  ),
                ],
              );
            },
          ),
        ),
        if (alertsState.errorMessage != null)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(alertsState.errorMessage!),
              TextButton(
                onPressed: () => bloc.add(
                  PriceAlertsSubscriptionRequested(
                    ownerId: alertsState.ownerId,
                    isAuthenticated: alertsState.isAuthenticated,
                  ),
                ),
                child: const Text('Recarregar alertas'),
              ),
            ],
          ),
        const SizedBox(height: 16),
        if (alertsState.loading && alertsState.alerts.isNotEmpty)
          const CntRefreshMark(),
        if (alertsState.loading ||
            alertsState.errorMessage == null ||
            alertsState.alerts.isNotEmpty)
          CntSectionCard(
            embedded: true,
            title: waitingForAlerts
                ? 'Alertas Monitorados'
                : 'Alertas Monitorados (${alertsState.evaluated.length})',
            subtitle: waitingForAlerts
                ? 'Consultando condições de preço…'
                : alertsState.triggeredCount > 0
                ? '${CntFormat.plural(alertsState.triggeredCount, 'gatilho atingido', 'gatilhos atingidos')} agora'
                : 'Nenhum gatilho disparado no momento',
            child: waitingForAlerts
                ? CntAreaSkeleton.custom(
                    label: 'Carregando alertas',
                    child: Column(
                      children: [
                        for (var i = 0; i < 3; i++)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                SizedBox(width: 34, child: CntBone(1, 34)),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CntBone(.3, 14),
                                      SizedBox(height: 6),
                                      CntBone(.7, 12),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 64, child: CntBone(1, 32)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  )
                : alertsState.evaluated.isEmpty
                ? Text(
                    'Crie um alerta acima para acompanhar uma cotação.',
                    style: t.label,
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: alertsState.evaluated.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 16, color: c.borderSubtle),
                    itemBuilder: (_, i) {
                      final ev = alertsState.evaluated[i];
                      final alert = ev.alert;
                      return Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: ev.isTriggered
                                  ? c.positiveSoft
                                  : c.elevated,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              LucideIcons.bellRing,
                              size: 16,
                              color: ev.isTriggered
                                  ? c.positive
                                  : c.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${alert.ticker} · ${alert.ruleType.label} ${AppFormatters.brl(alert.targetValue)}',
                                  style: t.bodySemiBold,
                                ),
                                Text(
                                  ev.isTriggered
                                      ? 'Gatilho atingido!'
                                      : 'Monitorando ativamente',
                                  style: t.micro.copyWith(
                                    color: ev.isTriggered
                                        ? c.positive
                                        : c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Excluir alerta',
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => CntActionDialog(
                                  icon: LucideIcons.bellOff,
                                  destructive: true,
                                  title: 'Excluir alerta de ${alert.ticker}?',
                                  content: const Text(
                                    'Você deixará de acompanhar esta condição de preço.',
                                  ),
                                  primary: FilledButton.icon(
                                    style: CntActionStyles.of(
                                      ctx,
                                      CntActionKind.danger,
                                    ),
                                    onPressed: () => Navigator.pop(ctx, true),
                                    icon: const Icon(LucideIcons.trash2),
                                    label: const Text('Excluir alerta'),
                                  ),
                                ),
                              );
                              if (confirmed == true &&
                                  mounted &&
                                  bloc.state.ownerId == alert.ownerId) {
                                bloc.add(PriceAlertDeleted(alert.id));
                              }
                            },
                            icon: Icon(
                              LucideIcons.trash2,
                              size: 16,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
      ],
    );
  }

  Widget _buildTableHeader(
    BuildContext context, {
    required List<
      ({int flex, String label, bool alignRight, _SortColumn? sort})
    >
    columns,
    required double trailingWidth,
  }) {
    final style = CntTableHeader.style(context);
    return CntTableHeader(
      child: Row(
        children: [
          for (final col in columns)
            Expanded(
              flex: col.flex,
              child: col.sort == null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        col.label,
                        textAlign: col.alignRight
                            ? TextAlign.right
                            : TextAlign.left,
                        style: style,
                      ),
                    )
                  : CntSortHeading(
                      inset: 10,
                      label: col.label,
                      active: _sortColumn == col.sort,
                      ascending: _sortAsc,
                      right: col.alignRight,
                      onPressed: () => _toggleSort(col.sort!),
                    ),
            ),
          const SizedBox(width: 12),
          SizedBox(
            width: trailingWidth,
            child: Text('Ações', textAlign: TextAlign.center, style: style),
          ),
        ],
      ),
    );
  }
}

/// Keep the selection accessible across searches and pages of results.
class _ComparisonSelection extends StatelessWidget {
  const _ComparisonSelection({
    required this.tickers,
    required this.onRemove,
    required this.onOpen,
  });

  final List<String> tickers;
  final ValueChanged<String> onRemove;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 6,
              children: [
                for (final ticker in tickers)
                  CntFilterChip(
                    selected: true,
                    label: ticker,
                    removeTooltip: 'Retirar $ticker da comparação',
                    onTap: () => onRemove(ticker),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: TextButton(
            onPressed: onOpen,
            child: Text(
              'Comparar (${tickers.length}/4)',
              style: context.cntText.labelSemiBold.copyWith(color: c.primary),
            ),
          ),
        ),
      ],
    );
  }
}

class _ScreenerMobileCard extends StatelessWidget {
  const _ScreenerMobileCard({
    required this.sec,
    required this.isCompared,
    required this.onToggleCompare,
    required this.onOpen,
  });
  final Security sec;
  final bool isCompared;
  final VoidCallback? onToggleCompare;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return CntDataRow(
      selected: isCompared,
      inset: 6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntPressable(
            onTap: onOpen,
            borderRadius: CntRadius.controls,
            child: Row(
              children: [
                CntAssetMonogram(
                  ticker: sec.ticker,
                  accentColor: c.primary,
                  size: 32,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sec.ticker,
                        style: t.bodySemiBold.copyWith(color: c.primary),
                      ),
                      Text(
                        sec.fiiSegment ?? sec.name,
                        style: t.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Flexible(child: MarketColumn.price.cell(sec)),
                const Icon(LucideIcons.chevronRight, size: 16),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CntMetricGrid(
            minWidth: 120,
            children: [
              MarketColumn.pvp.cell(sec, mobile: true),
              MarketColumn.dy.cell(sec, mobile: true),
              for (final m in [
                (
                  'Último rendimento',
                  sec.lastDividendBrl == null
                      ? 'N/D'
                      : AppFormatters.brl(sec.lastDividendBrl!),
                ),
                (
                  'Vacância',
                  sec.vacancyPct == null
                      ? 'N/D'
                      : CntFormat.percent(sec.vacancyPct!, showPlusSign: false),
                ),
                (
                  'Cap rate',
                  sec.capRatePct == null
                      ? 'N/D'
                      : CntFormat.percent(sec.capRatePct!, showPlusSign: false),
                ),
                (
                  'Liquidez',
                  sec.dailyLiquidityM == null
                      ? 'N/D'
                      : AppFormatters.brl(sec.dailyLiquidityM! * 1e6),
                ),
              ])
                if (m.$2 != 'N/D' || m.$1 == 'Último rendimento')
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.$1, style: t.micro),
                      Text(
                        m.$2,
                        style: t.tableValue.copyWith(
                          color: m.$2 == "N/D"
                              ? c.textSecondary
                              : c.textPrimary,
                        ),
                      ),
                    ],
                  ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton(
                onPressed: onToggleCompare,
                child: Text(
                  isCompared
                      ? 'Remover da comparação'
                      : onToggleCompare == null
                      ? 'Limite de 4'
                      : 'Comparar',
                ),
              ),
              TextButton(onPressed: onOpen, child: const Text('Raio-X')),
              IconButton(
                tooltip: 'Lançar na carteira',
                icon: const Icon(LucideIcons.plus, size: 18),
                onPressed: () => context.read<AssetDestinations>().compose(
                  context,
                  initialTicker: sec.ticker,
                  initialAssetClass: sec.assetClass,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompareMetricSpec {
  const _CompareMetricSpec({
    required this.group,
    required this.label,
    this.higherIsBetter,
    required this.extract,
    required this.format,
  });

  final String group;
  final String label;
  final bool? higherIsBetter;
  final double? Function(ScreenerSecurityEntity) extract;
  final String Function(double) format;
}

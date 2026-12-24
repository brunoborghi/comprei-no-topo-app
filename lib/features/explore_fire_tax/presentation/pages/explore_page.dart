import 'dart:async';

import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_targets.dart'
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
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/explore_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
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
    return BlocProvider<ExploreCubit>(
      create: (_) => getIt<ExploreCubit>(),
      child: _ExploreView(initialTab: initialTab, initialTicker: initialTicker),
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

class _ExploreViewState extends State<_ExploreView> {
  bool _showMissing = false;
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _alertTickerCtrl = TextEditingController();
  final TextEditingController _alertPriceCtrl = TextEditingController();

  _ExploreSubTab _tab = _ExploreSubTab.buscador;
  AlertRuleType _alertRuleType = AlertRuleType.belowPrice;
  String _fiiSegmentFilter = 'Todos';
  _SortColumn _sortColumn = _SortColumn.dy;
  bool _sortAsc = false;

  String? _alertError;
  String? _pendingAlert;
  String _fundQuery = '';
  Timer? _fundTimer;
  final _fundSearch = TextEditingController();
  final _scroll = ScrollController();
  final _offsets = <_ExploreSubTab, double>{};
  void _switchTab(_ExploreSubTab next) {
    FocusScope.of(context).unfocus();
    if (_scroll.hasClients) _offsets[_tab] = _scroll.offset;
    setState(() => _tab = next);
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
      _alertError = null;
      _offsets.remove(_ExploreSubTab.alertas);
    });
    _switchTab(_ExploreSubTab.alertas);
  }

  void _detail(Security s) {
    final owned = context
        .read<PortfolioBloc>()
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
      builder: (inner) => SecurityRaioXPane(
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
              context.read<ExploreCubit>().setFilters(query: ticker);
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
        context.read<ExploreCubit>().loadFiis();
      });
    }

    if (ticker != null &&
        ticker.isNotEmpty &&
        _tab == _ExploreSubTab.comparador) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final cubit = context.read<ExploreCubit>();
        if (!cubit.state.compareTickers.contains(ticker)) {
          cubit.toggleCompareTicker(ticker);
        }
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _fundTimer?.cancel();
    _fundSearch.dispose();
    _searchCtrl.dispose();
    _alertTickerCtrl.dispose();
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
          ScaffoldMessenger.of(ctx)
              .showSnackBar(const SnackBar(content: Text('Alerta salvo.')));
        }
        setState(() => _pendingAlert = null);
      },
      child: BlocBuilder<ExploreCubit, ExploreState>(
        builder: (context, state) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isDesktopTable =
                  width >= 1100 &&
                  MediaQuery.textScalerOf(context).scale(14) <= 16;
              final pad = width >= 680 ? 24.0 : 16.0;

              return SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsets.all(pad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CntUnderlineTabs<_ExploreSubTab>(
                      wrap: true,
                      selected: _tab,
                      onChanged: (t) {
                        _switchTab(t);
                        if (t == _ExploreSubTab.fiis &&
                            state.fiiItems.isEmpty &&
                            state.fiiStatus.isEmpty &&
                            !state.loadingFiis) {
                          context.read<ExploreCubit>().loadFiis();
                        }
                      },
                      items: [
                        const (
                          id: _ExploreSubTab.buscador,
                          label: 'Buscador (Screener)',
                          count: null,
                        ),
                        const (
                          id: _ExploreSubTab.fiis,
                          label: 'Fundos Imobiliários',
                          count: null,
                        ),
                        (
                          id: _ExploreSubTab.comparador,
                          label: 'Comparador',
                          count: state.compareTickers.length,
                        ),
                        (
                          id: _ExploreSubTab.alertas,
                          label: 'Alertas de Preço',
                          count: alertsBadge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Offstage(
                      offstage: _tab != _ExploreSubTab.buscador,
                      child: TickerMode(
                        enabled: _tab == _ExploreSubTab.buscador,
                        child: _buildScreenerTab(context, state),
                      ),
                    ),
                    if (_tab == _ExploreSubTab.fiis ||
                        state.fiiItems.isNotEmpty)
                      Offstage(
                        offstage: _tab != _ExploreSubTab.fiis,
                        child: _buildFiisTab(context, state, isDesktopTable),
                      ),
                    if (_tab == _ExploreSubTab.comparador)
                      _buildComparatorTab(context, state),
                    if (_tab == _ExploreSubTab.alertas)
                      _buildAlertsTab(context, alertsState),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildScreenerTab(BuildContext context, ExploreState state) {
    final cubit = context.read<ExploreCubit>();
    void clear() {
      _searchCtrl.clear();
      cubit.setFilters(
        clearClass: true,
        query: '',
        minDy: 0,
        maxPvp: 50,
        maxPl: 50,
        minRoe: 0,
      );
    }

    return ExploreScreener(
      query: state.query,
      items: state.filteredItems,
      loading: state.isLoading,
      failed: state.errorMessage != null,
      filterKey:
          '${state.selectedClass}|${state.query}|${state.minDy}|${state.maxPvp}|${state.maxPl}|${state.minRoe}',
      compared: state.compareTickers,
      onRetry: () => cubit.loadCatalog(),
      onClear: state.hasCriteria || state.query.isNotEmpty ? clear : null,
      onVisible: (visible) =>
          cubit.hydrateProfiles(visible.map((item) => item.ticker)),
      onDetail: _detail,
      onCompare: (asset) => cubit.toggleCompareTicker(asset.ticker),
      onChart: (asset) => context.go(
        '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(asset.ticker)}',
      ),
      onRecord: (asset) => QuickComposerSheet.show(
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
            onSearch: (q) => cubit.setFilters(query: q),
            onApply: (next) {
              final changed = next.selectedClass != state.selectedClass;
              cubit.setFilters(
                assetClass: changed ? next.selectedClass : null,
                clearClass: changed && next.selectedClass == null,
                query: next.query == state.query ? null : next.query,
                minDy: next.minDy,
                maxPvp: next.maxPvp,
                maxPl: next.maxPl,
                minRoe: next.minRoe,
              );
            },
          ),
          if (state.catalogStatus == "continue")
            TextButton(
              onPressed: state.isLoading ? null : cubit.moreCatalog,
              child: const Text("Resultados parciais · Carregar mais ativos"),
            ),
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
    bool isDesktopTable,
  ) {
    final c = context.cnt;
    final t = context.cntText;
    final cubit = context.read<ExploreCubit>();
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
              _fundTimer?.cancel();
              _fundTimer = Timer(const Duration(milliseconds: 350), () {
                if (mounted) cubit.loadFiis(search: value);
              });
            },
            decoration: InputDecoration(
              hintText: 'Ticker ou nome do fundo',
              prefixIcon: const Icon(LucideIcons.search, size: 18),
              suffixIcon: q.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpar busca',
                      onPressed: () {
                        _fundTimer?.cancel();
                        _fundSearch.clear();
                        cubit.loadFiis(search: '');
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
                SizedBox(
                  width: 240,
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: selected,
                    items: [
                      for (final seg in ['Todos', ...segments])
                        DropdownMenuItem(
                          value: seg,
                          child: Text(
                            seg == 'Todos' ? 'Todos os setores' : seg,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) =>
                        setState(() => _fiiSegmentFilter = v ?? 'Todos'),
                  ),
                ),
              if (!isDesktopTable) ...[
                DropdownButton<_SortColumn>(
                  value: _sortColumn,
                  items: [
                    for (final col in _SortColumn.values)
                      DropdownMenuItem(
                        value: col,
                        child: Text(
                          ['Ativo', 'Preço', 'P/VP', 'DY 12M'][col.index],
                        ),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null && v != _sortColumn) _toggleSort(v);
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
                onPressed: state.loadingFiis ? null : cubit.loadFiis,
                icon: const Icon(LucideIcons.refreshCw, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (state.fiiStatus == "continue")
            TextButton(
              onPressed: state.loadingFiis
                  ? null
                  : () => cubit.loadFiis(append: true),
              child: const Text("Carregar mais fundos"),
            ),
          if (state.fiiStatus == "expired")
            const Text("A revisão expirou. Atualize os fundos."),
          if (state.failedFiis)
            CntLoadFailure(
              subject: 'os fundos',
              stale: allFiis.isNotEmpty,
              onRetry: cubit.loadFiis,
            ),
          if (state.loadingFiis && allFiis.isNotEmpty) const CntRefreshMark(),
          if (state.loadingFiis && allFiis.isEmpty)
            const CntAreaSkeleton(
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
          else if (fiis.isEmpty)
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
                        _fundTimer?.cancel();
                        _fundSearch.clear();
                        cubit.loadFiis(search: '');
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
            CntPagedList<ScreenerSecurityEntity>(
              items: fiis,
              filterKey: (selected, q, _sortColumn, _sortAsc).toString(),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onVisibleItems: (visible) =>
                  cubit.hydrateProfiles(visible.map((item) => item.ticker)),
              itemBuilder: (_, fii, i) {
                final compared = state.compareTickers.contains(fii.ticker);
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
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: c.borderSubtle)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: CntPressable(
                          onTap: () => _detail(fii),
                          borderRadius: CntRadius.controls,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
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
                            : CntFormat.brlCompact(fii.dailyLiquidityM! * 1e6),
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
                                  !compared && state.compareTickers.length >= 4
                                  ? null
                                  : () => cubit.toggleCompareTicker(fii.ticker),
                              child: Text(compared ? 'Remover' : 'Comparar'),
                            ),
                            IconButton(
                              tooltip: 'Lançar na carteira',
                              onPressed: () => QuickComposerSheet.show(
                                context,
                                initialTicker: fii.ticker,
                                initialAssetClass: fii.assetClass,
                              ),
                              icon: Icon(
                                LucideIcons.plus,
                                size: 16,
                                color: c.primary,
                              ),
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
                  cubit.hydrateProfiles(visible.map((item) => item.ticker)),
              itemBuilder: (_, fii, i) => _ScreenerMobileCard(
                sec: fii,
                isCompared: state.compareTickers.contains(fii.ticker),
                onOpen: () => _detail(fii),
                onToggleCompare:
                    state.compareTickers.length >= 4 &&
                        !state.compareTickers.contains(fii.ticker)
                    ? null
                    : () => cubit.toggleCompareTicker(fii.ticker),
              ),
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
                      decoration: const InputDecoration(
                        hintText: 'Ticker, nome ou setor',
                        prefixIcon: Icon(LucideIcons.search, size: 18),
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
      context.read<ExploreCubit>().toggleCompareTicker(ticker);
    }
  }

  Widget _buildComparatorTab(BuildContext context, ExploreState state) {
    final c = context.cnt;
    final t = context.cntText;
    final cubit = context.read<ExploreCubit>();
    final items = state.compareSecurities;
    double? roe(ScreenerSecurityEntity s) =>
        state.ratios[s.ticker]?.roePct ?? s.metric(ScreenerMetric.roe);
    final sameCurrency =
        items.map((s) => s.assetClass == AssetClass.stocksEua).toSet().length ==
        1;
    String money(double v) => items.first.assetClass == AssetClass.stocksEua
        ? AppFormatters.usd(v)
        : AppFormatters.brl(v);
    if (state.isLoading && state.allCatalogItems.isEmpty) {
      return const CntAreaSkeleton.compact(
        label: 'Carregando comparador',
        rows: 5,
      );
    }
    if (state.errorMessage != null && state.allCatalogItems.isEmpty) {
      return CntLoadFailure(
        subject: 'os ativos para comparação',
        onRetry: () => cubit.loadCatalog(),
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
        extract: (s) => state.ratios[s.ticker]?.ebitdaMarginPct,
        format: (v) => CntFormat.percent(v, showPlusSign: false),
      ),
      _CompareMetricSpec(
        group: 'CVM',
        label: 'Liquidez corrente',
        extract: (s) => state.ratios[s.ticker]?.currentLiquidity,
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
        extract: (s) => s.roicPct ?? state.ratios[s.ticker]?.roicPct,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'Margem Líquida',
        higherIsBetter: true,
        extract: (s) => s.netMarginPct ?? state.ratios[s.ticker]?.netMarginPct,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Endividamento & Crescimento',
        label: 'Dívida Líq. / EBITDA',
        higherIsBetter: false,
        extract: (s) => s.debtEbitda ?? state.ratios[s.ticker]?.netDebtToEbitda,
        format: (v) => '${CntFormat.decimal(v, decimals: 2)}x',
      ),
      _CompareMetricSpec(
        group: 'Endividamento & Crescimento',
        label: 'CAGR Receitas (5a)',
        higherIsBetter: true,
        extract: (s) =>
            s.cagrRev5yPct ?? state.ratios[s.ticker]?.cagrRevenue5yPct,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Endividamento & Crescimento',
        label: 'CAGR Lucros (5a)',
        higherIsBetter: true,
        extract: (s) =>
            s.cagrNet5yPct ?? state.ratios[s.ticker]?.cagrNetIncome5yPct,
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
        final fiscal = const {
          "ROE",
          "ROIC",
          "Margem Líquida",
          "Dívida Líq. / EBITDA",
          "CAGR Receitas (5a)",
          "CAGR Lucros (5a)",
          "Margem EBITDA",
          "Liquidez corrente",
        }.contains(metric.label);
        final years = valid
            .map((e) => state.ratios[e.ticker]?.fiscalYear)
            .toSet();
        if (metric.higherIsBetter == null ||
            valid.length < 2 ||
            items.map((e) => e.assetClass).toSet().length != 1 ||
            fiscal && (years.length != 1 || years.contains(null))) {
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
        .where((s) => !state.compareTickers.contains(s.ticker))
        .toList(growable: false);

    Widget buildMatrixTable() {
      if (isMobile) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var mIdx = 0; mIdx < metrics.length; mIdx++)
              () {
                final metric = metrics[mIdx];
                final bestVal = metricBestVal[mIdx];
                return Container(
                  margin: EdgeInsets.only(
                    bottom: mIdx < metrics.length - 1 ? 10 : 0,
                  ),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.elevated.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(metric.label, style: t.labelSemiBold),
                      Text(metric.group, style: t.micro),
                      const SizedBox(height: 8),
                      if (items.length <= 2)
                        Row(
                          children: [
                            for (var sIdx = 0; sIdx < items.length; sIdx++) ...[
                              Expanded(
                                child: () {
                                  final s = items[sIdx];
                                  final raw = metric.extract(s);
                                  final isWinner =
                                      raw != null &&
                                      bestVal != null &&
                                      raw == bestVal;
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isWinner
                                          ? c.positive.withValues(alpha: 0.10)
                                          : c.card,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isWinner
                                            ? c.positive.withValues(alpha: 0.35)
                                            : c.borderSubtle,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.ticker,
                                          style: t.micro.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: isWinner
                                                ? c.positive
                                                : c.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Row(
                                          children: [
                                            if (isWinner) ...[
                                              Icon(
                                                LucideIcons.award,
                                                size: 13,
                                                color: c.positive,
                                              ),
                                              const SizedBox(width: 4),
                                            ],
                                            Flexible(
                                              child: Text(
                                                raw != null
                                                    ? metric.format(raw)
                                                    : 'N/D',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: t.tableValue.copyWith(
                                                  color: isWinner
                                                      ? c.positive
                                                      : (raw == null
                                                            ? c.textSecondary
                                                            : c.textPrimary),
                                                  fontWeight: isWinner
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                }(),
                              ),
                              if (sIdx < items.length - 1)
                                const SizedBox(width: 8),
                            ],
                          ],
                        )
                      else
                        Column(
                          children: [
                            for (
                              var rowStart = 0;
                              rowStart < items.length;
                              rowStart += 2
                            ) ...[
                              Row(
                                children: [
                                  for (
                                    var sIdx = rowStart;
                                    sIdx < rowStart + 2;
                                    sIdx++
                                  ) ...[
                                    Expanded(
                                      child: sIdx < items.length
                                          ? () {
                                              final s = items[sIdx];
                                              final raw = metric.extract(s);
                                              final isWinner =
                                                  raw != null &&
                                                  bestVal != null &&
                                                  raw == bestVal;
                                              return Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 8,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: isWinner
                                                      ? c.positive.withValues(
                                                          alpha: 0.10,
                                                        )
                                                      : c.card,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: isWinner
                                                        ? c.positive.withValues(
                                                            alpha: 0.35,
                                                          )
                                                        : c.borderSubtle,
                                                  ),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      s.ticker,
                                                      style: t.micro.copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: isWinner
                                                            ? c.positive
                                                            : c.textSecondary,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 3),
                                                    Row(
                                                      children: [
                                                        if (isWinner) ...[
                                                          Icon(
                                                            LucideIcons.award,
                                                            size: 13,
                                                            color: c.positive,
                                                          ),
                                                          const SizedBox(
                                                            width: 4,
                                                          ),
                                                        ],
                                                        Flexible(
                                                          child: Text(
                                                            raw != null
                                                                ? metric.format(
                                                                    raw,
                                                                  )
                                                                : 'N/D',
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: t.tableValue.copyWith(
                                                              color: isWinner
                                                                  ? c.positive
                                                                  : (raw == null
                                                                        ? c.textSecondary
                                                                        : c.textPrimary),
                                                              fontWeight:
                                                                  isWinner
                                                                  ? FontWeight
                                                                        .w700
                                                                  : FontWeight
                                                                        .w500,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }()
                                          : const SizedBox.shrink(),
                                    ),
                                    if (sIdx == rowStart)
                                      const SizedBox(width: 8),
                                  ],
                                ],
                              ),
                              if (rowStart + 2 < items.length)
                                const SizedBox(height: 8),
                            ],
                          ],
                        ),
                    ],
                  ),
                );
              }(),
          ],
        );
      }

      return Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder(
          horizontalInside: BorderSide(color: c.borderSubtle, width: 1),
        ),
        columnWidths: {
          0: const FlexColumnWidth(2.0),
          for (var i = 0; i < items.length; i++)
            i + 1: const FlexColumnWidth(1.2),
        },
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.55),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Text('INDICADOR', style: t.micro),
              ),
              for (final s in items)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Text(
                    s.ticker,
                    textAlign: TextAlign.right,
                    style: t.labelSemiBold.copyWith(color: c.primary),
                  ),
                ),
            ],
          ),
          for (var mIdx = 0; mIdx < metrics.length; mIdx++)
            () {
              final metric = metrics[mIdx];
              final bestVal = metricBestVal[mIdx];
              return TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          metric.label,
                          style: t.label.copyWith(color: c.textPrimary),
                        ),
                        Text(
                          metric.group,
                          style: t.micro.copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  for (final s in items)
                    () {
                      final raw = metric.extract(s);
                      final isWinner =
                          raw != null && bestVal != null && raw == bestVal;
                      return Container(
                        color: isWinner
                            ? c.positive.withValues(alpha: 0.08)
                            : Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (isWinner) ...[
                              Icon(
                                LucideIcons.award,
                                size: 13,
                                color: c.positive,
                              ),
                              const SizedBox(width: 5),
                            ],
                            Flexible(
                              child: Text(
                                raw != null ? metric.format(raw) : 'N/D',
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.tableValue.copyWith(
                                  color: isWinner
                                      ? c.positive
                                      : (raw == null
                                            ? c.textSecondary
                                            : c.textPrimary),
                                  fontWeight: isWinner
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }(),
                ],
              );
            }(),
        ],
      );
    }

    return CntSectionCard(
      title: 'Comparador Lado a Lado (até 4 ativos)',
      subtitle: 'Selecione até quatro ativos. O destaque compara ao menos dois valores disponíveis por linha. N/D indica ausência de dados.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final ticker in state.compareTickers.where(
            (t) => !items.any((s) => s.ticker == t),
          ))
            TextButton(
              onPressed: () => cubit.toggleCompareTicker(ticker),
              child: Text('$ticker indisponível · Remover'),
            ),
          if (state.isLoading) const CntRefreshMark(),
          if (state.errorMessage != null)
            CntLoadFailure(
              subject: 'o catálogo',
              stale: true,
              onRetry: () => cubit.loadCatalog(),
            ),
          // Selected Asset Cards (Logo + Clickable Ticker + Win Counter + Remove X) + Add Picker
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final s in items)
                () {
                  final classColor =
                      CntColors.assetClassColors[s.assetClass.label] ??
                      c.primary;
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
                      color: c.elevated.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.borderSubtle),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                              onTap: () => cubit.toggleCompareTicker(s.ticker),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  LucideIcons.x,
                                  size: 14,
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(priceStr, style: t.tableValue),
                            if (metricBestVal.values.any((v) => v != null))
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: wins > 0 ? c.positiveSoft : c.elevated,
                                  borderRadius: BorderRadius.circular(999),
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
                                      '$wins ${wins == 1 ? 'vitória' : 'vitórias'}',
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
              if (state.compareTickers.length < 4 && availableToAdd.isNotEmpty)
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
            if (state.comparing) const CntRefreshMark(),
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
                  onPressed: state.comparing
                      ? null
                      : () => cubit.refreshComparison(force: true),
                  child: const Text('Atualizar indicadores'),
                ),
              ],
            ),
            if (metrics.isNotEmpty) buildMatrixTable(),
            const SizedBox(height: 20),
            Text(
              'Comparativo Visual — DY 12m vs ROE (%)',
              style: t.bodySemiBold,
            ),
            const SizedBox(height: 8),
            if (chartItems.length < 2 || chartItems.length != items.length)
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntSectionCard(
          title: 'Criar Novo Alerta de Preço',
          subtitle: 'Informe o ticker, a condição e o preço-alvo. O alerta não executa operações.',
          child: LayoutBuilder(
            builder: (ctx, box) {
              final isCompact = box.maxWidth < 600;
              final tickerField = SizedBox(
                width: isCompact ? double.infinity : 170,
                child: CntFieldWell(
                  label: 'Ticker',
                  child: TextField(
                    controller: _alertTickerCtrl,
                    onChanged: (_) {
                      if (_alertError != null) {
                        setState(() => _alertError = null);
                      }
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
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<AlertRuleType>(
                      value: _alertRuleType,
                      isExpanded: true,
                      dropdownColor: c.elevated,
                      style: t.body,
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
                ),
              );
              final priceField = SizedBox(
                width: isCompact ? double.infinity : 200,
                child: CntFieldWell(
                  label: 'Preço-alvo',
                  prefixText: 'R\$',
                  child: TextField(
                    controller: _alertPriceCtrl,
                    onChanged: (_) {
                      if (_alertError != null) {
                        setState(() => _alertError = null);
                      }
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
                        if (ticker.isEmpty ||
                            ticker.contains(RegExp(r'\s')) ||
                            target == null ||
                            target <= 0) {
                          setState(
                            () => _alertError =
                                ticker.isEmpty || ticker.contains(RegExp(r'\s'))
                                ? 'Informe um ticker sem espaços.'
                                : 'Informe um preço maior que zero, como 30,50.',
                          );
                          return;
                        }
                        setState(() => _alertError = null);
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
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [tickerField, ruleField, priceField, submitBtn],
              );
            },
          ),
        ),
        if (_alertError != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              _alertError!,
              style: t.body.copyWith(color: c.negative),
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
        if (alertsState.loading && alertsState.alerts.isEmpty)
          const CntAreaSkeleton.compact(label: 'Carregando alertas', rows: 3)
        else if (alertsState.errorMessage == null ||
            alertsState.alerts.isNotEmpty)
          CntSectionCard(
            title: 'Alertas Monitorados (${alertsState.evaluated.length})',
            subtitle: alertsState.triggeredCount > 0
                ? '${CntFormat.plural(alertsState.triggeredCount, 'gatilho atingido', 'gatilhos atingidos')} agora'
                : 'Nenhum gatilho disparado no momento',
            child: alertsState.evaluated.isEmpty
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
                                builder: (ctx) => AlertDialog(
                                  title: Text(
                                    'Excluir alerta de ${alert.ticker}?',
                                  ),
                                  content: const Text(
                                    'Você deixará de acompanhar esta condição de preço.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: const Text('Cancelar'),
                                    ),
                                    FilledButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Excluir alerta'),
                                    ),
                                  ],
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
    final c = context.cnt;
    final t = context.cntText;
    return Container(
      padding: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.borderSubtle)),
      ),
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
                        style: t.micro.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                        ),
                      ),
                    )
                  : ExploreSortHeading(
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
            child: Text(
              'Ações',
              textAlign: TextAlign.center,
              style: t.micro.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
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
                MarketColumn.price.cell(sec),
                const Icon(LucideIcons.chevronRight, size: 16),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 18,
            runSpacing: 10,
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
                      Text(m.$2, style: t.labelSemiBold),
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
                onPressed: () => QuickComposerSheet.show(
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

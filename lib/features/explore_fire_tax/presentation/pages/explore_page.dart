import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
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
  const ExplorePage({
    super.key,
    this.initialTab,
    this.initialTicker,
  });

  final String? initialTab;
  final String? initialTicker;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ExploreCubit>(
      create: (_) => getIt<ExploreCubit>(),
      child: _ExploreView(
        initialTab: initialTab,
        initialTicker: initialTicker,
      ),
    );
  }
}

class _ExploreView extends StatefulWidget {
  const _ExploreView({
    this.initialTab,
    this.initialTicker,
  });

  final String? initialTab;
  final String? initialTicker;

  @override
  State<_ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<_ExploreView> {
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _alertTickerCtrl = TextEditingController();
  final TextEditingController _alertPriceCtrl = TextEditingController();

  _ExploreSubTab _tab = _ExploreSubTab.buscador;
  AlertRuleType _alertRuleType = AlertRuleType.belowPrice;
  String _fiiSegmentFilter = 'Todos';
  _SortColumn _sortColumn = _SortColumn.dy;
  bool _sortAsc = false;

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

    if (ticker != null && ticker.isNotEmpty && _tab == _ExploreSubTab.comparador) {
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
      final cmp = switch (_sortColumn) {
        _SortColumn.ticker => a.ticker.compareTo(b.ticker),
        _SortColumn.price => a.price.compareTo(b.price),
        _SortColumn.pvp => a.pvp.compareTo(b.pvp),
        _SortColumn.dy => a.dyPct.compareTo(b.dyPct),
      };
      return _sortAsc ? cmp : -cmp;
    });
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    final alertsState = context.watch<PriceAlertsBloc>().state;
    final alertsBadge = alertsState.triggeredCount > 0
        ? alertsState.triggeredCount
        : alertsState.alerts.length;

    return BlocBuilder<ExploreCubit, ExploreState>(
      builder: (context, state) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isDesktopTable = width >= 860;
            final pad = width >= 680 ? 24.0 : 16.0;

            return SingleChildScrollView(
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CntUnderlineTabs<_ExploreSubTab>(
                    selected: _tab,
                    onChanged: (t) {
                      setState(() => _tab = t);
                      if (t == _ExploreSubTab.fiis) {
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
                  if (_tab == _ExploreSubTab.buscador)
                    _buildScreenerTab(context, state, isDesktopTable)
                  else if (_tab == _ExploreSubTab.fiis)
                    _buildFiisTab(context, state, isDesktopTable)
                  else if (_tab == _ExploreSubTab.comparador)
                    _buildComparatorTab(context, state)
                  else
                    _buildAlertsTab(context, alertsState),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildScreenerTab(
    BuildContext context,
    ExploreState state,
    bool isDesktopTable,
  ) {
    final c = context.cnt;
    final t = context.cntText;
    final cubit = context.read<ExploreCubit>();
    final items = _sorted(state.filteredItems);

    final chips = <CntActiveFilterChip>[
      if (state.selectedClass != null)
        CntActiveFilterChip(
          id: 'cls',
          label: 'Classe: ${state.selectedClass!.label}',
          onRemove: () => cubit.setFilters(clearClass: true),
        ),
      if (state.minDy > 0)
        CntActiveFilterChip(
          id: 'dy',
          label: 'DY >= ${state.minDy.toStringAsFixed(1)}%',
          onRemove: () => cubit.setFilters(minDy: 0),
        ),
      if (state.maxPvp < 50)
        CntActiveFilterChip(
          id: 'pvp',
          label: 'P/VP <= ${CntFormat.multiple(state.maxPvp, decimals: 1)}',
          onRemove: () => cubit.setFilters(maxPvp: 50),
        ),
      if (state.maxPl < 50)
        CntActiveFilterChip(
          id: 'pl',
          label: 'P/L <= ${CntFormat.multiple(state.maxPl, decimals: 1)}',
          onRemove: () => cubit.setFilters(maxPl: 50),
        ),
      if (state.minRoe > 0)
        CntActiveFilterChip(
          id: 'roe',
          label:
              'ROE >= ${CntFormat.percent(state.minRoe, decimals: 1, showPlusSign: false)}',
          onRemove: () => cubit.setFilters(minRoe: 0),
        ),
    ];

    return CntSectionCard(
      title: 'Buscador Fundamentalista (Screener)',
      subtitle: '${items.length} ativo(s) encontrado(s) no universo de mercado',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntFilterBar(
            searchController: _searchCtrl,
            onSearchChanged: (q) => cubit.setFilters(query: q),
            searchPlaceholder: 'Filtrar por ticker, empresa ou setor...',
            chips: chips,
            onClearAll: () {
              _searchCtrl.clear();
              cubit.setFilters(
                clearClass: true,
                query: '',
                minDy: 0,
                maxPvp: 50,
                maxPl: 50,
                minRoe: 0,
              );
            },
            panelTitle: 'Filtros fundamentalistas',
            panelContent: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CntFilterChip(
                      label: 'Todas',
                      selected: state.selectedClass == null,
                      onTap: () => cubit.setFilters(clearClass: true),
                    ),
                    for (final cls in const [
                      AssetClass.acoesBr,
                      AssetClass.fiis,
                      AssetClass.stocksEua,
                    ])
                      CntFilterChip(
                        label: cls.label,
                        selected: state.selectedClass == cls,
                        onTap: () => cubit.setFilters(assetClass: cls),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _ExploreMetricSlider(
                  label: 'DY mínimo: ${CntFormat.percent(state.minDy, decimals: 1, showPlusSign: false)}',
                  value: state.minDy.clamp(0, 14),
                  min: 0,
                  max: 14,
                  divisions: 28,
                  onChanged: (v) => cubit.setFilters(minDy: v),
                ),
                _ExploreMetricSlider(
                  label: state.maxPvp >= 50
                      ? 'P/VP máximo: Sem limite'
                      : 'P/VP máximo: ${CntFormat.multiple(state.maxPvp, decimals: 1)}',
                  value: state.maxPvp.clamp(0.5, 10),
                  min: 0.5,
                  max: 10,
                  divisions: 19,
                  onChanged: (v) => cubit.setFilters(
                    maxPvp: v >= 9.9 ? 50 : v,
                  ),
                ),
                _ExploreMetricSlider(
                  label: state.maxPl >= 50
                      ? 'P/L máximo: Sem limite'
                      : 'P/L máximo: ${CntFormat.multiple(state.maxPl, decimals: 1)}',
                  value: state.maxPl.clamp(1, 40),
                  min: 1,
                  max: 40,
                  divisions: 39,
                  onChanged: (v) => cubit.setFilters(
                    maxPl: v >= 39.5 ? 50 : v,
                  ),
                ),
                _ExploreMetricSlider(
                  label:
                      'ROE mínimo: ${CntFormat.percent(state.minRoe, decimals: 1, showPlusSign: false)}',
                  value: state.minRoe.clamp(0, 40),
                  min: 0,
                  max: 40,
                  divisions: 40,
                  onChanged: (v) => cubit.setFilters(minRoe: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (state.isLoading && items.isEmpty)
            const CntListSkeleton(label: 'Carregando catálogo')
          else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Text(
                'Nenhum ativo atende a esses critérios.',
                textAlign: TextAlign.center,
                style: t.label,
              ),
            )
          else if (isDesktopTable) ...[
            _buildTableHeader(
              context,
              columns: [
                (
                  flex: 4,
                  label: 'ATIVO / SETOR',
                  alignRight: false,
                  sort: _SortColumn.ticker,
                ),
                (
                  flex: 2,
                  label: 'PREÇO',
                  alignRight: true,
                  sort: _SortColumn.price,
                ),
                (flex: 2, label: 'P/L', alignRight: true, sort: null),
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
                (flex: 2, label: 'ROE', alignRight: true, sort: null),
              ],
              trailingWidth: 272,
            ),
            CntPagedList<ScreenerSecurityEntity>(
              items: items,
              filterKey:
                  '${state.selectedClass}|${state.query}|${state.minDy}|${state.maxPvp}|$_sortColumn|$_sortAsc',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onVisibleItems: (visible) => cubit.hydrateProfiles(
                visible.map((item) => item.ticker),
              ),
              itemBuilder: (_, sec, i) {
                final isCompared = state.compareTickers.contains(sec.ticker);
                return Column(
                  children: [
                    _ScreenerDesktopRow(
                      sec: sec,
                      isCompared: isCompared,
                      onToggleCompare: () =>
                          cubit.toggleCompareTicker(sec.ticker),
                      onQuickAlert: () {
                        _alertTickerCtrl.text = sec.ticker;
                        _alertPriceCtrl.text =
                            (sec.price * 0.95).toStringAsFixed(2);
                        setState(() => _tab = _ExploreSubTab.alertas);
                      },
                    ),
                    if (i < items.length - 1)
                      Divider(height: 1, color: c.borderSubtle),
                  ],
                );
              },
            ),
          ] else
            CntPagedList<ScreenerSecurityEntity>(
              items: items,
              filterKey:
                  '${state.selectedClass}|${state.query}|${state.minDy}|${state.maxPvp}',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onVisibleItems: (visible) => cubit.hydrateProfiles(
                visible.map((item) => item.ticker),
              ),
              itemBuilder: (_, sec, i) {
                return _ScreenerMobileCard(
                  sec: sec,
                  isCompared: state.compareTickers.contains(sec.ticker),
                  onToggleCompare: () => cubit.toggleCompareTicker(sec.ticker),
                );
              },
            ),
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
    final fiis = _sorted(
      _fiiSegmentFilter == 'Todos'
          ? allFiis
          : allFiis
              .where((f) => (f.fiiSegment ?? '') == _fiiSegmentFilter)
              .toList(),
    );

    return CntSectionCard(
      title: 'Radar de Fundos Imobiliários (FIIs)',
      subtitle: 'P/VP, Dividend Yield, vacância física e último rendimento',
      action: CntSegmentedTabs<String>(
        selected: _fiiSegmentFilter,
        onChanged: (seg) => setState(() => _fiiSegmentFilter = seg),
        items: const [
          (id: 'Todos', label: 'Todos'),
          (id: 'Tijolo', label: 'Tijolo'),
          (id: 'Papel', label: 'Papel'),
          (id: 'Híbrido', label: 'Híbrido'),
          (id: 'FOF', label: 'FOF'),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.isLoading && fiis.isEmpty)
            const CntListSkeleton(label: 'Carregando FIIs')
          else if (fiis.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
              child: Column(
                children: [
                  Icon(LucideIcons.searchX, size: 28, color: c.textSecondary),
                  const SizedBox(height: 10),
                  Text(
                    'Nenhum FII encontrado na categoria "$_fiiSegmentFilter".',
                    textAlign: TextAlign.center,
                    style: t.bodySemiBold,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Limpe o filtro para visualizar todos os fundos monitorados.',
                    textAlign: TextAlign.center,
                    style: t.label,
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: () => setState(() => _fiiSegmentFilter = 'Todos'),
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
                  label: 'FUNDO / SEGMENTO',
                  alignRight: false,
                  sort: _SortColumn.ticker,
                ),
                (
                  flex: 2,
                  label: 'COTAÇÃO',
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
                (flex: 2, label: 'VACÂNCIA', alignRight: true, sort: null),
                (flex: 2, label: 'CAP RATE', alignRight: true, sort: null),
                (flex: 2, label: 'ÚLT. REND.', alignRight: true, sort: null),
                (flex: 2, label: 'LIQUIDEZ', alignRight: true, sort: null),
              ],
              trailingWidth: 196,
            ),
            CntPagedList<ScreenerSecurityEntity>(
              items: fiis,
              filterKey: '$_fiiSegmentFilter|$_sortColumn|$_sortAsc',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onVisibleItems: (visible) => cubit.hydrateProfiles(
                visible.map((item) => item.ticker),
              ),
              itemBuilder: (_, fii, i) {
                final isCompared = state.compareTickers.contains(fii.ticker);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Row(
                          children: [
                            CntAssetMonogram(
                              ticker: fii.ticker,
                              accentColor:
                                  CntColors.assetClassColors['FIIs'] ?? c.info,
                              size: 32,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(fii.ticker, style: t.bodySemiBold),
                                  Text(
                                    () {
                                      final parts = <String>[
                                        if ((fii.fiiSegment ?? '')
                                            .trim()
                                            .isNotEmpty)
                                          fii.fiiSegment!.trim(),
                                        if (fii.sector.trim().isNotEmpty &&
                                            !fii.sector
                                                .toLowerCase()
                                                .contains('miscellaneous'))
                                          fii.sector.trim(),
                                      ];
                                      return parts.isEmpty
                                          ? 'FII'
                                          : parts.join(' · ');
                                    }(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.micro,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          AppFormatters.brl(fii.price),
                          textAlign: TextAlign.right,
                          style: t.tableValue,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          fii.pvp > 0
                              ? CntFormat.multiple(fii.pvp)
                              : '—',
                          textAlign: TextAlign.right,
                          style: t.tableValue.copyWith(
                            color: fii.pvp > 0 && fii.pvp <= 1.0
                                ? c.positive
                                : c.textPrimary,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          fii.dyPct > 0
                              ? CntFormat.percent(
                                  fii.dyPct,
                                  decimals: 2,
                                  showPlusSign: false,
                                )
                              : '—',
                          textAlign: TextAlign.right,
                          style: t.tableValue.copyWith(color: c.positive),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          fii.vacancyPct != null
                              ? CntFormat.percent(
                                  fii.vacancyPct!,
                                  decimals: 1,
                                  showPlusSign: false,
                                )
                              : '—',
                          textAlign: TextAlign.right,
                          style: t.label.copyWith(
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          fii.capRatePct != null
                              ? CntFormat.percent(
                                  fii.capRatePct!,
                                  decimals: 1,
                                  showPlusSign: false,
                                )
                              : '—',
                          textAlign: TextAlign.right,
                          style: t.label.copyWith(
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          fii.lastDividendBrl != null
                              ? AppFormatters.brl(fii.lastDividendBrl!)
                              : '—',
                          textAlign: TextAlign.right,
                          style: t.tableValue,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          fii.dailyLiquidityM != null
                              ? AppFormatters.brl(fii.dailyLiquidityM! * 1000000)
                              : '—',
                          textAlign: TextAlign.right,
                          style: t.tableValue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 196,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () =>
                                  cubit.toggleCompareTicker(fii.ticker),
                              child: Text(
                                isCompared ? 'No Comp.' : 'Comparar',
                              ),
                            ),
                            const SizedBox(width: 4),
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
              filterKey: _fiiSegmentFilter,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onVisibleItems: (visible) => cubit.hydrateProfiles(
                visible.map((item) => item.ticker),
              ),
              itemBuilder: (_, fii, i) => _ScreenerMobileCard(
                sec: fii,
                isCompared: state.compareTickers.contains(fii.ticker),
                onToggleCompare: () => cubit.toggleCompareTicker(fii.ticker),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildComparatorTab(BuildContext context, ExploreState state) {
    final c = context.cnt;
    final t = context.cntText;
    final cubit = context.read<ExploreCubit>();
    final items = state.compareSecurities;
    final isMobile = MediaQuery.sizeOf(context).width < 768;

    // 15 official comparator metrics matching openspec/_web_ref/src/views/ComparatorView.tsx
    final metrics = <_CompareMetricSpec>[
      _CompareMetricSpec(
        group: 'Qualidade & Valuation',
        label: 'Score Fundamentalista (0–100)',
        higherIsBetter: true,
        extract: (s) => s.pl > 0 || s.pvp > 0 || s.dyPct > 0 || s.roePct > 0
            ? s.fundamentalScore.toDouble()
            : null,
        format: (v) => '${v.round()} pts',
      ),
      _CompareMetricSpec(
        group: 'Qualidade & Valuation',
        label: 'Margem Preço Teto Bazin (6%)',
        higherIsBetter: true,
        extract: (s) => s.bazinMarginPct,
        format: (v) => '${v > 0 ? '+' : ''}${v.toStringAsFixed(1)}%',
      ),
      _CompareMetricSpec(
        group: 'Qualidade & Valuation',
        label: 'Margem Valor Justo Graham',
        higherIsBetter: true,
        extract: (s) => s.grahamMarginPct,
        format: (v) => '${v > 0 ? '+' : ''}${v.toStringAsFixed(1)}%',
      ),
      _CompareMetricSpec(
        group: 'Múltiplos',
        label: 'P/L',
        higherIsBetter: false,
        extract: (s) => s.pl > 0 ? s.pl : null,
        format: (v) => '${v.toStringAsFixed(1)}x',
      ),
      _CompareMetricSpec(
        group: 'Múltiplos',
        label: 'P/VP',
        higherIsBetter: false,
        extract: (s) => s.pvp > 0 ? s.pvp : null,
        format: (v) => '${v.toStringAsFixed(2)}x',
      ),
      _CompareMetricSpec(
        group: 'Múltiplos',
        label: 'EV / EBITDA',
        higherIsBetter: false,
        extract: (s) => s.evEbitda,
        format: (v) => '${v.toStringAsFixed(1)}x',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'Dividend Yield (12m)',
        higherIsBetter: true,
        extract: (s) => s.dyPct > 0 ? s.dyPct : null,
        format: (v) => '${v.toStringAsFixed(2)}%',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'ROE',
        higherIsBetter: true,
        extract: (s) => s.roePct > 0 ? s.roePct : null,
        format: (v) => '${v.toStringAsFixed(1)}%',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'ROIC',
        higherIsBetter: true,
        extract: (s) => s.roicPct,
        format: (v) => '${v.toStringAsFixed(1)}%',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'Margem Líquida',
        higherIsBetter: true,
        extract: (s) => s.netMarginPct,
        format: (v) => '${v.toStringAsFixed(1)}%',
      ),
      _CompareMetricSpec(
        group: 'Endividamento & Crescimento',
        label: 'Dívida Líq. / EBITDA',
        higherIsBetter: false,
        extract: (s) => s.debtEbitda,
        format: (v) => '${v.toStringAsFixed(2)}x',
      ),
      _CompareMetricSpec(
        group: 'Endividamento & Crescimento',
        label: 'CAGR Receitas (5a)',
        higherIsBetter: true,
        extract: (s) => s.cagrRev5yPct,
        format: (v) => '${v.toStringAsFixed(1)}%',
      ),
      _CompareMetricSpec(
        group: 'Endividamento & Crescimento',
        label: 'CAGR Lucros (5a)',
        higherIsBetter: true,
        extract: (s) => s.cagrNet5yPct,
        format: (v) => '${v.toStringAsFixed(1)}%',
      ),
      _CompareMetricSpec(
        group: 'Risco',
        label: 'Volatilidade Anualizada',
        higherIsBetter: false,
        extract: (s) => s.annualVolatilityPct,
        format: (v) => '${v.toStringAsFixed(1)}%',
      ),
      _CompareMetricSpec(
        group: 'Risco',
        label: 'Beta vs IBOV',
        higherIsBetter: false,
        extract: (s) => s.beta,
        format: (v) => v.toStringAsFixed(2),
      ),
    ];

    // Automatic win tally per ticker across all 15 metrics
    final winCounts = <String, int>{for (final s in items) s.ticker: 0};
    final metricBestVal = <int, double?>{};
    if (items.length >= 2) {
      for (var mIdx = 0; mIdx < metrics.length; mIdx++) {
        final metric = metrics[mIdx];
        final valid = <({String ticker, double val})>[];
        for (final s in items) {
          final v = metric.extract(s);
          if (v != null) valid.add((ticker: s.ticker, val: v));
        }
        if (valid.length < 2) {
          metricBestVal[mIdx] = null;
          continue;
        }
        double best = valid.first.val;
        for (final entry in valid.skip(1)) {
          if (metric.higherIsBetter ? entry.val > best : entry.val < best) {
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
      if (MediaQuery.sizeOf(context).width < 768) {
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
                      Text(
                        metric.label,
                        style: t.labelSemiBold,
                      ),
                      Text(
                        metric.group,
                        style: t.micro,
                      ),
                      const SizedBox(height: 8),
                      if (items.length <= 2)
                        Row(
                          children: [
                            for (var sIdx = 0; sIdx < items.length; sIdx++) ...[
                              Expanded(
                                child: () {
                                  final s = items[sIdx];
                                  final raw = metric.extract(s);
                                  final isWinner = raw != null &&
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
                            for (var rowStart = 0;
                                rowStart < items.length;
                                rowStart += 2) ...[
                              Row(
                                children: [
                                  for (var sIdx = rowStart;
                                      sIdx < rowStart + 2;
                                      sIdx++) ...[
                                    Expanded(
                                      child: sIdx < items.length
                                          ? () {
                                              final s = items[sIdx];
                                              final raw = metric.extract(s);
                                              final isWinner = raw != null &&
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
                                                                ? metric
                                                                    .format(raw)
                                                                : 'N/D',
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: t.tableValue
                                                                .copyWith(
                                                              color: isWinner
                                                                  ? c.positive
                                                                  : (raw == null
                                                                      ? c.textSecondary
                                                                      : c.textPrimary),
                                                              fontWeight: isWinner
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
                child: Text('INDICADOR (15 MÉTRICAS)', style: t.micro),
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
                        Text(metric.label, style: t.label.copyWith(color: c.textPrimary)),
                        Text(metric.group, style: t.micro.copyWith(fontSize: 10)),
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
      subtitle:
          'O melhor indicador em cada linha é destacado automaticamente com troféu para acelerar sua decisão.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                  final priceStr = s.assetClass == AssetClass.stocksEua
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
                                onTap: () => context.go(
                                  '/assets?ticker=${Uri.encodeComponent(s.ticker)}',
                                ),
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
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: wins > 0
                                    ? c.positiveSoft
                                    : c.elevated,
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
              if (items.length < 4 && availableToAdd.isNotEmpty)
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
                      Text('+ Adicionar ativo (${items.length}/4)', style: t.micro),
                      const SizedBox(height: 6),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          isDense: true,
                          hint: Text('Escolher ticker...', style: t.label),
                          dropdownColor: c.elevated,
                          style: t.body,
                          items: [
                            for (final avail in availableToAdd)
                              DropdownMenuItem(
                                value: avail.ticker,
                                child: Text(
                                  '${avail.ticker} · ${avail.sector}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (tk) {
                            if (tk != null) {
                              CntHaptics.selection();
                              cubit.toggleCompareTicker(tk);
                            }
                          },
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
              'Adicione de 1 a 4 ativos para comparar. A mesa começa vazia até a sua escolha.',
              style: t.label,
            )
          else ...[
            buildMatrixTable(),
            const SizedBox(height: 20),
            Text('Comparativo Visual — DY 12m vs ROE (%)', style: t.bodySemiBold),
            const SizedBox(height: 8),
            CntFundamentalsBarChart(
              data: [
                for (final s in items)
                  FundamentalBarItem(
                    label: s.ticker,
                    primaryValue: s.dyPct,
                    secondaryValue: s.roePct,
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
          subtitle: 'Monitore gatilhos de compra ou realização em tempo real',
          child: LayoutBuilder(
            builder: (ctx, box) {
              final isCompact = box.maxWidth < 600;
              final tickerField = SizedBox(
                width: isCompact ? double.infinity : 170,
                child: CntFieldWell(
                  label: 'Ticker',
                  child: TextField(
                    controller: _alertTickerCtrl,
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
                onPressed: () {
                  final ticker = _alertTickerCtrl.text.trim().toUpperCase();
                  final target = double.tryParse(
                    _alertPriceCtrl.text.replaceAll(',', '.'),
                  );
                  if (ticker.isEmpty || target == null || target <= 0) {
                    CntHaptics.heavy();
                    return;
                  }
                  CntHaptics.medium();
                  final now = DateTime.now();
                  bloc.add(
                    PriceAlertSaved(
                      PriceAlertEntity(
                        id: 'alert-${now.millisecondsSinceEpoch}',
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
                  _alertTickerCtrl.clear();
                  _alertPriceCtrl.clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Alerta criado para $ticker (${AppFormatters.brl(target)}).',
                      ),
                    ),
                  );
                },
                icon: const Icon(LucideIcons.bellPlus, size: 15),
                label: const Text('Criar alerta'),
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
        const SizedBox(height: 16),
        CntSectionCard(
          title: 'Alertas Monitorados (${alertsState.evaluated.length})',
          subtitle: alertsState.triggeredCount > 0
              ? '${CntFormat.plural(alertsState.triggeredCount, 'gatilho atingido', 'gatilhos atingidos')} agora'
              : 'Nenhum gatilho disparado no momento',
          child: alertsState.evaluated.isEmpty
              ? Text('Nenhum alerta criado ainda.', style: t.label)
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
                            color: ev.isTriggered ? c.positiveSoft : c.elevated,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            LucideIcons.bellRing,
                            size: 16,
                            color: ev.isTriggered ? c.positive : c.textSecondary,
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
                          onPressed: () =>
                              bloc.add(PriceAlertDeleted(alert.id)),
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
    required List<({int flex, String label, bool alignRight, _SortColumn? sort})>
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
                  ? Text(
                      col.label,
                      textAlign:
                          col.alignRight ? TextAlign.right : TextAlign.left,
                      style: t.micro.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    )
                  : CntPressable(
                      borderRadius: BorderRadius.circular(6),
                      haptic: CntHapticLevel.selection,
                      onTap: () => _toggleSort(col.sort!),
                      child: Row(
                        mainAxisAlignment: col.alignRight
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        children: [
                          Flexible(
                            child: Text(
                              col.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: col.alignRight
                                  ? TextAlign.right
                                  : TextAlign.left,
                              style: t.micro.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.6,
                                color: _sortColumn == col.sort
                                    ? c.primary
                                    : c.textSecondary,
                              ),
                            ),
                          ),
                          if (_sortColumn == col.sort) ...[
                            const SizedBox(width: 3),
                            Icon(
                              _sortAsc
                                  ? LucideIcons.arrowUp
                                  : LucideIcons.arrowDown,
                              size: 11,
                              color: c.primary,
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
          SizedBox(
            width: trailingWidth,
            child: Text(
              'AÇÕES',
              textAlign: TextAlign.right,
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

class _ScreenerDesktopRow extends StatelessWidget {
  const _ScreenerDesktopRow({
    required this.sec,
    required this.isCompared,
    required this.onToggleCompare,
    required this.onQuickAlert,
  });

  final ScreenerSecurityEntity sec;
  final bool isCompared;
  final VoidCallback onToggleCompare;
  final VoidCallback onQuickAlert;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final classColor =
        CntColors.assetClassColors[sec.assetClass.label] ?? c.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Row(
              children: [
                CntAssetMonogram(
                  ticker: sec.ticker,
                  accentColor: classColor,
                  size: 32,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sec.ticker, style: t.bodySemiBold),
                      Text(
                        '${sec.name} · ${sec.sector}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.micro,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              AppFormatters.brl(sec.price),
              textAlign: TextAlign.right,
              style: t.tableValue,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              sec.pl > 0 ? '${sec.pl.toStringAsFixed(1)}x' : 'N/A',
              textAlign: TextAlign.right,
              style: t.label.copyWith(fontFeatures: CntTheme.tabular),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              sec.pvp > 0 ? '${sec.pvp.toStringAsFixed(2)}x' : 'N/A',
              textAlign: TextAlign.right,
              style: t.tableValue.copyWith(
                color: sec.pvp > 0 && sec.pvp <= 1.0 ? c.positive : c.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              sec.dyPct > 0 ? '${sec.dyPct.toStringAsFixed(1)}%' : 'N/A',
              textAlign: TextAlign.right,
              style: t.tableValue.copyWith(
                color: sec.dyPct > 0 ? c.positive : c.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              sec.roePct > 0 ? '${sec.roePct.toStringAsFixed(1)}%' : 'N/A',
              textAlign: TextAlign.right,
              style: t.label.copyWith(fontFeatures: CntTheme.tabular),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 272,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: onToggleCompare,
                  child: Text(isCompared ? 'No Comp.' : 'Comparar'),
                ),
                IconButton(
                  tooltip: 'Gráfico ao Vivo',
                  onPressed: () {
                    CntHaptics.light();
                    context.go(
                      '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(sec.ticker)}',
                    );
                  },
                  icon: Icon(
                    LucideIcons.chartCandlestick,
                    size: 15,
                    color: c.textSecondary,
                  ),
                ),
                IconButton(
                  tooltip: 'Criar Alerta',
                  onPressed: onQuickAlert,
                  icon: Icon(
                    LucideIcons.bell,
                    size: 15,
                    color: c.textSecondary,
                  ),
                ),
                IconButton(
                  tooltip: 'Lançar na carteira',
                  onPressed: () => QuickComposerSheet.show(
                    context,
                    initialTicker: sec.ticker,
                    initialAssetClass: sec.assetClass,
                  ),
                  icon: Icon(LucideIcons.plus, size: 15, color: c.primary),
                ),
              ],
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
  });

  final ScreenerSecurityEntity sec;
  final bool isCompared;
  final VoidCallback onToggleCompare;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final classColor =
        CntColors.assetClassColors[sec.assetClass.label] ?? c.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CntAssetMonogram(
              ticker: sec.ticker,
              accentColor: classColor,
              size: 32,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(sec.ticker, style: t.bodySemiBold),
                  Text(
                    '${sec.name} · ${sec.sector}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.micro,
                  ),
                ],
              ),
            ),
            Text(AppFormatters.brl(sec.price), style: t.tableValue),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'P/VP ${CntFormat.multiple(sec.pvp)} · DY ${CntFormat.percent(sec.dyPct, decimals: 1)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.label.copyWith(
                  color: c.positive,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            CntPressable(
              borderRadius: BorderRadius.circular(8),
              haptic: CntHapticLevel.selection,
              onTap: onToggleCompare,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isCompared ? c.primarySoft : c.card,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isCompared ? c.primary : c.borderSubtle,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isCompared) ...[
                      Icon(LucideIcons.check, size: 13, color: c.primary),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      isCompared ? 'No Comparador' : 'Comparar',
                      style: t.labelSemiBold.copyWith(
                        color: isCompared ? c.primary : c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ExploreMetricSlider extends StatelessWidget {
  const _ExploreMetricSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.cntText.micro),
          CntSlider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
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
    required this.higherIsBetter,
    required this.extract,
    required this.format,
  });

  final String group;
  final String label;
  final bool higherIsBetter;
  final double? Function(ScreenerSecurityEntity) extract;
  final String Function(double) format;
}

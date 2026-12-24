import '../widgets/quick_composer_sheet.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import '../widgets/asset_class_row.dart';
import '../widgets/asset_perspectives.dart';
import '../../domain/services/position_insights.dart';

import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_read_status.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_filters.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/position_sparkline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/asset_class_summary_service.dart';

import '../widgets/open_portfolio_position.dart';

import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _AssetsViewMode { byClass, flat }

String _assetSubtitle(PortfolioAssetEntity asset) {
  final name = asset.name.trim();
  return name.isEmpty || name.toUpperCase() == asset.ticker.toUpperCase()
      ? asset.assetClass.label
      : name;
}

/// Market activity, portfolio positions and their Raio-X detail.
class AssetsPage extends StatefulWidget {
  const AssetsPage({super.key, this.initialTicker});

  final String? initialTicker;

  @override
  State<AssetsPage> createState() => _AssetsPageState();
}

class _AssetsPageState extends State<AssetsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  final AssetClassSummaryService _classSummaryService =
      const AssetClassSummaryService();
  _AssetsViewMode _viewMode = _AssetsViewMode.byClass;
  PositionOrder _order = PositionOrder.balance;
  bool _descending = true;
  final _expanded = <String>{};
  void _sort(PositionOrder next) => setState(() {
    _descending = _order == next ? !_descending : next != PositionOrder.ticker;
    _order = next;
  });
  // Searches reveal matches without changing which groups the user opened.
  final _expandedClasses = <AssetClass>{};
  final _collapsedMatches = <AssetClass>{};
  AssetClass? _classFilter;
  bool _onlyDiscounted = false;
  bool _onlyDividendPayers = false;
  bool _onlyPricingGaps = false;
  String? _selectedAssetId;
  String? _deepLinkTicker;
  bool _deepLinkOpened = false;

  @override
  void initState() {
    super.initState();
    _applyDeepLinkTicker(widget.initialTicker);
  }

  @override
  void didUpdateWidget(covariant AssetsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTicker != widget.initialTicker) {
      _applyDeepLinkTicker(widget.initialTicker);
    }
  }

  void _applyDeepLinkTicker(String? raw) {
    final clean = raw?.trim().toUpperCase();
    if (clean == null || clean.isEmpty) {
      _deepLinkTicker = null;
      _deepLinkOpened = false;
      return;
    }
    _deepLinkTicker = clean;
    _selectedAssetId = null;
    _deepLinkOpened = false;
  }

  void _openRaioX(PortfolioAssetEntity asset) {
    setState(() => _selectedAssetId = asset.id);
    openPortfolioPosition(context, asset, subtitle: _assetSubtitle(asset));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _query = "";
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PortfolioBloc, PortfolioState>(
      builder: (context, state) {
        final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
        final allAssets = state.snapshot.assets;
        final query = _query.trim().toLowerCase();

        final incomeTickers = state.snapshot.transactions
            .where(
              (tx) => tx.type.isIncome && (tx.ticker ?? '').trim().isNotEmpty,
            )
            .map((tx) => tx.ticker!.trim().toUpperCase())
            .toSet();
        final filtered = allAssets.where((asset) {
          if (_onlyPricingGaps && !asset.hasPricingGap) return false;
          final paysIncome =
              (asset.dy12m ?? 0) > 0 ||
              (asset.totalDividendsBrl ?? 0) > 0 ||
              incomeTickers.contains(asset.ticker.toUpperCase());
          if (_onlyDividendPayers && !paysIncome) {
            return false;
          }
          if (_classFilter != null && asset.assetClass != _classFilter) {
            return false;
          }
          if (_onlyDiscounted &&
              (asset.investedBrl <= 0 || asset.profitPct > 12)) {
            return false;
          }
          if (query.isEmpty) return true;
          return asset.ticker.toLowerCase().contains(query) ||
              asset.name.toLowerCase().contains(query) ||
              asset.sector.toLowerCase().contains(query);
        }).toList()..sort((a, b) => b.balanceBrl.compareTo(a.balanceBrl));

        PortfolioAssetEntity? selectedAsset;
        if (_deepLinkTicker != null && !state.pending && !state.unavailable) {
          final owned = allAssets
              .where((a) => a.ticker.toUpperCase() == _deepLinkTicker)
              .firstOrNull;
          selectedAsset = owned ?? marketReferenceAsset(_deepLinkTicker!);
          if (!_deepLinkOpened) {
            _deepLinkOpened = true;
            final target = selectedAsset;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || _deepLinkTicker != target.ticker.toUpperCase()) {
                return;
              }
              _openRaioX(target);
            });
          }
        } else if (_selectedAssetId != null) {
          selectedAsset = filtered
              .where((a) => a.id == _selectedAssetId)
              .firstOrNull;
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 768;
            final horizontalPadding = isWide ? 24.0 : 16.0;

            final portfolioTotalBrl = allAssets.fold<double>(
              0,
              (acc, a) => acc + a.balanceBrl,
            );
            final filteredIds = filtered.map((a) => a.id).toSet();
            final classGroups = _classSummaryService.groupByClass(
              filtered,
              portfolioTotalBrl: portfolioTotalBrl,
              bffClassSummaries: state.snapshot.classSummaries
                  .where(
                    (summary) => !allAssets.any(
                      (asset) =>
                          asset.assetClass == summary.assetClass &&
                          !filteredIds.contains(asset.id),
                    ),
                  )
                  .toList(),
            );

            final masterPane = _buildPositions(
              context,
              filtered: filtered,
              classGroups: classGroups,
              selectedAsset: selectedAsset,
              isMasked: isMasked,
              hydratingTickers: state.hydratingTickers,
              walletEmpty: allAssets.isEmpty,
              readState: state,
            );

            return Padding(
              padding: EdgeInsets.all(horizontalPadding),
              child: masterPane,
            );
          },
        );
      },
    );
  }

  Widget _buildPositions(
    BuildContext context, {
    required List<PortfolioAssetEntity> filtered,
    required List<AssetClassGroupSummary> classGroups,
    required PortfolioAssetEntity? selectedAsset,
    required bool isMasked,
    required Set<String> hydratingTickers,
    required bool walletEmpty,
    required PortfolioState readState,
  }) {
    final c = context.cnt;
    final loading = walletEmpty && readState.pending && !readState.unavailable;
    if (walletEmpty && !loading) {
      if (readState.unavailable) {
        return const SingleChildScrollView(child: PortfolioReadFailure());
      }
      if (readState.snapshot.transactions.isNotEmpty ||
          readState.snapshot.consolidatedHistory.isNotEmpty) {
        return const CntClosedPortfolioState();
      }
      return const CntEmptyPortfolioState.start(
        title: 'Nenhuma posição na carteira',
      );
    }
    final insights = PositionInsights(
      readState.snapshot,
      filtered,
      quotes: readState.liveQuotes,
    );
    final grouped = _viewMode == _AssetsViewMode.byClass;
    final ordered = grouped
        ? filtered
        : insights.ordered(filtered, _order, _descending);
    final hasFilter =
        _classFilter != null ||
        _onlyDiscounted ||
        _onlyDividendPayers ||
        _onlyPricingGaps;
    final showMatches = hasFilter || _query.trim().isNotEmpty;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final grouping = CntUnderlineTabs<_AssetsViewMode>.labels(
      iconFor: (mode) => mode == _AssetsViewMode.byClass
          ? LucideIcons.layers
          : LucideIcons.list,
      selected: _viewMode,
      onChanged: (mode) => setState(() {
        _viewMode = mode;
      }),
      items: [
        (
          id: _AssetsViewMode.byClass,
          label: loading ? 'Por Classe' : 'Por Classe (${classGroups.length})',
        ),
        (
          id: _AssetsViewMode.flat,
          label: loading ? 'Lista' : 'Lista (${filtered.length})',
        ),
      ],
    );
    final filters = PortfolioFilters(
      area: FilterArea.assets,
      controller: _searchCtrl,
      applied: PortfolioCriteria(
        assetClass: _classFilter,
        flags: {
          if (_onlyPricingGaps) PortfolioFlag.pricingGap,
          if (_onlyDiscounted) PortfolioFlag.margin,
          if (_onlyDividendPayers) PortfolioFlag.payers,
        },
      ),
      onSearch: (q) => setState(() {
        _query = q;
        _collapsedMatches.clear();
      }),
      onApply: (next, q) => setState(() {
        _query = q;
        _collapsedMatches.clear();
        _classFilter = next.assetClass;
        _onlyPricingGaps = next.flags.contains(PortfolioFlag.pricingGap);
        _onlyDiscounted = next.flags.contains(PortfolioFlag.margin);
        _onlyDividendPayers = next.flags.contains(PortfolioFlag.payers);
      }),
    );
    final listKey = ValueKey((
      _query,
      _classFilter,
      _onlyDiscounted,
      _onlyDividendPayers,
      _onlyPricingGaps,
      _viewMode,
      _order,
      _descending,
    ));
    return LayoutBuilder(
      builder: (context, box) {
        final columnsVisible = MarketColumns.fits(box.maxWidth - 28, scale);
        final columns = !loading && filtered.isNotEmpty && columnsVisible
            ? CntTableHeader(
                inset: 14,
                child: MarketColumns.header(
                  order: _order,
                  descending: _descending,
                  onSort: _sort,
                  byClass: grouped,
                ),
              )
            : null;
        final summary = loading
            ? const AssetSurface(
                padding: EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Posições · Saldo da seleção'),
                    CntBone(.55, 20),
                  ],
                ),
              )
            : MarketSnapshotHeader(
                data: insights,
                groups: classGroups,
                count: filtered.length,
                all: readState.snapshot.assets.length,
                orderMenu: columnsVisible || filtered.isEmpty
                    ? null
                    : PositionOrderMenu(
                        order: _order,
                        descending: _descending,
                        onSort: _sort,
                      ),
                onOpen: _openRaioX,
                masked: isMasked,
              );
        final toolbar = box.maxWidth >= 900 * scale
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: filters),
                  const SizedBox(width: 12),
                  grouping,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(alignment: Alignment.centerLeft, child: grouping),
                  const SizedBox(height: 8),
                  filters,
                ],
              );
        final positions = !loading && filtered.isEmpty
            ? SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(LucideIcons.search, size: 22, color: c.textSecondary),
                    const SizedBox(height: 10),
                    Text(
                      'Nenhuma posição neste filtro',
                      style: context.cntText.bodySemiBold,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      hasFilter
                          ? 'Altere os filtros ou mostre todas as posições.'
                          : 'Tente outro ticker, empresa ou setor.',
                      textAlign: TextAlign.center,
                      style: context.cntText.label.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => setState(() {
                        _query = '';
                        _searchCtrl.clear();
                        _classFilter = null;
                        _onlyDiscounted = false;
                        _onlyDividendPayers = false;
                        _onlyPricingGaps = false;
                        _collapsedMatches.clear();
                      }),
                      child: Text(
                        hasFilter
                            ? 'Mostrar todas as posições'
                            : 'Limpar busca',
                      ),
                    ),
                  ],
                ),
              )
            : grouped
            ? ListView.separated(
                shrinkWrap: true,
                key: listKey,
                primary: false,
                padding: EdgeInsets.zero,
                itemCount: loading ? 4 : classGroups.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  thickness: 1,
                  indent: 18,
                  endIndent: 18,
                  color: c.borderSubtle.withValues(
                    alpha: c.borderSubtle.a * .5,
                  ),
                ),
                itemBuilder: (context, index) {
                  if (loading) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: AssetPositionRow(byClass: true),
                    );
                  }
                  final group = classGroups[index];
                  final key = group.assetClass;
                  final collapsed = showMatches
                      ? _collapsedMatches.contains(key)
                      : !_expandedClasses.contains(key);
                  final section = _buildClassGroupSection(
                    context,
                    group: group,
                    insights: insights,
                    columns: columns,
                    onToggle: () => setState(() {
                      final classes = showMatches
                          ? _collapsedMatches
                          : _expandedClasses;
                      if (!classes.add(key)) classes.remove(key);
                    }),
                    collapsed: collapsed,
                    selectedAsset: selectedAsset,
                    isMasked: isMasked,
                    hydratingTickers: hydratingTickers,
                  );
                  return index == 0
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [const AssetClassRow.labels(), section],
                        )
                      : section;
                },
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?columns,
                  Expanded(
                    child: ListView.separated(
                      key: listKey,
                      primary: false,
                      itemCount: loading ? 5 : filtered.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: c.borderSubtle),
                      itemBuilder: (context, index) => _buildAssetRow(
                        context,
                        asset: loading ? null : ordered[index],
                        insights: insights,
                        selectedAsset: selectedAsset,
                        isMasked: isMasked,
                        hydratingTickers: hydratingTickers,
                      ),
                    ),
                  ),
                ],
              );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * .40),
              child: SingleChildScrollView(primary: false, child: summary),
            ),
            const SizedBox(height: 12),
            if (!walletEmpty && readState.unavailable)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: box.maxHeight * .24),
                child: const SingleChildScrollView(
                  child: PortfolioReadFailure(stale: true),
                ),
              ),
            Flexible(
              child: LayoutBuilder(
                builder: (context, area) => AssetSurface(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: area.maxHeight * .64,
                        ),
                        child: SingleChildScrollView(
                          primary: false,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: toolbar,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Flexible(child: positions),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildClassGroupSection(
    BuildContext context, {
    required AssetClassGroupSummary group,
    required PositionInsights insights,
    required Widget? columns,
    required VoidCallback onToggle,
    required bool collapsed,
    required PortfolioAssetEntity? selectedAsset,
    required bool isMasked,
    required Set<String> hydratingTickers,
  }) {
    final c = context.cnt;
    final report = context.read<PortfolioBloc>().state.snapshot.returnReport;
    double? classReturn = group.profitabilityPct;
    if (report != null) {
      classReturn = null;
      for (final series
          in (report['classes'] as List? ?? []).whereType<Map>()) {
        if (series['key'] != group.assetClass.label) continue;
        final points = series['points'] as List;
        if (points.isEmpty) continue;
        final last = points.last as Map;
        if (report['through'].toString().startsWith(
          last['input']['month'].toString(),
        )) {
          classReturn = (last['linkedPct'] as num?)?.toDouble();
        }
      }
    }
    final visibleAssets = collapsed
        ? const <PortfolioAssetEntity>[]
        : insights.ordered(group.assets, _order, _descending);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AssetClassRow(
          group: group,
          classReturn: classReturn,
          masked: isMasked,
          expanded: !collapsed,
          onToggle: onToggle,
        ),
        if (!collapsed) ...[
          Divider(height: 1, color: c.borderSubtle),
          ?columns,
          for (var i = 0; i < visibleAssets.length; i++) ...[
            _buildAssetRow(
              context,
              asset: visibleAssets[i],
              insights: insights,
              selectedAsset: selectedAsset,
              isMasked: isMasked,
              hydratingTickers: hydratingTickers,
            ),
            if (i < visibleAssets.length - 1)
              Divider(height: 1, color: c.borderSubtle),
          ],
        ],
      ],
    );
  }

  Widget _buildAssetRow(
    BuildContext context, {
    required PortfolioAssetEntity? asset,
    required PositionInsights insights,
    required PortfolioAssetEntity? selectedAsset,
    required bool isMasked,
    required Set<String> hydratingTickers,
  }) => AssetPositionRow(
    insights: insights,
    expanded: asset != null && _expanded.contains(asset.id),
    onExpand: asset == null
        ? null
        : () => setState(() {
            if (!_expanded.add(asset.id)) _expanded.remove(asset.id);
          }),
    byClass: _viewMode == _AssetsViewMode.byClass,
    asset: asset,
    selectedAsset: selectedAsset,
    isMasked: isMasked,
    hydratingTickers: hydratingTickers,
    onOpen: _openRaioX,
  );
}

class AssetPositionRow extends StatelessWidget {
  const AssetPositionRow({
    super.key,
    required this.byClass,
    this.asset,
    this.selectedAsset,
    this.isMasked = false,
    this.hydratingTickers = const {},
    this.onOpen,
    this.insights,
    this.expanded = false,
    this.onExpand,
  });
  final PositionInsights? insights;
  final bool expanded;
  final VoidCallback? onExpand;
  final bool byClass, isMasked;
  final PortfolioAssetEntity? asset, selectedAsset;
  final Set<String> hydratingTickers;
  final ValueChanged<PortfolioAssetEntity>? onOpen;

  @override
  Widget build(BuildContext context) {
    final asset = this.asset;
    final c = context.cnt;
    final t = context.cntText;
    final isSelected = asset != null && asset.id == selectedAsset?.id;
    final variationPct = asset?.effectiveVariationPct ?? 0.0;
    final profitabilityPct = asset?.effectiveProfitabilityPct ?? 0.0;
    final reference = asset?.referenceBrl;
    final referenceText = reference == null
        ? '—'
        : asset!.lacksValuation
        ? 'Custo ${AppFormatters.brl(reference)}'
        : AppFormatters.brl(reference);
    final missingReturn =
        asset == null ||
        asset.missingObservedReturn ||
        (asset.hasPricingGap && asset.profitabilityPct == null);
    final variationText =
        asset != null && asset.hasPricingGap && asset.variationPct == null
        ? '—'
        : AppFormatters.percent(variationPct);
    final positive = variationPct >= 0;
    final rentPositive = profitabilityPct >= 0;
    final classColor = asset == null
        ? c.textSecondary
        : c.assetClassColor(asset.assetClass.label);

    return CntPressable(
      borderRadius: BorderRadius.circular(10),
      haptic: CntHapticLevel.light,
      selected: isSelected,
      enabled: asset != null && onOpen != null,
      onTap: asset == null ? null : () => onOpen?.call(asset),
      child: CntDataRow(
        selected: isSelected || expanded,
        inset: 14,
        dense: MarketColumns.fits(
          MediaQuery.sizeOf(context).width,
          MediaQuery.textScalerOf(context).scale(1),
        ),
        divider: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, box) {
                final scale = MediaQuery.textScalerOf(context).scale(1);
                final stacked = box.maxWidth < 410 * scale;
                final launch = asset == null
                    ? const SizedBox(width: 44, child: CntBone(1, 36))
                    : _PositionLaunchButton(
                        key: ValueKey(asset.id),
                        asset: asset,
                      );
                final more = IconButton(
                  tooltip: expanded
                      ? 'Recolher detalhes · ${asset?.ticker}'
                      : 'Detalhes · ${asset?.ticker}',
                  onPressed: onExpand,
                  icon: Icon(
                    expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                    size: 18,
                    color: c.textSecondary,
                  ),
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 44,
                  ),
                  padding: EdgeInsets.zero,
                );
                final heading = Row(
                  children: [
                    if (asset == null)
                      const SizedBox(width: 34, child: CntBone(1, 34))
                    else
                      CntAssetMonogram(
                        ticker: asset.ticker,
                        brandCode: asset.brandCode,
                        accentColor: classColor,
                        size: 34,
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: asset == null
                          ? const CntAreaSkeleton.custom(
                              area: SkeletonArea.assets,
                              label: 'Carregando posição',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 6,
                                children: [CntBone(.4, 14), CntBone(.75, 11)],
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        asset.ticker,
                                        maxLines: stacked ? null : 1,
                                        overflow: stacked
                                            ? TextOverflow.clip
                                            : TextOverflow.ellipsis,
                                        style: t.tableValue.copyWith(
                                          color: c.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        isMasked
                                            ? '· •••%'
                                            : asset.lacksValuation
                                            ? '· —'
                                            : '· ${CntFormat.percent(asset.weightPct, decimals: 1)}',
                                        maxLines: stacked ? null : 1,
                                        overflow: stacked
                                            ? TextOverflow.clip
                                            : TextOverflow.ellipsis,
                                        style: t.label.copyWith(
                                          color: c.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                if (asset.showPricingContext)
                                  Text(
                                    insights?.quoteFor(asset) == null
                                        ? asset.pricingLabel
                                        : asset.pricingLabel.replaceFirst(
                                            'Última cotação',
                                            'Cotação do saldo',
                                          ),
                                    style: t.labelSemiBold.copyWith(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                Text(
                                  hydratingTickers.contains(
                                        asset.ticker.toUpperCase(),
                                      )
                                      ? 'Sincronizando cotação e perfil…'
                                      : _assetSubtitle(asset),
                                  maxLines: stacked ? null : 1,
                                  overflow: stacked
                                      ? TextOverflow.clip
                                      : TextOverflow.ellipsis,
                                  style: t.label.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    if (stacked) launch,
                  ],
                );
                if (asset != null &&
                    insights != null &&
                    MarketColumns.fits(box.maxWidth, scale)) {
                  return MarketColumns.row(
                    asset: asset,
                    heading: heading,
                    actions: SizedBox(
                      height: 44,
                      child: Row(
                        children: [
                          Expanded(child: more),
                          Expanded(child: launch),
                        ],
                      ),
                    ),
                    data: insights!,
                    masked: isMasked,
                    byClass: byClass,
                  );
                }
                final metrics = asset == null
                    ? const SizedBox(
                        width: 112,
                        child: Column(
                          spacing: 5,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            CntBone(.85, 15),
                            CntBone(.65, 12),
                            CntBone(.65, 12),
                          ],
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isMasked && !asset.lacksValuation) ...[
                            PositionSparkline(asset: asset, width: 44),
                            const SizedBox(width: 10),
                          ],
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                CntMaskedValue(
                                  referenceText,
                                  maxLines: null,
                                  overflow: TextOverflow.clip,
                                  placeholder: 'R\$ •••••',
                                  style: t.tableValue.copyWith(
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                CntMaskedValue(
                                  placeholder: 'Var. •••',
                                  'Var. $variationText',
                                  style: t.labelSemiBold.copyWith(
                                    color: isMasked || variationText == '—'
                                        ? c.textSecondary
                                        : positive
                                        ? c.positive
                                        : c.negative,
                                  ),
                                ),
                                CntMaskedValue(
                                  'Rent. ${(missingReturn ? '—' : AppFormatters.percent(profitabilityPct))}',
                                  maxLines: null,
                                  overflow: TextOverflow.clip,
                                  placeholder: 'Rent. •••',
                                  style: t.labelSemiBold.copyWith(
                                    color: isMasked || missingReturn
                                        ? c.textSecondary
                                        : rentPositive
                                        ? c.positive
                                        : c.negative,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                if (stacked) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      heading,
                      const SizedBox(height: 10),
                      if (asset == null)
                        const Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            SizedBox(width: 100, child: CntBone(1, 16)),
                            SizedBox(width: 75, child: CntBone(1, 14)),
                            SizedBox(width: 75, child: CntBone(1, 14)),
                          ],
                        )
                      else
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            if (!isMasked && !asset.lacksValuation)
                              PositionSparkline(
                                asset: asset,
                                width: 44,
                                hideMissing: true,
                              ),
                            CntMaskedValue(
                              referenceText,
                              placeholder: 'R\$ •••••',
                              style: t.tableValue,
                            ),
                            Wrap(
                              spacing: 10,
                              runSpacing: 4,
                              children: [
                                CntMaskedValue(
                                  'Var. $variationText',
                                  placeholder: 'Var. •••',
                                  style: t.labelSemiBold.copyWith(
                                    color: isMasked || variationText == '—'
                                        ? c.textSecondary
                                        : positive
                                        ? c.positive
                                        : c.negative,
                                  ),
                                ),
                                CntMaskedValue(
                                  'Rent. ${(missingReturn ? '—' : AppFormatters.percent(profitabilityPct))}',
                                  placeholder: 'Rent. •••',
                                  style: t.labelSemiBold.copyWith(
                                    color: isMasked || missingReturn
                                        ? c.textSecondary
                                        : rentPositive
                                        ? c.positive
                                        : c.negative,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: heading),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: metrics,
                      ),
                    ),
                    const SizedBox(width: 12),
                    launch,
                  ],
                );
              },
            ),
            if (asset != null && insights != null)
              LayoutBuilder(
                builder: (context, box) {
                  final compact = !MarketColumns.fits(
                    box.maxWidth,
                    MediaQuery.textScalerOf(context).scale(1),
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (compact)
                        Row(
                          children: [
                            Expanded(
                              child: !isMasked && asset.listed
                                  ? SessionQuote(
                                      asset: asset,
                                      data: insights!,
                                      compact: true,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            TextButton.icon(
                              onPressed: onExpand,
                              label: Text(expanded ? 'Recolher' : 'Detalhes'),
                              icon: Icon(
                                expanded
                                    ? LucideIcons.chevronUp
                                    : LucideIcons.chevronDown,
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                      if (expanded)
                        PositionDetails(
                          asset: asset,
                          data: insights!,
                          masked: isMasked,
                        ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _PositionLaunchButton extends StatefulWidget {
  const _PositionLaunchButton({super.key, required this.asset});
  final PortfolioAssetEntity asset;

  @override
  State<_PositionLaunchButton> createState() => _PositionLaunchButtonState();
}

class _PositionLaunchButtonState extends State<_PositionLaunchButton> {
  final _focus = FocusNode(debugLabel: 'Position launch');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asset = widget.asset;
    return IconButton(
      focusNode: _focus,
      tooltip: 'Lançar operação · ${asset.ticker}',
      style: CntActionStyles.of(context, CntActionKind.shortcut),
      icon: const Icon(LucideIcons.plus),
      onPressed: () async {
        await QuickComposerSheet.show(
          context,
          initialTicker: asset.ticker,
          initialAssetClass: asset.assetClass,
        );
        if (context.mounted && ModalRoute.of(context)?.isCurrent == true) {
          _focus.requestFocus();
        }
      },
    );
  }
}

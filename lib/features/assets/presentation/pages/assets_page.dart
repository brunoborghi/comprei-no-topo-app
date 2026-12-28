import 'package:comprei_no_topo_app/shared/portfolio/position_sparkline.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/return_reasons.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';

import '../widgets/quick_composer_sheet.dart';

import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import '../widgets/asset_class_row.dart';
import '../widgets/asset_perspectives.dart';
import '../../domain/services/position_insights.dart';

import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_filters.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/asset_class_summary_service.dart';

import '../widgets/open_portfolio_position.dart';

import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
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
  final _mobileScroll = ScrollController(keepScrollOffset: false);
  final TextEditingController _searchCtrl = TextEditingController();
  final AssetClassSummaryService _classSummaryService =
      const AssetClassSummaryService();
  _AssetsViewMode _viewMode = _AssetsViewMode.byClass;
  PositionOrder _order = PositionOrder.balance;
  bool _descending = true;
  final _expanded = <String>{};
  void _showFirstResult() {
    if (_mobileScroll.hasClients && _mobileScroll.offset > 0) {
      _mobileScroll.jumpTo(0);
    }
  }

  // At the foot of the page the newly opened content can otherwise sit
  // entirely below the navigation bar. Keep the tapped row in view.
  void _revealExpanded(BuildContext row, {bool group = false}) {
    if (!_mobileScroll.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !row.mounted || !_mobileScroll.hasClients) return;
      final box = row.findRenderObject();
      if (box == null || !box.attached) return;
      final viewport = RenderAbstractViewport.of(box);
      final top = viewport.getOffsetToReveal(box, 0).offset;
      final bottom = viewport.getOffsetToReveal(box, 1).offset;
      final position = _mobileScroll.position;
      // Leave space for the first position when opening a class.
      final target = (bottom + (group ? 88 : 0)).clamp(
        0.0,
        position.maxScrollExtent,
      );
      if (target <= position.pixels) return;
      final offset = top < target ? top : target;
      if (offset <= position.pixels) return;
      if (MediaQuery.disableAnimationsOf(row)) {
        position.jumpTo(offset);
      } else {
        position.animateTo(
          offset,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sort(PositionOrder next) => setState(() {
    _showFirstResult();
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
    _mobileScroll.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  String _query = "";
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PortfolioFeed, PortfolioView>(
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
            final mobile =
                constraints.maxWidth < AppLayoutTokens.tabletMinWidth;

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
              mobile: mobile,
              filtered: filtered,
              classGroups: classGroups,
              selectedAsset: selectedAsset,
              isMasked: isMasked,
              hydratingTickers: state.hydratingTickers,
              walletEmpty: allAssets.isEmpty,
              readState: state,
            );

            return Padding(
              padding: mobile
                  ? const EdgeInsets.symmetric(horizontal: 12)
                  : const EdgeInsets.all(24),
              child: masterPane,
            );
          },
        );
      },
    );
  }

  Widget _buildPositions(
    BuildContext context, {
    required bool mobile,
    required List<PortfolioAssetEntity> filtered,
    required List<AssetClassGroupSummary> classGroups,
    required PortfolioAssetEntity? selectedAsset,
    required bool isMasked,
    required Set<String> hydratingTickers,
    required bool walletEmpty,
    required PortfolioView readState,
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
    final quotedAt = quotesLabel(insights, readState.lastQuotesUpdatedAt);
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
      iconFor: mobile && MediaQuery.sizeOf(context).width < 365 * scale
          ? null
          : (mode) => mode == _AssetsViewMode.byClass
                ? LucideIcons.layers
                : LucideIcons.list,
      selected: _viewMode,
      onChanged: (mode) => setState(() {
        _showFirstResult();
        _viewMode = mode;
      }),
      items: [
        (
          id: _AssetsViewMode.byClass,
          label: loading ? 'Por classe' : 'Por classe (${classGroups.length})',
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
        _showFirstResult();
        _query = q;
        _collapsedMatches.clear();
      }),
      onApply: (next, q) => setState(() {
        _showFirstResult();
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
        final columnsVisible =
            !mobile && MarketColumns.fits(box.maxWidth - 28, scale);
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
        final orderMenu = columnsVisible || filtered.isEmpty
            ? null
            : PositionOrderMenu(
                order: _order,
                descending: _descending,
                onSort: _sort,
              );
        final toolbar = !mobile && box.maxWidth >= 900 * scale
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
                  Row(
                    children: [
                      Expanded(child: grouping),
                      if (mobile && orderMenu != null) orderMenu,
                    ],
                  ),
                  const SizedBox(height: 8),
                  filters,
                ],
              );
        final empty = !loading && filtered.isEmpty;
        Widget noResults(BuildContext context) => Padding(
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
                style: context.cntText.label.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => setState(() {
                  _showFirstResult();
                  _query = '';
                  _searchCtrl.clear();
                  _classFilter = null;
                  _onlyDiscounted = false;
                  _onlyDividendPayers = false;
                  _onlyPricingGaps = false;
                  _collapsedMatches.clear();
                }),
                child: Text(
                  hasFilter ? 'Mostrar todas as posições' : 'Limpar busca',
                ),
              ),
            ],
          ),
        );

        WidgetBuilder position(PortfolioAssetEntity? asset) =>
            (context) => _buildAssetRow(
              context,
              asset: asset,
              insights: insights,
              selectedAsset: selectedAsset,
              isMasked: isMasked,
              hydratingTickers: hydratingTickers,
            );

        // One lazy list, including the assets of each open class. Neither the
        // class nor its children need a separate viewport.
        final rows = <WidgetBuilder>[];
        if (empty) {
          rows.add(noResults);
        } else if (loading) {
          rows.addAll(List.filled(grouped ? 4 : 5, position(null)));
        } else if (grouped) {
          for (final group in classGroups) {
            final key = group.assetClass;
            final collapsed = showMatches
                ? _collapsedMatches.contains(key)
                : !_expandedClasses.contains(key);
            rows.add(
              (context) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!mobile && group == classGroups.first)
                    const AssetClassRow.labels(),
                  _classHeader(
                    group: group,
                    readState: readState,
                    expanded: !collapsed,
                    isMasked: isMasked,
                    onToggle: () => setState(() {
                      final classes = showMatches
                          ? _collapsedMatches
                          : _expandedClasses;
                      if (!classes.add(key)) classes.remove(key);
                      if (collapsed) _revealExpanded(context, group: true);
                    }),
                  ),
                  if (!collapsed && columns != null) columns,
                ],
              ),
            );
            if (!collapsed) {
              rows.addAll(
                insights
                    .ordered(group.assets, _order, _descending)
                    .map(position),
              );
            }
          }
        } else {
          rows.addAll(ordered.map(position));
        }
        Widget item(BuildContext context, int i) => Builder(builder: rows[i]);
        Widget separator(BuildContext context, int i) =>
            Divider(height: 1, color: c.borderSubtle);
        final stale = !walletEmpty && readState.unavailable;
        if (mobile) {
          return CustomScrollView(
            controller: _mobileScroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              if (stale)
                const SliverToBoxAdapter(
                  child: PortfolioReadFailure(stale: true),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                  child: loading
                      ? const CntBone(.55, 22)
                      : PositionsTotal(
                          data: insights,
                          count: filtered.length,
                          all: readState.snapshot.assets.length,
                          quotedAt: quotedAt,
                        ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 14),
                  child: toolbar,
                ),
              ),
              DecoratedSliver(
                decoration: CntCardSurface.decoration(c),
                sliver: SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 1,
                  ),
                  sliver: SliverList.separated(
                    key: listKey,
                    itemCount: rows.length,
                    itemBuilder: item,
                    separatorBuilder: separator,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
            ],
          );
        }

        final summary = loading
            ? const AssetSurface(
                padding: EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text('Posições'), CntBone(.55, 20)],
                ),
              )
            : MarketSnapshotHeader(
                data: insights,
                count: filtered.length,
                all: readState.snapshot.assets.length,
                orderMenu: orderMenu,
                onOpen: _openRaioX,
                masked: isMasked,
                quotedAt: quotedAt,
              );
        final positions = ListView.separated(
          key: listKey,
          primary: false,
          shrinkWrap: grouped,
          padding: EdgeInsets.zero,
          itemCount: rows.length,
          itemBuilder: item,
          separatorBuilder: separator,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * .40),
              child: SingleChildScrollView(primary: false, child: summary),
            ),
            const SizedBox(height: 12),
            if (stale)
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
                      if (!grouped && columns != null) columns,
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

  Widget _classHeader({
    required AssetClassGroupSummary group,
    required PortfolioView readState,
    required VoidCallback onToggle,
    required bool expanded,
    required bool isMasked,
  }) {
    final report = readState.snapshot.returnReport;
    double? classReturn = group.profitabilityPct;
    String? note;
    if (report?.classReturns != null) {
      // The management summary is the only source once the API publishes it.
      final summary = report!.classReturn(group.assetClass.label);
      classReturn = summary?.linkedPct;
      note = classReturnNote(
        quality: summary?.linkedQuality,
        blockedMonths: summary?.blockedMonths ?? 0,
        blocker: summary?.blocker,
      );
    } else if (report != null) {
      classReturn = null;
      for (final series in report.classes) {
        if (series.key != group.assetClass.label) continue;
        final last = series.latestAt(report.through);
        if (last != null) classReturn = last.linkedPct;
      }
    }
    return AssetClassRow(
      group: group,
      classReturn: classReturn,
      returnNote: note,
      masked: isMasked,
      expanded: expanded,
      onToggle: onToggle,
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
    key: asset == null ? null : ValueKey(asset.id),
    insights: insights,
    expanded: asset != null && _expanded.contains(asset.id),
    onExpand: asset == null
        ? null
        : () => setState(() {
            if (_expanded.add(asset.id)) {
              _revealExpanded(context);
            } else {
              _expanded.remove(asset.id);
            }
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
    if (asset == null) {
      return const CntDataRow(
        inset: 14,
        divider: false,
        child: CntAreaSkeleton.custom(
          area: SkeletonArea.assets,
          label: 'Carregando posição',
          child: Row(
            spacing: 10,
            children: [
              SizedBox(width: 34, child: CntBone(1, 34)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [CntBone(.4, 14), CntBone(.75, 11)],
                ),
              ),
              SizedBox(width: 86, child: CntBone(1, 15)),
            ],
          ),
        ),
      );
    }
    final data = insights;
    final note = asset.pricingNote(data?.quotesDay);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final selected = asset.id == selectedAsset?.id;
    final syncing = hydratingTickers.contains(asset.ticker.toUpperCase());
    final weight = isMasked
        ? '•••%'
        : asset.lacksValuation
        ? null
        : CntFormat.percent(asset.weightPct, decimals: 1);
    final logo = CntAssetMonogram(
      ticker: asset.ticker,
      brandCode: asset.brandCode,
      accentColor: c.assetClassColor(asset.assetClass.label),
      size: 34,
    );
    final more = Semantics(
      expanded: expanded,
      child: IconButton(
        tooltip: expanded
            ? 'Recolher detalhes · ${asset.ticker}'
            : 'Detalhes · ${asset.ticker}',
        onPressed: onExpand,
        icon: Icon(
          expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
          size: 18,
          color: expanded ? c.primary : c.textSecondary,
        ),
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
        padding: EdgeInsets.zero,
      ),
    );

    return LayoutBuilder(
      builder: (context, box) {
        final table =
            data != null && MarketColumns.fits(box.maxWidth - 28, scale);
        final launch = _PositionLaunchButton(
          key: ValueKey(asset.id),
          asset: asset,
          withLabel: !table,
        );
        final row = table
            ? MarketColumns.row(
                asset: asset,
                heading: Row(
                  spacing: 10,
                  children: [
                    logo,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  asset.ticker,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.tableValue,
                                ),
                              ),
                              Text(' · ${weight ?? "—"}', style: t.label),
                            ],
                          ),
                          Text(
                            syncing
                                ? 'Sincronizando cotação e perfil…'
                                : _assetSubtitle(asset),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.label,
                          ),
                          if (note != null)
                            Text(
                              note,
                              style: asset.hasPricingGap
                                  ? t.labelSemiBold.copyWith(color: c.warning)
                                  : t.micro,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                actions: SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      Expanded(child: more),
                      Expanded(child: launch),
                    ],
                  ),
                ),
                data: data,
                masked: isMasked,
                byClass: byClass,
              )
            : Row(
                children: [
                  Expanded(
                    child: _compactPosition(
                      context,
                      asset,
                      logo: logo,
                      weight: weight,
                      note: note,
                      syncing: syncing,
                    ),
                  ),
                  more,
                ],
              );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CntPressable(
              borderRadius: CntRadius.smallCorners,
              selected: selected,
              onTap: onOpen == null ? null : () => onOpen!(asset),
              child: CntDataRow(
                selected: selected || expanded,
                inset: table ? 14 : 0,
                dense: table,
                divider: false,
                child: row,
              ),
            ),
            if (expanded && data != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: PositionDetails(
                  asset: asset,
                  data: data,
                  masked: isMasked,
                  launch: table ? null : launch,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _compactPosition(
    BuildContext context,
    PortfolioAssetEntity asset, {
    required Widget logo,
    required String? weight,
    required String? note,
    required bool syncing,
  }) {
    final c = context.cnt, t = context.cntText;
    final reference = asset.referenceBrl;
    final variation = asset.observedVariation;
    final name = asset.name.trim();
    final short =
        MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(context).scale(360);
    final subtitle = [
      if (!byClass) asset.assetClass.label,
      if (weight != null)
        !byClass
            ? weight
            : short
            ? 'Peso $weight'
            : '$weight da carteira',
    ].join(' · ');
    final identity = Row(
      spacing: 10,
      children: [
        logo,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(asset.ticker, style: t.tableValue),
              if (name.isNotEmpty &&
                  name.toUpperCase() != asset.ticker.toUpperCase())
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.label,
                ),
              if (subtitle.isNotEmpty) Text(subtitle, style: t.label),
              if (note != null && !asset.hasPricingGap)
                Text(note, style: t.micro),
            ],
          ),
        ),
      ],
    );
    Widget result(CntTerm term, double value) => CntMaskedValue(
      '${term.shortLabel} ${AppFormatters.percent(value)}',
      placeholder: '${term.shortLabel} •••',
      maxLines: null,
      style: t.labelSemiBold.copyWith(
        color: isMasked || value == 0
            ? c.textSecondary
            : value > 0
            ? c.positive
            : c.negative,
      ),
    );
    final values = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 2,
      children: [
        CntMaskedValue(
          asset.lacksValuation
              ? 'Sem preço'
              : reference == null
              ? '—'
              : AppFormatters.brl(reference),
          maxLines: null,
          overflow: TextOverflow.clip,
          style: t.tableValue,
        ),
        if (asset.lacksValuation && reference != null)
          CntMaskedValue(
            'Custo ${AppFormatters.brl(reference)}',
            placeholder: 'Custo •••',
            maxLines: null,
            style: t.label,
          ),
      ],
    );
    final results = [
      if (variation != null) result(CntTerm.resultadoSobreCusto, variation),
      if (asset.observedReturn case final value?)
        result(CntTerm.rentabilidade, value),
    ];
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: LayoutBuilder(
        builder: (context, box) {
          final scaler = MediaQuery.textScalerOf(context);
          final stack = box.maxWidth < scaler.scale(228);
          final roomy = box.maxWidth >= scaler.scale(480);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 5,
            children: [
              if (stack) ...[
                identity,
                values,
              ] else
                Row(
                  spacing: 6,
                  children: [
                    Expanded(child: identity),
                    if (roomy && !isMasked && !asset.lacksValuation)
                      PositionSparkline(
                        asset: asset,
                        width: 44,
                        hideMissing: true,
                      ),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: box.maxWidth * .51),
                      child: DefaultTextStyle.merge(
                        textAlign: TextAlign.end,
                        child: roomy
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                spacing: 2,
                                children: [values, ...results],
                              )
                            : values,
                      ),
                    ),
                  ],
                ),
              // Beside the name there is no room for both without cutting them.
              if (!roomy && results.isNotEmpty)
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 12,
                  children: results,
                ),
              if (asset.hasPricingGap && note != null)
                Text(note, style: t.labelSemiBold.copyWith(color: c.warning)),
              if (syncing)
                Text('Sincronizando cotação e perfil…', style: t.label),
            ],
          );
        },
      ),
    );
  }
}

class _PositionLaunchButton extends StatefulWidget {
  const _PositionLaunchButton({
    super.key,
    required this.asset,
    required this.withLabel,
  });
  final bool withLabel;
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
    final tooltip = 'Registrar movimentação · ${asset.ticker}';
    Future<void> launch() async {
      await QuickComposerSheet.show(
        context,
        initialTicker: asset.ticker,
        initialAssetClass: asset.assetClass,
      );
      if (context.mounted && ModalRoute.of(context)?.isCurrent == true) {
        _focus.requestFocus();
      }
    }

    if (widget.withLabel) {
      return Tooltip(
        message: tooltip,
        child: TextButton.icon(
          focusNode: _focus,
          onPressed: launch,
          icon: const Icon(LucideIcons.plus, size: 16),
          label: const Text('Registrar movimentação'),
        ),
      );
    }
    return IconButton(
      focusNode: _focus,
      tooltip: tooltip,
      style: CntActionStyles.of(context, CntActionKind.shortcut),
      icon: const Icon(LucideIcons.plus),
      onPressed: launch,
    );
  }
}

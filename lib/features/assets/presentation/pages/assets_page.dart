import 'package:comprei_no_topo_app/shared/portfolio/position_sparkline.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/return_reasons.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';

import '../widgets/quick_composer_sheet.dart';

import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import '../widgets/asset_class_row.dart';
import '../widgets/asset_perspectives.dart';
import '../widgets/assets_bench.dart';
import '../../domain/services/position_insights.dart';

import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_filters.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/asset_class_summary_service.dart';

import '../widgets/open_portfolio_position.dart';
import '../widgets/position_summit.dart';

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
          duration: CntMotion.of(row).base,
          curve: CntMotion.standard,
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
  final _searchFocus = FocusNode(debugLabel: 'Positions search');

  /// Aberto ao lado da bancada.
  PortfolioAssetEntity? _panel;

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
    final beside =
        AssetsBench.panelFits(context) &&
        (context.read<BenchCubit?>()?.state.enabled ?? false);
    setState(() {
      _selectedAssetId = asset.id;
      _panel = beside ? asset : null;
    });
    if (beside) return;
    openPortfolioPosition(context, asset, subtitle: _assetSubtitle(asset));
  }

  @override
  void dispose() {
    _mobileScroll.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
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
              padding: EdgeInsets.symmetric(
                horizontal: CntPageScaffold.marginFor(
                  MediaQuery.sizeOf(context).width,
                ),
                vertical: mobile ? 0 : CntSpace.x6,
              ),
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
    final grouping = CntUnderlineTabs<_AssetsViewMode>(
      expand: false,
      iconFor: mobile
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
          label: 'Por classe',
          count: loading ? null : classGroups.length,
        ),
        (
          id: _AssetsViewMode.flat,
          label: 'Lista',
          count: loading ? null : filtered.length,
        ),
      ],
    );
    final filters = PortfolioFilters(
      area: FilterArea.assets,
      controller: _searchCtrl,
      searchFocus: _searchFocus,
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
    void clearFilter() => setState(() {
      _showFirstResult();
      _query = '';
      _searchCtrl.clear();
      _classFilter = null;
      _onlyDiscounted = false;
      _onlyDividendPayers = false;
      _onlyPricingGaps = false;
      _collapsedMatches.clear();
    });
    final bench = BenchToggle.openOf(context);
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
            !mobile &&
            MarketColumns.fits(box.maxWidth - CntSpace.x4 * 2, scale);
        final columns = !loading && filtered.isNotEmpty && columnsVisible
            ? CntTableHeader(
                inset: CntSpace.x4,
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
            // Choosing the same field again turns the direction around.
            : CntFilterMenu<PositionOrder>(
                tooltip: 'Ordenar posições',
                prefix: 'Ordenar',
                compact: mobile,
                icon: _descending ? LucideIcons.arrowDown : LucideIcons.arrowUp,
                options: {
                  for (final field in PositionOrder.values) field: field.label,
                },
                selected: _order,
                onSelected: _sort,
              );
        final toolbar = !mobile && box.maxWidth >= 900 * scale
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: filters),
                  const SizedBox(width: CntSpace.x3),
                  if (orderMenu != null) ...[
                    orderMenu,
                    const SizedBox(width: CntSpace.x3),
                  ],
                  grouping,
                  const BenchToggle(),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: grouping),
                      ?orderMenu,
                      const BenchToggle(),
                    ],
                  ),
                  const SizedBox(height: CntSpace.x2),
                  filters,
                ],
              );
        final empty = !loading && filtered.isEmpty;
        Widget noResults(BuildContext context) => CntEmptyState(
          kind: CntEmptyKind.filtered,
          title: 'Nenhuma posição neste filtro',
          message: hasFilter
              ? 'Altere os filtros ou mostre todas as posições.'
              : 'Tente outro ticker, empresa ou setor.',
          actionLabel: hasFilter ? 'Mostrar todas as posições' : 'Limpar busca',
          onAction: clearFilter,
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
        Widget separator(BuildContext context, int i) => const CntDivider();
        final stale = !walletEmpty && readState.unavailable;
        final summary = MarketSnapshotHeader(
          data: loading ? null : insights,
          classes: classGroups,
          count: filtered.length,
          all: readState.snapshot.assets.length,
          onOpen: _openRaioX,
          quotedAt: quotedAt,
          summit: loading ? null : walletSummit(readState),
        );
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
                  padding: const EdgeInsets.only(top: CntSpace.x4),
                  child: summary,
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: CntSpace.x3),
                  child: toolbar,
                ),
              ),
              DecoratedSliver(
                decoration: CntCardSurface.decoration(c),
                sliver: SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    vertical: CntSpace.x1,
                    horizontal: CntStroke.hairline,
                  ),
                  sliver: SliverList.separated(
                    key: listKey,
                    itemCount: rows.length,
                    itemBuilder: item,
                    separatorBuilder: separator,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: CntSpace.x4)),
            ],
          );
        }

        final top = <Widget>[
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: box.maxHeight * .40),
            child: SingleChildScrollView(primary: false, child: summary),
          ),
          const SizedBox(height: CntSpace.x4),
          if (stale)
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * .24),
              child: const SingleChildScrollView(
                child: PortfolioReadFailure(stale: true),
              ),
            ),
        ];
        if (bench) {
          final opened = _panel;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...top,
              Expanded(
                child: AssetsBench(
                  assets: filtered,
                  insights: insights,
                  quotes: readState.liveQuotes,
                  report: readState.snapshot.returnReport,
                  masked: isMasked,
                  hydrating: hydratingTickers,
                  loading: loading,
                  filters: filters,
                  searchFocus: _searchFocus,
                  onClearFilter: showMatches ? clearFilter : null,
                  empty: noResults(context),
                  onOpen: _openRaioX,
                  // A posição de agora, e não a do momento em que abriu. Um
                  // ativo só consultado não está na carteira.
                  panel: opened == null
                      ? null
                      : readState.snapshot.assets
                                .where((asset) => asset.id == opened.id)
                                .firstOrNull ??
                            (opened.ownerId == 'explore' ? opened : null),
                  onClosePanel: () => setState(() => _panel = null),
                ),
              ),
            ],
          );
        }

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
            ...top,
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
                            horizontal: CntSpace.x4,
                            vertical: CntSpace.x3,
                          ),
                          child: toolbar,
                        ),
                      ),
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

  /// Lugar do saldo no esqueleto da linha.
  static const _balanceBone = 86.0;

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
        inset: CntSpace.x4,
        divider: false,
        child: CntAreaSkeleton.custom(
          area: SkeletonArea.assets,
          label: 'Carregando posição',
          child: Row(
            spacing: CntSpace.x3,
            children: [
              SizedBox(
                width: CntSize.logoMd,
                child: CntBone(1, CntSize.logoMd),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CntSpace.x1_5,
                  children: [
                    CntBone(.4, CntSpace.x4),
                    CntBone(.75, CntSpace.x3),
                  ],
                ),
              ),
              SizedBox(width: _balanceBone, child: CntBone(1, CntSpace.x4)),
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
    final weight = asset.lacksValuation
        ? null
        : CntFormat.percent(asset.weightPct, decimals: 1);
    final accent = c.assetClassColor(asset.assetClass.label);
    final more = Semantics(
      expanded: expanded,
      child: CntIconButton(
        tooltip: expanded
            ? 'Recolher detalhes · ${asset.ticker}'
            : 'Detalhes · ${asset.ticker}',
        onPressed: onExpand,
        selected: expanded,
        icon: expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
      ),
    );
    final open = onOpen == null ? null : () => onOpen!(asset);

    return LayoutBuilder(
      builder: (context, box) {
        final table =
            data != null &&
            MarketColumns.fits(box.maxWidth - CntSpace.x4 * 2, scale);
        final launch = _PositionLaunchButton(
          key: ValueKey(asset.id),
          asset: asset,
          withLabel: !table,
        );
        final row = table
            ? MarketColumns.row(
                asset: asset,
                syncing: syncing,
                heading: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CntAssetCell(
                      ticker: asset.ticker,
                      name: '${weight ?? "—"} · ${_assetSubtitle(asset)}',
                      brandCode: asset.brandCode,
                      accentColor: accent,
                    ),
                    if (note != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: CntSize.logoMd + CntSpace.x3,
                        ),
                        child: Text(
                          note,
                          style: asset.hasPricingGap
                              ? t.labelStrong.copyWith(color: c.warning)
                              : t.caption.copyWith(color: c.textSecondary),
                        ),
                      ),
                  ],
                ),
                actions: Row(
                  children: [
                    Expanded(child: more),
                    Expanded(child: launch),
                  ],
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
            // The top bar of the app shows the reading. The row only fills the
            // cells that are missing.
            if (syncing)
              CntRefreshMark(
                label: 'Sincronizando cotação e perfil de ${asset.ticker}',
              ),
            CntPressable(
              borderRadius: CntRadius.tags,
              selected: selected,
              pressedScale: 1,
              onTap: open,
              child: CntDataRow(
                selected: selected || expanded,
                inset: table ? CntSpace.x4 : 0,
                dense: table,
                divider: false,
                child: row,
              ),
            ),
            CntDisclosureBody(
              expanded: expanded && data != null,
              child: expanded && data != null
                  ? PositionDetails(
                      asset: asset,
                      data: data,
                      masked: isMasked,
                      launch: table ? null : launch,
                      onOpen: open,
                    )
                  : null,
            ),
          ],
        );
      },
    );
  }

  Widget _compactPosition(
    BuildContext context,
    PortfolioAssetEntity asset, {
    required String? weight,
    required String? note,
    required bool syncing,
  }) {
    final c = context.cnt, t = context.cntText;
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
    final results = [
      if (asset.sessionMove case final move?) PositionResult.session(move),
      if (variation != null)
        PositionResult(CntTerm.resultadoSobreCusto, variation),
      if (asset.observedReturn case final value?)
        PositionResult(CntTerm.rentabilidade, value),
    ];
    return Padding(
      padding: const EdgeInsets.only(left: CntSpace.x3),
      child: LayoutBuilder(
        builder: (context, box) {
          final roomy =
              box.maxWidth >= MediaQuery.textScalerOf(context).scale(480);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x1,
            children: [
              CntRecord(
                minInlineWidth: 250,
                leading: CntAssetLogo(
                  ticker: asset.ticker,
                  brandCode: asset.brandCode,
                  accentColor: c.assetClassColor(asset.assetClass.label),
                ),
                title: Text(asset.ticker),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (name.isNotEmpty &&
                        name.toUpperCase() != asset.ticker.toUpperCase())
                      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (subtitle.isNotEmpty) Text(subtitle),
                    if (note != null && !asset.hasPricingGap) Text(note),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: CntSpace.x2,
                  children: [
                    if (roomy && !asset.lacksValuation)
                      PositionSparkline(
                        asset: asset,
                        width: 44,
                        hideMissing: true,
                      ),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          PositionBalance(asset),
                          if (asset.sessionMove == null && syncing)
                            const CntAreaSkeleton.custom(
                              label: 'Carregando cotação',
                              child: SizedBox(
                                width: CntSpace.x16,
                                child: CntBone(1, CntSpace.x4),
                              ),
                            ),
                          if (roomy) ...results,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Beside the name there is no room for both without cutting them.
              if (!roomy && results.isNotEmpty)
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: CntSpace.x3,
                  children: results,
                ),
              if (asset.hasPricingGap && note != null)
                Text(note, style: t.labelStrong.copyWith(color: c.warning)),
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
      return CntTooltip(
        message: tooltip,
        child: CntButton.ghost(
          label: 'Registrar movimentação',
          icon: LucideIcons.plus,
          focusNode: _focus,
          onPressed: launch,
        ),
      );
    }
    return CntIconButton(
      focusNode: _focus,
      tooltip: tooltip,
      kind: CntIconButtonKind.filled,
      icon: LucideIcons.plus,
      onPressed: launch,
    );
  }
}

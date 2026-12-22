import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/pagination/cnt_paged_collection.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/asset_class_summary_service.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/custom_products_overlay.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _AssetsViewMode { byClass, flat }

/// Responsive Master-Detail page for `Meus Ativos` (`ativos`)
/// aligned 1:1 with `openspec/_web_ref/src/views/AtivosView.tsx`.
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
  final Set<AssetClass> _collapsedClasses = <AssetClass>{};
  AssetClass? _classFilter;
  bool _onlyDiscounted = false;
  bool _onlyDividendPayers = false;
  String? _selectedAssetId;
  String? _deepLinkTicker;
  bool _deepLinkOpened = false;
  int _page = 1;
  int _loadedLots = 1;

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
    if (clean == null || clean.isEmpty) return;
    _deepLinkTicker = clean;
    _selectedAssetId = null;
    _deepLinkOpened = false;
  }

  void _openRaioX(PortfolioAssetEntity asset) {
    setState(() => _selectedAssetId = asset.id);
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 768) {
      showCntRightDrawer<void>(
        context: context,
        title: asset.ticker,
        subtitle: asset.name,
        width: 640,
        scrollBody: false,
        body: SecurityRaioXPane(asset: asset, embedInDrawer: true),
      );
      return;
    }
    final c = context.cnt;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: c.canvas,
          body: SafeArea(
            child: SecurityRaioXPane(
              asset: asset,
              showBackHeader: true,
            ),
          ),
        ),
      ),
    );
  }

  PortfolioAssetEntity _buildExploreFallbackAsset(String ticker) {
    final catalogMatch = ExploreCatalogService.catalog
        .where((s) => s.ticker.toUpperCase() == ticker.toUpperCase())
        .firstOrNull;
    final now = DateTime.now().toUtc();
    final isUsd = catalogMatch?.assetClass == AssetClass.stocksEua;
    return PortfolioAssetEntity(
      id: 'explore_$ticker',
      ownerId: 'explore',
      ticker: ticker,
      name: catalogMatch?.name ?? ticker,
      assetClass: catalogMatch?.assetClass ?? AssetClass.acoesBr,
      sector: catalogMatch?.sector ?? 'Mercado',
      currency: isUsd ? CurrencyCode.usd : CurrencyCode.brl,
      quantity: 0,
      avgPrice: catalogMatch?.price ?? 0,
      currentPrice: catalogMatch?.price ?? 0,
      fxRate: isUsd ? 5.80 : 1.0,
      balanceBrl: 0,
      investedBrl: 0,
      weightPct: 0,
      dy12m: catalogMatch?.dyPct,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _searchCtrl.clear();
      _classFilter = null;
      _onlyDiscounted = false;
      _onlyDividendPayers = false;
      _page = 1;
      _loadedLots = 1;
    });
  }

  void _resetPaging() {
    _page = 1;
    _loadedLots = 1;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PortfolioBloc, PortfolioState>(
      builder: (context, state) {
        final allAssets = state.snapshot.assets;
        final query = _searchCtrl.text.trim().toLowerCase();

        final incomeTickers = state.snapshot.transactions
            .where(
              (tx) =>
                  tx.type.isIncome && (tx.ticker ?? '').trim().isNotEmpty,
            )
            .map((tx) => tx.ticker!.trim().toUpperCase())
            .toSet();
        final filtered = allAssets.where((asset) {
          final paysIncome = (asset.dy12m ?? 0) > 0 ||
              (asset.totalDividendsBrl ?? 0) > 0 ||
              incomeTickers.contains(asset.ticker.toUpperCase());
          if (_onlyDividendPayers && !paysIncome) {
            return false;
          }
          if (_classFilter != null && asset.assetClass != _classFilter) {
            return false;
          }
          if (_onlyDiscounted && asset.profitPct > 12) {
            return false;
          }
          if (query.isEmpty) return true;
          return asset.ticker.toLowerCase().contains(query) ||
              asset.name.toLowerCase().contains(query) ||
              asset.sector.toLowerCase().contains(query);
        }).toList()
          ..sort((a, b) => b.balanceBrl.compareTo(a.balanceBrl));

        PortfolioAssetEntity? selectedAsset;
        if (_deepLinkTicker != null) {
          final owned = allAssets
              .where((a) => a.ticker.toUpperCase() == _deepLinkTicker)
              .firstOrNull;
          selectedAsset = owned ?? _buildExploreFallbackAsset(_deepLinkTicker!);
          if (!_deepLinkOpened) {
            _deepLinkOpened = true;
            final target = selectedAsset;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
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
            final filterKey =
                '${_searchCtrl.text}|$_classFilter|$_onlyDiscounted|$_onlyDividendPayers|$_viewMode';
            final isDesktopPager = constraints.maxWidth >= 768;
            final collection = CntPagedCollection<PortfolioAssetEntity>(
              items: filtered,
              page: _page,
              filterKey: filterKey,
            );
            final pageAssets = isDesktopPager
                ? collection.pageItems
                : collection.visibleLots(_loadedLots);
            final pageIds = pageAssets.map((a) => a.id).toSet();
            final classGroups = _classSummaryService.groupByClass(
              filtered,
              portfolioTotalBrl: portfolioTotalBrl,
              bffClassSummaries: state.snapshot.classSummaries,
            );

            final masterPane = _buildMasterCard(
              context,
              filtered: filtered,
              pageAssets: pageAssets,
              pageIds: pageIds,
              collection: collection,
              isDesktopPager: isDesktopPager,
              classGroups: classGroups,
              selectedAsset: selectedAsset,
              isDesktopMasterDetail: false,
              hydratingTickers: state.hydratingTickers,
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

  Widget _buildMasterCard(
    BuildContext context, {
    required List<PortfolioAssetEntity> filtered,
    required List<PortfolioAssetEntity> pageAssets,
    required Set<String> pageIds,
    required CntPagedCollection<PortfolioAssetEntity> collection,
    required bool isDesktopPager,
    required List<AssetClassGroupSummary> classGroups,
    required PortfolioAssetEntity? selectedAsset,
    required bool isDesktopMasterDetail,
    required Set<String> hydratingTickers,
  }) {
    final c = context.cnt;
    final activeChips = <CntActiveFilterChip>[
      if (_classFilter != null)
        CntActiveFilterChip(
          id: 'class',
          label: 'Classe: ${_classFilter!.label}',
          onRemove: () => setState(() {
            _classFilter = null;
            _resetPaging();
          }),
        ),
      if (_onlyDiscounted)
        CntActiveFilterChip(
          id: 'discount',
          label: 'Com margem',
          onRemove: () => setState(() {
            _onlyDiscounted = false;
            _resetPaging();
          }),
        ),
      if (_onlyDividendPayers)
        CntActiveFilterChip(
          id: 'payers',
          label: 'Pagadores',
          onRemove: () => setState(() {
            _onlyDividendPayers = false;
            _resetPaging();
          }),
        ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.borderSubtle, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CntSegmentedTabs<_AssetsViewMode>(
                  selected: _viewMode,
                  expand: true,
                  onChanged: (mode) => setState(() {
                    _viewMode = mode;
                    _resetPaging();
                  }),
                  items: [
                    (
                      id: _AssetsViewMode.byClass,
                      label: 'Por Classe (${classGroups.length})',
                    ),
                    (
                      id: _AssetsViewMode.flat,
                      label: 'Lista (${filtered.length})',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _MasterQuickActionRow(
                  icon: LucideIcons.landmark,
                  iconColor: c.accent,
                  label: 'Outros Ativos',
                  trailingIcon: LucideIcons.plus,
                  onTap: () => CustomProductsOverlay.show(context),
                ),
                const SizedBox(height: 6),
                _MasterQuickActionRow(
                  icon: LucideIcons.fileSpreadsheet,
                  iconColor: c.info,
                  label: 'Importar / Exportar (XLSX, CSV, JSON)',
                  trailingIcon: LucideIcons.arrowUpRight,
                  onTap: () => SmartImportExportSheet.show(context),
                ),
                const SizedBox(height: 10),
                CntFilterBar(
                  searchController: _searchCtrl,
                  onSearchChanged: (_) => setState(_resetPaging),
                  searchPlaceholder: 'Ticker, empresa ou setor...',
                  chips: activeChips,
                  onClearAll: _clearFilters,
                  panelTitle: 'Filtrar lista de ativos',
                  panelContent: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Classe de ativo',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          CntFilterChip(
                            label: 'Todas as classes',
                            selected: _classFilter == null,
                            onTap: () => setState(() {
                              _classFilter = null;
                              _resetPaging();
                            }),
                          ),
                          for (final cls in AssetClass.values)
                            CntFilterChip(
                              label: cls.label,
                              selected: _classFilter == cls,
                              onTap: () => setState(() {
                                _classFilter = cls;
                                _resetPaging();
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          CntFilterChip(
                            label: 'Margem de segurança',
                            selected: _onlyDiscounted,
                            onTap: () => setState(() {
                              _onlyDiscounted = !_onlyDiscounted;
                              _resetPaging();
                            }),
                          ),
                          CntFilterChip(
                            label: 'Pagadores de proventos',
                            selected: _onlyDividendPayers,
                            onTap: () => setState(() {
                              _onlyDividendPayers = !_onlyDividendPayers;
                              _resetPaging();
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: c.borderSubtle),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Nenhum ativo encontrado.',
                        style: TextStyle(fontSize: 13, color: c.textSecondary),
                      ),
                    ),
                  )
                : NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (isDesktopPager) return false;
                      if (notification.metrics.pixels >=
                          notification.metrics.maxScrollExtent - 80) {
                        if (pageAssets.length < filtered.length) {
                          setState(() => _loadedLots += 1);
                        }
                      }
                      return false;
                    },
                    child: _viewMode == _AssetsViewMode.byClass
                        ? ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            itemCount: classGroups.length,
                            itemBuilder: (context, index) {
                              final group = classGroups[index];
                              final visibleAssets = group.assets
                                  .where((a) => pageIds.contains(a.id))
                                  .toList(growable: false);
                              if (visibleAssets.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              final collapsed =
                                  _collapsedClasses.contains(group.assetClass);
                              return _buildClassGroupSection(
                                context,
                                group: group,
                                visibleAssets: visibleAssets,
                                collapsed: collapsed,
                                selectedAsset: selectedAsset,
                                isDesktopMasterDetail: isDesktopMasterDetail,
                                hydratingTickers: hydratingTickers,
                              );
                            },
                          )
                        : ListView.separated(
                            itemCount: pageAssets.length,
                            separatorBuilder: (_, _) =>
                                Divider(height: 1, color: c.borderSubtle),
                            itemBuilder: (context, index) => _buildAssetRow(
                              context,
                              asset: pageAssets[index],
                              selectedAsset: selectedAsset,
                              isDesktopMasterDetail: isDesktopMasterDetail,
                              hydratingTickers: hydratingTickers,
                            ),
                          ),
                  ),
          ),
          if (isDesktopPager && collection.totalPages > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: CntPager(
                page: collection.safePage,
                totalPages: collection.totalPages,
                totalItems: collection.total,
                onPageChanged: (page) => setState(() => _page = page),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildClassGroupSection(
    BuildContext context, {
    required AssetClassGroupSummary group,
    required List<PortfolioAssetEntity> visibleAssets,
    required bool collapsed,
    required PortfolioAssetEntity? selectedAsset,
    required bool isDesktopMasterDetail,
    required Set<String> hydratingTickers,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    final classColor = c.assetClassColor(group.assetClass.label);
    final varPositive = group.profitPct >= 0;
    final rentPositive = group.profitabilityPct >= 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
      child: Container(
        decoration: BoxDecoration(
          color: c.surface.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CntPressable(
              borderRadius: BorderRadius.circular(14),
              haptic: CntHapticLevel.selection,
              onTap: () {
                setState(() {
                  if (collapsed) {
                    _collapsedClasses.remove(group.assetClass);
                  } else {
                    _collapsedClasses.add(group.assetClass);
                  }
                });
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 28,
                          decoration: BoxDecoration(
                            color: classColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      group.assetClass.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.bodySemiBold.copyWith(
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: classColor.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${group.assetCount}',
                                      style: t.micro.copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: classColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${group.portfolioWeightPct.toStringAsFixed(1)}% da carteira'
                                '${group.weightedDy12mPct > 0 ? ' · DY ${group.weightedDy12mPct.toStringAsFixed(1)}%' : ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.micro.copyWith(color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            CntMaskedValue(
                              AppFormatters.brl(group.totalBalanceBrl),
                              placeholder: 'R\$ •••••',
                              style: CntTheme.monoNum(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Wrap(
                              alignment: WrapAlignment.end,
                              children: [
                                Text(
                                  'Var. ${AppFormatters.percent(group.profitPct)}',
                                  style: CntTheme.monoNum(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: varPositive ? c.positive : c.negative,
                                  ),
                                ),
                                Text(
                                  ' · ',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: c.textSecondary,
                                  ),
                                ),
                                Text(
                                  'Rent. ${AppFormatters.percent(group.profitabilityPct)}',
                                  style: CntTheme.monoNum(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: rentPositive ? c.positive : c.negative,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                          ),
                          ),
                        const SizedBox(width: 6),
                        Icon(
                          collapsed
                              ? LucideIcons.chevronRight
                              : LucideIcons.chevronDown,
                          size: 16,
                          color: c.textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (group.portfolioWeightPct / 100).clamp(0.0, 1.0),
                        minHeight: 3,
                        backgroundColor: c.borderSubtle,
                        valueColor: AlwaysStoppedAnimation<Color>(classColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!collapsed) ...[
              Divider(height: 1, color: c.borderSubtle),
              for (var i = 0; i < visibleAssets.length; i++) ...[
                _buildAssetRow(
                  context,
                  asset: visibleAssets[i],
                  selectedAsset: selectedAsset,
                  isDesktopMasterDetail: isDesktopMasterDetail,
                  hydratingTickers: hydratingTickers,
                ),
                if (i < visibleAssets.length - 1)
                  Divider(height: 1, color: c.borderSubtle),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAssetRow(
    BuildContext context, {
    required PortfolioAssetEntity asset,
    required PortfolioAssetEntity? selectedAsset,
    required bool isDesktopMasterDetail,
    required Set<String> hydratingTickers,
  }) {
    final c = context.cnt;
    final isSelected = isDesktopMasterDetail && asset.id == selectedAsset?.id;
    final variationPct = asset.effectiveVariationPct;
    final profitabilityPct = asset.effectiveProfitabilityPct;
    final positive = variationPct >= 0;
    final rentPositive = profitabilityPct >= 0;
    final classColor = c.assetClassColor(asset.assetClass.label);

    return CntPressable(
      borderRadius: BorderRadius.circular(10),
      haptic: CntHapticLevel.light,
      onTap: () => _openRaioX(asset),
      child: Container(
        color: isSelected ? c.primarySoft : Colors.transparent,
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        child: Row(
          children: [
            CntAssetMonogram(
              ticker: asset.ticker,
              brandCode: asset.brandCode,
              accentColor: classColor,
              size: 34,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          asset.ticker,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          '· ${asset.weightPct.toStringAsFixed(1)}%',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: CntTheme.monoNum(
                            fontSize: 11,
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hydratingTickers.contains(asset.ticker.toUpperCase())
                        ? 'Sincronizando cotação e perfil…'
                        : asset.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (MediaQuery.sizeOf(context).width >= 420)
              CntMicroSparkline(
                values: asset.sparkline,
                positive: rentPositive,
                width: 44,
                height: 20,
              ),
            if (MediaQuery.sizeOf(context).width >= 420)
              const SizedBox(width: 10),
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CntMaskedValue(
                  AppFormatters.brl(asset.balanceBrl),
                  placeholder: 'R\$ •••••',
                  style: CntTheme.monoNum(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Var. ${AppFormatters.percent(variationPct)}',
                  style: CntTheme.monoNum(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: positive ? c.positive : c.negative,
                  ),
                ),
                Text(
                  'Rent. ${AppFormatters.percent(profitabilityPct)}',
                  style: CntTheme.monoNum(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: rentPositive ? c.positive : c.negative,
                  ),
                ),
              ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MasterQuickActionRow extends StatelessWidget {
  const _MasterQuickActionRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.trailingIcon,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final IconData trailingIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    return CntPressable(
      borderRadius: BorderRadius.circular(10),
      haptic: CntHapticLevel.light,
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: c.elevated.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.borderSubtle, width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: iconColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
            ),
            Icon(trailingIcon, size: 14, color: c.textSecondary),
          ],
        ),
      ),
    );
  }
}

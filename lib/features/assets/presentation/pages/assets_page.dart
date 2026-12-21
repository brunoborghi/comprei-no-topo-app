import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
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
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    return BlocBuilder<PortfolioBloc, PortfolioState>(
      builder: (context, state) {
        final allAssets = state.snapshot.assets;
        final query = _searchCtrl.text.trim().toLowerCase();

        final filtered = allAssets.where((asset) {
          if (_onlyDividendPayers && (asset.dy12m ?? 0) <= 0) {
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
        if (_deepLinkTicker != null && _selectedAssetId == null) {
          final owned = allAssets
              .where((a) => a.ticker.toUpperCase() == _deepLinkTicker)
              .firstOrNull;
          selectedAsset = owned ?? _buildExploreFallbackAsset(_deepLinkTicker!);
        } else if (filtered.isNotEmpty) {
          selectedAsset = filtered.firstWhere(
            (a) => a.id == _selectedAssetId,
            orElse: () => filtered.first,
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktopMasterDetail = constraints.maxWidth >= 980;
            final horizontalPadding = isDesktopMasterDetail ? 24.0 : 16.0;

            final portfolioTotalBrl = allAssets.fold<double>(
              0,
              (acc, a) => acc + a.balanceBrl,
            );
            final classGroups = _classSummaryService.groupByClass(
              filtered,
              portfolioTotalBrl: portfolioTotalBrl,
              bffClassSummaries: state.snapshot.classSummaries,
            );

            final masterPane = _buildMasterCard(
              context,
              filtered: filtered,
              classGroups: classGroups,
              selectedAsset: selectedAsset,
              isDesktopMasterDetail: isDesktopMasterDetail,
            );

            if (!isDesktopMasterDetail) {
              return Padding(
                padding: EdgeInsets.all(horizontalPadding),
                child: masterPane,
              );
            }

            return Padding(
              padding: EdgeInsets.all(horizontalPadding),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 370, child: masterPane),
                  const SizedBox(width: 20),
                  Expanded(
                    child: selectedAsset == null
                        ? Container(
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: c.card,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: c.borderSubtle),
                            ),
                            child: Center(
                              child: Text(
                                'Selecione um ativo para abrir o Raio-X Fundamentalista.',
                                style: TextStyle(color: c.textSecondary),
                              ),
                            ),
                          )
                        : SecurityRaioXPane(asset: selectedAsset),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMasterCard(
    BuildContext context, {
    required List<PortfolioAssetEntity> filtered,
    required List<AssetClassGroupSummary> classGroups,
    required PortfolioAssetEntity? selectedAsset,
    required bool isDesktopMasterDetail,
  }) {
    final c = context.cnt;
    final activeChips = <CntActiveFilterChip>[
      if (_classFilter != null)
        CntActiveFilterChip(
          id: 'class',
          label: 'Classe: ${_classFilter!.label}',
          onRemove: () => setState(() => _classFilter = null),
        ),
      if (_onlyDiscounted)
        CntActiveFilterChip(
          id: 'discount',
          label: 'Com margem',
          onRemove: () => setState(() => _onlyDiscounted = false),
        ),
      if (_onlyDividendPayers)
        CntActiveFilterChip(
          id: 'payers',
          label: 'Pagadores',
          onRemove: () => setState(() => _onlyDividendPayers = false),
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
                  onChanged: (mode) => setState(() => _viewMode = mode),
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
                  onSearchChanged: (_) => setState(() {}),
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
                          fontWeight: FontWeight.w500,
                          color: c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      DropdownButtonFormField<AssetClass?>(
                        initialValue: _classFilter,
                        isExpanded: true,
                        decoration: const InputDecoration(isDense: true),
                        items: [
                          const DropdownMenuItem<AssetClass?>(
                            value: null,
                            child: Text(
                              'Todas as classes',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          for (final cls in AssetClass.values)
                            DropdownMenuItem<AssetClass?>(
                              value: cls,
                              child: Text(
                                cls.label,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => _classFilter = v),
                      ),
                      const SizedBox(height: 10),
                      CheckboxListTile(
                        value: _onlyDiscounted,
                        onChanged: (v) =>
                            setState(() => _onlyDiscounted = v ?? false),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          'Apenas com margem de segurança',
                          style: TextStyle(fontSize: 12, color: c.textPrimary),
                        ),
                      ),
                      CheckboxListTile(
                        value: _onlyDividendPayers,
                        onChanged: (v) =>
                            setState(() => _onlyDividendPayers = v ?? false),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          'Somente pagadores de proventos',
                          style: TextStyle(fontSize: 12, color: c.textPrimary),
                        ),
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
                : _viewMode == _AssetsViewMode.byClass
                    ? ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        itemCount: classGroups.length,
                        itemBuilder: (context, index) {
                          final group = classGroups[index];
                          final collapsed =
                              _collapsedClasses.contains(group.assetClass);
                          return _buildClassGroupSection(
                            context,
                            group: group,
                            collapsed: collapsed,
                            selectedAsset: selectedAsset,
                            isDesktopMasterDetail: isDesktopMasterDetail,
                          );
                        },
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: c.borderSubtle),
                        itemBuilder: (context, index) => _buildAssetRow(
                          context,
                          asset: filtered[index],
                          selectedAsset: selectedAsset,
                          isDesktopMasterDetail: isDesktopMasterDetail,
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassGroupSection(
    BuildContext context, {
    required AssetClassGroupSummary group,
    required bool collapsed,
    required PortfolioAssetEntity? selectedAsset,
    required bool isDesktopMasterDetail,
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
                        Column(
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
                            Row(
                              mainAxisSize: MainAxisSize.min,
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
              for (var i = 0; i < group.assets.length; i++) ...[
                _buildAssetRow(
                  context,
                  asset: group.assets[i],
                  selectedAsset: selectedAsset,
                  isDesktopMasterDetail: isDesktopMasterDetail,
                ),
                if (i < group.assets.length - 1)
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
      onTap: () {
        if (isDesktopMasterDetail) {
          setState(() => _selectedAssetId = asset.id);
        } else {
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
      },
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
                      Text(
                        '· ${asset.weightPct.toStringAsFixed(1)}%',
                        style: CntTheme.monoNum(
                          fontSize: 11,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    asset.name,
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
            CntMicroSparkline(
              values: asset.sparkline,
              positive: positive,
              width: 44,
              height: 20,
            ),
            const SizedBox(width: 10),
            Column(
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

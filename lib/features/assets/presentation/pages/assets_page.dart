import '../widgets/quick_composer_sheet.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_read_status.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_filters.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/asset_class_summary_service.dart';

import '../widgets/open_portfolio_position.dart';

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

  String _assetSubtitle(PortfolioAssetEntity asset) {
    final name = asset.name.trim();
    return name.isEmpty || name.toUpperCase() == asset.ticker.toUpperCase()
        ? asset.assetClass.label
        : name;
  }

  void _openRaioX(PortfolioAssetEntity asset) {
    setState(() => _selectedAssetId = asset.id);
    openPortfolioPosition(context, asset, subtitle: _assetSubtitle(asset));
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
          selectedAsset = owned ?? _buildExploreFallbackAsset(_deepLinkTicker!);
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

            final masterPane = _buildMasterCard(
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

  Widget _buildMasterCard(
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
    if (walletEmpty) {
      if (readState.unavailable) {
        return const SingleChildScrollView(child: PortfolioReadFailure());
      }
      if (readState.pending) {
        return const SingleChildScrollView(
          child: CntAreaSkeleton(area: SkeletonArea.assets),
        );
      }
      if (readState.snapshot.transactions.isNotEmpty ||
          readState.snapshot.consolidatedHistory.isNotEmpty) {
        return const CntClosedPortfolioState();
      }
      return const CntEmptyPortfolioState.start(
        title: 'Nenhuma posição na carteira',
      );
    }
    final visibleBalance = filtered.fold<double>(
      0,
      (sum, asset) => sum + asset.balanceBrl,
    );
    final hasFilter =
        _classFilter != null || _onlyDiscounted || _onlyDividendPayers;
    final listKey = ValueKey((
      _query,
      _classFilter,
      _onlyDiscounted,
      _onlyDividendPayers,
      _viewMode,
    ));
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: CntRadius.cards,
        border: Border.all(color: c.borderSubtle, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, box) => Column(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * .72),
              child: SingleChildScrollView(
                primary: false,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${filtered.length} de ${readState.snapshot.assets.length} posições · Saldo da seleção',
                                  style: context.cntText.label.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                                if (filtered.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: CntMaskedValue(
                                      AppFormatters.brl(visibleBalance),
                                      placeholder: 'R\$ •••••',
                                      style: context.cntText.sectionTitle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Como começar sua carteira',
                            icon: const Icon(LucideIcons.info, size: 19),
                            onPressed: () =>
                                CntEmptyPortfolioState.showGuide(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      CntSegmentedTabs<_AssetsViewMode>(
                        selected: _viewMode,
                        expand: true,
                        onChanged: (mode) => setState(() {
                          _viewMode = mode;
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

                      PortfolioFilters(
                        area: FilterArea.assets,
                        controller: _searchCtrl,
                        applied: PortfolioCriteria(
                          assetClass: _classFilter,
                          flags: {
                            if (_onlyDiscounted) PortfolioFlag.margin,
                            if (_onlyDividendPayers) PortfolioFlag.payers,
                          },
                        ),
                        onSearch: (q) => setState(() {
                          _query = q;
                          if (q.isNotEmpty) _collapsedClasses.clear();
                        }),
                        onApply: (next, q) => setState(() {
                          _query = q;
                          _collapsedClasses.clear();
                          _classFilter = next.assetClass;
                          _onlyDiscounted = next.flags.contains(
                            PortfolioFlag.margin,
                          );
                          _onlyDividendPayers = next.flags.contains(
                            PortfolioFlag.payers,
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Divider(height: 1, color: c.borderSubtle),
            if (!walletEmpty && readState.unavailable)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: box.maxHeight * .24),
                child: const SingleChildScrollView(
                  child: PortfolioReadFailure(stale: true),
                ),
              ),
            if (!walletEmpty && readState.pending) const CntRefreshMark(),
            Expanded(
              child: filtered.isEmpty
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(
                            LucideIcons.search,
                            size: 22,
                            color: c.textSecondary,
                          ),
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
                              _collapsedClasses.clear();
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
                  : _viewMode == _AssetsViewMode.byClass
                  ? ListView.builder(
                      key: listKey,
                      primary: false,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: classGroups.length,
                      itemBuilder: (context, index) {
                        final group = classGroups[index];
                        final visibleAssets = group.assets;
                        if (visibleAssets.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        final collapsed = _collapsedClasses.contains(
                          group.assetClass,
                        );
                        return _buildClassGroupSection(
                          context,
                          group: group,
                          visibleAssets: visibleAssets,
                          collapsed: collapsed,
                          selectedAsset: selectedAsset,
                          isMasked: isMasked,
                          hydratingTickers: hydratingTickers,
                        );
                      },
                    )
                  : ListView.separated(
                      key: listKey,
                      primary: false,
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: c.borderSubtle),
                      itemBuilder: (context, index) => _buildAssetRow(
                        context,
                        asset: filtered[index],
                        selectedAsset: selectedAsset,
                        isMasked: isMasked,
                        hydratingTickers: hydratingTickers,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClassGroupSection(
    BuildContext context, {
    required AssetClassGroupSummary group,
    required List<PortfolioAssetEntity> visibleAssets,
    required bool collapsed,
    required PortfolioAssetEntity? selectedAsset,
    required bool isMasked,
    required Set<String> hydratingTickers,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    final classColor = c.assetClassColor(group.assetClass.label);
    final varPositive = group.profitPct >= 0;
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
    final rentPositive = (classReturn ?? 0) >= 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
      child: Container(
        decoration: BoxDecoration(
          color: c.surface.withValues(alpha: 0.6),
          borderRadius: CntRadius.cards,
          border: Border.all(color: c.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CntPressable(
              borderRadius: CntRadius.cards,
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
                    LayoutBuilder(
                      builder: (context, box) {
                        final stacked =
                            box.maxWidth <
                            420 * MediaQuery.textScalerOf(context).scale(1);
                        final metrics = Align(
                          alignment: Alignment.centerRight,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              CntMaskedValue(
                                AppFormatters.brl(group.totalBalanceBrl),
                                maxLines: null,
                                overflow: TextOverflow.clip,
                                placeholder: 'R\$ •••••',
                                style: t.tableValue.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Wrap(
                                alignment: WrapAlignment.end,
                                spacing: stacked ? 12 : 0,
                                children: [
                                  CntMaskedValue(
                                    placeholder: 'Var. •••',
                                    'Var. ${AppFormatters.percent(group.profitPct)}',
                                    style: t.labelSemiBold.copyWith(
                                      color: isMasked
                                          ? c.textSecondary
                                          : varPositive
                                          ? c.positive
                                          : c.negative,
                                    ),
                                  ),
                                  if (!stacked)
                                    Text(
                                      ' · ',
                                      style: t.label.copyWith(
                                        color: c.textSecondary,
                                      ),
                                    ),
                                  CntMaskedValue(
                                    'Rent. ${(classReturn == null ? '—' : AppFormatters.percent(classReturn))}',
                                    maxLines: null,
                                    overflow: TextOverflow.clip,
                                    placeholder: 'Rent. •••',
                                    style: t.labelSemiBold.copyWith(
                                      color: isMasked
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
                        );
                        final heading = Row(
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
                                          maxLines: stacked ? null : 1,
                                          overflow: stacked
                                              ? TextOverflow.clip
                                              : TextOverflow.ellipsis,
                                          style: t.bodySemiBold,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: classColor.withValues(
                                            alpha: 0.14,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          '${group.assetCount}',
                                          style: t.micro.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: classColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${isMasked ? '•••%' : CntFormat.percent(group.portfolioWeightPct, decimals: 1)} da carteira'
                                    '${!isMasked && group.weightedDy12mPct > 0 ? ' · DY ${CntFormat.percent(group.weightedDy12mPct, decimals: 1)}' : ''}',
                                    maxLines: stacked ? null : 1,
                                    overflow: stacked
                                        ? TextOverflow.clip
                                        : TextOverflow.ellipsis,
                                    style: t.micro.copyWith(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (!stacked) Flexible(child: metrics),
                            const SizedBox(width: 6),
                            Icon(
                              collapsed
                                  ? LucideIcons.chevronRight
                                  : LucideIcons.chevronDown,
                              size: 16,
                              color: c.textSecondary,
                            ),
                          ],
                        );
                        if (!stacked) return heading;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            heading,
                            const SizedBox(height: 8),
                            metrics,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    if (!isMasked)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: (group.portfolioWeightPct / 100).clamp(
                            0.0,
                            1.0,
                          ),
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
                  isMasked: isMasked,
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
    required bool isMasked,
    required Set<String> hydratingTickers,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    final isSelected = asset.id == selectedAsset?.id;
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: LayoutBuilder(
          builder: (context, box) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final stacked = box.maxWidth < 410 * scale;
            final launch = _PositionLaunchButton(
              key: ValueKey(asset.id),
              asset: asset,
            );
            final heading = Row(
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
                              maxLines: stacked ? null : 1,
                              overflow: stacked
                                  ? TextOverflow.clip
                                  : TextOverflow.ellipsis,
                              style: t.labelSemiBold.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              isMasked
                                  ? '· •••%'
                                  : '· ${CntFormat.percent(asset.weightPct, decimals: 1)}',
                              maxLines: stacked ? null : 1,
                              overflow: stacked
                                  ? TextOverflow.clip
                                  : TextOverflow.ellipsis,
                              style: t.label.copyWith(color: c.textSecondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hydratingTickers.contains(asset.ticker.toUpperCase())
                            ? 'Sincronizando cotação e perfil…'
                            : _assetSubtitle(asset),
                        maxLines: stacked ? null : 1,
                        overflow: stacked
                            ? TextOverflow.clip
                            : TextOverflow.ellipsis,
                        style: t.label.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (stacked) launch,
              ],
            );
            if (box.maxWidth >= 820 * scale) {
              Widget metric(
                String label,
                String value,
                Color color,
                double width,
              ) => SizedBox(
                width: width > 0 ? width * scale : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      label,
                      style: t.micro.copyWith(color: c.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    CntMaskedValue(
                      value,
                      placeholder: label == 'Saldo'
                          ? 'R\$ •••••'
                          : label == 'Rentabilidade'
                          ? 'Rent. •••'
                          : 'Var. •••',
                      maxLines: null,
                      style: t.tableValue.copyWith(
                        color: isMasked ? c.textSecondary : color,
                      ),
                    ),
                  ],
                ),
              );
              return Row(
                children: [
                  Expanded(child: heading),
                  metric(
                    'Variação',
                    AppFormatters.percent(variationPct),
                    positive ? c.positive : c.negative,
                    114,
                  ),
                  metric(
                    'Rentabilidade',
                    (asset.missingObservedReturn
                        ? '—'
                        : AppFormatters.percent(profitabilityPct)),
                    rentPositive ? c.positive : c.negative,
                    134,
                  ),
                  const SizedBox(width: 24),
                  SizedBox(
                    width: 210 * scale,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (!isMasked)
                          CntMicroSparkline(
                            values: asset.sparkline,
                            positive:
                                asset.sparkline.length >= 2 &&
                                asset.sparkline.last >= asset.sparkline.first,
                            width: 44,
                            height: 20,
                          ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: metric(
                            'Saldo',
                            AppFormatters.brl(asset.balanceBrl),
                            c.textPrimary,
                            0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  launch,
                ],
              );
            }
            final metrics = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isMasked && box.maxWidth >= 420 * scale) ...[
                  CntMicroSparkline(
                    values: asset.sparkline,
                    positive:
                        asset.sparkline.length >= 2 &&
                        asset.sparkline.last >= asset.sparkline.first,
                    width: 44,
                    height: 20,
                  ),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      CntMaskedValue(
                        AppFormatters.brl(asset.balanceBrl),
                        maxLines: null,
                        overflow: TextOverflow.clip,
                        placeholder: 'R\$ •••••',
                        style: t.tableValue.copyWith(color: c.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      CntMaskedValue(
                        placeholder: 'Var. •••',
                        'Var. ${AppFormatters.percent(variationPct)}',
                        style: t.labelSemiBold.copyWith(
                          color: isMasked
                              ? c.textSecondary
                              : positive
                              ? c.positive
                              : c.negative,
                        ),
                      ),
                      CntMaskedValue(
                        'Rent. ${(asset.missingObservedReturn ? '—' : AppFormatters.percent(profitabilityPct))}',
                        maxLines: null,
                        overflow: TextOverflow.clip,
                        placeholder: 'Rent. •••',
                        style: t.labelSemiBold.copyWith(
                          color: isMasked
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
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      CntMaskedValue(
                        AppFormatters.brl(asset.balanceBrl),
                        placeholder: 'R\$ •••••',
                        style: t.tableValue,
                      ),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          CntMaskedValue(
                            'Var. ${AppFormatters.percent(variationPct)}',
                            placeholder: 'Var. •••',
                            style: t.labelSemiBold.copyWith(
                              color: isMasked
                                  ? c.textSecondary
                                  : positive
                                  ? c.positive
                                  : c.negative,
                            ),
                          ),
                          CntMaskedValue(
                            'Rent. ${(asset.missingObservedReturn ? '—' : AppFormatters.percent(profitabilityPct))}',
                            placeholder: 'Rent. •••',
                            style: t.labelSemiBold.copyWith(
                              color: isMasked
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
      icon: Icon(LucideIcons.plus, size: 18, color: context.cnt.primary),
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

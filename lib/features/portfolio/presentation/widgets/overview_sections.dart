import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Section 1: 4-KPI Executive Strip (1:1 with `ExecutiveKpiStrip` in `OverviewWidgets.tsx`).
class ExecutiveKpiStrip extends StatelessWidget {
  const ExecutiveKpiStrip({
    super.key,
    required this.summary,
    required this.assetCount,
    required this.activeAlertsCount,
    required this.columns,
    this.totalProfitabilityPct,
    this.qualityLabel,
    this.incomeComplete = false,
    this.partial = false,
  });

  final PortfolioSummaryEntity summary;
  final int assetCount;
  final int activeAlertsCount;
  final int columns;
  final String? qualityLabel;
  final double? totalProfitabilityPct;
  final bool incomeComplete;
  final bool partial;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final masked = context.select<PrivacyCubit, bool>((c) => c.state);
    final isPositive = summary.totalProfitBrl >= 0;
    final profitColor = masked
        ? c.textSecondary
        : isPositive
        ? c.positive
        : c.negative;
    final noProjection =
        !incomeComplete && summary.projectedAnnualDividendsBrl <= 0;
    final monthlyAvgDiv = summary.projectedAnnualDividendsBrl / 12;

    final cards = [
      _ExecutiveKpiCard(
        label: partial ? 'Patrimônio parcial' : 'Patrimônio total',
        icon: LucideIcons.wallet,
        iconColor: c.primary,
        valueWidget: CntMaskedValue(
          AppFormatters.brl(summary.totalBalanceBrl),
          style: context.cntText.kpiValue,
          overflow: TextOverflow.visible,
        ),
        footerWidget: partial
            ? Text(
                '$assetCount ativos · avaliação incompleta',
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              )
            : Wrap(
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '$assetCount ativos · Aplicado ',
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                  CntMaskedValue(
                    AppFormatters.brl(summary.totalInvestedBrl),
                    placeholder: 'R\$ •••',
                    maxLines: null,
                    overflow: TextOverflow.visible,
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
      ),
      _ExecutiveKpiCard(
        label: 'Resultado sobre custo',
        icon: partial
            ? LucideIcons.info
            : masked
            ? LucideIcons.eyeOff
            : isPositive
            ? LucideIcons.trendingUp
            : LucideIcons.trendingDown,
        iconColor: partial ? c.textSecondary : profitColor,
        valueWidget: partial
            ? Text('—', style: context.cntText.kpiValue)
            : CntMaskedValue(
                AppFormatters.brl(summary.totalProfitBrl),
                style: context.cntText.kpiValue.copyWith(color: profitColor),
                overflow: TextOverflow.visible,
              ),
        footerWidget: partial
            ? Text(
                'Resultado indisponível',
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              )
            : Wrap(
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CntMaskedValue(
                    'Var. ${AppFormatters.percent(summary.totalProfitPct)} sobre custo',
                    placeholder: 'Var. •••',
                    maxLines: null,
                    overflow: TextOverflow.visible,
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: summary.totalProfitPct >= 0
                          ? c.positive
                          : c.negative,
                    ),
                  ),
                  if (totalProfitabilityPct != null) ...[
                    const SizedBox(width: 6),
                    CntMaskedValue(
                      '· Rent. ${AppFormatters.percent(totalProfitabilityPct!)} acumulada · ${qualityLabel ?? "Sem classificação"}',
                      placeholder: '· Rent. •••',
                      maxLines: null,
                      overflow: TextOverflow.visible,
                      style: CntTheme.monoNum(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: totalProfitabilityPct! >= 0
                            ? c.positive
                            : c.negative,
                      ),
                    ),
                  ] else ...[
                    const SizedBox(width: 6),
                    Text(
                      'Rentabilidade indisponível',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ],
              ),
      ),
      _ExecutiveKpiCard(
        label: 'Proventos projetados / ano',
        icon: LucideIcons.coins,
        iconColor: c.positive,
        valueWidget: noProjection
            ? Text("—", style: context.cntText.kpiValue)
            : CntMaskedValue(
                AppFormatters.brl(summary.projectedAnnualDividendsBrl),
                style: context.cntText.kpiValue,
                overflow: TextOverflow.visible,
              ),
        footerWidget: noProjection
            ? Text(
                "Projeção indisponível",
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              )
            : Wrap(
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CntMaskedValue(
                    'DY 12M ${AppFormatters.percent(summary.weightedDy12mPct, showPlusSign: false)} · ',
                    placeholder: 'DY 12M ••• · ',
                    maxLines: null,
                    overflow: TextOverflow.visible,
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.positive,
                    ),
                  ),
                  CntMaskedValue(
                    '${AppFormatters.brl(monthlyAvgDiv)}/mês',
                    placeholder: 'R\$ •••/mês',
                    maxLines: null,
                    overflow: TextOverflow.visible,
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
      ),
      _ExecutiveKpiCard(
        label: 'Score Fundamentalista',
        icon: LucideIcons.shieldCheck,
        iconColor: c.info,
        valueWidget: Text(
          summary.weightedFundamentalScore == null
              ? '—'
              : '${summary.weightedFundamentalScore!.toStringAsFixed(0)} / 100',
          style: context.cntText.kpiValue,
        ),
        footerWidget: Row(
          children: [
            Icon(
              activeAlertsCount == 0 ? LucideIcons.info : LucideIcons.bellRing,
              size: 13,
              color: c.textSecondary,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                activeAlertsCount == 0
                    ? summary.weightedFundamentalScore == null
                          ? 'Sem nota disponível'
                          : 'Média ponderada'
                    : CntFormat.plural(
                        activeAlertsCount,
                        'alerta monitorado',
                        'alertas monitorados',
                      ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
            ),
          ],
        ),
      ),
    ];

    if (columns == 1) {
      return Column(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            cards[i],
            if (i < cards.length - 1) const SizedBox(height: 12),
          ],
        ],
      );
    }

    if (columns == 2) {
      return Column(
        children: [
          CntEqualHeightRow(gap: 12, children: [cards[0], cards[1]]),
          const SizedBox(height: 12),
          CntEqualHeightRow(gap: 12, children: [cards[2], cards[3]]),
        ],
      );
    }

    return CntEqualHeightRow(gap: 12, children: cards);
  }
}

class _ExecutiveKpiCard extends StatelessWidget {
  const _ExecutiveKpiCard({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.valueWidget,
    required this.footerWidget,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final Widget valueWidget;
  final Widget footerWidget;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final isMobile = MediaQuery.sizeOf(context).width < 768;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 18,
        vertical: isMobile ? 14 : 16,
      ),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: CntRadius.cards,
        border: Border.all(color: c.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,

                  style: context.cntText.label.copyWith(
                    fontSize: isMobile ? 12 : null,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: isMobile ? 26 : 28,
                height: isMobile ? 26 : 28,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: CntRadius.smallCorners,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: isMobile ? 14 : 15, color: iconColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: valueWidget,
          ),
          const SizedBox(height: 6),
          footerWidget,
        ],
      ),
    );
  }
}

/// Section 2 (Right): Saúde e Risco da Carteira (1:1 with `PortfolioHealthRiskCard`).
class PortfolioHealthRiskCard extends StatelessWidget {
  final Map? report;
  const PortfolioHealthRiskCard({
    this.report,
    super.key,
    required this.summary,
    required this.assets,
  });

  final PortfolioSummaryEntity summary;
  final List<PortfolioAssetEntity> assets;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final metrics = _computeHealthMetrics(summary, assets, report: report);
    final hhiColor = metrics.hhi < 1500
        ? c.positive
        : metrics.hhi < 2500
        ? c.warning
        : c.negative;
    final hhiLabel = metrics.hhi < 1500
        ? 'Diversificada'
        : metrics.hhi < 2500
        ? 'Moderada'
        : 'Concentrada';

    return CntSectionCard(
      title: 'Saúde e Risco da Carteira',
      subtitle: 'Risco e concentração · N/D indica dados insuficientes',
      action: _InlineNavButton(
        label: 'Risco',
        onTap: () => context.go(AppDestination.risco.path),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _RiskMetricCell(
                  label: 'Volatilidade anual',
                  value: metrics.volatilityPct == null
                      ? 'N/D'
                      : CntFormat.percent(metrics.volatilityPct!, decimals: 1),
                  caption: metrics.volatilityPct == null
                      ? 'Série insuficiente'
                      : 'Desvio padrão da série',
                  valueColor: c.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RiskMetricCell(
                  label: 'Índice de Sharpe',
                  value: metrics.sharpe == null
                      ? 'N/D'
                      : CntFormat.decimal(metrics.sharpe!, decimals: 2),
                  caption: metrics.sharpe == null
                      ? 'Série insuficiente'
                      : 'Excesso sobre CDI · anualizado',
                  valueColor: metrics.sharpe == null
                      ? c.textSecondary
                      : metrics.sharpe! >= 1
                      ? c.positive
                      : metrics.sharpe! >= 0.4
                      ? c.warning
                      : c.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _RiskMetricCell(
                  label: 'Beta vs IBOV',
                  value: metrics.beta == null
                      ? 'N/D'
                      : CntFormat.decimal(metrics.beta!, decimals: 2),
                  caption: metrics.beta == null
                      ? 'Sem série do IBOV'
                      : 'Sensibilidade ao IBOV · índice de referência = 1',
                  valueColor: metrics.beta == null ? c.textSecondary : c.info,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RiskMetricCell(
                  label: 'Índice HHI',
                  value: metrics.hhi <= 0
                      ? "N/D"
                      : CntFormat.decimal(metrics.hhi, decimals: 0),
                  caption: metrics.hhi <= 0 ? "Sem posição positiva" : hhiLabel,
                  valueColor: metrics.hhi <= 0 ? c.textSecondary : hhiColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.borderSubtle, width: 1),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'VaR Mensal (95%)',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                    CntMaskedValue(
                      metrics.volatilityPct == null
                          ? 'N/D'
                          : '-${AppFormatters.brl(metrics.varMonthly95Brl)}',
                      placeholder: 'R\$ •••',
                      style: CntTheme.monoNum(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: metrics.volatilityPct == null
                            ? c.textSecondary
                            : c.negative,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Divider(height: 1, color: c.borderSubtle),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Maior posição individual',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        metrics.topAssetTicker != null
                            ? '${metrics.topAssetTicker} (${CntFormat.percent(metrics.topAssetWeightPct, decimals: 1)})'
                            : 'N/D',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: CntTheme.monoNum(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RiskMetricCell extends StatelessWidget {
  const _RiskMetricCell({
    required this.label,
    required this.value,
    required this.caption,
    required this.valueColor,
  });

  final String label;
  final String value;
  final String caption;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.elevated.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: CntTheme.monoNum(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            caption,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _HealthMetrics {
  const _HealthMetrics({
    required this.volatilityPct,
    required this.sharpe,
    required this.beta,
    required this.hhi,
    required this.varMonthly95Brl,
    required this.topAssetTicker,
    required this.topAssetWeightPct,
  });

  final double? volatilityPct;
  final double? sharpe;
  final double? beta;
  final double hhi;
  final double varMonthly95Brl;
  final String? topAssetTicker;
  final double topAssetWeightPct;
}

_HealthMetrics _computeHealthMetrics(
  PortfolioSummaryEntity summary,
  List<PortfolioAssetEntity> assets, {
  Map? report,
}) {
  final total = summary.totalBalanceBrl;
  if (assets.isEmpty || total <= 0) {
    return const _HealthMetrics(
      volatilityPct: null,
      sharpe: null,
      beta: null,
      hhi: 0,
      varMonthly95Brl: 0,
      topAssetTicker: null,
      topAssetWeightPct: 0,
    );
  }

  // Single source of truth shared with `Risco e Metas` (`RiskCerradoService`).
  final riskSummary = const RiskCerradoService().compute(
    assets: assets,
    cerradoNotes: const {},
    report: report,
  );

  final hhi = riskSummary.hhi;
  PortfolioAssetEntity? topAsset;

  for (final a in assets) {
    if (topAsset == null || a.balanceBrl > topAsset.balanceBrl) {
      topAsset = a;
    }
  }

  final vol = riskSummary.weightedVolatilityPct;
  final monthlyVol = vol == null ? null : (vol / 100) / math.sqrt(12);
  final var95 = monthlyVol == null ? null : total * monthlyVol * 1.645;

  return _HealthMetrics(
    volatilityPct: vol,
    sharpe: riskSummary.estimatedSharpe,
    beta: riskSummary.weightedBeta,
    hhi: hhi,
    varMonthly95Brl: var95 ?? 0,
    topAssetTicker: topAsset?.ticker,
    topAssetWeightPct: topAsset != null
        ? (topAsset.balanceBrl / total) * 100
        : 0,
  );
}

/// Section 3: Maiores Altas e Baixas + Principais Posições (Top 5)
/// (1:1 with `MoversAndTopPositionsGrid` in `OverviewWidgets.tsx`).
class MoversAndTopPositionsGrid extends StatelessWidget {
  const MoversAndTopPositionsGrid({
    super.key,
    required this.summary,
    required this.isWide,
  });

  final PortfolioSummaryEntity summary;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final moversCard = _MoversCard(
      gainers: summary.topGainers,
      losers: summary.topLosers,
    );
    final topPositionsCard = _TopPositionsCard(positions: summary.topPositions);

    if (isWide) {
      return CntEqualHeightRow(
        flexes: const [5, 6],
        children: [moversCard, topPositionsCard],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [moversCard, const SizedBox(height: 16), topPositionsCard],
    );
  }
}

class _MoversCard extends StatelessWidget {
  const _MoversCard({required this.gainers, required this.losers});

  final List<PortfolioAssetEntity> gainers;
  final List<PortfolioAssetEntity> losers;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    return CntSectionCard(
      title: 'Maiores Altas e Baixas da Carteira',
      subtitle: 'Oscilação diária dos ativos em custódia',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final twoCols = constraints.maxWidth >= 420;
          final strictGainers = gainers
              .where((a) => a.effectiveDailyChangePct > 0)
              .take(5)
              .toList(growable: false);
          final strictLosers = losers
              .where((a) => a.effectiveDailyChangePct < 0)
              .take(5)
              .toList(growable: false);
          final gainersColumn = _MoverColumn(
            title: 'Maiores altas',
            icon: LucideIcons.arrowUpRight,
            accentColor: c.positive,
            items: strictGainers,
            emptyText: 'Nenhum ativo em alta no pregão',
          );
          final losersColumn = _MoverColumn(
            title: 'Maiores quedas',
            icon: LucideIcons.arrowDownRight,
            accentColor: c.negative,
            items: strictLosers,
            emptyText: 'Nenhum ativo em queda no pregão',
          );

          if (twoCols) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: gainersColumn),
                const SizedBox(width: 14),
                Expanded(child: losersColumn),
              ],
            );
          }
          return Column(
            children: [gainersColumn, const SizedBox(height: 14), losersColumn],
          );
        },
      ),
    );
  }
}

class _MoverColumn extends StatelessWidget {
  const _MoverColumn({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.items,
    required this.emptyText,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final List<PortfolioAssetEntity> items;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: accentColor),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              emptyText,
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
          )
        else
          for (var i = 0; i < items.length; i++) ...[
            _MoverItemTile(asset: items[i]),
            if (i < items.length - 1) const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _MoverItemTile extends StatelessWidget {
  const _MoverItemTile({required this.asset});

  final PortfolioAssetEntity asset;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final change = asset.effectiveDailyChangePct;
    final color = change >= 0 ? c.positive : c.negative;
    final classColor =
        CntColors.assetClassColors[asset.assetClass.label] ?? c.primary;

    return CntPressable(
      borderRadius: BorderRadius.circular(10),
      haptic: CntHapticLevel.light,
      onTap: () => context.go(
        '${AppDestination.ativos.path}?ticker=${Uri.encodeComponent(asset.ticker)}',
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: c.elevated.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.borderSubtle, width: 1),
        ),
        child: Row(
          children: [
            CntAssetMonogram(
              ticker: asset.ticker,
              brandCode: asset.brandCode,
              accentColor: classColor,
              size: 30,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    asset.ticker,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  Text(
                    asset.sector,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              AppFormatters.percent(change),
              style: CntTheme.monoNum(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopPositionsCard extends StatelessWidget {
  const _TopPositionsCard({required this.positions});

  final List<PortfolioAssetEntity> positions;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    return CntSectionCard(
      title: 'Principais Posições (Top 5)',
      subtitle: 'Maior representatividade patrimonial',
      action: _InlineNavButton(
        label: 'Ver todos',
        onTap: () => context.go(AppDestination.ativos.path),
      ),
      child: positions.isEmpty
          ? Text(
              'Adicione ativos para acompanhar suas maiores posições.',
              style: TextStyle(fontSize: 13, color: c.textSecondary),
            )
          : Column(
              children: [
                for (var i = 0; i < positions.length && i < 5; i++) ...[
                  _TopPositionRow(asset: positions[i]),
                  if (i < math.min(positions.length, 5) - 1)
                    Divider(height: 16, color: c.borderSubtle),
                ],
              ],
            ),
    );
  }
}

class _TopPositionRow extends StatelessWidget {
  const _TopPositionRow({required this.asset});

  final PortfolioAssetEntity asset;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final positive = asset.profitPct >= 0;
    final classColor =
        CntColors.assetClassColors[asset.assetClass.label] ?? c.primary;

    return CntPressable(
      borderRadius: BorderRadius.circular(10),
      haptic: CntHapticLevel.light,
      onTap: () => context.go(
        '${AppDestination.ativos.path}?ticker=${Uri.encodeComponent(asset.ticker)}',
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 420;
            return Row(
              children: [
                CntAssetMonogram(
                  ticker: asset.ticker,
                  brandCode: asset.brandCode,
                  accentColor: classColor,
                  size: 34,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            asset.ticker,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),

                          CntMaskedValue(
                            CntFormat.percent(asset.weightPct, decimals: 1),
                            placeholder: '•••%',
                            style: CntTheme.monoNum(
                              fontSize: 12,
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
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(width: 10),
                  CntMicroSparkline(
                    values: asset.sparkline,
                    positive: positive,
                  ),
                ],
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CntMaskedValue(
                      AppFormatters.brl(asset.balanceBrl),
                      placeholder: 'R\$ •••',
                      style: CntTheme.monoNum(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppFormatters.percent(asset.profitPct),
                      style: CntTheme.monoNum(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: positive ? c.positive : c.negative,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Section 4: Pulso de Mercado & Focus BCB (5 cols) + Últimas Notícias e Fatos Relevantes (7 cols)
/// (1:1 with `MarketIndicesAndNewsRow` in `OverviewWidgets.tsx`).
class MarketIndicesAndNewsRow extends StatefulWidget {
  const MarketIndicesAndNewsRow({
    super.key,
    required this.liveQuotes,
    required this.isWide,
    this.news,
    this.focusIndicators,
  });

  final Map<String, LiveQuoteEntity> liveQuotes;
  final bool isWide;
  final List<NewsItemEntity>? news;
  final List<FocusIndicatorEntity>? focusIndicators;

  @override
  State<MarketIndicesAndNewsRow> createState() =>
      _MarketIndicesAndNewsRowState();
}

class _MarketIndicesAndNewsRowState extends State<MarketIndicesAndNewsRow> {
  List<NewsItemEntity> _news = const [];
  List<FocusIndicatorEntity> _focus = const [];
  bool _loadingNews = false;

  @override
  void initState() {
    super.initState();
    _news = widget.news ?? const [];
    _focus = widget.focusIndicators ?? const [];
    _loadingNews = widget.news == null;
    if (widget.news == null || widget.focusIndicators == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadMarketPreview();
      });
    }
  }

  Future<void> _loadMarketPreview() async {
    if (!getIt.isRegistered<LiveMarketRepository>()) {
      if (mounted) setState(() => _loadingNews = false);
      return;
    }
    final repo = getIt<LiveMarketRepository>();
    List<String> tickers = const [];
    try {
      tickers = context
          .read<PortfolioBloc>()
          .state
          .snapshot
          .assets
          .map((a) => a.ticker)
          .toList(growable: false);
    } catch (_) {}
    if (widget.focusIndicators == null) {
      final focus = await repo.fetchFocusIndicators();
      if (!mounted) return;
      _focus = focus.dataOrNull?.indicators ?? const [];
    }
    if (widget.news == null) {
      final news = await repo.fetchNews(portfolioTickers: tickers);
      if (!mounted) return;
      _news = news.dataOrNull ?? const [];
    }
    if (!mounted) return;
    setState(() => _loadingNews = false);
  }

  @override
  Widget build(BuildContext context) {
    final indicesCard = _MarketPulseFocusCard(
      liveQuotes: widget.liveQuotes,
      focusIndicators: _focus,
    );
    final newsCard = _RecentNewsPreviewCard(news: _news, loading: _loadingNews);
    final isWide = widget.isWide;

    if (isWide) {
      return CntEqualHeightRow(
        flexes: const [5, 7],
        children: [indicesCard, newsCard],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [indicesCard, const SizedBox(height: 16), newsCard],
    );
  }
}

class _MarketPulseFocusCard extends StatelessWidget {
  const _MarketPulseFocusCard({
    required this.liveQuotes,
    required this.focusIndicators,
  });

  final Map<String, LiveQuoteEntity> liveQuotes;
  final List<FocusIndicatorEntity> focusIndicators;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    final ibov = liveQuotes['^BVSP'];
    final usd = liveQuotes['USDBRL=X'];
    final sp500 = liveQuotes['^GSPC'];
    final ifix =
        liveQuotes['IFIX.SA'] ?? liveQuotes['IFIX'] ?? liveQuotes['^IFIX'];

    final indices = [
      (
        label: 'IBOVESPA',
        value: ibov != null ? CntFormat.points(ibov.price) : '—',
        change: ibov?.changePct,
      ),
      (
        label: 'Dólar (USD/BRL)',
        value: usd != null ? AppFormatters.brl(usd.price) : '—',
        change: usd?.changePct,
      ),
      (
        label: 'S&P 500',
        value: sp500 != null ? CntFormat.points(sp500.price) : '—',
        change: sp500?.changePct,
      ),
      (
        label: 'IFIX',
        value:
            ifix != null && CntFormat.isPlausibleMarketPrice('IFIX', ifix.price)
            ? CntFormat.points(ifix.price)
            : '—',
        change:
            ifix != null && CntFormat.isPlausibleMarketPrice('IFIX', ifix.price)
            ? ifix.changePct
            : null,
      ),
    ];

    return CntSectionCard(
      title: 'Pulso de Mercado & Focus BCB',
      subtitle: 'Referências macro e índices globais',
      action: _InlineNavButton(
        label: 'Gráficos',
        onTap: () => context.go(AppDestination.mercado.path),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntEqualHeightRow(
            gap: 10,
            children: [
              _IndexMiniTile(item: indices[0]),
              _IndexMiniTile(item: indices[1]),
            ],
          ),
          const SizedBox(height: 10),
          CntEqualHeightRow(
            gap: 10,
            children: [
              _IndexMiniTile(item: indices[2]),
              _IndexMiniTile(item: indices[3]),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.borderSubtle, width: 1),
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.landmark, size: 15, color: c.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Boletim Focus BCB',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  children: [
                    Text(
                      _focusLabel('Selic'),
                      style: CntTheme.monoNum(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.info,
                      ),
                    ),
                    Text(
                      _focusLabel('IPCA'),
                      style: CntTheme.monoNum(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.warning,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _focusLabel(String needle) {
    for (final row in focusIndicators) {
      if (row.name.toLowerCase().contains(needle.toLowerCase()) &&
          row.visibleHorizons.isNotEmpty) {
        return '$needle ${row.visibleHorizons.first.year}: ${CntFormat.percent(row.visibleHorizons.first.value)}';
      }
    }
    return '$needle 26: —';
  }
}

class _IndexMiniTile extends StatelessWidget {
  const _IndexMiniTile({required this.item});

  final ({String label, String value, double? change}) item;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final change = item.change;
    final positive = (change ?? 0) >= 0;

    final symbol = switch (item.label.toUpperCase()) {
      'IBOV' || 'IBOVESPA' => '^BVSP',
      'S&P 500' => '^GSPC',
      'DÓLAR' || 'USD/BRL' => 'USDBRL=X',
      'IFIX' => 'IFIX.SA',
      'BTC' || 'BITCOIN' => 'BTC-USD',
      _ => item.label,
    };

    return CntPressable(
      borderRadius: BorderRadius.circular(12),
      haptic: CntHapticLevel.light,
      onTap: () => context.go(
        '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(symbol)}',
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.elevated.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.borderSubtle, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
            const SizedBox(height: 6),
            Text(
              item.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CntTheme.monoNum(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              change == null ? '—' : AppFormatters.percent(change),
              style: CntTheme.monoNum(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: positive ? c.positive : c.negative,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentNewsPreviewCard extends StatelessWidget {
  const _RecentNewsPreviewCard({required this.news, required this.loading});

  final List<NewsItemEntity> news;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    final isMobile = MediaQuery.sizeOf(context).width < 768;
    final headlines = news.take(4).toList(growable: false);

    return CntSectionCard(
      title: 'Últimas Notícias e Fatos Relevantes',
      subtitle: 'Monitoramento contínuo da sua carteira e macroeconomia',
      action: _InlineNavButton(
        label: 'Notícias',
        onTap: () => context.go(AppDestination.noticias.path),
      ),
      child: loading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: CntAreaSkeleton(area: SkeletonArea.news, rows: 3),
            )
          : headlines.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Nenhuma notícia disponível no momento.',
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
            )
          : Column(
              children: [
                for (var i = 0; i < headlines.length; i++) ...[
                  CntPressable(
                    borderRadius: BorderRadius.circular(10),
                    haptic: CntHapticLevel.light,
                    onTap: () => context.go(AppDestination.noticias.path),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: isMobile
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: c.primarySoft,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        headlines[i].category,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: c.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${headlines[i].publisher} · ${CntFormat.dateTimeBr(headlines[i].publishedAt)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: c.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  headlines[i].title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: c.textPrimary,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.primarySoft,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    headlines[i].category,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: c.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        headlines[i].title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: c.textPrimary,
                                          height: 1.35,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${headlines[i].publisher} · ${CntFormat.dateTimeBr(headlines[i].publishedAt)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: c.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  if (i < headlines.length - 1)
                    Divider(height: 14, color: c.borderSubtle),
                ],
              ],
            ),
    );
  }
}

/// Section 5: Tríade Operacional (Progresso FIRE + Próximos proventos + Alertas monitorados)
/// (1:1 with `OperationalTriad` in `OverviewWidgets.tsx`).
class OperationalTriad extends StatelessWidget {
  final Map? fire;
  const OperationalTriad({
    this.fire,
    super.key,
    required this.summary,
    required this.alerts,
    required this.isWide,
  });

  final PortfolioSummaryEntity summary;
  final List<PriceAlertEntity> alerts;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);

    final goal = FireGoal.read(fire);
    final monthlyFireTargetBrl = goal.income;
    final fireCapitalTargetBrl = goal.capital;
    final fireProgressPct = goal.progress(summary.totalBalanceBrl);
    final fireProgress = fireProgressPct / 100.0;
    final upcomingDividendsBrl = summary.upcomingDividendsBrl > 0
        ? summary.upcomingDividendsBrl
        : summary.projectedAnnualDividendsBrl / 12;

    final activeAlerts = alerts.where((a) => a.active).toList();
    final tickersPreview = activeAlerts
        .map((a) => a.ticker)
        .toSet()
        .take(3)
        .join(', ');

    final cards = [
      _TriadCard(
        icon: LucideIcons.flame,
        iconColor: c.warning,
        title: 'Progresso FIRE',
        actionLabel: 'Simular',
        onTap: () => context.go(AppDestination.fire.path),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CntMaskedValue(
                  CntFormat.percent(fireProgressPct, decimals: 1),
                  placeholder: '•••%',
                  style: CntTheme.monoNum(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                CntMaskedValue(
                  '${CntFormat.brlCompact(monthlyFireTargetBrl)}/mês',
                  placeholder: 'R\$ •••/mês',
                  style: context.cntText.label,
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: isMasked ? 0 : fireProgress,
                minHeight: 7,
                backgroundColor: c.elevated,
                valueColor: AlwaysStoppedAnimation<Color>(c.primary),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isMasked
                  ? 'Regra dos ${CntFormat.decimal(goal.swr, decimals: 2)}% a.a. · Patrimônio alvo R\$ •••'
                  : 'Regra dos ${CntFormat.decimal(goal.swr, decimals: 2)}% a.a. · Patrimônio alvo ${CntFormat.brlCompact(fireCapitalTargetBrl)}',
              style: context.cntText.label,
            ),
          ],
        ),
      ),
      _TriadCard(
        icon: LucideIcons.calendarClock,
        iconColor: c.positive,
        title: 'Próximos proventos',
        actionLabel: 'Agenda',
        onTap: () => context.go(AppDestination.proventos.path),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CntMaskedValue(
              AppFormatters.brl(upcomingDividendsBrl),
              placeholder: 'R\$ ••••',
              style: CntTheme.monoNum(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: c.positive,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Estimativa mensal média com base no DY ponderado da carteira',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: c.textSecondary,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
      _TriadCard(
        icon: LucideIcons.bellRing,
        iconColor: c.info,
        title: 'Alertas monitorados',
        actionLabel: 'Gerenciar',
        onTap: () => context.go(AppDestination.explorar.path),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              CntFormat.plural(
                activeAlerts.length,
                'gatilho ativo',
                'gatilhos ativos',
              ),
              style: CntTheme.monoNum(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              activeAlerts.isEmpty
                  ? 'Crie alertas de preço-alvo em Explorar Mercado'
                  : 'Monitorando: $tickersPreview',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: c.textSecondary,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    ];

    if (isWide) {
      return CntEqualHeightRow(children: cards);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cards[0],
        const SizedBox(height: 12),
        cards[1],
        const SizedBox(height: 12),
        cards[2],
      ],
    );
  }
}

class _TriadCard extends StatelessWidget {
  const _TriadCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.actionLabel,
    required this.onTap,
    required this.child,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String actionLabel;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    return CntPressable(
      borderRadius: BorderRadius.circular(16),
      haptic: CntHapticLevel.light,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.borderSubtle, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 15, color: iconColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                Text(
                  actionLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.primary,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(LucideIcons.chevronRight, size: 14, color: c.primary),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _InlineNavButton extends StatelessWidget {
  const _InlineNavButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntPressable(
      borderRadius: BorderRadius.circular(8),
      haptic: CntHapticLevel.light,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: c.primary,
              ),
            ),
            const SizedBox(width: 3),
            Icon(LucideIcons.arrowRight, size: 13, color: c.primary),
          ],
        ),
      ),
    );
  }
}

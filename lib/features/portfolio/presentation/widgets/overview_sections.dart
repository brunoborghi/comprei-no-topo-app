import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/management_volatility.dart';

import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/position_sparkline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_issues.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Only issues the investor can act on belong in the opening summary.
/// Keep automatic updates and the full audit in Pendências.
class OverviewReviewLink extends StatelessWidget {
  const OverviewReviewLink({super.key});

  @override
  Widget build(BuildContext context) {
    final (snapshot, uncertain) = context.select(
      (PortfolioBloc bloc) => (
        bloc.state.snapshot,
        bloc.state.transactionStatus == PortfolioTransactionStatus.uncertain,
      ),
    );
    final issue = uncertain
        ? 'Confirme o último lançamento'
        : PortfolioIssues(snapshot).groups.keys
              .where((kind) => !kind.automatic)
              .firstOrNull
              ?.title;
    if (issue == null) return const SizedBox.shrink();
    final c = context.cnt;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: CntPressable(
        onTap: () => context.go(AppDestination.pendencias.path),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          constraints: const BoxConstraints(minHeight: 44),
          decoration: BoxDecoration(
            color: c.warning.withValues(alpha: c.highContrast ? 0 : .07),
            borderRadius: CntRadius.controls,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  Icon(LucideIcons.circleAlert, size: 17, color: c.warning),
                  Flexible(
                    child: Text(issue, style: context.cntText.labelSemiBold),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Flexible(
                    child: Text(
                      'Conferir',
                      style: context.cntText.labelSemiBold.copyWith(
                        color: c.primary,
                      ),
                    ),
                  ),
                  Icon(LucideIcons.arrowRight, size: 15, color: c.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The balance leads the summary. Cost, expected income and time-weighted
/// returns retain their distinct references at every screen size.
class ExecutiveKpiStrip extends StatelessWidget {
  const ExecutiveKpiStrip({
    super.key,
    required this.summary,
    required this.assetCount,
    int? activeAlertsCount,
    this.quoteTime,
    this.monthlyReturn,
    this.monthLabel,
    required this.columns,
    this.totalProfitabilityPct,
    this.qualityLabel,
    this.incomeComplete = false,
    this.partial = false,
    this.estimated = false,
  });

  final PortfolioSummaryEntity? summary;
  final Widget? quoteTime;
  final int assetCount;
  final double? monthlyReturn;
  final String? monthLabel;
  final int columns;
  final String? qualityLabel;
  final double? totalProfitabilityPct;
  final bool incomeComplete;
  final bool partial;
  final bool estimated;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final masked = context.select<PrivacyCubit, bool>((c) => c.state);
    final summary = this.summary;
    final count = summary?.costBasis?.count ?? (partial ? 0 : assetCount);
    final hasResult = count > 0;
    final hasBase =
        (summary?.costBasis?.investedBrl ?? summary?.totalInvestedBrl ?? 0) > 0;
    final ptax = summary?.costBasis?.ptaxCount ?? 0;
    final reference = [
      if (partial) 'Parcial · $count de $assetCount ativos',
      if (ptax > 0)
        'Custo estimado pela PTAX em ${CntFormat.plural(ptax, "ativo", "ativos")}',
      if (!partial && ptax == 0) 'Var.',
    ].join(' · ');
    final isPositive = summary != null && summary.totalProfitBrl >= 0;
    final profitColor = masked
        ? c.textSecondary
        : isPositive
        ? c.positive
        : c.negative;
    final noProjection =
        summary == null ||
        (!incomeComplete && summary.projectedAnnualDividendsBrl <= 0);

    final note = CntMetric.captionStyle(context);
    final secondary = note.copyWith(fontWeight: FontWeight.w600);
    final columns = MediaQuery.textScalerOf(context).scale(14) > 18
        ? (this.columns == 4 ? 2 : 1)
        : this.columns;
    final compact =
        columns == 2 &&
        MediaQuery.sizeOf(context).width < 560 &&
        !c.highContrast;
    final cards = [
      CntMetric(
        loadingArea: SkeletonArea.overview,
        tone: CntCardTone.featured,
        label: partial ? 'Patrimônio parcial' : 'Patrimônio total',
        icon: LucideIcons.wallet,
        value: summary == null
            ? null
            : CntMaskedValue(
                AppFormatters.brl(summary.totalBalanceBrl),
                overflow: TextOverflow.visible,
              ),
        caption: summary == null
            ? null
            : partial
            ? Text('$assetCount ativos · avaliação parcial')
            : Wrap(
                spacing: 8,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${estimated ? "Estimado · " : ""}${CntFormat.plural(assetCount, 'ativo', 'ativos')}',
                  ),
                  CntMaskedValue(
                    'Aplicado ${AppFormatters.brl(summary.totalInvestedBrl)}',
                    placeholder: 'Aplicado R\$ •••',
                    maxLines: null,
                    overflow: TextOverflow.visible,
                  ),
                ],
              ),
      ),
      CntMetric(
        loadingArea: SkeletonArea.overview,
        label: 'Resultado sobre custo',
        icon: summary == null || !hasResult
            ? LucideIcons.info
            : masked
            ? LucideIcons.eyeOff
            : isPositive
            ? LucideIcons.trendingUp
            : LucideIcons.trendingDown,
        value: summary == null
            ? null
            : !hasResult
            ? const Text('—')
            : CntMaskedValue(
                AppFormatters.brl(summary.totalProfitBrl),
                overflow: TextOverflow.visible,
              ),
        valueColor: hasResult ? profitColor : null,
        caption: summary == null
            ? null
            : !hasResult
            ? const Text('Sem ativos com valor e custo disponíveis')
            : !hasBase
            ? Text(
                partial
                    ? '$reference · Sem base percentual'
                    : 'Sem base percentual',
              )
            : CntMetricChange(
                change: masked ? null : summary.totalProfitPct,
                child: CntMaskedValue(
                  '$reference${partial || ptax > 0 ? " ·" : ""} ${AppFormatters.percent(summary.totalProfitPct)}',
                  placeholder: '$reference •••',
                  maxLines: null,
                  overflow: TextOverflow.visible,
                ),
              ),
      ),
      CntMetric(
        loadingArea: SkeletonArea.overview,
        label: 'Proventos projetados / ano',
        icon: compact ? null : LucideIcons.coins,
        value: summary == null
            ? null
            : noProjection
            ? const Text('—')
            : CntMaskedValue(
                AppFormatters.brl(summary.projectedAnnualDividendsBrl),
                overflow: TextOverflow.visible,
              ),
        caption: summary == null
            ? null
            : noProjection
            ? const Text('Projeção indisponível')
            : Wrap(
                spacing: 8,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CntMaskedValue(
                    'DY 12M ${AppFormatters.percent(summary.weightedDy12mPct, showPlusSign: false)}',
                    placeholder: 'DY 12M •••',
                    maxLines: null,
                    overflow: TextOverflow.visible,
                    style: secondary,
                  ),
                  CntMaskedValue(
                    '${AppFormatters.brl(summary.projectedAnnualDividendsBrl / 12)}/mês',
                    placeholder: 'R\$ •••/mês',
                    maxLines: null,
                    overflow: TextOverflow.visible,
                  ),
                ],
              ),
      ),
      CntMetric(
        loadingArea: SkeletonArea.overview,
        label: 'Rentabilidade acumulada',
        icon: compact ? null : LucideIcons.chartLine,
        value: summary == null
            ? null
            : CntMaskedValue(
                totalProfitabilityPct == null
                    ? '—'
                    : AppFormatters.percent(totalProfitabilityPct!),
                placeholder: '•••%',
                overflow: TextOverflow.visible,
              ),
        caption: summary == null
            ? null
            : masked
            ? const Text('Rentabilidade oculta')
            : Wrap(
                spacing: 8,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    totalProfitabilityPct == null
                        ? 'Acumulado indisponível'
                        : qualityLabel ?? 'Desde a origem',
                  ),
                  if (monthlyReturn != null && monthLabel != null)
                    CntMetricChange(
                      change: monthlyReturn,
                      child: Text(
                        '$monthLabel · ${AppFormatters.percent(monthlyReturn!)}',
                      ),
                    ),
                ],
              ),
      ),
    ];
    final [balance, cost, income, returns] = cards;
    final headline = balance.value == null
        ? balance
        : Semantics(
            container: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text(
                      balance.label,
                      style: context.cntText.labelSemiBold.copyWith(
                        color: c.primary,
                      ),
                    ),
                    ?quoteTime,
                  ],
                ),
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: DefaultTextStyle(
                    style: context.cntText.kpiValue.copyWith(
                      fontSize: compact ? 34 : 38,
                      height: 1.12,
                      letterSpacing: -1,
                    ),
                    child: balance.value!,
                  ),
                ),
                const SizedBox(height: 6),
                if (balance.caption != null)
                  DefaultTextStyle(style: note, child: balance.caption!),
              ],
            ),
          );
    if (compact && cost.value != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          headline,
          const SizedBox(height: 12),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(cost.label, style: note),
              DefaultTextStyle(
                style: context.cntText.tableValue.copyWith(
                  color: cost.valueColor,
                ),
                child: cost.value!,
              ),
              if (cost.caption != null)
                DefaultTextStyle(style: note, child: cost.caption!),
            ],
          ),
          const SizedBox(height: 18),
          CntEqualHeightRow(gap: 16, children: [income, returns]),
        ],
      );
    }

    // Strong separation remains available in high contrast mode.
    final metrics = [
      for (final metric in [headline, cost, income, returns])
        if (c.highContrast) CntCardSurface(child: metric) else metric,
    ];
    if (columns == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: metrics,
      );
    }
    if (columns == 2) {
      return Column(
        spacing: 18,
        children: [
          CntEqualHeightRow(gap: 16, children: metrics.take(2).toList()),
          CntEqualHeightRow(gap: 16, children: metrics.skip(2).toList()),
        ],
      );
    }
    return CntEqualHeightRow(
      gap: 20,
      flexes: const [13, 10, 11, 11],
      children: metrics,
    );
  }
}

/// Section 2 (Right): Saúde e Risco da Carteira (1:1 with `PortfolioHealthRiskCard`).
class PortfolioHealthRiskCard extends StatelessWidget {
  final Map? report;
  final Map<String, dynamic>? returnReport;
  const PortfolioHealthRiskCard({
    this.returnReport,
    this.report,
    super.key,
    required this.summary,
    required this.assets,
  });

  final PortfolioSummaryEntity? summary;
  final List<PortfolioAssetEntity> assets;

  @override
  Widget build(BuildContext context) {
    return CntSectionCard(
      embedded: true,
      title: 'Saúde e Risco da Carteira',
      subtitle: 'Risco e concentração · N/D indica dados insuficientes',
      action: CntActionLink(
        label: 'Risco',
        onTap: () => context.go(AppDestination.risco.path),
      ),
      child: _metrics(context),
    );
  }

  Widget _metrics(BuildContext context) {
    final c = context.cnt;
    final estimate = report?['portfolio']?['volatility']?['value'] == null
        ? estimateVolatility(returnReport)
        : null;
    final metrics = _computeHealthMetrics(
      summary,
      assets,
      report: report,
      estimate: estimate,
    );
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntMetricGrid(
          minWidth: 138,
          children: [
            _RiskMetricCell(
              loading: summary == null,
              label: 'Volatilidade anual',
              value: metrics.volatilityPct == null
                  ? 'N/D'
                  : CntFormat.percent(metrics.volatilityPct!, decimals: 1),
              caption: estimate == null
                  ? RiskMetricsSummary.portfolioCaption(report, 'volatility')
                  : 'Estimado · TWR com RDB · ${estimate.months} meses',
              valueColor: c.textPrimary,
            ),
            _RiskMetricCell(
              loading: summary == null,
              label: 'Índice de Sharpe',
              value: metrics.sharpe == null
                  ? 'N/D'
                  : CntFormat.decimal(metrics.sharpe!, decimals: 2),
              caption: RiskMetricsSummary.portfolioCaption(report, 'sharpe'),
              valueColor: metrics.sharpe == null
                  ? c.textSecondary
                  : metrics.sharpe! >= 1
                  ? c.positive
                  : metrics.sharpe! >= 0.4
                  ? c.warning
                  : c.textPrimary,
            ),
            _RiskMetricCell(
              loading: summary == null,
              label: 'Beta vs IBOV',
              value: metrics.beta == null
                  ? 'N/D'
                  : CntFormat.decimal(metrics.beta!, decimals: 2),
              caption: RiskMetricsSummary.portfolioCaption(report, 'beta'),
              valueColor: metrics.beta == null ? c.textSecondary : c.info,
            ),
            _RiskMetricCell(
              loading: summary == null,
              label: 'Índice HHI',
              value: metrics.hhi <= 0
                  ? "N/D"
                  : CntFormat.decimal(metrics.hhi, decimals: 0),
              caption: metrics.hhi <= 0 ? "Sem posição positiva" : hhiLabel,
              valueColor: metrics.hhi <= 0 ? c.textSecondary : hhiColor,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'VaR Mensal (95%)',
                      style: CntMetric.captionStyle(context),
                    ),
                  ),
                  if (summary == null)
                    const SizedBox(
                      width: 64,
                      child: CntAreaSkeleton.custom(
                        label: 'Carregando VaR',
                        child: CntBone(1, 14),
                      ),
                    )
                  else
                    Flexible(
                      child: CntMaskedValue(
                        metrics.volatilityPct == null
                            ? 'N/D'
                            : '-${AppFormatters.brl(metrics.varMonthly95Brl)}',
                        placeholder: 'R\$ •••',
                        maxLines: null,
                        overflow: TextOverflow.visible,
                        style: CntTheme.monoNum(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: metrics.volatilityPct == null
                              ? c.textSecondary
                              : c.negative,
                        ),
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

                      style: CntMetric.captionStyle(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: summary == null
                        ? const CntAreaSkeleton.custom(
                            label: "Carregando maior posição",
                            child: CntBone(.75, 14),
                          )
                        : Text(
                            metrics.topAssetTicker != null
                                ? '${metrics.topAssetTicker} (${CntFormat.percent(metrics.topAssetWeightPct, decimals: 1)})'
                                : 'N/D',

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
    );
  }
}

class _RiskMetricCell extends StatelessWidget {
  const _RiskMetricCell({
    required this.label,
    required this.loading,
    required this.value,
    required this.caption,
    required this.valueColor,
  });

  final String label;
  final bool loading;
  final String value;
  final String caption;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => CntMetric(
    tone: CntCardTone.inset,
    label: label,
    valueColor: valueColor,
    value: loading ? null : Text(value),
    caption: Text(caption),
  );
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
  PortfolioSummaryEntity? summary,
  List<PortfolioAssetEntity> assets, {
  Map? report,
  ManagementVolatility? estimate,
}) {
  if (summary == null || assets.isEmpty || summary.totalBalanceBrl <= 0) {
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
  final total = summary.totalBalanceBrl;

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

  final vol = riskSummary.weightedVolatilityPct ?? estimate?.pct;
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

  final PortfolioSummaryEntity? summary;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final moversCard = _MoversCard(
      gainers: summary?.topGainers,
      losers: summary?.topLosers,
    );
    final topPositionsCard = _TopPositionsCard(
      positions: summary?.topPositions,
    );

    if (isWide) {
      return CntEqualHeightRow(
        gap: 32,
        flexes: const [5, 6],
        children: [moversCard, topPositionsCard],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        moversCard,
        Divider(height: 40, color: context.cnt.borderSubtle),
        topPositionsCard,
      ],
    );
  }
}

class _MoversCard extends StatelessWidget {
  const _MoversCard({required this.gainers, required this.losers});

  final List<PortfolioAssetEntity>? gainers;
  final List<PortfolioAssetEntity>? losers;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    return CntSectionCard(
      embedded: true,
      title: 'Maiores Altas e Baixas da Carteira',
      subtitle:
          'Último preço em relação ao fechamento anterior, na moeda do ativo.',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final twoCols = constraints.maxWidth >= 420;
          final strictGainers = gainers
              ?.where(
                (a) =>
                    a.dailyChangePct != null && a.effectiveDailyChangePct > 0,
              )
              .take(5)
              .toList(growable: false);
          final strictLosers = losers
              ?.where(
                (a) =>
                    a.dailyChangePct != null && a.effectiveDailyChangePct < 0,
              )
              .take(5)
              .toList(growable: false);
          final gainersColumn = _MoverColumn(
            title: 'Maiores altas',
            icon: LucideIcons.arrowUpRight,
            accentColor: c.positive,
            items: strictGainers,
            emptyText: 'Sem altas confirmadas',
          );
          final losersColumn = _MoverColumn(
            title: 'Maiores quedas',
            icon: LucideIcons.arrowDownRight,
            accentColor: c.negative,
            items: strictLosers,
            emptyText: 'Sem quedas confirmadas',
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
  final List<PortfolioAssetEntity>? items;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final items = this.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: accentColor),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (items == null)
          CntAreaSkeleton.custom(
            label: 'Carregando $title',
            child: const _PositionRows(),
          )
        else if (items.isEmpty)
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
          for (var i = 0; i < items.length; i++)
            _MoverItemTile(asset: items[i]),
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
    return CntDataRow(
      onTap: () => context.go(
        '${AppDestination.ativos.path}?ticker=${Uri.encodeComponent(asset.ticker)}',
      ),
      child: CntRecord(
        leading: CntAssetMonogram(
          ticker: asset.ticker,
          brandCode: asset.brandCode,
          accentColor: c.assetClassColor(asset.assetClass.label),
          size: 32,
        ),
        title: Text(asset.ticker),
        subtitle: asset.sector.isEmpty
            ? null
            : Text(asset.sector, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: Text(
          AppFormatters.percent(change),
          style: context.cntText.tableValue.copyWith(color: color),
        ),
      ),
    );
  }
}

class _PositionRows extends StatelessWidget {
  const _PositionRows();
  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      for (var i = 0; i < 5; i++)
        const SizedBox(
          height: 52,
          child: Row(
            spacing: 10,
            children: [
              SizedBox(width: 30, child: CntBone(1, 30)),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [CntBone(.68, 14), CntBone(.48, 10)],
                ),
              ),
              SizedBox(width: 54, child: CntBone(1, 14)),
            ],
          ),
        ),
    ],
  );
}

class _TopPositionsCard extends StatelessWidget {
  const _TopPositionsCard({required this.positions});

  final List<PortfolioAssetEntity>? positions;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final positions = this.positions;

    return CntSectionCard(
      embedded: true,
      title: 'Principais Posições (Top 5)',
      subtitle: 'Maior representatividade patrimonial',
      action: CntActionLink(
        label: 'Ver todos',
        onTap: () => context.go(AppDestination.ativos.path),
      ),
      loadingPlaceholder: positions == null ? const _PositionRows() : null,
      child: positions == null || positions.isEmpty
          ? Text(
              'Adicione ativos para acompanhar suas maiores posições.',
              style: TextStyle(fontSize: 13, color: c.textSecondary),
            )
          : Column(
              children: [
                for (var i = 0; i < positions.length && i < 5; i++)
                  _TopPositionRow(asset: positions[i]),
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
    final masked = context.select<PrivacyCubit, bool>((c) => c.state);
    final t = context.cntText;
    return CntDataRow(
      onTap: () => context.go(
        '${AppDestination.ativos.path}?ticker=${Uri.encodeComponent(asset.ticker)}',
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final compact =
              box.maxWidth < 420 * MediaQuery.textScalerOf(context).scale(1);
          return CntRecord(
            leading: CntAssetMonogram(
              ticker: asset.ticker,
              brandCode: asset.brandCode,
              accentColor: c.assetClassColor(asset.assetClass.label),
              size: 34,
            ),
            title: Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(asset.ticker),
                CntMaskedValue(
                  CntFormat.percent(asset.weightPct, decimals: 1),
                  placeholder: '•••%',
                  style: t.micro,
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(asset.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (compact && !masked)
                  PositionSparkline(asset: asset, hideMissing: true),
              ],
            ),
            trailing: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              children: [
                if (!compact && !masked) PositionSparkline(asset: asset),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 2,
                  children: [
                    CntMaskedValue(
                      AppFormatters.brl(asset.balanceBrl),
                      placeholder: 'R\$ •••',
                      style: t.tableValue,
                      maxLines: null,
                      overflow: TextOverflow.clip,
                    ),
                    Text(
                      AppFormatters.percent(asset.profitPct),
                      style: t.labelSemiBold.copyWith(
                        color: positive ? c.positive : c.negative,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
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
    this.pendingPortfolio = false,
    this.focusIndicators,
  });

  final Map<String, LiveQuoteEntity> liveQuotes;
  final bool isWide, pendingPortfolio;
  final List<NewsItemEntity>? news;
  final List<FocusIndicatorEntity>? focusIndicators;

  @override
  State<MarketIndicesAndNewsRow> createState() =>
      _MarketIndicesAndNewsRowState();
}

class _MarketIndicesAndNewsRowState extends State<MarketIndicesAndNewsRow> {
  List<NewsItemEntity> _news = const [];
  List<FocusIndicatorEntity> _focus = const [];
  bool _loadingNews = false, _loadingFocus = false;

  @override
  void initState() {
    super.initState();
    _news = widget.news ?? const [];
    _focus = widget.focusIndicators ?? const [];
    _loadingNews = widget.news == null;
    _loadingFocus = widget.focusIndicators == null;
    if (_loadingFocus) _loadFocus();
    if (_loadingNews && !widget.pendingPortfolio) _loadNews();
  }

  @override
  void didUpdateWidget(covariant MarketIndicesAndNewsRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pendingPortfolio &&
        !widget.pendingPortfolio &&
        _loadingNews) {
      _loadNews();
    }
  }

  Future<void> _loadFocus() async {
    if (!getIt.isRegistered<LiveMarketRepository>()) {
      _loadingFocus = false;
      return;
    }
    try {
      final result = await getIt<LiveMarketRepository>().fetchFocusIndicators();
      if (mounted) _focus = result.dataOrNull?.indicators ?? const [];
    } finally {
      if (mounted) setState(() => _loadingFocus = false);
    }
  }

  Future<void> _loadNews() async {
    if (!getIt.isRegistered<LiveMarketRepository>()) {
      _loadingNews = false;
      return;
    }
    final tickers =
        context
            .read<PortfolioBloc?>()
            ?.state
            .snapshot
            .assets
            .map((a) => a.ticker)
            .toList(growable: false) ??
        const <String>[];
    try {
      final result = await getIt<LiveMarketRepository>().fetchNews(
        portfolioTickers: tickers,
      );
      if (mounted) _news = result.dataOrNull ?? const [];
    } finally {
      if (mounted) setState(() => _loadingNews = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final indicesCard = _MarketPulseFocusCard(
      liveQuotes: widget.liveQuotes,
      focusIndicators: _focus,
      loadingFocus: _loadingFocus,
      loadingQuotes: widget.pendingPortfolio,
    );
    final newsCard = _RecentNewsPreviewCard(news: _news, loading: _loadingNews);
    final isWide = widget.isWide;

    if (isWide) {
      return CntEqualHeightRow(
        gap: 32,
        flexes: const [5, 7],
        children: [indicesCard, newsCard],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        indicesCard,
        Divider(height: 40, color: context.cnt.borderSubtle),
        newsCard,
      ],
    );
  }
}

class _MarketPulseFocusCard extends StatelessWidget {
  const _MarketPulseFocusCard({
    required this.liveQuotes,
    required this.focusIndicators,
    required this.loadingFocus,
    required this.loadingQuotes,
  });

  final Map<String, LiveQuoteEntity> liveQuotes;
  final List<FocusIndicatorEntity> focusIndicators;
  final bool loadingFocus, loadingQuotes;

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
      embedded: true,
      title: 'Pulso de Mercado & Focus BCB',
      subtitle: 'Referências macro e índices globais',
      action: CntActionLink(
        label: 'Gráficos',
        onTap: () => context.go(AppDestination.mercado.path),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntEqualHeightRow(
            gap: 10,
            children: [
              _IndexMiniTile(loading: loadingQuotes, item: indices[0]),
              _IndexMiniTile(loading: loadingQuotes, item: indices[1]),
            ],
          ),
          const SizedBox(height: 10),
          CntEqualHeightRow(
            gap: 10,
            children: [
              _IndexMiniTile(loading: loadingQuotes, item: indices[2]),
              _IndexMiniTile(loading: loadingQuotes, item: indices[3]),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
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
                    Flexible(
                      child: Text(
                        'Boletim Focus BCB',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                if (loadingFocus)
                  const SizedBox(
                    width: 160,
                    child: CntAreaSkeleton.custom(
                      label: 'Carregando Focus',
                      child: CntBone(1, 14),
                    ),
                  )
                else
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
    return '$needle —';
  }
}

class _IndexMiniTile extends StatelessWidget {
  const _IndexMiniTile({required this.item, required this.loading});
  final bool loading;

  final ({String label, String value, double? change}) item;

  @override
  Widget build(BuildContext context) {
    final change = item.change;

    final symbol = switch (item.label.toUpperCase()) {
      'IBOV' || 'IBOVESPA' => '^BVSP',
      'S&P 500' => '^GSPC',
      'DÓLAR' || 'USD/BRL' || 'DÓLAR (USD/BRL)' => 'USDBRL=X',
      'IFIX' => 'IFIX.SA',
      'BTC' || 'BITCOIN' => 'BTC-USD',
      _ => item.label,
    };

    return CntPressable(
      borderRadius: CntRadius.panels,
      haptic: CntHapticLevel.light,
      onTap: () => context.go(
        '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(symbol)}',
      ),
      child: CntMetric(
        tone: CntCardTone.inset,
        label: item.label,
        value: loading && item.value == '—' ? null : Text(item.value),
        caption: change == null
            ? const Text('—')
            : CntMetricChange(
                change: change,
                child: Text(AppFormatters.percent(change)),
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

    final t = context.cntText;
    final isMobile = MediaQuery.sizeOf(context).width < 768;
    final headlines = news.take(4).toList(growable: false);

    return CntSectionCard(
      embedded: true,
      title: 'Últimas Notícias e Fatos Relevantes',
      subtitle: 'Monitoramento contínuo da sua carteira e macroeconomia',
      action: CntActionLink(
        label: 'Notícias',
        onTap: () => context.go(AppDestination.noticias.path),
      ),
      loadingPlaceholder: loading
          ? Column(
              spacing: 16,
              children: [
                for (var i = 0; i < 4; i++)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      const Row(
                        spacing: 12,
                        children: [
                          SizedBox(width: 56, child: CntBone(1, 16)),
                          Expanded(child: CntBone(.48, 12)),
                        ],
                      ),
                      const CntBone(.96, 15),
                      if (isMobile) const CntBone(.66, 15),
                    ],
                  ),
              ],
            )
          : null,
      child: headlines.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Nenhuma notícia disponível no momento.',
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
            )
          : Column(
              children: [
                for (var i = 0; i < headlines.length; i++)
                  CntDataRow(
                    divider: i < headlines.length - 1,
                    onTap: () => context.go(AppDestination.noticias.path),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 5,
                      children: [
                        Text(
                          headlines[i].title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySemiBold.copyWith(height: 1.35),
                        ),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          children: [
                            if (headlines[i].category.isNotEmpty)
                              Text(
                                headlines[i].category,
                                style: t.labelSemiBold.copyWith(
                                  color: c.accent,
                                ),
                              ),
                            Text(
                              '${headlines[i].publisher} · ${CntFormat.dateTimeBr(headlines[i].publishedAt)}',
                              style: t.micro,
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

/// Keep the investor's next actions close to the portfolio chart.
class OperationalTriad extends StatelessWidget {
  final Map? fire;
  const OperationalTriad({
    this.fire,
    this.dividends,
    super.key,
    required this.summary,
    required this.alerts,
    required this.isWide,
  });

  final PortfolioSummaryEntity? summary;
  final DividendsConsolidatedSummaryEntity? dividends;
  final List<PriceAlertEntity> alerts;
  final bool isWide;

  /// Show a single scheduled credit, without treating the agenda total as
  /// a payment from one issuer. Undated and settled entries stay in the ledger.
  ConsolidatedDividendEntryEntity? _nextCredit() {
    final now = DateTime.now().toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    ConsolidatedDividendEntryEntity? first;
    DateTime? firstDay;
    for (final entry in dividends!.entries) {
      if (entry.status.trim().toLowerCase() != 'a receber' ||
          entry.netTotalBrl <= 0 ||
          entry.ticker.trim().isEmpty) {
        continue;
      }
      final date = DateTime.tryParse(entry.date);
      if (date == null) continue;
      final day = DateTime.utc(date.year, date.month, date.day);
      if (day.isBefore(today) || firstDay != null && !day.isBefore(firstDay)) {
        continue;
      }
      first = entry;
      firstDay = day;
    }
    return first;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);

    final summary = this.summary;
    final goal = FireGoal.read(fire);
    final monthlyFireTargetBrl = goal.income;
    final fireCapitalTargetBrl = goal.capital;
    final fireProgressPct = summary == null
        ? null
        : goal.progress(summary.totalBalanceBrl);
    final fireProgress = fireProgressPct == null
        ? null
        : fireProgressPct / 100.0;
    // The valuation summary may use a monthly average as a fallback.
    // Only the consolidated agenda identifies announced payments.
    final announced = (dividends?.upcomingTotalBrl ?? 0) > 0;
    final hasAverage = (dividends?.monthlyAverage12mBrl ?? 0) > 0;
    final income = announced
        ? dividends!.upcomingTotalBrl
        : hasAverage
        ? dividends!.monthlyAverage12mBrl
        : summary?.upcomingDividendsBrl;
    final partial = dividends?.incomeBook?['complete'] == false;
    final credit = announced && !isMasked ? _nextCredit() : null;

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
        child: fireProgressPct == null
            ? const CntAreaSkeleton.custom(
                label: 'Carregando progresso FIRE',
                child: Column(
                  spacing: 10,
                  children: [CntBone(.6, 18), CntBone(1, 7), CntBone(.9, 14)],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      CntMaskedValue(
                        CntFormat.percent(fireProgressPct, decimals: 1),
                        placeholder: '•••%',
                        style: CntTheme.monoNum(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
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
                      minHeight: 5,
                      backgroundColor: c.elevated,
                      valueColor: AlwaysStoppedAnimation<Color>(c.primary),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isMasked
                        ? 'Regra dos ${CntFormat.decimal(goal.swr, decimals: 2)}% a.a. · Patrimônio alvo R\$ •••'
                        : 'Meta de ${CntFormat.brlCompact(fireCapitalTargetBrl)} · retirada de ${CntFormat.decimal(goal.swr, decimals: 2)}% a.a.',
                    style: context.cntText.label,
                  ),
                ],
              ),
      ),
      _TriadCard(
        icon: LucideIcons.calendarClock,
        iconColor: c.positive,
        title: announced || summary == null
            ? 'Próximos proventos'
            : 'Renda mensal',
        actionLabel: 'Agenda',
        onTap: () => context.go(AppDestination.proventos.path),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (summary == null)
              const CntAreaSkeleton.custom(
                label: 'Carregando próximos proventos',
                child: CntBone(.5, 22),
              )
            else if (income == null || income <= 0)
              Text('—', style: context.cntText.kpiValueSm)
            else
              FittedBox(
                fit: BoxFit.scaleDown,
                child: CntMaskedValue(
                  AppFormatters.brl(income),
                  overflow: TextOverflow.visible,
                  placeholder: 'R\$ ••••',
                  style: context.cntText.kpiValue.copyWith(
                    fontSize: 23,
                    color: c.positive,
                  ),
                ),
              ),
            const SizedBox(height: 6),
            if (summary != null)
              Text(
                announced
                    ? (partial
                          ? 'Total anunciado · dados parciais'
                          : 'Total anunciado a receber')
                    : hasAverage
                    ? 'Média recebida nos últimos 12 meses'
                    : income == null || income <= 0
                    ? 'Sem previsão de recebimentos'
                    : 'Estimativa mensal com base no DY da carteira',
                style: context.cntText.label,
              ),
            if (credit != null) ...[
              const SizedBox(height: 10),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    CntFormat.dateBr(credit.date),
                    style: context.cntText.micro,
                  ),
                  Text(credit.ticker, style: context.cntText.labelSemiBold),
                  CntMaskedValue(
                    AppFormatters.brl(credit.netTotalBrl),
                    style: context.cntText.labelSemiBold,
                    overflow: TextOverflow.visible,
                    maxLines: null,
                  ),
                ],
              ),
            ],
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
              activeAlerts.isEmpty
                  ? 'Nenhum alerta ativo'
                  : CntFormat.plural(
                      activeAlerts.length,
                      'alerta ativo',
                      'alertas ativos',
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
                  ? 'Defina um preço-alvo em Explorar Ativos'
                  : tickersPreview,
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
      return CntEqualHeightRow(
        gap: 24,
        children: [cards[1], cards[0], cards[2]],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cards[1],
        Divider(height: 30, color: c.borderSubtle),
        cards[0],
        Divider(height: 30, color: c.borderSubtle),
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
      borderRadius: CntRadius.cards,
      haptic: CntHapticLevel.light,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CntCardIcon(icon, color: iconColor),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(title, style: context.cntText.bodySemiBold),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        actionLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(LucideIcons.chevronRight, size: 14, color: c.primary),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

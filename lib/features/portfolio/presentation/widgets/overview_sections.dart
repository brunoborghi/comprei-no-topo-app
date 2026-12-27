import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';

import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/management_volatility.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/shared/portfolio/position_sparkline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_issues.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'overview_sections_risk.dart';
part 'overview_sections_ranking.dart';
part 'overview_sections_operations.dart';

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
        ? 'Confirme a última movimentação'
        : PortfolioIssues(snapshot).groups.keys
              .where((kind) => !kind.automatic)
              .firstOrNull
              ?.title;
    if (issue == null) return const SizedBox.shrink();
    final c = context.cnt;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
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

/// Names what the partial total leaves out and where to check it.
class _PartialBalance extends StatelessWidget {
  const _PartialBalance({
    required this.unpriced,
    required this.uncosted,
    required this.total,
  });
  final int unpriced, uncosted, total;

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          unpriced > 0
              ? '$unpriced de $total ativos sem preço, fora deste valor'
              : uncosted > 0
              ? '$uncosted de $total ativos sem custo, fora do resultado'
              : '$total ativos · avaliação parcial',
        ),
        if (router != null && (unpriced > 0 || uncosted > 0))
          CntPressable(
            onTap: () => router.go(AppDestination.pendencias.path),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
              child: Align(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  'Ver quais',
                  style: context.cntText.labelSemiBold.copyWith(
                    color: context.cnt.primary,
                  ),
                ),
              ),
            ),
          ),
      ],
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
    this.announcedOnly = false,
    this.partial = false,
    this.unpricedCount = 0,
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

  /// The income amount covers announced payments, not a full year.
  final bool announcedOnly;
  final bool partial;

  /// Positions without a price. They are left out of the balance.
  final int unpricedCount;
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
        'Custo estimado pelo dólar oficial em ${CntFormat.plural(ptax, "ativo", "ativos")}',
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
            ? _PartialBalance(
                unpriced: unpricedCount,
                uncosted: assetCount - count - unpricedCount,
                total: assetCount,
              )
            : Wrap(
                spacing: 8,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${estimated ? "Estimado · " : ""}${CntFormat.plural(assetCount, 'ativo', 'ativos')}',
                  ),
                  CntMaskedValue(
                    'Investido ${AppFormatters.brl(summary.totalInvestedBrl)}',
                    placeholder: 'Investido R\$ •••',
                    maxLines: null,
                    overflow: TextOverflow.visible,
                  ),
                ],
              ),
      ),
      CntMetric(
        loadingArea: SkeletonArea.overview,
        term: CntTerm.resultadoSobreCusto,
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
                  '${reference.isEmpty ? '' : '$reference · '}${AppFormatters.percent(summary.totalProfitPct)}',
                  placeholder: '$reference •••',
                  maxLines: null,
                  overflow: TextOverflow.visible,
                ),
              ),
      ),
      CntMetric(
        loadingArea: SkeletonArea.overview,
        term: announcedOnly
            ? CntTerm.proventosAnunciados
            : CntTerm.proventosEstimados,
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
            : announcedOnly
            ? const Text('Já anunciados, ainda não pagos')
            : Wrap(
                spacing: 8,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CntMaskedValue(
                    '${AppFormatters.percent(summary.weightedDy12mPct, showPlusSign: false)} do patrimônio',
                    placeholder: '•••% do patrimônio',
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
        term: CntTerm.rentabilidade,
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
                const SizedBox(height: 8),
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
                const SizedBox(height: 8),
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
          const SizedBox(height: 16),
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
          const SizedBox(height: 24),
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
        spacing: 24,
        children: metrics,
      );
    }
    if (columns == 2) {
      return Column(
        spacing: 24,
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

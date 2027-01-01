import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';

import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/management_volatility.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lens_switch.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_treemap.dart';

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/shared/portfolio/position_sparkline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_issues.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'overview_lens_blocks.dart';

import '../portfolio_surfaces.dart';

part 'overview_sections_risk.dart';
part 'overview_sections_ranking.dart';
part 'overview_sections_operations.dart';

/// Only issues the investor can act on belong in the opening summary.
/// Keep automatic updates and the full audit in Pendências.
class OverviewReviewBanner extends StatelessWidget {
  const OverviewReviewBanner({super.key, required this.issues});

  /// The first one is named and the others are counted.
  final List<String> issues;

  /// Empty when nothing waits for the investor.
  static List<String> of(PortfolioState state) => [
    if (state.transactionStatus == PortfolioTransactionStatus.uncertain)
      IssueKind.unconfirmed.title,
    for (final kind in PortfolioIssues(state.snapshot).groups.keys)
      if (!kind.automatic) kind.title,
  ];

  @override
  Widget build(BuildContext context) => CntBanner(
    message: issues.first,
    others: issues.length - 1,
    onAction: () => context.go(AppDestination.pendencias.path),
  );
}

/// The balance leads the summary. Cost, expected income and time-weighted
/// returns retain their distinct references at every screen size.
class ExecutiveKpiStrip extends StatelessWidget {
  const ExecutiveKpiStrip({
    super.key,
    required this.summary,
    required this.assetCount,
    this.quotedAt,
    this.summit,
    this.monthlyReturn,
    this.monthLabel,
    this.totalProfitabilityPct,
    this.qualityLabel,
    this.incomeComplete = false,
    this.announcedOnly = false,
    this.partial = false,
    this.unpricedCount = 0,
    this.estimated = false,
    this.yieldOnCostPct,
    this.volatility,
    this.peak = const {},
  });

  final PortfolioSummaryEntity? summary;

  /// When the quotes were read, already written: "28/12 às 14:02".
  final String? quotedAt;

  /// The highest balance, from the same series as the chart.
  final CntHighWater? summit;
  final int assetCount;
  final double? monthlyReturn;
  final String? monthLabel;
  final String? qualityLabel;
  final double? totalProfitabilityPct;
  final bool incomeComplete;

  /// The income amount covers announced payments, not a full year.
  final bool announcedOnly;
  final bool partial;

  /// Positions without a price. They are left out of the balance.
  final int unpricedCount;
  final bool estimated;

  /// Proventos de 12 meses sobre o custo da carteira.
  final double? yieldOnCostPct;
  final ({double? pct, String caption})? volatility;

  /// O maior patrimônio e a distância até ele, da série diária do servidor. Com
  /// eles, a distância pelos fechamentos mensais sai: seriam dois números para a
  /// mesma pergunta.
  final Map<String, Widget> peak;

  int get _count => summary?.costBasis?.count ?? (partial ? 0 : assetCount);

  /// Os indicadores da faixa também aparecem num bloco, na visão em que a faixa
  /// não os traz.
  Widget get investedMetric => CntMetric(
    loadingArea: SkeletonArea.overview,
    term: CntTerm.valorInvestido,
    value: summary == null ? null : CntAmount(summary!.totalInvestedBrl),
  );

  Widget get resultMetric {
    final summary = this.summary;
    final count = _count;
    final hasResult = count > 0;
    final hasBase =
        (summary?.costBasis?.investedBrl ?? summary?.totalInvestedBrl ?? 0) > 0;
    final ptax = summary?.costBasis?.ptaxCount ?? 0;
    final reference = [
      if (partial) 'Parcial · $count de $assetCount ativos',
      if (ptax > 0)
        'Custo estimado pelo dólar oficial em ${CntFormat.plural(ptax, "ativo", "ativos")}',
      if (!hasBase) 'Sem base percentual',
    ].join(' · ');
    return CntMetric(
      loadingArea: SkeletonArea.overview,
      term: CntTerm.resultadoSobreCusto,
      value: summary == null
          ? null
          : CntAmount(
              hasResult ? summary.totalProfitBrl : null,
              signed: true,
              tone: true,
            ),
      change: summary == null || !hasResult || !hasBase
          ? null
          : CntDelta(summary.totalProfitPct),
      caption: summary == null
          ? null
          : !hasResult
          ? const Text('Sem ativos com valor e custo disponíveis')
          : reference.isEmpty
          ? null
          : Text(reference),
    );
  }

  Widget get incomeMetric {
    final summary = this.summary;
    final noProjection =
        summary == null ||
        (!incomeComplete && summary.projectedAnnualDividendsBrl <= 0);
    return CntMetric(
      loadingArea: SkeletonArea.overview,
      term: announcedOnly
          ? CntTerm.proventosAnunciados
          : CntTerm.proventosEstimados,
      value: summary == null
          ? null
          : CntAmount(
              noProjection ? null : summary.projectedAnnualDividendsBrl,
            ),
      caption: summary == null
          ? null
          : noProjection
          ? const Text('Projeção indisponível')
          : announcedOnly
          ? null
          : Wrap(
              spacing: CntSpace.x1,
              children: [
                CntMaskedValue(
                  '${CntFormat.brl(summary.projectedAnnualDividendsBrl / 12)} por mês ·',
                  placeholder: 'R\$ ••••• por mês ·',
                  maxLines: null,
                ),
                Text('DY ${CntFormat.percent(summary.weightedDy12mPct)}'),
              ],
            ),
    );
  }

  Widget get yieldOnCostMetric => CntMetric(
    loadingArea: SkeletonArea.overview,
    term: CntTerm.rendimentoSobreCusto,
    value: summary == null
        ? null
        : switch (yieldOnCostPct) {
            final pct? => Text(CntFormat.percent(pct)),
            null => const CntAmount(null),
          },
    caption: summary == null
        ? null
        : Text(yieldOnCostPct == null ? 'Indisponível' : 'Últimos 12 meses'),
  );

  Widget get returnMetric => CntMetric(
    loadingArea: SkeletonArea.overview,
    term: CntTerm.rentabilidade,
    value: summary == null
        ? null
        : totalProfitabilityPct == null
        ? const CntAmount(null)
        : Text(CntFormat.percent(totalProfitabilityPct!, showPlusSign: true)),
    change: summary == null || monthlyReturn == null || monthLabel == null
        ? null
        : CntDelta(monthlyReturn, period: 'em $monthLabel'),
    caption: summary == null
        ? null
        : Text(
            totalProfitabilityPct == null
                ? 'Acumulado indisponível'
                : qualityLabel ?? 'Desde a origem',
          ),
  );

  /// O retorno do mês sozinho, onde o acumulado já aparece ao lado.
  Widget? get monthMetric =>
      summary == null ||
          totalProfitabilityPct == null ||
          monthlyReturn == null ||
          monthLabel == null
      ? null
      : CntMetric(
          loadingArea: SkeletonArea.overview,
          term: CntTerm.rentabilidade,
          value: Text(CntFormat.percent(monthlyReturn!, showPlusSign: true)),
          caption: Text(['Em $monthLabel', ?qualityLabel].join(' · ')),
        );

  Widget get _volatilityMetric => CntMetric(
    loadingArea: SkeletonArea.overview,
    term: CntTerm.oscilacao,
    value: summary == null
        ? null
        : switch (volatility?.pct) {
            final pct? => Text(CntFormat.percent(pct, decimals: 1)),
            null => const CntAmount(null),
          },
    caption: summary == null
        ? null
        : Text(volatility?.caption ?? 'Indisponível'),
  );

  Widget get _summitMetric => CntSummitMetric(
    summit,
    loadingArea: SkeletonArea.overview,
    loading: summary == null,
    missing: unpricedCount > 0 ? 'Há ativos sem preço' : 'Ainda sem histórico',
  );

  @override
  Widget build(BuildContext context) {
    final summary = this.summary;
    final uncosted = assetCount - _count - unpricedCount;
    final missing = !partial
        ? null
        : unpricedCount > 0
        ? '$unpricedCount de $assetCount ativos sem preço, fora deste valor'
        : uncosted > 0
        ? '$uncosted de $assetCount ativos sem custo, fora do resultado'
        : '$assetCount ativos · avaliação parcial';
    final router = GoRouter.maybeOf(context);

    final hero = CntArrangeInert(
      child: CntMetric.hero(
        loadingArea: SkeletonArea.overview,
        label: partial
            ? '${CntTerm.patrimonio.label} parcial'
            : CntTerm.patrimonio.label,
        value: summary == null
            ? null
            : CntAmount(summary.totalBalanceBrl, rolling: true),
        caption: summary == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x1,
                children: [
                  Wrap(
                    spacing: CntSpace.x3,
                    runSpacing: CntSpace.x1,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        missing ??
                            '${estimated ? "Estimado · " : ""}${CntFormat.plural(assetCount, 'ativo', 'ativos')}',
                      ),
                      CntFreshness.delayed(
                        quotedAt == null
                            ? 'Cotações sem horário informado'
                            : 'Cotações de $quotedAt',
                      ),
                      if (router != null &&
                          (unpricedCount > 0 || (partial && uncosted > 0)))
                        CntActionLink(
                          label: 'Ver quais',
                          onTap: () =>
                              router.go(AppDestination.pendencias.path),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
    // Só a faixa acompanha a visão. O valor principal é o mesmo nas duas.
    final strip = Builder(
      builder: (context) => CntArrangedStrip(
        surface: overviewKpis,
        maxItemWidth: CntStatStrip.itemMax,
        items: switch (overviewLens(context)) {
          CntLens.price => {
            'return': returnMetric,
            'volatility': _volatilityMetric,
            if (peak.isEmpty) 'from-peak': _summitMetric else ...peak,
          },
          CntLens.business => {
            'invested': investedMetric,
            'result': resultMetric,
            'income': incomeMetric,
            'yield-on-cost': yieldOnCostMetric,
          },
        },
      ),
    );
    const lens = CntArrangeInert(child: CntLensSwitch());
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        // O valor na largura da coluna lateral e quatro indicadores ao lado.
        final value = scaler.scale(CntPageScaffold.asideMin);
        if (box.maxWidth >= value + CntSpace.x12 + scaler.scale(_stripWidth)) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x12,
            children: [
              SizedBox(
                width: value,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CntSpace.x4,
                  children: [hero, lens],
                ),
              ),
              Expanded(child: strip),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.cntDensity.sectionGap,
          children: [
            if (box.maxWidth >= scaler.scale(600))
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x4,
                children: [
                  Expanded(child: hero),
                  lens,
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x4,
                children: [hero, lens],
              ),
            strip,
          ],
        );
      },
    );
  }

  /// Quatro indicadores no mínimo de [CntStatStrip].
  static const _stripWidth = 4 * 160.0;
}

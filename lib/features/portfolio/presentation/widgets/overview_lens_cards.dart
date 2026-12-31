import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_allocation_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_contribution.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_drift_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_returns_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_risk_return_scatter.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/benchmark_history.dart';
import '../../domain/entities/overview_income.dart';
import '../../domain/entities/portfolio_enums.dart';
import '../../domain/entities/portfolio_snapshot.dart';
import 'allocation_goals_card.dart';
import 'overview_lens_blocks.dart';
import 'portfolio_return_comparison.dart';

enum OverviewHorizon {
  m1('1M', 1),
  m3('3M', 3),
  m6('6M', 6),
  m12('1A', 12),
  m24('2A', 24),
  m60('5A', 60),
  all('Tudo', null);

  const OverviewHorizon(this.label, this.points);
  final String label;
  final int? points;

  /// Os que um gráfico mensal também sabe mostrar.
  static const monthly = [m6, m12, m24, m60, all];

  /// O patrimônio tem o saldo de cada dia até um ano.
  bool get daily => points != null && points! <= 12;

  /// Curto demais para pontos mensais.
  bool get dailyOnly => !monthly.contains(this);

  /// Fechamentos no gráfico mensal. Um período curto leva também o fechamento
  /// anterior, de onde ele começa.
  int? get closings => dailyOnly ? points! + 1 : points;
}

class OverviewHorizonTabs extends StatelessWidget {
  const OverviewHorizonTabs({
    super.key,
    required this.selected,
    required this.onChanged,
    this.items = OverviewHorizon.monthly,
  });

  final List<OverviewHorizon> items;
  final OverviewHorizon selected;
  final ValueChanged<OverviewHorizon> onChanged;

  @override
  Widget build(BuildContext context) => CntChartTabs<OverviewHorizon>(
    selected: selected,
    items: [for (final h in items) (id: h, label: h.label)],
    onChanged: onChanged,
  );
}

/// Rentabilidade contra índices. Começa contra o CDI. O período e os índices
/// são deste bloco e ficam ao trocar a visão.
class OverviewReturnsCard extends StatefulWidget {
  const OverviewReturnsCard({
    super.key,
    required this.snapshot,
    required this.load,
    required this.accumulated,
    this.month,
    this.loading = false,
  });

  final PortfolioSnapshot snapshot;
  final Future<BenchmarkHistory> Function()? load;

  /// O acumulado, que na visão Técnica já está na faixa do topo.
  final Widget accumulated;

  /// No lugar do acumulado quando o gráfico já o diz: o retorno do mês.
  final Widget? month;
  final bool loading;

  @override
  State<OverviewReturnsCard> createState() => _OverviewReturnsCardState();
}

class _OverviewReturnsCardState extends State<OverviewReturnsCard> {
  final _indices = {BenchmarkSeriesKey.cdi};
  OverviewHorizon _horizon = OverviewHorizon.all;

  Widget _lead(Widget metric) =>
      OverviewLensOnly(lens: CntLens.business, child: metric);

  @override
  Widget build(BuildContext context) => CntSectionCard(
    title: 'Rentabilidade contra índices',
    minInlineWidth: CntChartTheme.wideWidth,
    action: OverviewHorizonTabs(
      selected: _horizon,
      onChanged: (h) => setState(() => _horizon = h),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.loading) ...[
          _lead(widget.accumulated),
          CntBenchmarkReturnChart(
            data: const [],
            activeBenchmarks: const {},
            loading: true,
          ),
        ] else
          PortfolioReturnComparison(
            snapshot: widget.snapshot,
            limit: _horizon.points,
            load: widget.load,
            lead: (said) => _lead(
              said ? widget.month ?? widget.accumulated : widget.accumulated,
            ),
            indices: _indices,
            toggle: (b) => setState(() {
              if (!_indices.add(b)) _indices.remove(b);
            }),
          ),
      ],
    ),
  );
}

class OverviewMonthlyReturnsCard extends StatelessWidget {
  const OverviewMonthlyReturnsCard({
    super.key,
    required this.months,
    this.loading = false,
  });

  /// Nulo sem a série mensal.
  final List<CntMonthReturn>? months;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final months = this.months;
    return CntSectionCard(
      title: 'Rentabilidade mensal',
      child: months == null && !loading
          ? const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.section,
              title: 'A rentabilidade de cada mês não está disponível.',
            )
          : CntReturnsTable(months: months ?? const [], loading: loading),
    );
  }
}

class OverviewRiskReturnCard extends StatelessWidget {
  const OverviewRiskReturnCard({
    super.key,
    required this.data,
    this.loading = false,
  });

  final ({List<CntRiskPoint> classes, CntRiskReference portfolio})? data;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final data = this.data;
    return CntSectionCard(
      title: 'Risco × retorno por classe',
      subtitle:
          'Volatilidade em até 36 meses · rentabilidade em 12 meses fechados',
      action: CntActionLink(
        label: 'Ver risco',
        onTap: () => context.go(AppDestination.risco.path),
      ),
      child: data == null && !loading
          ? const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.section,
              title: 'O risco de cada classe não está disponível.',
            )
          : CntRiskReturnScatter(
              title: 'Risco × retorno por classe',
              volatilityLabel: CntTerm.oscilacao.label,
              classes: data?.classes ?? const [],
              portfolio:
                  data?.portfolio ??
                  const CntRiskReference(
                    'Carteira',
                    volatilityPct: null,
                    returnPct: null,
                  ),
              loading: loading,
            ),
    );
  }
}

class OverviewContributionCard extends StatelessWidget {
  const OverviewContributionCard({
    super.key,
    required this.parts,
    required this.invested,
    required this.result,
    this.loading = false,
  });

  final List<CntContributionPart> parts;

  /// Na visão Fundamentos já estão na faixa do topo.
  final Widget invested, result;
  final bool loading;

  @override
  Widget build(BuildContext context) => CntSectionCard(
    title: 'Atribuição de resultado por classe',
    subtitle: 'Posições atuais, sem proventos',
    action: CntActionLink(
      label: 'Ver ativos',
      onTap: () => context.go(AppDestination.ativos.path),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OverviewLensOnly(
          lens: CntLens.price,
          child: CntStatStrip(
            maxItemWidth: CntStatStrip.itemMax,
            children: [invested, result],
          ),
        ),
        CntContribution(parts: parts, loading: loading),
      ],
    ),
  );
}

/// Alocação e desvio da meta: lado a lado quando os dois cabem.
class OverviewAllocation extends StatelessWidget {
  const OverviewAllocation({
    super.key,
    required this.summary,
    required this.targets,
    this.partial = false,
  });

  final PortfolioSummaryEntity? summary;
  final Map<AssetClass, double> targets;

  /// Há ativos sem preço, fora da conta.
  final bool partial;

  static const _beside = 760.0;

  @override
  Widget build(BuildContext context) {
    final summary = this.summary;
    final parts = [
      for (final entry
          in summary?.allocations ?? const <ClassAllocationEntry>[])
        if (entry.balanceBrl > 0)
          CntAllocationPart(
            label: entry.assetClass.label,
            value: entry.balanceBrl,
          ),
    ];
    final cards = [
      if (summary == null || parts.isNotEmpty)
        CntSectionCard(
          title: 'Alocação por classe',
          child: CntAllocationBar(parts: parts, loading: summary == null),
        ),
      CntSectionCard(
        title: 'Metas por classe',
        subtitle: partial
            ? '3 maiores desvios, sem ativos sem preço'
            : '3 maiores desvios',
        action: context.settings.riskEnabled
            ? CntActionLink(
                label: 'Ajustar metas',
                onTap: () =>
                    context.go('${AppDestination.risco.path}?tab=metas'),
              )
            : null,
        child: summary == null
            ? const CntDriftChart(items: [], limit: 3, loading: true)
            : AllocationGaps(summary: summary, targets: targets, limit: 3),
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) =>
          cards.length > 1 &&
              box.maxWidth >= MediaQuery.textScalerOf(context).scale(_beside)
          ? CntEqualHeightRow(
              gap: context.cntDensity.sectionGap,
              children: cards,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.cntDensity.sectionGap,
              children: cards,
            ),
    );
  }
}

Widget _toIncome(BuildContext context) => CntActionLink(
  label: 'Ver proventos',
  onTap: () => context.go(AppDestination.proventos.path),
);

class OverviewMonthlyIncomeCard extends StatelessWidget {
  const OverviewMonthlyIncomeCard({
    super.key,
    required this.income,
    this.loading = false,
  });

  final OverviewIncome? income;
  final bool loading;

  static String _name(int month) {
    final name = monthNames[month];
    return '${name[0].toUpperCase()}${name.substring(1, 3)}';
  }

  @override
  Widget build(BuildContext context) {
    final income = this.income;
    final masked = context.select<PrivacyCubit, bool>((c) => c.state);
    return CntSectionCard(
      title: income == null
          ? 'Proventos mensais'
          : 'Proventos mensais · ${income.year}',
      action: _toIncome(context),
      child: income == null && !loading
          ? const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.section,
              title: 'O resumo por mês ainda não está disponível aqui.',
            )
          : income != null && !income.hasYear
          ? CntEmptyState(
              size: CntStateSize.section,
              title: 'Nenhum provento em ${income.year}.',
            )
          : CntStackedDividendsChart(
              data: [
                if (income != null)
                  for (final (i, received) in income.receivedByMonth.indexed)
                    MonthlyDividendBarPoint(
                      monthLabel: _name(i),
                      received: received,
                      announced: income.announcedByMonth[i],
                      estimated: 0,
                    ),
              ],
              isMasked: masked,
              averageBrl: income?.averageYearBrl,
              currentMonthIndex: income?.currentMonth,
              totalLabel: income == null ? null : 'Total de ${income.year}',
              onMonthTapped: income == null
                  ? null
                  : (i) {
                      if (i == null) return;
                      final month = '${i + 1}'.padLeft(2, '0');
                      context.go(
                        '${AppDestination.extrato.path}'
                        '?month=${income.year}-$month',
                      );
                    },
              tapLabel: (i) => 'Abrir extrato de ${monthNames[i]}',
              loading: loading,
            ),
    );
  }
}

/// Quanto a carteira pagou em 12 meses, por mês e sobre o custo.
class OverviewIncomeCard extends StatelessWidget {
  const OverviewIncomeCard({
    super.key,
    required this.income,
    required this.projected,
    required this.yieldOnCost,
    this.loading = false,
  });

  final OverviewIncome? income;

  /// Na visão Fundamentos já está na faixa do topo.
  final Widget projected;
  final Widget yieldOnCost;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final income = this.income;
    CntMetric money(String label, double? value, {String? caption}) =>
        CntMetric(
          loadingArea: SkeletonArea.overview,
          label: label,
          value: loading ? null : CntAmount(value),
          caption: loading || caption == null ? null : Text(caption),
        );
    return CntSectionCard(
      title: 'Renda passiva',
      minInlineWidth: OverviewBlock.threeWide,
      action: _toIncome(context),
      child: CntStatStrip(
        maxItemWidth: CntStatStrip.itemMax,
        children: [
          money(
            'Recebido em 12 meses',
            income?.received12mBrl,
            caption: income == null
                ? 'Indisponível'
                : income.partial
                ? 'Dados parciais'
                : null,
          ),
          money('Média mensal', income?.average12mBrl),
          yieldOnCost,
          if (overviewLens(context) == CntLens.price) projected,
        ],
      ),
    );
  }
}

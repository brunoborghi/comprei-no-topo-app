import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';

import '../widgets/allocation_goals_card.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';

import 'package:intl/intl.dart' show DateFormat;

import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_history.dart';

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_quote_pulse.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum _ChartHorizon {
  m6('6M', 6),
  m12('1A', 12),
  m24('2A', 24),
  m60('5A', 60),
  all('Tudo', null);

  const _ChartHorizon(this.label, this.points);
  final String label;
  final int? points;
}

class PortfolioOverviewPage extends StatefulWidget {
  const PortfolioOverviewPage({super.key});

  @override
  State<PortfolioOverviewPage> createState() => _PortfolioOverviewPageState();
}

class _PortfolioOverviewPageState extends State<PortfolioOverviewPage> {
  bool _returns = false;
  final _indices = <BenchmarkSeriesKey>{};
  _ChartHorizon _horizon = _ChartHorizon.all;

  @override
  Widget build(BuildContext context) {
    final inShell = context.findAncestorWidgetOfExactType<AppShell>() != null;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final allAlerts = context.select<PriceAlertsBloc, List<PriceAlertEntity>>(
      (b) => b.state.alerts,
    );
    final pulse = PortfolioQuotePulse(
      child: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          final summary = state.snapshot.assets.isEmpty ? null : state.summary;
          final bloc = context.read<PortfolioBloc>();
          Future<void> refresh() async {
            final owner = bloc.state.ownerId;
            final authenticated = bloc.state.isAuthenticated;
            final complete = bloc.stream.firstWhere(
              (next) =>
                  next.ownerId != owner ||
                  next.isAuthenticated != authenticated ||
                  (!next.readInProgress &&
                      (next.status == PortfolioLoadStatus.ready ||
                          next.status == PortfolioLoadStatus.failure)),
            );
            bloc.add(
              PortfolioSubscriptionRequested(
                ownerId: owner,
                isAuthenticated: authenticated,
              ),
            );
            await complete;
          }

          Widget recovery({required bool stale}) => Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    stale
                        ? 'Dados desatualizados. Exibindo a última carteira confirmada.'
                        : 'Carteira indisponível. Não foi possível confirmar os dados.',
                  ),
                  OutlinedButton(
                    onPressed: refresh,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          );
          if (summary == null) {
            if (state.readFailed ||
                state.status == PortfolioLoadStatus.failure) {
              return recovery(stale: false);
            }
            if (state.summary != null &&
                state.snapshot.assets.isEmpty &&
                !state.readInProgress &&
                state.status == PortfolioLoadStatus.ready) {
              if (state.snapshot.transactions.isNotEmpty ||
                  state.snapshot.consolidatedHistory.isNotEmpty) {
                return const CntClosedPortfolioState();
              }
              return const CntEmptyPortfolioState.start(
                title: 'Sua carteira ainda está vazia',
              );
            }
          }

          return RefreshIndicator.noSpinner(
            onRefresh: refresh,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final scaledWidth =
                    width /
                    MediaQuery.textScalerOf(context)
                        .scale(1)
                        .clamp(1, double.infinity);
                final isDesktop = scaledWidth >= 1040;
                final isTablet = width >= 680;
                final primarySeries = state.snapshot.managementReturns.primary;
                final month = primarySeries?.months.lastOrNull;
                final report = state.snapshot.returnReport;
                final legacy =
                    report?['primaryManagement'] == null &&
                    report?['dailyTwr'] == null &&
                    report?['managementScope'] == null;
                final horizontalPadding = isTablet ? 24.0 : 16.0;
                final balances = OverviewHistory.balances(
                  state.snapshot.consolidatedHistory,
                  report,
                  _horizon.points,
                  current: summary == null
                      ? null
                      : (
                          month: DateTime.now()
                              .toUtc()
                              .subtract(const Duration(hours: 3))
                              .toIso8601String()
                              .substring(0, 7),
                          balance: summary.totalBalanceBrl,
                          invested: summary.totalInvestedBrl,
                        ),
                );
                final window = primarySeries?.select(_horizon.points);
                final comparison = window == null
                    ? null
                    : OverviewHistory.compare(window, report, _indices);
                final points =
                    comparison?.points ??
                    (legacy
                        ? OverviewHistory.select(
                            [],
                            state.snapshot.monthlyProfitability,
                            limit: _horizon.points,
                          ).returns
                        : <BenchmarkReturnPoint>[]);
                final available =
                    comparison?.available ?? <BenchmarkSeriesKey>{};
                final selected = available.intersection(_indices);
                final besideChart =
                    isDesktop && !isMasked && balances.isNotEmpty;
                final height = isDesktop
                    ? 320.0
                    : isTablet
                    ? 280.0
                    : MediaQuery.sizeOf(context).height <= 850
                    ? 190.0
                    : 210.0;
                final chart = CntSectionCard(
                  embedded: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          CntChartTabs<bool>(
                            heading: true,
                            selected: _returns,
                            items: const [
                              (id: false, label: 'Evolução Patrimonial'),
                              (id: true, label: 'Rentabilidade'),
                            ],
                            onChanged: (v) => setState(() => _returns = v),
                          ),
                          if (!isMasked)
                            CntChartTabs<_ChartHorizon>(
                              selected: _horizon,
                              items: [
                                for (final h in _ChartHorizon.values)
                                  (id: h, label: h.label),
                              ],
                              onChanged: (h) => setState(() => _horizon = h),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (isMasked)
                        const Text('Patrimônio oculto')
                      else if (summary == null)
                        const CntAreaSkeleton.custom(
                          label: 'Carregando gráfico',
                          child: CntBone(1, 256),
                        )
                      else if (_returns) ...[
                        if (points.isEmpty)
                          const Text('Sem dados em comum neste período.')
                        else ...[
                          CntBenchmarkReturnChart(
                            key: ValueKey((
                              _horizon,
                              selected.join(),
                              window?.revision,
                            )),
                            data: points,
                            activeBenchmarks: selected,
                            height: height,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              '${primarySeries?.label ?? "Série de referência"} · ${points.first.label} – ${points.last.label}${selected.isEmpty ? "" : " · Período comum"}',
                              style: context.cntText.label,
                            ),
                          ),
                        ],
                        if (available.isNotEmpty)
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Comparar com',
                                style: context.cntText.label,
                              ),
                              for (final b in available)
                                CntChartReference(
                                  label: b.label,
                                  color: b.colorFor(context.cnt),
                                  selected: selected.contains(b),
                                  value:
                                      points.isNotEmpty &&
                                          b.extract(points.last).isFinite
                                      ? AppFormatters.percent(
                                          b.extract(points.last),
                                        )
                                      : null,
                                  onTap: () => setState(() {
                                    if (!_indices.add(b)) {
                                      _indices.remove(b);
                                    }
                                  }),
                                ),
                            ],
                          ),
                      ] else if (balances.isEmpty)
                        const Text('Ainda não há saldos mensais disponíveis.')
                      else ...[
                        CntWealthEvolutionChart(
                          key: ValueKey((_horizon, window?.revision)),
                          data: balances,
                          isMasked: false,
                          height: height,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          balances.any((p) => p.wealth == null)
                              ? 'Capital aplicado em linha tracejada. Patrimônio apenas onde há saldo disponível.'
                              : 'Patrimônio e capital aplicado em R\$ · ${balances.length} meses${window?.daily == true ? " · Estimado" : ""}',
                          style: context.cntText.label,
                        ),
                      ],
                    ],
                  ),
                );
                final priorities = OperationalTriad(
                  fire: state.snapshot.fire,
                  summary: summary,
                  dividends: state.snapshot.dividendsSummary,
                  alerts: allAlerts,
                  isWide: !besideChart && scaledWidth >= 850,
                );
                final divider = Divider(
                  height: isTablet ? 48 : 32,
                  thickness: 1,
                  color: context.cnt.borderSubtle,
                );
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(horizontalPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.readFailed) recovery(stale: true),
                      if (!inShell) ...[
                        Semantics(
                          header: true,
                          child: Text(
                            'Resumo da carteira',
                            style: context.cntText.pageTitle,
                          ),
                        ),
                        SizedBox(height: isTablet ? 20 : 12),
                      ],
                      ExecutiveKpiStrip(
                        quoteTime: _QuoteTime(state.lastQuotesUpdatedAt),
                        estimated: state.snapshot.assets.any(
                          (asset) => asset.estimatedValuation,
                        ),
                        partial: state.snapshot.assets.any(
                          (asset) => asset.hasPricingGap,
                        ),
                        incomeComplete:
                            state
                                .snapshot
                                .dividendsSummary
                                ?.incomeBook?['complete'] ==
                            true,
                        summary: summary,
                        assetCount: state.snapshot.assets.length,

                        columns: isDesktop
                            ? 4
                            : scaledWidth < 300
                            ? 1
                            : 2,
                        qualityLabel: primarySeries == null
                            ? 'Série de referência'
                            : '${primarySeries.label} · ${primarySeries.statusLabel}',
                        totalProfitabilityPct: legacy
                            ? state.snapshot.totalProfitabilityPct
                            : primarySeries?.accumulated.lastOrNull,
                        monthlyReturn: month != null && month.available
                            ? month.returnPct
                            : null,
                        monthLabel: month == null
                            ? null
                            : '${month.month.substring(5)}/${month.month.substring(0, 4)}',
                      ),
                      if (!isMasked && summary != null && !state.readFailed)
                        const OverviewReviewLink(),
                      divider,
                      if (besideChart)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: chart),
                            const SizedBox(width: 28),
                            Container(
                              width: (width * .29).clamp(302.0, 392.0),
                              padding: const EdgeInsets.only(left: 24),
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(
                                    color: context.cnt.borderSubtle,
                                  ),
                                ),
                              ),
                              child: priorities,
                            ),
                          ],
                        )
                      else ...[
                        chart,
                        if (!isMasked) ...[divider, priorities],
                      ],
                      if (!isMasked) ...[
                        divider,
                        MoversAndTopPositionsGrid(
                          summary: summary,
                          isWide: isDesktop,
                        ),
                        divider,
                        PortfolioHealthRiskCard(
                          report: state.snapshot.returnReport?['risk'] as Map?,
                          summary: summary,
                          assets: state.snapshot.assets,
                        ),
                        divider,
                        AllocationGoalsCard(
                          key: ValueKey(state.ownerId),
                          summary: summary,
                          serverTargets: state.snapshot.classTargets,
                          isDesktop: isDesktop,
                          isWideCards: scaledWidth >= 1180,
                          embedded: true,
                        ),
                        divider,
                        MarketIndicesAndNewsRow(
                          key: ValueKey(('news', state.ownerId)),
                          pendingPortfolio: summary == null,
                          liveQuotes: state.liveQuotes,
                          isWide: isDesktop,
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );

    return ColoredBox(
      color: context.cnt.card,
      child: getIt.isRegistered<MarketIntelligenceCubit>()
          ? BlocProvider<MarketIntelligenceCubit>(
              create: (_) => getIt<MarketIntelligenceCubit>()..loadAll(),
              child: pulse,
            )
          : pulse,
    );
  }
}

class _QuoteTime extends StatelessWidget {
  const _QuoteTime(this.time);
  final DateTime? time;

  @override
  Widget build(BuildContext context) {
    final label = time == null
        ? 'Horário indisponível'
        : DateFormat('dd/MM/yyyy · HH:mm').format(time!.toLocal());
    final detail = time == null
        ? 'Cotações sem horário informado'
        : 'Cotações · $label';
    return Tooltip(
      message: detail,
      excludeFromSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Icon(LucideIcons.clock3, size: 13, color: context.cnt.textSecondary),
          Flexible(
            child: Text(
              label,
              semanticsLabel: detail,
              style: context.cntText.micro,
            ),
          ),
        ],
      ),
    );
  }
}

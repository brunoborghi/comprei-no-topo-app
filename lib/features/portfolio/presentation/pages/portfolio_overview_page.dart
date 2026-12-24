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
                final isDesktop = width >= 1040;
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
                final height = isDesktop ? 350.0 : 256.0;
                final chart = CntSectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: isTablet ? 380 : double.infinity,
                            child: CntSegmentedTabs<bool>(
                              expand: true,
                              selected: _returns,
                              items: const [
                                (id: false, label: 'Evolução Patrimonial'),
                                (id: true, label: 'Rentabilidade'),
                              ],
                              onChanged: (v) => setState(() => _returns = v),
                            ),
                          ),
                          if (!isMasked)
                            SizedBox(
                              width: isTablet ? 310 : double.infinity,
                              child: CntSegmentedTabs<_ChartHorizon>(
                                expand: true,
                                selected: _horizon,
                                items: [
                                  for (final h in _ChartHorizon.values)
                                    (id: h, label: h.label),
                                ],
                                onChanged: (h) => setState(() => _horizon = h),
                              ),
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
                        if (available.isNotEmpty)
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text('Comparar com', style: context.cntText.body),
                              for (final b in available)
                                _BenchmarkToggleChip(
                                  benchmark: b,
                                  selected: selected.contains(b),
                                  periodReturnPct: points.isEmpty
                                      ? double.nan
                                      : b.extract(points.last),
                                  onTap: () => setState(() {
                                    if (!_indices.add(b)) {
                                      _indices.remove(b);
                                    }
                                  }),
                                ),
                            ],
                          ),
                        if (points.isEmpty)
                          const Text('Sem dados em comum neste período.')
                        else ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              '${primarySeries?.label ?? "Série de referência"} · ${points.first.label} – ${points.last.label}${selected.isEmpty ? "" : " · Período comum"}',
                              style: context.cntText.body,
                            ),
                          ),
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
                        ],
                      ] else if (balances.isEmpty)
                        const Text('Ainda não há saldos mensais disponíveis.')
                      else ...[
                        Text(
                          balances.any((p) => p.wealth == null)
                              ? 'Capital aplicado em linha tracejada. Patrimônio apenas onde há saldo disponível.'
                              : 'Patrimônio e capital aplicado em R\$ · ${balances.length} meses${window?.daily == true ? " · Estimado" : ""}',
                          style: context.cntText.body,
                        ),
                        const SizedBox(height: 10),
                        CntWealthEvolutionChart(
                          key: ValueKey((_horizon, window?.revision)),
                          data: balances,
                          isMasked: false,
                          height: height,
                        ),
                      ],
                    ],
                  ),
                );
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: isTablet ? 20 : 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.readFailed) recovery(stale: true),
                      // 1. FAIXA EXECUTIVA DE 4 KPIs (sem toolbar duplicada abaixo do header)
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Resumo da carteira',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (summary == null)
                            const SizedBox(
                              width: 148,
                              child: CntAreaSkeleton.custom(
                                label: 'Carregando horário das cotações',
                                child: CntBone(1, 14),
                              ),
                            )
                          else
                            Text(
                              state.lastQuotesUpdatedAt == null
                                  ? 'Cotações sem horário informado'
                                  : 'Cotações · ${DateFormat('dd/MM/yyyy · HH:mm').format(state.lastQuotesUpdatedAt!.toLocal())}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ExecutiveKpiStrip(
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
                            : width < 360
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
                      const SizedBox(height: 16),
                      chart,
                      if (!isMasked) ...[
                        const SizedBox(height: 16),
                        PortfolioHealthRiskCard(
                          report: state.snapshot.returnReport?['risk'] as Map?,
                          summary: summary,
                          assets: state.snapshot.assets,
                        ),
                        const SizedBox(height: 16),

                        // 3. MAIORES ALTAS/BAIXAS + TOP 5 POSIÇÕES
                        MoversAndTopPositionsGrid(
                          summary: summary,
                          isWide: isDesktop,
                        ),
                        const SizedBox(height: 16),

                        // 4. PULSO DE MERCADO & FOCUS BCB + NOTÍCIAS
                        MarketIndicesAndNewsRow(
                          pendingPortfolio: summary == null,
                          liveQuotes: state.liveQuotes,
                          isWide: isDesktop,
                        ),
                        const SizedBox(height: 16),

                        // 5. TRÍADE OPERACIONAL (FIRE + PROVENTOS + ALERTAS)
                        OperationalTriad(
                          fire: state.snapshot.fire,
                          summary: summary,
                          alerts: allAlerts,
                          isWide: isTablet,
                        ),
                        const SizedBox(height: 16),

                        AllocationGoalsCard(
                          key: ValueKey(state.ownerId),
                          summary: summary,
                          serverTargets: state.snapshot.classTargets,
                          isDesktop: isDesktop,
                          isWideCards: width >= 1180,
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

    if (!getIt.isRegistered<MarketIntelligenceCubit>()) {
      return pulse;
    }
    return BlocProvider<MarketIntelligenceCubit>(
      create: (_) => getIt<MarketIntelligenceCubit>()..loadAll(),
      child: pulse,
    );
  }
}

class _BenchmarkToggleChip extends StatelessWidget {
  const _BenchmarkToggleChip({
    required this.benchmark,
    required this.selected,
    required this.periodReturnPct,
    required this.onTap,
  });

  final BenchmarkSeriesKey benchmark;
  final bool selected;
  final double periodReturnPct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    return CntPressable(
      borderRadius: BorderRadius.circular(8),
      haptic: CntHapticLevel.selection,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.elevated : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? c.borderStrong : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: benchmark
                    .colorFor(c)
                    .withValues(alpha: selected ? 1.0 : 0.35),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              benchmark.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: selected ? c.textPrimary : c.textSecondary,
              ),
            ),
            if (selected && periodReturnPct.isFinite) ...[
              const SizedBox(width: 5),
              Text(
                AppFormatters.percent(periodReturnPct),
                style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

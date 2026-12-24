import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';

import 'package:comprei_no_topo_app/features/assets/presentation/widgets/open_portfolio_position.dart';

import '../widgets/portfolio_pricing_gaps.dart';
import '../widgets/returns_audit.dart';
import '../widgets/management_returns.dart';

import 'package:intl/intl.dart' show DateFormat;

import '../widgets/allocation_goals_card.dart';

import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_history.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_quote_pulse.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _ChartMode { patrimonio, retorno, legado }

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

/// Executive Portfolio Overview (`visao-geral`) aligned 1:1 with
/// `openspec/_web_ref/src/views/PulsoView.tsx` and `OverviewWidgets.tsx`.
class PortfolioOverviewPage extends StatefulWidget {
  const PortfolioOverviewPage({super.key});

  @override
  State<PortfolioOverviewPage> createState() => _PortfolioOverviewPageState();
}

class _PortfolioOverviewPageState extends State<PortfolioOverviewPage> {
  final GlobalKey _dialSectionKey = GlobalKey();
  _ChartMode _chartMode = _ChartMode.patrimonio;
  _ChartHorizon _horizon = _ChartHorizon.all;
  final Set<BenchmarkSeriesKey> _activeBenchmarks = {BenchmarkSeriesKey.cdi};

  void _scrollToRebalanceDial() {
    final ctx = _dialSectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final allAlerts = context.select<PriceAlertsBloc, List<PriceAlertEntity>>(
      (b) => b.state.alerts,
    );
    final activeAlertsCount = allAlerts.where((a) => a.active).length;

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
                final management = state.snapshot.managementReturns;
                final primarySeries = management.primary;
                final horizontalPadding = isTablet ? 24.0 : 16.0;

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
                        activeAlertsCount: activeAlertsCount,
                        columns: isDesktop
                            ? 4
                            : width < 360
                            ? 1
                            : 2,
                        qualityLabel: primarySeries == null
                            ? returnQualityLabel(
                                state.snapshot.returnReport?['quality'],
                              )
                            : '${primarySeries.label} · ${primarySeries.statusLabel}',
                        totalProfitabilityPct: primarySeries != null
                            ? primarySeries.accumulated.lastOrNull
                            : state
                                          .snapshot
                                          .returnReport?['primaryManagement'] ==
                                      null &&
                                  state.snapshot.returnReport?['dailyTwr'] ==
                                      null
                            ? state.snapshot.totalProfitabilityPct
                            : null,
                      ),
                      const SizedBox(height: 16),
                      PortfolioPricingGaps(
                        assets: state.snapshot.assets,
                        portfolio: bloc,
                        onOpenPosition: openPortfolioPosition,
                      ),

                      // 2. EVOLUÇÃO PATRIMONIAL (8) + SAÚDE & RISCO (4)
                      if (primarySeries != null &&
                          !isMasked &&
                          _chartMode == _ChartMode.patrimonio)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ManagementReturnShortcut(
                            window: primarySeries,
                            onOpen: () => setState(() {
                              _chartMode = _ChartMode.retorno;
                              _horizon = _ChartHorizon.all;
                            }),
                          ),
                        ),
                      if (isDesktop)
                        CntEqualHeightRow(
                          flexes: const [8, 4],
                          children: [
                            _buildWealthEvolutionCard(
                              context,
                              summary,
                              report: state.snapshot.returnReport,
                              consolidatedHistory:
                                  state.snapshot.consolidatedHistory,
                              monthlyProfitability:
                                  state.snapshot.monthlyProfitability,
                              isMasked: isMasked,
                            ),
                            PortfolioHealthRiskCard(
                              report:
                                  state.snapshot.returnReport?['risk'] as Map?,
                              summary: summary,
                              assets: state.snapshot.assets,
                            ),
                          ],
                        )
                      else ...[
                        _buildWealthEvolutionCard(
                          context,
                          summary,
                          report: state.snapshot.returnReport,
                          consolidatedHistory:
                              state.snapshot.consolidatedHistory,
                          monthlyProfitability:
                              state.snapshot.monthlyProfitability,
                          isMasked: isMasked,
                        ),
                        const SizedBox(height: 16),
                        PortfolioHealthRiskCard(
                          report: state.snapshot.returnReport?['risk'] as Map?,
                          summary: summary,
                          assets: state.snapshot.assets,
                        ),
                      ],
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

                      // 6. ALOCAÇÃO E REBALANCEAMENTO AO VIVO
                      KeyedSubtree(
                        key: _dialSectionKey,
                        child: AllocationGoalsCard(
                          key: ValueKey(state.ownerId),
                          summary: summary,
                          serverTargets: state.snapshot.classTargets,
                          isDesktop: isDesktop,
                          isWideCards: width >= 1180,
                        ),
                      ),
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

  Widget _buildWealthEvolutionCard(
    BuildContext context,
    PortfolioSummaryEntity? summary, {
    required Map<String, dynamic>? report,
    required List<MonthlyWealthPointEntity> consolidatedHistory,
    List<MonthlyProfitabilityPointEntity> monthlyProfitability = const [],
    required bool isMasked,
  }) {
    final c = context.cnt;
    // Privacy rule 1:1 with PulsoView.tsx: auto-force Retorno % when masked.
    final effectiveMode = isMasked ? _ChartMode.retorno : _chartMode;

    final history = OverviewHistory.select(
      consolidatedHistory,
      monthlyProfitability,
      limit: _horizon.points,
    );
    final slicedWealth = history.wealth;
    final slicedReturns = history.returns;
    final performance = effectiveMode != _ChartMode.patrimonio;
    final hasManagement =
        report?['dailyTwr'] != null || report?['managementScope'] != null;
    final showManagement = effectiveMode == _ChartMode.retorno && hasManagement;
    final modes = [
      (id: _ChartMode.patrimonio, label: 'Patrimônio'),
      (id: _ChartMode.retorno, label: 'Retorno %'),
      if (hasManagement && monthlyProfitability.isNotEmpty)
        (id: _ChartMode.legado, label: 'Série legada'),
    ];
    final available = performance
        ? slicedReturns.length >= 2
        : slicedWealth.length >= 2;
    final largestDrift = summary == null
        ? null
        : _findLargestUnderweight(summary);
    final isMobile = MediaQuery.sizeOf(context).width < 768;

    Widget? driftPill;
    if (largestDrift != null) {
      driftPill = CntPressable(
        borderRadius: BorderRadius.circular(9),
        haptic: CntHapticLevel.light,
        onTap: _scrollToRebalanceDial,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: c.primarySoft,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: c.primary.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.slidersHorizontal, size: 13, color: c.primary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  isMasked
                      ? 'Rebalancear'
                      : 'Rebalancear (${largestDrift.assetClass.label} ${largestDrift.deviationPp.toStringAsFixed(1).replaceAll('.', ',')} pp)',
                  style: CntTheme.monoNum(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return CntSectionCard(
      title: 'Evolução Patrimonial',
      subtitle: summary == null
          ? null
          : showManagement
          ? 'Rentabilidade gerencial'
          : history.coverage(performance: performance),
      action: isMobile
          ? driftPill
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ?driftPill,
                CntSegmentedTabs<_ChartMode>(
                  selected: effectiveMode,
                  items: modes,
                  onChanged: (mode) {
                    if (isMasked && mode == _ChartMode.patrimonio) return;
                    setState(() => _chartMode = mode);
                  },
                ),
              ],
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (report != null)
            Align(
              alignment: Alignment.centerLeft,
              child: ReturnsAudit(report: report, masked: isMasked),
            )
          else if (consolidatedHistory.isNotEmpty ||
              monthlyProfitability.isNotEmpty)
            const CntNotice(
              type: CntNoticeType.info,
              message: 'Histórico legado sem origem confirmada. Reconcilie para obter a série observada.',
            ),
          if (isMobile) ...[
            CntSegmentedTabs<_ChartMode>(
              selected: effectiveMode,
              expand: true,
              items: modes,
              onChanged: (mode) {
                if (isMasked && mode == _ChartMode.patrimonio) return;
                setState(() => _chartMode = mode);
              },
            ),
            const SizedBox(height: 8),
            CntSegmentedTabs<_ChartHorizon>(
              selected: _horizon,
              expand: true,
              items: [
                for (final h in _ChartHorizon.values) (id: h, label: h.label),
              ],
              onChanged: (h) => setState(() => _horizon = h),
            ),
            if (isMasked && !showManagement) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.eyeOff, size: 12, color: c.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    'Modo privacidade: exibindo retorno %',
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                ],
              ),
            ],
          ] else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CntSegmentedTabs<_ChartHorizon>(
                  selected: _horizon,
                  items: [
                    for (final h in _ChartHorizon.values)
                      (id: h, label: h.label),
                  ],
                  onChanged: (h) => setState(() => _horizon = h),
                ),
                if (isMasked && !showManagement)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.eyeOff,
                        size: 13,
                        color: c.textSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Privacidade ativa · exibindo Retorno %',
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ],
                  ),
              ],
            ),
          const SizedBox(height: 14),
          if (summary == null)
            const CntAreaSkeleton.custom(
              label: 'Carregando evolução patrimonial',
              child: CntBone(1, 256),
            )
          else if (showManagement)
            ManagementReturns(
              report: report!,
              masked: isMasked,
              limit: _horizon.points,
            )
          else if (!available)
            Text(
              performance
                  ? 'São necessários dois meses consecutivos com retorno da carteira e CDI.'
                  : 'São necessários dois meses consecutivos de patrimônio consolidado.',
              style: context.cntText.body,
            )
          else if (!performance)
            CntWealthEvolutionChart(
              data: slicedWealth,
              isMasked: isMasked,
              height: 256,
            )
          else
            CntBenchmarkReturnChart(
              data: slicedReturns,
              activeBenchmarks: _activeBenchmarks,
              height: 256,
            ),
          if (performance && !showManagement && available)
            const SizedBox(height: 12),
          if (performance && !showManagement && available)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Comparar:',
                  style: TextStyle(fontSize: 12, color: c.textSecondary),
                ),
                for (final b in const [BenchmarkSeriesKey.cdi])
                  _BenchmarkToggleChip(
                    benchmark: b,
                    selected: _activeBenchmarks.contains(b),
                    periodReturnPct: b.extract(slicedReturns.last),
                    onTap: () {
                      setState(() {
                        if (_activeBenchmarks.contains(b)) {
                          _activeBenchmarks.remove(b);
                        } else {
                          _activeBenchmarks.add(b);
                        }
                      });
                    },
                  ),
              ],
            ),
        ],
      ),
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
            if (selected) ...[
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

ClassAllocationEntry? _findLargestUnderweight(PortfolioSummaryEntity summary) {
  ClassAllocationEntry? worst;
  for (final entry in summary.allocations) {
    if (entry.deviationPp < -0.5) {
      if (worst == null || entry.deviationPp < worst.deviationPp) {
        worst = entry;
      }
    }
  }
  return worst;
}

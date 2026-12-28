import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';

import '../widgets/portfolio_return_comparison.dart';

import '../widgets/allocation_goals_card.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_allocation_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_drift_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_moment.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';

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
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_quote_pulse.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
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
  const PortfolioOverviewPage({
    super.key,
    required this.activeAlertTickersFor,
    required this.marketPanel,
    this.benchmark = ScreenFactory.loadBenchmarkHistory,
  });

  final LoadBenchmarkHistory? Function() benchmark;
  final List<String> Function(String ownerId) activeAlertTickersFor;
  final Widget Function({
    required PortfolioState state,
    required bool pendingPortfolio,
    required bool isWide,
  })
  marketPanel;

  @override
  State<PortfolioOverviewPage> createState() => _PortfolioOverviewPageState();
}

class _PortfolioOverviewPageState extends State<PortfolioOverviewPage> {
  bool _returns = false;
  final _indices = <BenchmarkSeriesKey>{};
  _ChartHorizon _horizon = _ChartHorizon.all;

  /// Topos já festejados nesta tela. O aparelho guarda os das outras vezes.
  final _summits = <String>{};

  /// Um novo topo desde a última visita. Festeja uma vez por mês de topo: a onda
  /// no último ponto e o aviso.
  bool _reachedSummit(String owner, CntHighWater? summit) {
    final day = summit != null && summit.atTop ? summit.date : null;
    if (day == null) return false;
    final event = 'novo-topo/$owner/${day.toIso8601String().substring(0, 7)}';
    if (_summits.contains(event)) return true;
    final preferences = ScreenFactory.devicePreferences();
    if (preferences == null || preferences.momentSeen(event)) return false;
    _summits.add(event);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showCntMoment(
        context,
        preferences: preferences,
        event: event,
        title: 'Novo topo',
        message: 'Desta vez ele é seu.',
      );
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final inShell = context.findAncestorWidgetOfExactType<AppShell>() != null;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final pulse = PortfolioQuotePulse(
      child: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          final loadHistory = state.isAuthenticated ? widget.benchmark() : null;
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

          if (summary == null) {
            if (state.readFailed ||
                state.status == PortfolioLoadStatus.failure) {
              return CntPageScaffold(
                status: CntPageStatus.error,
                error: CntLoadFailure(
                  subject: 'a carteira',
                  size: CntStateSize.page,
                  onRetry: refresh,
                ),
                body: const [],
              );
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
                title: 'Sua carteira começa aqui',
              );
            }
          }

          return RefreshIndicator.noSpinner(
            // In the compact web shell the outer gesture reloads the document.
            notificationPredicate: (notice) =>
                !(inShell && CntWebRefresh.enabled(context)) &&
                defaultScrollNotificationPredicate(notice),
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
                final isTablet = width >= CntBreakpoint.medium.min;
                // The scaffold opens the side column from this width on. Large
                // text needs the whole page.
                final beside =
                    MediaQuery.sizeOf(context).width >=
                        CntBreakpoint.desktop.min &&
                    MediaQuery.textScalerOf(context).scale(1) <= 1.3;
                final primarySeries = state.snapshot.managementReturns.primary;
                final month = primarySeries?.months.lastOrNull;
                final report = state.snapshot.returnReport;
                final legacy = report?.legacy ?? true;
                final unpriced = state.snapshot.assets
                    .where((asset) => asset.lacksValuation)
                    .length;
                final history = OverviewHistory.points(
                  WealthHistory.ofSnapshot(
                    state.snapshot,
                    balance: summary?.totalBalanceBrl,
                    invested: summary?.totalInvestedBrl,
                  ),
                );
                // Sempre do histórico inteiro: o período do gráfico não muda o
                // topo da carteira.
                // Sem o preço de um ativo, falta o saldo de agora.
                final known = WealthPoint.highWater(history);
                final summit = summary == null || unpriced > 0 ? null : known;
                final celebrate = _reachedSummit(state.ownerId, summit);
                final months = _horizon.points;
                final balances = months == null || history.length <= months
                    ? history
                    : history.sublist(history.length - months);
                final window = primarySeries?.select(months);
                final height = beside
                    ? 320.0
                    : isTablet
                    ? 280.0
                    : 210.0;
                final note = CntMetric.captionStyle(context);
                final chart = CntCardSurface(
                  padding: isTablet ? null : const EdgeInsets.all(CntSpace.x4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: CntSpace.x4,
                        runSpacing: CntSpace.x3,
                        children: [
                          CntChartTabs<bool>(
                            heading: true,
                            selected: _returns,
                            items: const [
                              (id: false, label: 'Evolução do patrimônio'),
                              (id: true, label: 'Rentabilidade'),
                            ],
                            onChanged: (v) => setState(() => _returns = v),
                          ),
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
                      const SizedBox(height: CntSpace.x4),
                      // The return is itself the private figure: there is no
                      // shape to keep without giving it away.
                      if (_returns && isMasked)
                        SizedBox(
                          height: height,
                          child: const Center(
                            child: CntEmptyState(
                              kind: CntEmptyKind.masked,
                              title: 'Rentabilidade oculta',
                            ),
                          ),
                        )
                      else if (_returns && summary != null)
                        PortfolioReturnComparison(
                          key: ValueKey(state.ownerId),
                          snapshot: state.snapshot,
                          height: height,
                          limit: months,
                          load: loadHistory == null
                              ? null
                              : () => loadHistory(state.ownerId),
                          indices: _indices,
                          toggle: (b) => setState(() {
                            if (!_indices.add(b)) _indices.remove(b);
                          }),
                        )
                      else if (summary != null && balances.isEmpty)
                        const CntEmptyState(
                          kind: CntEmptyKind.unavailable,
                          title: 'Ainda não há saldos mensais disponíveis.',
                        )
                      else ...[
                        // The period changes the data, never the chart.
                        CntSummitChart(
                          key: ValueKey(state.ownerId),
                          data: balances,
                          isMasked: isMasked,
                          height: height,
                          showContributions: true,
                          loading: summary == null,
                          celebrate: celebrate,
                          summit: known,
                        ),
                        if (summary != null) ...[
                          const SizedBox(height: CntSpace.x2),
                          Text(
                            [
                              if (balances.any((p) => p.wealth == null))
                                'Patrimônio apenas onde há saldo disponível'
                              else
                                CntFormat.plural(
                                  balances.length,
                                  'mês',
                                  'meses',
                                ),
                              if (window?.daily == true) 'Estimado',
                              if (balances.any((p) => p.contribution != null))
                                'As marcas na base são os meses com aporte',
                            ].join(' · '),
                            style: note,
                          ),
                          if (unpriced > 0)
                            Text(
                              'O mês atual entra no gráfico quando todos os ativos tiverem preço.',
                              style: note,
                            ),
                        ],
                      ],
                    ],
                  ),
                );
                final priorities = OperationalTriad(
                  fire: state.snapshot.fire,
                  summary: summary,
                  dividends: state.snapshot.dividendsSummary,
                  activeAlertTickers: widget.activeAlertTickersFor(
                    state.ownerId,
                  ),
                  isWide: !beside && scaledWidth >= 1040,
                );
                final positions = MoversAndTopPositionsGrid(
                  summary: summary,
                  positions: state.snapshot.assets,
                  quotesPending: !state.quotesSettled,
                  isWide: isDesktop,
                );
                final allocation =
                    isDesktop || summary == null || summary.allocations.isEmpty
                    ? null
                    : CntSectionCard(
                        title: 'Alocação por classe',
                        child: CntAllocationBar(
                          parts: [
                            for (final entry in summary.allocations)
                              if (entry.balanceBrl > 0)
                                CntAllocationPart(
                                  label: entry.assetClass.label,
                                  value: entry.balanceBrl,
                                ),
                          ],
                        ),
                      );
                final health = PortfolioHealthRiskCard(
                  returnReport: report,
                  report: report?.risk,
                  summary: summary,
                  assets: state.snapshot.assets,
                );
                final goals = CntSectionCard(
                  title: 'Metas por classe',
                  subtitle: unpriced > 0
                      ? 'As três mais distantes, sem contar ativos sem preço'
                      : 'As três classes mais distantes do que você definiu',
                  action: CntActionLink(
                    label: 'Ajustar metas',
                    onTap: () =>
                        context.go('${AppDestination.risco.path}?tab=metas'),
                  ),
                  child: summary == null
                      ? const CntDriftChart(items: [], limit: 3, loading: true)
                      : AllocationGaps(
                          summary: summary,
                          targets: state.snapshot.classTargets,
                          limit: 3,
                        ),
                );
                final market = CntCardSurface(
                  padding: isTablet ? null : const EdgeInsets.all(CntSpace.x4),
                  child: widget.marketPanel(
                    state: state,
                    pendingPortfolio: summary == null,
                    isWide: isDesktop,
                  ),
                );
                final readAt = state.lastQuotesUpdatedAt?.toLocal();
                final quotedAt = readAt == null
                    ? null
                    : DateFormat("dd/MM 'às' HH:mm").format(readAt);
                final issues = isMasked || summary == null || state.readFailed
                    ? const <String>[]
                    : OverviewReviewBanner.of(state);
                return CntPageScaffold(
                  lead: [
                    if (state.readFailed)
                      CntLoadFailure(
                        subject: 'a carteira',
                        stale: true,
                        staleSince: quotedAt,
                        onRetry: refresh,
                      ),
                    if (issues.isNotEmpty) OverviewReviewBanner(issues: issues),
                    if (!inShell)
                      Semantics(
                        header: true,
                        child: Text(
                          'Resumo da carteira',
                          style: context.cntText.pageTitle,
                        ),
                      ),
                    ExecutiveKpiStrip(
                      quotedAt: quotedAt,
                      summit: summit,
                      estimated: state.snapshot.assets.any(
                        (asset) => asset.estimatedValuation,
                      ),
                      partial: state.snapshot.assets.any(
                        (asset) => asset.hasPricingGap,
                      ),
                      unpricedCount: unpriced,
                      incomeComplete:
                          state
                              .snapshot
                              .dividendsSummary
                              ?.incomeBook
                              ?.complete ==
                          true,
                      announcedOnly:
                          state.snapshot.dividendsSummary?.announcedOnly ??
                          false,
                      summary: summary,
                      assetCount: state.snapshot.assets.length,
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
                          : CntFormat.monthKey(month.month),
                    ),
                  ],
                  body: [
                    chart,
                    if (!beside) priorities,
                    ?allocation,
                    positions,
                    health,
                    if (!beside) goals,
                    if (beside) market,
                  ],
                  // Never empty: it keeps every section mounted, so scrolling
                  // back does not load the benchmark history again.
                  aside: beside ? [priorities, goals] : [market],
                );
              },
            ),
          );
        },
      ),
    );

    return ColoredBox(color: context.cnt.canvas, child: pulse);
  }
}

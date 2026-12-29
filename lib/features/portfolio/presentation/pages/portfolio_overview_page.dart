import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';

import '../../domain/entities/overview_income.dart';
import '../../domain/entities/portfolio_snapshot.dart';
import '../widgets/class_colors_note.dart';
import '../widgets/overview_lens_blocks.dart';
import '../widgets/overview_lens_cards.dart';
import '../widgets/overview_lens_data.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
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
import 'package:material_ui/material_ui.dart';

class PortfolioOverviewPage extends StatefulWidget {
  const PortfolioOverviewPage({
    super.key,
    required this.activeAlertTickersFor,
    required this.marketPanel,
    this.benchmark = ScreenFactory.loadBenchmarkHistory,
    this.incomeFor,
    this.recall,
  });

  /// Os proventos, com a conta da tela Proventos. Nulo é indisponível aqui.
  final OverviewIncome? Function(PortfolioState state)? incomeFor;

  /// Uma linha acima do valor principal. Traz o próprio respiro abaixo dela e,
  /// sem o que mostrar, não ocupa altura.
  final Widget? recall;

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
  (PortfolioSnapshot, PortfolioSummaryEntity?)? _read;
  late OverviewLensData _data;

  /// As contas dos blocos, refeitas só quando a carteira muda.
  OverviewLensData _lensData(PortfolioState state) {
    if (!identical(_read?.$1, state.snapshot) ||
        !identical(_read?.$2, state.summary)) {
      _read = (state.snapshot, state.summary);
      _data = OverviewLensData.of(state.snapshot, state.summary);
    }
    return _data;
  }

  OverviewHorizon _horizon = OverviewHorizon.all;

  /// A nota de versão, nesta abertura da tela. Nulo antes de haver carteira.
  bool? _colorsNote;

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
        title: CntVoice.of(context).newSummit,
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
          final data = _lensData(state);
          final income = summary == null ? null : widget.incomeFor?.call(state);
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
              ClassColorsNote.claim();
              return CntEmptyPortfolioState.start(
                title: CntVoice.of(context).emptyPortfolio,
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
                final chart = CntSectionCard(
                  title: 'Evolução do patrimônio',
                  action: OverviewHorizonTabs(
                    selected: _horizon,
                    onChanged: (h) => setState(() => _horizon = h),
                  ),
                  child: summary != null && balances.isEmpty
                      ? const CntEmptyState(
                          kind: CntEmptyKind.unavailable,
                          title: 'Ainda não há saldos mensais disponíveis.',
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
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
                                  if (balances.any(
                                    (p) => p.contribution != null,
                                  ))
                                    'Marcas na base: aportes',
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
                final health = PortfolioHealthRiskCard(
                  returnReport: report,
                  report: report?.risk,
                  summary: summary,
                  assets: state.snapshot.assets,
                );
                final market = CntCardSurface(
                  key: const ValueKey('market'),
                  padding: isTablet ? null : const EdgeInsets.all(CntSpace.x4),
                  child: widget.marketPanel(
                    state: state,
                    pendingPortfolio: summary == null,
                    isWide: isDesktop && !beside,
                  ),
                );
                final readAt = state.lastQuotesUpdatedAt?.toLocal();
                final quotedAt = readAt == null
                    ? null
                    : DateFormat("dd/MM 'às' HH:mm").format(readAt);
                final issues = isMasked || summary == null || state.readFailed
                    ? const <String>[]
                    : OverviewReviewBanner.of(state);
                final strip = ExecutiveKpiStrip(
                  yieldOnCostPct: income?.yieldOnCostPct,
                  volatility: data.volatility,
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
                      state.snapshot.dividendsSummary?.incomeBook?.complete ==
                      true,
                  announcedOnly:
                      state.snapshot.dividendsSummary?.announcedOnly ?? false,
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
                );
                final blocks = OverviewLensBlocks(
                  blocks: {
                    OverviewBlock.returns: OverviewReturnsCard(
                      key: ValueKey(state.ownerId),
                      snapshot: state.snapshot,
                      loading: summary == null,
                      height: height,
                      load: loadHistory == null
                          ? null
                          : () => loadHistory(state.ownerId),
                      accumulated: strip.returnMetric,
                      month: strip.monthMetric,
                    ),
                    OverviewBlock.monthlyReturns: OverviewMonthlyReturnsCard(
                      months: data.months,
                      loading: summary == null,
                    ),
                    OverviewBlock.riskReturn: OverviewRiskReturnCard(
                      data: data.risk,
                      loading: summary == null,
                    ),
                    OverviewBlock.contribution: OverviewContributionCard(
                      parts: data.contribution,
                      loading: summary == null,
                      invested: strip.investedMetric,
                      result: strip.resultMetric,
                    ),
                    OverviewBlock.allocation: OverviewAllocation(
                      summary: summary,
                      targets: state.snapshot.classTargets,
                      partial: unpriced > 0,
                    ),
                    OverviewBlock.monthlyIncome: OverviewMonthlyIncomeCard(
                      income: income,
                      loading: summary == null,
                    ),
                    OverviewBlock.income: OverviewIncomeCard(
                      income: income,
                      loading: summary == null,
                      projected: strip.incomeMetric,
                      yieldOnCost: strip.yieldOnCostMetric,
                    ),
                    OverviewBlock.positions: positions,
                    OverviewBlock.health: health,
                  },
                );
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
                    // Juntos: vazio, o espaço não deixa um vão entre as seções.
                    if (widget.recall case final recall?)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [recall, strip],
                      )
                    else
                      strip,
                    if (summary != null &&
                        (_colorsNote ??= ClassColorsNote.claim()))
                      ClassColorsNote(
                        onClose: () => setState(() => _colorsNote = false),
                      ),
                  ],
                  body: [chart, if (!beside) priorities, blocks],
                  // Never empty: it keeps every section mounted, so scrolling
                  // back does not load the benchmark history again.
                  aside: [if (beside) priorities, market],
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

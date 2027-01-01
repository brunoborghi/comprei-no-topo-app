import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';

import '../../domain/entities/overview_income.dart';
import '../../domain/entities/portfolio_snapshot.dart';
import '../bloc/wealth_daily_bloc.dart';
import '../portfolio_surfaces.dart';
import '../widgets/class_colors_note.dart';
import '../widgets/overview_lens_blocks.dart';
import '../widgets/overview_lens_cards.dart';
import '../widgets/overview_lens_data.dart';
import '../widgets/overview_wealth_card.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_moment.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';

import 'package:intl/intl.dart' show DateFormat;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_quote_pulse.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PortfolioOverviewPage extends StatefulWidget {
  const PortfolioOverviewPage({
    super.key,
    required this.activeAlertTickersFor,
    required this.marketPanel,
    this.benchmark = ScreenFactory.loadBenchmarkHistory,
    this.wealthDaily = ScreenFactory.wealthDailyBloc,
    this.incomeFor,
    this.recall,
    this.finding,
  });

  /// Os proventos, com a conta da tela Proventos. Nulo é indisponível aqui.
  final OverviewIncome? Function(PortfolioState state)? incomeFor;

  /// Uma linha acima do valor principal. Traz o próprio respiro abaixo dela e,
  /// sem o que mostrar, não ocupa altura.
  final Widget? recall;

  /// O achado de maior prioridade, abaixo de [recall] e com a mesma regra.
  final Widget? finding;

  final LoadBenchmarkHistory? Function() benchmark;

  /// O patrimônio por dia. Nulo, o gráfico é só mensal.
  final WealthDailyBloc? Function() wealthDaily;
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

  late OverviewHorizon _horizon =
      OverviewHorizon.values
          .asNameMap()[ScreenFactory.devicePreferences()?.wealthPeriod] ??
      OverviewHorizon.all;

  /// Da tela, e não do gráfico: a lista descarta o que sai de vista, e voltar
  /// não pode consultar de novo.
  WealthDailyBloc? _wealth;

  @override
  void initState() {
    super.initState();
    _wealth = widget.wealthDaily();
  }

  @override
  void dispose() {
    _wealth?.close();
    super.dispose();
  }

  void _choose(OverviewHorizon horizon) {
    setState(() => _horizon = horizon);
    ScreenFactory.devicePreferences()?.setWealthPeriod(horizon.name);
  }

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
      // O valor completa o título. O que vem depois dele é o apoio.
      final copy = CntVoice.of(context).newSummit;
      final end = copy.indexOf('.');
      final rest = end < 0 ? '' : copy.substring(end + 1).trim();
      showCntMoment(
        context,
        preferences: preferences,
        event: event,
        title: end < 0 ? copy : copy.substring(0, end),
        message: rest.isEmpty ? null : rest,
        amount: summit!.top,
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
                  cause: ConnectionScope.offlineOf(context)
                      ? 'Você está sem conexão.'
                      : null,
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
              final closed =
                  state.snapshot.transactions.isNotEmpty ||
                  state.snapshot.consolidatedHistory.isNotEmpty;
              if (!closed) ClassColorsNote.claim();
              return CntPageScaffold(
                notice: CntOfflineNotice(onRetry: refresh),
                status: CntPageStatus.empty,
                empty: Center(
                  child: closed
                      ? const CntClosedPortfolioState()
                      : CntEmptyPortfolioState.start(
                          title: CntVoice.of(context).emptyPortfolio,
                        ),
                ),
                body: const [],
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
                // Com texto ampliado, duas colunas ficariam estreitas.
                final enlarged =
                    MediaQuery.textScalerOf(context).scale(1) > 1.3;
                // Estes dois blocos também cabem na coluna lateral: a largura
                // que vale é a do lugar em que a pessoa os deixou.
                Widget roomy(Widget Function(bool isWide) builder) =>
                    LayoutBuilder(
                      builder: (context, slot) {
                        final margins =
                            2 *
                            CntPageScaffold.marginFor(
                              MediaQuery.sizeOf(context).width,
                            );
                        return builder(
                          (slot.maxWidth + margins) * scaledWidth / width >=
                              1040,
                        );
                      },
                    );
                final primarySeries = state.snapshot.managementReturns.primary;
                final month = primarySeries?.months.lastOrNull;
                final report = state.snapshot.returnReport;
                final legacy = report?.legacy ?? true;
                final unpriced = state.snapshot.assets
                    .where((asset) => asset.lacksValuation)
                    .length;
                final summit = data.summit;
                final celebrate = _reachedSummit(state.ownerId, summit);
                // Os blocos fixos, cada um na sua camada: rolar move as camadas
                // em vez de pintar todos de novo a cada quadro.
                final chart = RepaintBoundary(
                  child: OverviewWealthCard(
                    bloc: state.isAuthenticated ? _wealth : null,
                    snapshot: state.snapshot,
                    ownerId: state.ownerId,
                    horizon: _horizon,
                    onHorizon: _choose,
                    history: data.history,
                    summit: data.known,
                    isMasked: isMasked,
                    celebrate: celebrate,
                    loading: summary == null,
                    estimated: primarySeries?.daily == true,
                    unpriced: unpriced > 0,
                    gapTold: !data.lead(masked: isMasked).isEmpty,
                  ),
                );
                final priorities = RepaintBoundary(
                  child: roomy(
                    (isWide) => OperationalTriad(
                      fire: state.snapshot.fire,
                      summary: summary,
                      dividends: state.snapshot.dividendsSummary,
                      activeAlertTickers: widget.activeAlertTickersFor(
                        state.ownerId,
                      ),
                      isWide: isWide,
                    ),
                  ),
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
                final market = RepaintBoundary(
                  key: const ValueKey('market'),
                  child: roomy(
                    (isWide) => CntCardSurface(
                      padding: isTablet
                          ? null
                          : const EdgeInsets.all(CntSpace.x4),
                      child: widget.marketPanel(
                        state: state,
                        pendingPortfolio: summary == null,
                        isWide: isWide && !enlarged,
                      ),
                    ),
                  ),
                );
                final readAt = state.lastQuotesUpdatedAt?.toLocal();
                final quotedAt = readAt == null
                    ? null
                    : DateFormat("dd/MM 'às' HH:mm").format(readAt);
                final issues = summary == null || state.readFailed
                    ? const <String>[]
                    : OverviewReviewBanner.of(state);
                final strip = ExecutiveKpiStrip(
                  yieldOnCostPct: income?.yieldOnCostPct,
                  volatility: data.volatility,
                  quotedAt: quotedAt,
                  summit: summit,
                  peak: wealthPeakMetrics(state.snapshot),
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
                final riskShown = context.settings.riskEnabled;
                final cards = <OverviewBlock, Widget>{
                  OverviewBlock.returns: OverviewReturnsCard(
                    key: ValueKey(state.ownerId),
                    snapshot: state.snapshot,
                    loading: summary == null,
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
                  if (riskShown)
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
                  if (riskShown) OverviewBlock.health: health,
                };
                return CntPageScaffold(
                  notice: PortfolioReadNotice(failed: state.readFailed),
                  lead: [
                    if (issues.isNotEmpty) OverviewReviewBanner(issues: issues),
                    if (!inShell)
                      Semantics(
                        header: true,
                        child: Text(
                          'Resumo da carteira',
                          style: context.cntText.pageTitle,
                        ),
                      ),
                    if (summary == null)
                      CntLeadLine.waiting(label: 'Carregando resumo')
                    else
                      ?CntLeadLine.optional(data.lead(masked: isMasked)),
                    // Juntos: vazio, o espaço não deixa um vão entre as seções.
                    CntArrangeLive(
                      child: widget.recall == null && widget.finding == null
                          ? strip
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final slot in [
                                  ?widget.recall,
                                  ?widget.finding,
                                ])
                                  CntArrangeInert(child: slot),
                                strip,
                              ],
                            ),
                    ),
                    if (summary != null &&
                        (_colorsNote ??= ClassColorsNote.claim()))
                      ClassColorsNote(
                        onClose: () => setState(() => _colorsNote = false),
                      ),
                  ],
                  arrange: overviewSurface(context.cntDensity.cardPadding),
                  blocks: {
                    OverviewFixed.chart: chart,
                    OverviewFixed.priorities: priorities,
                    for (final MapEntry(:key, :value) in cards.entries)
                      key.id: OverviewLensBlocks(block: key, child: value),
                    OverviewFixed.market: market,
                  },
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

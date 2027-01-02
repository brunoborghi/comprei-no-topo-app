import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_journey_signals.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_moment.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_portfolio_back_links.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_waterfall.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/explore_fire_tax_surfaces.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/fire_answer.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'fire_simulator_page_controls.dart';
part 'fire_simulator_page_income.dart';
part 'fire_simulator_page_kpis.dart';
part 'fire_simulator_page_magic.dart';
part 'fire_simulator_page_projection.dart';
part 'fire_simulator_page_result.dart';

/// Independência financeira. O valor acompanha o dedo no próprio deslizante, e a
/// projeção roda ao soltar.
class FireSimulatorPage extends StatelessWidget {
  const FireSimulatorPage({
    super.key,
    this.simulator = ScreenFactory.fireSimulatorCubit,
  });
  final FireSimulatorCubit Function() simulator;

  @override
  Widget build(BuildContext context) {
    final state = context.select(
      (PortfolioFeed b) => (
        readInProgress: b.state.readInProgress,
        status: b.state.status,
        readFailed: b.state.readFailed,
        summary: b.state.summary,
        snapshot: b.state.snapshot,
        ownerId: b.state.ownerId,
      ),
    );
    final busy =
        state.readInProgress ||
        {
          PortfolioLoadStatus.initial,
          PortfolioLoadStatus.loading,
          PortfolioLoadStatus.refreshing,
        }.contains(state.status);
    final failed =
        state.readFailed || state.status == PortfolioLoadStatus.failure;
    final empty = state.summary == null && state.snapshot.assets.isEmpty;
    if (empty && failed) {
      return CntPageScaffold(
        status: CntPageStatus.error,
        body: const [],
        error: CntLoadFailure(
          subject: 'a carteira',
          size: CntStateSize.page,
          cause: ConnectionScope.offlineOf(context)
              ? 'Você está sem conexão.'
              : null,
          onRetry: () => context.read<PortfolioRefresh>().retry(
            context.read<PortfolioFeed>().state,
          ),
        ),
      );
    }
    final settings = context.settings;
    final goal = state.snapshot.fire.goalOr(FireGoal.initial(settings));
    final balance =
        (state.summary?.totalBalanceBrl ??
                state.snapshot.assets.fold<double>(
                  0,
                  (sum, a) => sum + a.balanceBrl,
                ))
            .clamp(0.0, double.infinity)
            .toDouble();
    return BlocProvider<FireSimulatorCubit>(
      key: ValueKey((state.ownerId, empty && busy)),
      create: (_) => simulator()
        ..start(
          balance,
          goal,
          wallet: state.snapshot,
          contribution: settings.fireContribution,
          realReturnPct: settings.fireRealReturnPct,
        ),
      child: _FireSimulatorView(
        snapshot: state.snapshot,
        ownerId: state.ownerId,
        balance: balance,
        goal: goal,
        loading: empty && busy,
        reached:
            !busy &&
            !failed &&
            goal.revision != null &&
            balance >= goal.capital,
        refreshing: busy && !failed,
        failed: failed,
      ),
    );
  }
}

/// A rolagem da tela, com as margens do sistema. [notice] entra no topo.
class _FireFrame extends StatelessWidget {
  const _FireFrame({required this.child, this.notice});

  final Widget child;
  final Widget? notice;

  @override
  Widget build(BuildContext context) {
    final margin = CntPageScaffold.marginFor(MediaQuery.sizeOf(context).width);
    final gap = context.cntDensity.sectionGap;
    return CustomScrollView(
      slivers: [
        if (notice case final notice?)
          CntNoticeSliver(
            padding: EdgeInsets.fromLTRB(margin, gap, margin, 0),
            child: notice,
          ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: margin, vertical: gap),
          sliver: SliverToBoxAdapter(child: child),
        ),
      ],
    );
  }
}

class _FireSimulatorView extends StatefulWidget {
  const _FireSimulatorView({
    required this.snapshot,
    required this.ownerId,
    required this.balance,
    required this.goal,
    required this.loading,
    required this.reached,
    required this.refreshing,
    required this.failed,
  });

  final PortfolioSnapshot snapshot;
  final String? ownerId;
  final double balance;
  final FireGoal goal;
  final bool loading;

  /// A carteira real já alcança a meta confirmada.
  final bool reached;
  final bool refreshing;

  /// A última leitura falhou, e o que se vê é a carteira de antes.
  final bool failed;

  @override
  State<_FireSimulatorView> createState() => _FireSimulatorViewState();
}

class _FireSimulatorViewState extends State<_FireSimulatorView> {
  late _FireDraft _draft;
  int _years = 30;
  bool _manual = false, _compareScenarios = true;

  /// Lado a lado ou empilhados, os dois mantêm o estado ao mudar a janela.
  final _controlsKey = GlobalKey(), _projectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final initial = context.read<FireSimulatorCubit>().state;
    _draft = _FireDraft(
      currentBalanceBrl: initial.currentBalanceBrl,
      monthlyContributionBrl: initial.monthlyContributionBrl,
      targetMonthlyIncomeBrl: initial.targetMonthlyIncomeBrl,
      expectedRealReturnPct: initial.expectedRealReturnPct,
      swrPct: initial.swrPct,
    );
    _celebrate();
  }

  @override
  void didUpdateWidget(_FireSimulatorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reached && !oldWidget.reached) _celebrate();
    if (oldWidget.snapshot != widget.snapshot) {
      context.read<FireSimulatorCubit>().update(wallet: widget.snapshot);
    }
    final updateGoal =
        oldWidget.goal.revision != widget.goal.revision &&
        _draft.targetMonthlyIncomeBrl == oldWidget.goal.income &&
        _draft.swrPct == oldWidget.goal.swr;
    if (!updateGoal && (_manual || oldWidget.balance == widget.balance)) return;
    _draft = _draft.copyWith(
      currentBalanceBrl: _manual ? null : widget.balance,
      targetMonthlyIncomeBrl: updateGoal ? widget.goal.income : null,
      swrPct: updateGoal ? widget.goal.swr : null,
    );
    _commitToCubit();
  }

  /// Uma vez por meta confirmada, e só com o saldo real: a simulação não conta.
  void _celebrate() {
    if (!widget.reached) return;
    final preferences = ScreenFactory.devicePreferences();
    if (preferences == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showCntMoment(
        context,
        preferences: preferences,
        event: 'independencia/${widget.ownerId}/${widget.goal.revision}',
        title: 'Você alcançou sua meta de independência',
        message: 'Sua carteira já chega ao patrimônio alvo.',
      );
    });
  }

  void _commitToCubit() => context.read<FireSimulatorCubit>().update(
    currentBalanceBrl: _draft.currentBalanceBrl,
    monthlyContributionBrl: _draft.monthlyContributionBrl,
    targetMonthlyIncomeBrl: _draft.targetMonthlyIncomeBrl,
    expectedRealReturnPct: _draft.expectedRealReturnPct,
    swrPct: _draft.swrPct,
    horizonYears: _years,
  );

  void _apply(_FireDraft next) {
    setState(() => _draft = next);
    _commitToCubit();
  }

  void _restore() {
    final settings = context.settingsNow;
    _manual = false;
    _years = 30;
    _compareScenarios = true;
    _apply(
      _FireDraft(
        currentBalanceBrl: widget.balance,
        monthlyContributionBrl: settings.fireContribution,
        targetMonthlyIncomeBrl: widget.goal.income,
        expectedRealReturnPct: settings.fireRealReturnPct,
        swrPct: widget.goal.swr,
      ),
    );
  }

  Future<void> _editAmounts() async {
    final form = GlobalKey<_FireAmountsFormState>();
    final unsaved = ValueNotifier(false);
    final amounts = await showCntRightDrawer<_FireAmounts>(
      context: context,
      title: 'Editar valores',
      subtitle: 'Mudar os números aqui não altera sua meta.',
      body: _FireAmountsForm(
        key: form,
        unsaved: unsaved,
        initial: (
          balance: _draft.currentBalanceBrl,
          contribution: _draft.monthlyContributionBrl,
          income: _draft.targetMonthlyIncomeBrl,
        ),
      ),
      unsaved: unsaved,
      footer: CntButton(
        label: 'Simular',
        expand: true,
        onPressed: () => form.currentState?.submit(),
      ),
    );
    if (!mounted || amounts == null) return;
    // O campo tem duas casas. O saldo só vira simulado quando muda de verdade.
    final changed =
        amounts.balance !=
        double.parse(_draft.currentBalanceBrl.toStringAsFixed(2));
    if (changed) _manual = amounts.balance != widget.balance;
    _apply(
      _draft.copyWith(
        currentBalanceBrl: changed ? amounts.balance : null,
        monthlyContributionBrl: amounts.contribution,
        targetMonthlyIncomeBrl: amounts.income,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final masked = context.select<PrivacyCubit, bool>((p) => p.state);
    final loading = widget.loading;
    final simulation = context.watch<FireSimulatorCubit>().state;
    final outcome = _FireOutcome.of(
      simulation,
      now: clock.now(),
      simulated: _manual,
    );

    final paths = CntPathList.optional(context, [
      ?incomeStepPath(CntJourneySignals.missingToNextStepOf(context)),
    ]);

    final controls = _FireControls(
      key: _controlsKey,
      draft: _draft,
      manual: _manual,
      compare: _compareScenarios,
      loading: loading,
      masked: masked,
      onChanged: _apply,
      onCompare: (value) => setState(() => _compareScenarios = value),
      onEdit: _editAmounts,
      onRestore: _restore,
    );
    final projection = _FireProjection(
      key: _projectionKey,
      outcome: outcome,
      years: _years,
      loading: loading,
      masked: masked,
      compare: _compareScenarios,
      onYears: (value) {
        _years = value;
        _apply(_draft);
      },
    );
    final inShell = context.findAncestorWidgetOfExactType<AppShell>() != null;
    final blocks = {
      if (paths != null && !loading)
        FireBlock.paths: CntReadingWidth(child: paths),
      FireBlock.simulation: _FireSimulation(
        controls: controls,
        projection: projection,
      ),
      FireBlock.outcome: CntFlowGrid(
        minItemWidth: CntChartTheme.wideWidth,
        maxColumns: 2,
        children: [
          // Os dois são curtos: juntos, dividem a linha com o gráfico.
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: context.cntDensity.sectionGap,
            children: [
              _FireResult(outcome: outcome, loading: loading),
              _FireIncome(widget.snapshot.fire?.income, loading: loading),
            ],
          ),
          _FireComposition(outcome: outcome, loading: loading, masked: masked),
        ],
      ),
      FireBlock.magicNumber: _FireMagicNumbers(
        simulation.magicNumbers,
        loading: loading,
        masked: masked,
      ),
    };

    return CntArrangeHost(
      surface: fireSurface,
      child: _FireFrame(
        notice: PortfolioReadNotice(failed: widget.failed),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CntArrangeInert(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Na moldura, o título e a volta já estão no cabeçalho.
                  if (!inShell) ...[
                    const CntPortfolioBackLinks(),
                    const SizedBox(height: CntSpace.x3),
                    Semantics(
                      header: true,
                      child: Text(
                        CntTerm.independenciaFinanceira.label,
                        style: context.cntText.pageTitle,
                      ),
                    ),
                    const SizedBox(height: CntSpace.x6),
                  ],
                  if (widget.refreshing) const CntRefreshMark(),
                  FireAnswerPanel(loading ? null : outcome.answer),
                  const SizedBox(height: CntSpace.x4),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: CntSpace.x3,
                    runSpacing: CntSpace.x2,
                    children: [
                      CntBadge(
                        loading
                            ? 'Consultando a carteira'
                            : widget.goal.revision == null
                            ? 'Meta inicial sugerida'
                            : 'Meta de renda',
                        icon: LucideIcons.target,
                      ),
                      Text(
                        'Valores de hoje, descontada a inflação. A simulação não altera sua meta.',
                        style: context.cntText.label,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: CntSpace.x6),
            FireKpiStrip(years: _years, data: loading ? null : outcome.kpis),
            _FireBlocks(blocks),
          ],
        ),
      ),
    );
  }
}

/// Os blocos abaixo dos indicadores.
class _FireBlocks extends StatelessWidget {
  const _FireBlocks(this.blocks);

  final Map<String, Widget> blocks;

  @override
  Widget build(BuildContext context) {
    final first = context
        .arranged(fireSurface)
        .visible(blocks.keys.toSet())
        .firstOrNull;
    return Padding(
      // Os caminhos, sem linha acima, ficam mais perto dos indicadores.
      padding: EdgeInsets.only(
        top: first == FireBlock.paths
            ? CntSpace.x6
            : context.cntDensity.sectionGap,
      ),
      child: CntArrangeBlocks(
        surface: fireSurface,
        blocks: {
          for (final MapEntry(:key, :value) in blocks.entries)
            key: _FireSection(
              ruled: key != FireBlock.paths,
              first: key == first,
              child: value,
            ),
        },
      ),
    );
  }
}

/// Um bloco da tela, com a linha que o separa do anterior. Entre dois blocos há
/// sempre [CntSpace.x8], em qualquer densidade. Os caminhos não têm linha.
class _FireSection extends StatelessWidget {
  const _FireSection({
    required this.ruled,
    required this.first,
    required this.child,
  });

  final bool ruled, first;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final above = context.cntDensity.sectionGap;
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: ruled || !first ? CntSpace.x8 - above : 0,
          ),
          child: child,
        ),
        if (ruled)
          Positioned(
            top: (CntSpace.x8 - CntStroke.hairline) / 2 - above,
            left: 0,
            right: 0,
            child: const CntDivider(),
          ),
      ],
    );
  }
}

/// Os parâmetros ao lado da projeção ou, sem espaço, acima dela.
class _FireSimulation extends StatelessWidget {
  const _FireSimulation({required this.controls, required this.projection});
  final Widget controls, projection;

  /// A área da tela, com as margens, em que os dois dividem a linha.
  static const _wide = 1040.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final margins =
          2 * CntPageScaffold.marginFor(MediaQuery.sizeOf(context).width);
      final wide =
          box.maxWidth + margins >=
          MediaQuery.textScalerOf(context).scale(_wide);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: wide
            ? [
                CntEqualHeightRow(
                  gap: CntSpace.x6,
                  flexes: const [4, 8],
                  children: [controls, projection],
                ),
              ]
            : [controls, const SizedBox(height: CntSpace.x6), projection],
      );
    },
  );
}

/// O que a simulação responde, escrito para as regiões da tela. As contas vêm
/// prontas em [FireSimulatorState].
class _FireOutcome {
  const _FireOutcome._({
    required this.answer,
    required this.kpis,
    required this.points,
    required this.neededBrl,
    required this.scenarios,
    required this.startBrl,
    required this.investedBrl,
    required this.yieldBrl,
    required this.lastYear,
  });

  factory _FireOutcome.of(
    FireSimulatorState simulation, {
    required DateTime now,
    required bool simulated,
  }) {
    final FireSimulatorState(projection: result, :summary) = simulation;
    final end = result.trajectory.last;
    final years = end.year;
    final rate = simulation.expectedRealReturnPct;
    final base = result.yearsToFireBase, best = result.yearsToFireOptimistic;
    return _FireOutcome._(
      answer: FireAnswer(
        contributionBrl: simulation.monthlyContributionBrl,
        neededBrl: result.fireNumberBrl,
        balanceBrl: simulation.currentBalanceBrl,
        progressPct: result.currentProgressPct,
        years: base,
        horizonYears: years,
        realReturnPct: rate,
        withdrawalPct: simulation.swrPct,
        now: now,
        simulatedBalance: simulated,
      ),
      kpis: (
        fireNumberBrl: result.fireNumberBrl,
        progressPct: result.currentProgressPct,
        optimisticMonth: FireAnswer.month(best, now),
        optimisticTimeLabel: FireAnswer.span(best, years),
        finalMonthlyIncome: summary.finalMonthlyIncomeBrl,
      ),
      points: [
        for (final point in result.trajectory)
          FireChartPoint(
            yearLabel: '${now.year + point.year}',
            baseBrl: point.baseBrl,
            conservativeBrl: point.conservativeBrl,
            optimisticBrl: point.optimisticBrl,
          ),
      ],
      neededBrl: result.fireNumberBrl,
      scenarios: [
        for (final (name, rate, balance, span) in [
          (
            'Conservador',
            summary.conservativeRatePct,
            end.conservativeBrl,
            result.yearsToFireConservative,
          ),
          ('Base', rate, end.baseBrl, base),
          ('Otimista', summary.optimisticRatePct, end.optimisticBrl, best),
        ])
          (
            name: name,
            rate: '${CntFormat.percent(rate, decimals: 1)} ao ano',
            balanceBrl: balance,
            deadline: FireAnswer.deadline(span, now, years),
          ),
      ],
      startBrl: simulation.currentBalanceBrl,
      investedBrl: summary.investedBrl,
      yieldBrl: summary.yieldBrl,
      lastYear: now.year + years,
    );
  }

  final FireAnswer answer;
  final FireKpis kpis;
  final List<FireChartPoint> points;
  final double neededBrl, startBrl, investedBrl, yieldBrl;
  final List<({String name, String rate, double balanceBrl, String deadline})>
  scenarios;
  final int lastYear;
}

class _FireDraft {
  const _FireDraft({
    required this.currentBalanceBrl,
    required this.monthlyContributionBrl,
    required this.targetMonthlyIncomeBrl,
    required this.expectedRealReturnPct,
    required this.swrPct,
  });

  final double currentBalanceBrl;
  final double monthlyContributionBrl;
  final double targetMonthlyIncomeBrl;
  final double expectedRealReturnPct;
  final double swrPct;

  _FireDraft copyWith({
    double? currentBalanceBrl,
    double? monthlyContributionBrl,
    double? targetMonthlyIncomeBrl,
    double? expectedRealReturnPct,
    double? swrPct,
  }) {
    return _FireDraft(
      currentBalanceBrl: currentBalanceBrl ?? this.currentBalanceBrl,
      monthlyContributionBrl:
          monthlyContributionBrl ?? this.monthlyContributionBrl,
      targetMonthlyIncomeBrl:
          targetMonthlyIncomeBrl ?? this.targetMonthlyIncomeBrl,
      expectedRealReturnPct:
          expectedRealReturnPct ?? this.expectedRealReturnPct,
      swrPct: swrPct ?? this.swrPct,
    );
  }
}

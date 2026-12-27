import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/fire_answer.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_portfolio_back_links.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/overview_targets.dart'
    show parseContribution;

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

/// Interactive FIRE Simulator (`fire`) aligned 1:1 with `FireSimulatorView.tsx` (Onda 4):
/// - Lei P4 (Sliders 60 FPS): local `ValueNotifier<_FireDraft>` in `Slider.onChanged`
///   with pure in-memory projection + `Duration.zero` chart, committing to Cubit on `onChangeEnd`
/// - Responsive 2–3 column grid for Número Mágico (Efeito Bola de Neve) on desktop/tablet
class FireSimulatorPage extends StatelessWidget {
  const FireSimulatorPage({
    super.key,
    this.projection = ScreenFactory.fireProjectionService,
  });
  final FireProjectionService Function() projection;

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
    final failure = CntLoadFailure(
      subject: 'a carteira',
      stale: !empty,
      onRetry: () => context.read<PortfolioRefresh>().retry(
        context.read<PortfolioFeed>().state,
      ),
    );
    if (empty && failed) {
      return SingleChildScrollView(
        child: Padding(padding: const EdgeInsets.all(16), child: failure),
      );
    }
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
      create: (_) =>
          ScreenFactory.fireSimulatorCubit()
            ..start(balance, state.snapshot.fire.effectiveGoal),
      child: _FireSimulatorView(
        projection,
        balance,
        state.snapshot.fire.effectiveGoal,
        empty && busy,
        failed
            ? failure
            : busy
            ? const CntRefreshMark()
            : null,
      ),
    );
  }
}

class FireKpiStrip extends StatelessWidget {
  const FireKpiStrip({super.key, this.data, this.years = 30});
  final int years;
  final ({
    double fireNumberBrl,
    double progressPct,
    String baseTimeLabel,
    String optimisticTimeLabel,
    String? baseMonth,
    String? optimisticMonth,
    double finalMonthlyIncome,
  })?
  data;
  @override
  Widget build(BuildContext context) {
    final data = this.data;
    Widget arrival(String? month, String otherwise) => month == null
        ? Text(otherwise)
        : CntMaskedValue('Em $month', placeholder: 'Data oculta');

    final cards = [
      CntMetric(
        label: CntTerm.valorNecessario.label,
        term: CntTerm.valorNecessario,
        tone: CntCardTone.featured,
        value: data == null
            ? null
            : CntMaskedValue(AppFormatters.brl(data.fireNumberBrl)),
        caption: data == null
            ? null
            : CntMaskedValue(
                'Você já tem ${CntFormat.percent(data.progressPct, decimals: 1)}',
                placeholder: 'Você já tem •••%',
                maxLines: 2,
                overflow: TextOverflow.visible,
              ),
      ),
      CntMetric(
        label: CntTerm.prazoIndependencia.label,
        term: CntTerm.prazoIndependencia,
        value: data == null ? null : _FireDeadline(data.baseTimeLabel),
        caption: arrival(
          data?.baseMonth,
          'Com o aporte e o retorno escolhidos',
        ),
      ),
      CntMetric(
        label: 'No cenário otimista',
        term: CntTerm.cenarios,
        value: data == null ? null : _FireDeadline(data.optimisticTimeLabel),
        caption: arrival(
          data?.optimisticMonth,
          'Retorno 2 pontos maior por ano',
        ),
      ),
      CntMetric(
        label: 'Renda possível em $years anos',
        term: CntTerm.rendaPossivel,
        value: data == null
            ? null
            : CntMaskedValue(
                '${AppFormatters.brl(data.finalMonthlyIncome)}/mês',
                placeholder: 'R\$ •••/mês',
              ),
        caption: const Text('No cenário base, em valores de hoje'),
      ),
    ];

    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        return CntMetricGrid(
          minWidth: width >= 992 ? 240 : (width / 2 - 10).clamp(144, 490),
          children: cards,
        );
      },
    );
  }
}

class _FireSimulatorView extends StatefulWidget {
  final FireProjectionService Function() projection;
  const _FireSimulatorView(
    this.projection,
    this.balance,
    this.goal,
    this.loading,
    this.notice,
  );
  final bool loading;
  final FireGoal goal;
  final double balance;
  final Widget? notice;

  @override
  State<_FireSimulatorView> createState() => _FireSimulatorViewState();
}

class _FireSimulatorViewState extends State<_FireSimulatorView> {
  late final FireProjectionService _projectionService = widget.projection();
  late final ValueNotifier<_FireDraft> _draftNotifier;
  final _amountFocus = List.generate(3, (_) => FocusNode());
  int _years = 30;
  bool _manual = false;
  @override
  void didUpdateWidget(_FireSimulatorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final draft = _draftNotifier.value;
    final updateGoal =
        oldWidget.goal.revision != widget.goal.revision &&
        draft.targetMonthlyIncomeBrl == oldWidget.goal.income &&
        draft.swrPct == oldWidget.goal.swr;
    if (updateGoal || (!_manual && oldWidget.balance != widget.balance)) {
      final next = _draftNotifier.value.copyWith(
        currentBalanceBrl: _manual ? draft.currentBalanceBrl : widget.balance,
        targetMonthlyIncomeBrl: updateGoal ? widget.goal.income : null,
        swrPct: updateGoal ? widget.goal.swr : null,
      );
      _draftNotifier.value = next;
      _commitToCubit(next);
    }
  }

  bool _compareScenarios = true;

  @override
  void initState() {
    super.initState();
    final initial = context.read<FireSimulatorCubit>().state;
    _draftNotifier = ValueNotifier<_FireDraft>(
      _FireDraft(
        currentBalanceBrl: initial.currentBalanceBrl,
        monthlyContributionBrl: initial.monthlyContributionBrl,
        targetMonthlyIncomeBrl: initial.targetMonthlyIncomeBrl,
        expectedRealReturnPct: initial.expectedRealReturnPct,
        swrPct: initial.swrPct,
      ),
    );
  }

  @override
  void dispose() {
    for (final node in _amountFocus) {
      node.dispose();
    }
    _draftNotifier.dispose();
    super.dispose();
  }

  void _commitToCubit(_FireDraft d) {
    context.read<FireSimulatorCubit>().update(
      currentBalanceBrl: d.currentBalanceBrl,
      monthlyContributionBrl: d.monthlyContributionBrl,
      targetMonthlyIncomeBrl: d.targetMonthlyIncomeBrl,
      expectedRealReturnPct: d.expectedRealReturnPct,
      swrPct: d.swrPct,
      horizonYears: _years,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final isMasked = context.select<PrivacyCubit, bool>((p) => p.state);
    final snapshot = context.select<PortfolioFeed, PortfolioSnapshot>(
      (b) => b.state.snapshot,
    );
    final goal = snapshot.fire.effectiveGoal;
    final income = snapshot.fire?.income;
    final origins = income?.origins;
    final fx = income?.fxReferences;
    final taxCount = income?.estimatedTaxCount;
    String? amount(double? value) =>
        value == null ? null : AppFormatters.brl(value);
    final received = amount(income?.receivedBrl);
    final announced = amount(income?.announcedBrl);
    const magic = MagicNumberService();
    final magicAssets = snapshot.assets
        .where((a) => magic.isEligible(a, snapshot.transactions))
        .toList(growable: false);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width >= MediaQuery.textScalerOf(context).scale(1040);
        final scenarioSource = widget.loading
            ? 'Consultando a carteira'
            : goal.revision == null
            ? 'Meta inicial sugerida'
            : 'Sua meta de renda';
        final pad = width >= 680 ? 24.0 : 16.0;

        return SingleChildScrollView(
          padding: EdgeInsets.all(pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (context.findAncestorWidgetOfExactType<AppShell>() ==
                  null) ...[
                const CntPortfolioBackLinks(),
                const SizedBox(height: 12),
              ],
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                spacing: 16,
                runSpacing: 10,
                children: [
                  Text('Independência financeira', style: t.pageTitle),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.target,
                        size: 16,
                        color: context.cnt.primary,
                      ),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(scenarioSource, style: t.labelSemiBold),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Valores de hoje, já descontada a inflação. Mudar os números aqui não altera sua meta.',
                style: t.label,
              ),
              const SizedBox(height: 12),
              if (widget.notice != null) widget.notice!,
              const SizedBox(height: 12),
              // Reactive 60 FPS section driven purely by local ValueNotifier (Lei P4)
              ValueListenableBuilder<_FireDraft>(
                valueListenable: _draftNotifier,
                builder: (context, draft, _) {
                  final proj = _projectionService.project(
                    currentBalanceBrl: draft.currentBalanceBrl,
                    monthlyContributionBrl: draft.monthlyContributionBrl,
                    targetMonthlyIncomeBrl: draft.targetMonthlyIncomeBrl,
                    expectedRealReturnPct: draft.expectedRealReturnPct,
                    swrPct: draft.swrPct,
                    horizonYears: _years,
                  );

                  final now = DateTime.now();
                  String fmtYears(double? years) =>
                      FireAnswer.deadline(years, now, _years);
                  final chartPoints = [
                    for (final pt in proj.trajectory)
                      FireChartPoint(
                        yearLabel: '${now.year + pt.year}',
                        baseBrl: pt.baseBrl,
                        conservativeBrl: pt.conservativeBrl,
                        optimisticBrl: pt.optimisticBrl,
                      ),
                  ];

                  final finalBalance = proj.trajectory.isNotEmpty
                      ? proj.trajectory.last.baseBrl
                      : 0.0;
                  final finalMonthlyIncome =
                      finalBalance * (draft.swrPct / 100) / 12;

                  final invested = draft.monthlyContributionBrl * 12 * _years;
                  final end = proj.trajectory.last;
                  final rate = draft.expectedRealReturnPct;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FireAnswerPanel(
                        widget.loading
                            ? null
                            : FireAnswer(
                                contributionBrl: draft.monthlyContributionBrl,
                                neededBrl: proj.fireNumberBrl,
                                balanceBrl: draft.currentBalanceBrl,
                                progressPct: proj.currentProgressPct,
                                years: proj.yearsToFireBase,
                                horizonYears: _years,
                                realReturnPct: draft.expectedRealReturnPct,
                                withdrawalPct: draft.swrPct,
                                now: now,
                                simulatedBalance: _manual,
                              ),
                      ),
                      const SizedBox(height: 24),
                      FireKpiStrip(
                        years: _years,
                        data: widget.loading
                            ? null
                            : (
                                fireNumberBrl: proj.fireNumberBrl,
                                progressPct: proj.currentProgressPct,
                                baseMonth: FireAnswer.month(
                                  proj.yearsToFireBase,
                                  now,
                                ),
                                optimisticMonth: FireAnswer.month(
                                  proj.yearsToFireOptimistic,
                                  now,
                                ),
                                baseTimeLabel: FireAnswer.span(
                                  proj.yearsToFireBase,
                                  _years,
                                ),
                                optimisticTimeLabel: FireAnswer.span(
                                  proj.yearsToFireOptimistic,
                                  _years,
                                ),
                                finalMonthlyIncome: finalMonthlyIncome,
                              ),
                      ),
                      Divider(height: 40, color: context.cnt.borderSubtle),
                      if (isDesktop)
                        CntEqualHeightRow(
                          gap: 36,
                          flexes: const [4, 7],
                          children: [
                            _buildControlsCard(context, draft),
                            _buildProjectionChartCard(
                              context,
                              chartPoints: chartPoints,
                              fireTargetBrl: proj.fireNumberBrl,
                              isMasked: isMasked,
                            ),
                          ],
                        )
                      else ...[
                        _buildControlsCard(context, draft),
                        const SizedBox(height: 24),
                        _buildProjectionChartCard(
                          context,
                          chartPoints: chartPoints,
                          fireTargetBrl: proj.fireNumberBrl,
                          isMasked: isMasked,
                        ),
                      ],
                      if (!widget.loading)
                        Divider(height: 42, color: context.cnt.borderSubtle),
                      if (!widget.loading)
                        CntSectionCard(
                          embedded: true,
                          title: 'Resultado em ${now.year + _years}',
                          subtitle:
                              'Estimativa com o aporte e o retorno escolhidos.',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (width >=
                                  740 *
                                      MediaQuery.textScalerOf(context).scale(1))
                                const CntTableHeader(
                                  inset: 8,
                                  child: Row(
                                    children: [
                                      Expanded(child: Text('Cenário')),
                                      Expanded(
                                        child: Text(
                                          'Saldo projetado',
                                          textAlign: TextAlign.end,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          'Prazo',
                                          textAlign: TextAlign.end,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              for (final row in [
                                (
                                  'Conservador',
                                  rate - 2,
                                  end.conservativeBrl,
                                  proj.yearsToFireConservative,
                                ),
                                (
                                  'Base',
                                  rate,
                                  end.baseBrl,
                                  proj.yearsToFireBase,
                                ),
                                (
                                  'Otimista',
                                  rate + 2,
                                  end.optimisticBrl,
                                  proj.yearsToFireOptimistic,
                                ),
                              ]) ...[
                                CntDataRow(
                                  inset: 8,
                                  child: _scenarioRow(
                                    context,
                                    width,
                                    row.$1,
                                    '${CntFormat.percent(row.$2, decimals: 1)} ao ano',
                                    AppFormatters.brl(row.$3),
                                    fmtYears(row.$4),
                                  ),
                                ),
                              ],
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  icon: const Icon(
                                    LucideIcons.circleQuestionMark,
                                    size: 16,
                                  ),
                                  label: const Text('O que muda nos cenários'),
                                  onPressed: () => showCntTermHelp(
                                    context,
                                    CntTerm.cenarios,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'De onde vem o saldo no cenário base',
                                style: t.bodySemiBold,
                              ),
                              for (final item in [
                                ('Saldo inicial', draft.currentBalanceBrl),
                                ('Aportes', invested),
                                (
                                  'Rendimento',
                                  finalBalance -
                                      invested -
                                      draft.currentBalanceBrl,
                                ),
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    spacing: 12,
                                    children: [
                                      Text(item.$1, style: t.label),
                                      CntMaskedValue(
                                        AppFormatters.brl(item.$2),
                                        style: t.labelSemiBold,
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 12),
                              TextButton.icon(
                                icon: const Icon(LucideIcons.info, size: 16),
                                label: const Text('Premissas do cálculo'),
                                onPressed: () => showCntRightDrawer<void>(
                                  context: context,
                                  title: 'Premissas do cálculo',
                                  body: Text(
                                    'Valor necessário = renda mensal × 12 ÷ retirada por ano. A renda possível aplica a mesma retirada ao saldo final e divide por 12.\n\nOs valores são de hoje. O retorno anual acima da inflação vira uma taxa mensal equivalente. O aporte entra no fim de cada mês. O gráfico mostra um ponto por ano e o prazo é calculado mês a mês.\n\nOs cenários variam o retorno em 2 pontos percentuais. O saldo continua crescendo depois de alcançar o valor necessário. Não há saques, impostos, custos ou variação das taxas ao longo do tempo. A simulação não garante renda nem mede a duração do patrimônio após as retiradas.',
                                    style: t.label,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
              if (!widget.loading)
                Divider(height: 42, color: context.cnt.borderSubtle),
              if (!widget.loading)
                CntSectionCard(
                  embedded: true,
                  title: 'Renda da carteira',
                  subtitle: received == null && announced == null
                      ? 'Proventos indisponíveis'
                      : income?.complete != true ||
                            received == null ||
                            announced == null
                      ? 'Estimado · cobertura parcial'
                      : taxCount != null && taxCount > 0
                      ? 'Estimado · impostos previstos'
                      : 'Cobertura completa',
                  child: isMasked
                      ? const Text('Valores ocultos')
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CntMetricGrid(
                              minWidth: 180,
                              children: [
                                for (final item in [
                                  ('Recebido em 12 meses', received),
                                  ('Anunciado a receber', announced),
                                ])
                                  CntMetric(
                                    tone: CntCardTone.inset,
                                    label: item.$1,
                                    value: Text(item.$2 ?? 'Indisponível'),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (income != null)
                              TextButton(
                                onPressed: () => showCntRightDrawer<void>(
                                  context: context,
                                  title: 'Detalhes dos proventos',
                                  body: Text(
                                    [
                                      if (income.fromExclusive != null &&
                                          income.through != null)
                                        "${income.fromExclusive} a ${income.through}",
                                      if (origins != null && origins.isNotEmpty)
                                        "Fontes · ${origins.join(', ')}",
                                      if (income.unresolved != null)
                                        "Pendências · ${income.unresolved}",
                                      if (taxCount != null)
                                        'Imposto estimado em $taxCount parcelas',
                                      if (fx != null)
                                        for (final ref in fx) 'Câmbio · $ref',
                                      'Os valores anunciados são separados dos recebidos.',
                                    ].join('\n'),
                                    style: t.label,
                                  ),
                                ),
                                child: const Text('Detalhes dos proventos'),
                              ),
                            const Text(
                              'O histórico considera o direito de cada pagamento. Valores anunciados não entram no saldo inicial.',
                            ),
                          ],
                        ),
                ),
              if (!widget.loading)
                Divider(height: 42, color: context.cnt.borderSubtle),
              if (!widget.loading)
                CntSectionCard(
                  embedded: true,
                  title: CntTerm.cotasMaisUma.label,
                  action: const CntTermHelpButton(CntTerm.cotasMaisUma),
                  child: isMasked
                      ? const Text('Valores ocultos')
                      : magicAssets.isEmpty
                      ? Text(
                          'Faltam ativos com proventos. O cálculo precisa de um histórico de pagamento ou do rendimento em 12 meses.',
                          style: t.label,
                        )
                      : _buildMagicNumberGrid(
                          context,
                          magicAssets: magicAssets,
                          transactions: snapshot.transactions,
                          columns: width >= 1200 ? 3 : (width >= 700 ? 2 : 1),
                        ),
                ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMagicNumberGrid(
    BuildContext context, {
    required List<PortfolioAssetEntity> magicAssets,
    required List<PortfolioTransactionEntity> transactions,
    required int columns,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    const magic = MagicNumberService();

    Widget buildCard(PortfolioAssetEntity a) {
      final magicUnits = magic.magicUnits(a, transactions);
      final unverified = magicUnits <= 0;
      final pct = magicUnits > 0
          ? (a.quantity / magicUnits * 100).clamp(0.0, 100.0)
          : 0.0;
      final classColor = c.assetClassColor(a.assetClass.label);

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.elevated,
          borderRadius: CntRadius.panels,
          border: c.highContrast ? Border.all(color: c.borderStrong) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CntAssetMonogram(
                  ticker: a.ticker,
                  brandCode: a.brandCode,
                  accentColor: classColor,
                  size: 32,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.ticker, style: t.bodySemiBold),
                      if (!unverified)
                        Text(
                          '${CntFormat.plural(a.quantity.floor(), 'cota', 'cotas')} de $magicUnits',
                          style: t.micro.copyWith(color: c.textSecondary),
                        ),
                      if (unverified)
                        Text(
                          'Falta o período dos proventos para calcular',
                          style: t.micro.copyWith(color: c.textSecondary),
                        ),
                    ],
                  ),
                ),
                if (!unverified)
                  Text(
                    CntFormat.percent(pct, decimals: 0),
                    style: t.tableValue.copyWith(
                      color: pct >= 100 ? c.positive : c.primary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (!unverified)
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: pct / 100,
                  minHeight: 5,
                  backgroundColor: c.card,
                  valueColor: AlwaysStoppedAnimation(
                    pct >= 100 ? c.positive : c.primary,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  unverified
                      ? 'Rendimento ou preço indisponível'
                      : 'Rende ${CntFormat.percent(a.dy12m!)} em 12 meses',
                  style: t.micro.copyWith(color: c.textSecondary),
                ),
                if (!unverified)
                  Text(
                    [
                      'Cerca de ${AppFormatters.brl(magic.monthlyIncomePerUnit(a, transactions) * a.quantity * 12)} por ano',
                      if (a.pricing?['asOf'] case final Object day)
                        'preço de ${CntFormat.dateBr(day)}',
                    ].join(' · '),
                    style: t.micro.copyWith(color: c.textSecondary),
                  ),
                CntPressable(
                  borderRadius: BorderRadius.circular(6),
                  haptic: CntHapticLevel.medium,
                  onTap: () => context.read<AssetDestinations>().compose(
                    context,
                    initialTicker: a.ticker,
                    initialAssetClass: a.assetClass,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: Text(
                      'Registrar compra',
                      style: t.micro.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (columns == 1) {
      return Column(
        children: [
          for (var i = 0; i < magicAssets.length; i++) ...[
            buildCard(magicAssets[i]),
            if (i < magicAssets.length - 1) const SizedBox(height: 10),
          ],
        ],
      );
    }

    return Column(
      children: [
        for (var i = 0; i < magicAssets.length; i += columns) ...[
          CntEqualHeightRow(
            gap: 12,
            children: [
              for (var col = 0; col < columns; col++)
                (i + col) < magicAssets.length
                    ? buildCard(magicAssets[i + col])
                    : const SizedBox.shrink(),
            ],
          ),
          if (i + columns < magicAssets.length) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _scenarioRow(
    BuildContext context,
    double width,
    String title,
    String rate,
    String balance,
    String deadline,
  ) {
    final t = context.cntText;
    final name = Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(title, style: t.bodySemiBold),
        Text(rate, style: t.label),
      ],
    );
    final value = CntMaskedValue(
      balance,
      style: t.tableValue,
      maxLines: null,
      overflow: TextOverflow.clip,
    );
    final date = _FireDeadline(deadline, style: t.label);
    if (width < 740 * MediaQuery.textScalerOf(context).scale(1)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          name,
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 10,
            runSpacing: 4,
            children: [value, date],
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: name),
        Expanded(
          child: Align(alignment: Alignment.centerRight, child: value),
        ),
        Expanded(
          child: Align(alignment: Alignment.centerRight, child: date),
        ),
      ],
    );
  }

  void _apply(_FireDraft next) {
    _draftNotifier.value = next;
    _commitToCubit(next);
  }

  Future<void> _editAmounts(_FireDraft d) async {
    final key = GlobalKey<FormState>();
    final fields = List.generate(
      _amountFocus.length,
      (_) => GlobalKey<FormFieldState<String>>(),
    );
    final amounts = [
      d.currentBalanceBrl,
      d.monthlyContributionBrl,
      d.targetMonthlyIncomeBrl,
    ];
    const labels = ['Saldo inicial', 'Aporte mensal', 'Renda mensal desejada'];
    final accepted = await showDialog<bool>(
      context: context,
      builder: (ctx) => CntActionDialog(
        icon: LucideIcons.slidersHorizontal,
        title: 'Editar valores',
        content: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: TextFormField(
                    key: fields[i],
                    focusNode: _amountFocus[i],
                    style: ctx.cntText.tableValue,
                    textInputAction: i == 2
                        ? TextInputAction.done
                        : TextInputAction.next,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    initialValue: amounts[i]
                        .toStringAsFixed(2)
                        .replaceAll('.', ','),
                    decoration: InputDecoration(
                      labelText: labels[i],
                      prefixText: 'R\$ ',
                      hintText: "0,00",
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (s) {
                      final value = parseContribution(s ?? '');
                      if (value == null || value < 0 || !value.isFinite) {
                        return 'Informe um valor válido';
                      }
                      if (i == 2 && value == 0) {
                        return 'A renda deve ser positiva';
                      }
                      return null;
                    },
                    onSaved: (s) => amounts[i] = parseContribution(s!)!,
                  ),
                ),
            ],
          ),
        ),
        primary: FilledButton(
          onPressed: () {
            if (!key.currentState!.validate()) {
              final index = fields.indexWhere(
                (field) => field.currentState!.hasError,
              );
              if (index != -1) focusInvalidField(_amountFocus[index]);
              return;
            }
            key.currentState!.save();
            Navigator.pop(ctx, true);
          },
          child: const Text('Simular'),
        ),
      ),
    );
    if (!mounted || accepted != true) return;
    final changed =
        amounts.first != double.parse(d.currentBalanceBrl.toStringAsFixed(2));
    if (changed) setState(() => _manual = amounts.first != widget.balance);
    _apply(
      _draftNotifier.value.copyWith(
        currentBalanceBrl: changed ? amounts.first : null,
        monthlyContributionBrl: amounts[1],
        targetMonthlyIncomeBrl: amounts[2],
      ),
    );
  }

  Widget _buildControlsCard(BuildContext context, _FireDraft draft) {
    final t = context.cntText;

    return CntSectionCard(
      embedded: true,
      title: 'Ajuste a simulação',
      subtitle: 'As mudanças valem só enquanto esta tela estiver aberta.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _manual ? 'Saldo simulado' : 'Saldo da carteira',
            style: t.label,
          ),
          if (widget.loading)
            const CntBone(.5, 20)
          else
            CntMaskedValue(
              AppFormatters.brl(draft.currentBalanceBrl),
              placeholder: 'R\$ •••',
              style: t.bodySemiBold,
            ),
          if (widget.loading) ...[
            for (final label in [
              if (!context.select((PrivacyCubit c) => c.state)) ...[
                'Aporte mensal',
                'Renda mensal desejada',
              ],
              'Retorno acima da inflação',
              'Retirada por ano',
            ]) ...[
              const SizedBox(height: 24),
              Text(label, style: t.label),
              const SizedBox(height: 12),
              const CntBone(1, 16),
            ],
          ] else ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!context.select((PrivacyCubit c) => c.state))
                  FilledButton.icon(
                    onPressed: () => _editAmounts(draft),
                    icon: const Icon(LucideIcons.pencil),
                    label: const Text('Editar valores'),
                  ),
                TextButton.icon(
                  icon: const Icon(LucideIcons.rotateCcw),
                  onPressed: () {
                    setState(() {
                      _manual = false;
                      _years = 30;
                      _compareScenarios = true;
                    });
                    _apply(
                      _FireDraft(
                        currentBalanceBrl: widget.balance,
                        monthlyContributionBrl: 3000,
                        targetMonthlyIncomeBrl: context
                            .read<PortfolioFeed>()
                            .state
                            .snapshot
                            .fire
                            .effectiveGoal
                            .income,
                        expectedRealReturnPct: 6.5,
                        swrPct: context
                            .read<PortfolioFeed>()
                            .state
                            .snapshot
                            .fire
                            .effectiveGoal
                            .swr,
                      ),
                    );
                  },
                  label: const Text('Restaurar padrões'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (!context.select((PrivacyCubit c) => c.state)) ...[
              _FireSliderControl(
                label: 'Aporte mensal',
                valueText: AppFormatters.brl(draft.monthlyContributionBrl),
                maskValue: true,
                min: 0,
                max: draft.monthlyContributionBrl > 30000
                    ? draft.monthlyContributionBrl
                    : 30000,
                divisions: 60,
                value: draft.monthlyContributionBrl,
                onChanged: (v) => _draftNotifier.value = draft.copyWith(
                  monthlyContributionBrl: v,
                ),
                onChangeEnd: (v) =>
                    _commitToCubit(draft.copyWith(monthlyContributionBrl: v)),
              ),
              _FireSliderControl(
                label: 'Renda mensal desejada',
                valueText: AppFormatters.brl(draft.targetMonthlyIncomeBrl),
                maskValue: true,
                min: draft.targetMonthlyIncomeBrl < 500
                    ? draft.targetMonthlyIncomeBrl
                    : 500,
                max: draft.targetMonthlyIncomeBrl > 40000
                    ? draft.targetMonthlyIncomeBrl
                    : 40000,
                divisions: 79,
                value: draft.targetMonthlyIncomeBrl,
                onChanged: (v) => _draftNotifier.value = draft.copyWith(
                  targetMonthlyIncomeBrl: v,
                ),
                onChangeEnd: (v) =>
                    _commitToCubit(draft.copyWith(targetMonthlyIncomeBrl: v)),
              ),
            ],
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final rate in [4.5, 6.5, 8.5])
                  CntFilterChip(
                    label: CntFormat.percent(rate, decimals: 1),
                    selected: draft.expectedRealReturnPct == rate,
                    onTap: () =>
                        _apply(draft.copyWith(expectedRealReturnPct: rate)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _FireSliderControl(
              label: CntTerm.retornoReal.label,
              term: CntTerm.retornoReal,
              valueText:
                  '${AppFormatters.percent(draft.expectedRealReturnPct, showPlusSign: false, decimals: 1)} ao ano',
              min: 0.0,
              max: 13.0,
              divisions: 26,
              value: draft.expectedRealReturnPct.clamp(0.0, 13.0),
              onChanged: (v) => _draftNotifier.value = draft.copyWith(
                expectedRealReturnPct: v,
              ),
              onChangeEnd: (v) =>
                  _commitToCubit(draft.copyWith(expectedRealReturnPct: v)),
            ),
            _FireSliderControl(
              label: CntTerm.retiradaAnual.label,
              term: CntTerm.retiradaAnual,
              valueText:
                  '${AppFormatters.percent(draft.swrPct, showPlusSign: false, decimals: 2)} ao ano',
              min: 3.0,
              max: 7.0,
              divisions: 16,
              value: draft.swrPct.clamp(3.0, 7.0),
              onChanged: (v) =>
                  _draftNotifier.value = draft.copyWith(swrPct: v),
              onChangeEnd: (v) => _commitToCubit(draft.copyWith(swrPct: v)),
            ),
            const SizedBox(height: 6),
            CntPreferenceSwitch(
              title: 'Mostrar os 3 cenários no gráfico',
              value: _compareScenarios,
              onChanged: (v) => setState(() => _compareScenarios = v),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProjectionChartCard(
    BuildContext context, {
    required List<FireChartPoint> chartPoints,
    required double fireTargetBrl,
    required bool isMasked,
  }) {
    return CntSectionCard(
      embedded: true,
      title: 'Projeção do patrimônio',
      subtitle: 'Escolha o prazo para comparar o saldo com o valor necessário.',
      child: Column(
        children: [
          CntSegmentedTabs<int>(
            selected: _years,
            expand: true,
            items: [
              for (final n in [10, 20, 30, 40]) (id: n, label: '$n anos'),
            ],
            onChanged: (v) {
              setState(() => _years = v);
              _commitToCubit(_draftNotifier.value);
            },
          ),
          const SizedBox(height: 12),
          if (widget.loading)
            CntAreaSkeleton.custom(
              label: 'Carregando projeção',
              child: CntBone(
                1,
                MediaQuery.sizeOf(context).width < 600 ? 230 : 310,
              ),
            )
          else if (isMasked)
            const Text(
              'Projeção protegida. Selecione “Mostrar valores” para ver o gráfico.',
            )
          else
            CntFireProjectionChart(
              key: ValueKey(_years),
              data: chartPoints,
              fireTargetBrl: fireTargetBrl,
              isMasked: isMasked,
              showScenarios: _compareScenarios,
              height: MediaQuery.sizeOf(context).width < 600 ? 230 : 310,
            ),
        ],
      ),
    );
  }
}

class _FireDeadline extends StatelessWidget {
  const _FireDeadline(this.value, {this.style});
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (!context.select((PrivacyCubit c) => c.state)) {
      return Text(value, style: style);
    }
    return Text(
      '••• anos',
      semanticsLabel: 'Prazo protegido',
      style: (style ?? DefaultTextStyle.of(context).style).copyWith(
        color: context.cnt.textSecondary,
      ),
    );
  }
}

class _FireSliderControl extends StatelessWidget {
  const _FireSliderControl({
    required this.label,
    required this.valueText,
    required this.min,
    required this.max,
    required this.divisions,
    required this.value,
    required this.onChanged,
    required this.onChangeEnd,
    this.maskValue = false,
    this.term,
  });

  final CntTerm? term;

  final String label;
  final String valueText;
  final bool maskValue;
  final double min;
  final double max;
  final int divisions;
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: term == null
                    ? Text(label, style: t.label)
                    : Align(
                        alignment: Alignment.centerLeft,
                        child: CntTermHelp(
                          term: term!,
                          child: CntTermLabel(label, style: t.label),
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              maskValue
                  ? CntMaskedValue(
                      valueText,
                      placeholder: 'R\$ •••',
                      style: t.labelSemiBold,
                    )
                  : Text(valueText, style: t.labelSemiBold),
            ],
          ),
          const SizedBox(height: 4),
          CntSlider(
            min: min,
            max: max,
            divisions: divisions,
            value: value,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ],
      ),
    );
  }
}

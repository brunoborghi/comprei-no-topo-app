import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_portfolio_back_links.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _FirePreset { conservador, base, otimista }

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
  const FireSimulatorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FireSimulatorCubit>(
      create: (context) {
        final cubit = getIt<FireSimulatorCubit>();
        final portfolio = context.read<PortfolioBloc>().state;
        final summaryBalance = portfolio.summary?.totalBalanceBrl;
        final snapshotBalance = portfolio.snapshot.assets.fold<double>(
          0,
          (sum, asset) => sum + asset.balanceBrl,
        );
        final balance = (summaryBalance != null && summaryBalance > 0)
            ? summaryBalance
            : snapshotBalance;
        if (balance > 0) {
          cubit.update(currentBalanceBrl: balance);
        }
        return cubit;
      },
      child: const _FireSimulatorView(),
    );
  }
}

class _FireSimulatorView extends StatefulWidget {
  const _FireSimulatorView();

  @override
  State<_FireSimulatorView> createState() => _FireSimulatorViewState();
}

class _FireSimulatorViewState extends State<_FireSimulatorView> {
  final FireProjectionService _projectionService =
      getIt<FireProjectionService>();
  late final ValueNotifier<_FireDraft> _draftNotifier;
  _FirePreset _preset = _FirePreset.base;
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
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final isMasked = context.select<PrivacyCubit, bool>((p) => p.state);
    final snapshot = context.select<PortfolioBloc, PortfolioSnapshot>(
      (b) => b.state.snapshot,
    );
    const magic = MagicNumberService();
    final magicAssets = snapshot.assets
        .where(
          (a) =>
              magic.isEligible(a, snapshot.transactions) &&
              magic.magicUnits(a, snapshot.transactions) > 0,
        )
        .toList(growable: false);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width >= 1040;
        final pad = width >= 680 ? 24.0 : 16.0;

        return SingleChildScrollView(
          padding: EdgeInsets.all(pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CntPortfolioBackLinks(),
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
                  );

                  final chartPoints = [
                    for (final pt in proj.trajectory)
                      FireChartPoint(
                        yearLabel: '${2026 + pt.year}',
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

                  String fmtYears(double? yrs) {
                    if (yrs == null) return '> 30 anos';
                    if (yrs <= 0) return 'Meta atingida!';
                    final whole = yrs.floor();
                    final months = ((yrs - whole) * 12).round();
                    return '${whole}a ${months}m (${2026 + whole})';
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildFireKpis(
                        context,
                        fireNumberBrl: proj.fireNumberBrl,
                        progressPct: proj.currentProgressPct,
                        baseTimeLabel: fmtYears(proj.yearsToFireBase),
                        optimisticTimeLabel:
                            fmtYears(proj.yearsToFireOptimistic),
                        finalMonthlyIncome: finalMonthlyIncome,
                        realReturnPct: draft.expectedRealReturnPct,
                        width: width,
                      ),
                      const SizedBox(height: 16),
                      if (isDesktop)
                        CntEqualHeightRow(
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
                        _buildProjectionChartCard(
                          context,
                          chartPoints: chartPoints,
                          fireTargetBrl: proj.fireNumberBrl,
                          isMasked: isMasked,
                        ),
                        const SizedBox(height: 16),
                        _buildControlsCard(context, draft),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              // 3. NÚMERO MÁGICO — RESPONSIVE 2–3 COLUMN GRID ON DESKTOP
              CntSectionCard(
                title: 'Número Mágico — Efeito Bola de Neve',
                subtitle:
                    'Quantidade de cotas/ações necessária para que os dividendos mensais comprem 1 nova cota automaticamente.',
                child: magicAssets.isEmpty
                    ? Text(
                        'Faltam pagadores elegíveis. O Número Mágico usa DY ou histórico de proventos, sem inventar rendimento.',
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
      final fromHistory = magic.receivedLast12m(a.ticker, transactions) > 0 ||
          (a.totalDividendsBrl ?? 0) > 0;
      final pct = magicUnits > 0
          ? (a.quantity / magicUnits * 100).clamp(0.0, 100.0)
          : 0.0;
      final classColor = c.assetClassColor(a.assetClass.label);

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.elevated.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.borderSubtle),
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
                      Text(
                        'Meta: $magicUnits cotas',
                        style: t.micro,
                      ),
                    ],
                  ),
                ),
                Text(
                  '${pct.toStringAsFixed(0)}%',
                  style: t.tableValue.copyWith(
                    color: pct >= 100 ? c.positive : c.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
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
                  fromHistory
                      ? 'Base: histórico de proventos'
                      : 'DY ${(a.dy12m ?? 0).toStringAsFixed(1)}% a.a.',
                  style: t.micro,
                ),
                CntPressable(
                  borderRadius: BorderRadius.circular(6),
                  haptic: CntHapticLevel.medium,
                  onTap: () => QuickComposerSheet.show(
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
                      '+ Aportar',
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

  Widget _buildFireKpis(
    BuildContext context, {
    required double fireNumberBrl,
    required double progressPct,
    required String baseTimeLabel,
    required String optimisticTimeLabel,
    required double finalMonthlyIncome,
    required double realReturnPct,
    required double width,
  }) {
    final c = context.cnt;
    final t = context.cntText;

    final cards = [
      _FireKpiCard(
        label: 'Patrimônio FIRE',
        icon: LucideIcons.flame,
        iconColor: c.warning,
        valueWidget: CntMaskedValue(
          AppFormatters.brl(fireNumberBrl),
          style: t.kpiValue.copyWith(fontSize: 20, color: c.primary),
        ),
        captionWidget: CntMaskedValue(
          'Progresso FIRE ${CntFormat.percent(progressPct, decimals: 1)}',
          placeholder: 'Progresso FIRE •••%',
        ),
      ),
      _FireKpiCard(
        label: 'Prazo Base',
        icon: LucideIcons.clock,
        iconColor: c.info,
        valueWidget: Text(
          baseTimeLabel,
          style: t.kpiValue.copyWith(fontSize: 20),
        ),
        caption: 'Juro real ${CntFormat.percent(realReturnPct, decimals: 1)} a.a.',
      ),
      _FireKpiCard(
        label: 'Cenário Otimista',
        icon: LucideIcons.trendingUp,
        iconColor: c.positive,
        valueWidget: Text(
          optimisticTimeLabel,
          style: t.kpiValue.copyWith(fontSize: 20, color: c.positive),
        ),
        caption: '+2,0 pp retorno real',
      ),
      _FireKpiCard(
        label: 'Renda Passiva',
        icon: LucideIcons.coins,
        iconColor: c.accent,
        valueWidget: CntMaskedValue(
          '${AppFormatters.brl(finalMonthlyIncome)}/mês',
          placeholder: 'R\$ •••/mês',
          style: t.kpiValue.copyWith(fontSize: 19),
        ),
        caption: 'Ao fim do horizonte',
      ),
    ];

    if (width >= 1040) {
      return CntEqualHeightRow(gap: 12, children: cards);
    }

    return Column(
      children: [
        CntEqualHeightRow(gap: 12, children: [cards[0], cards[1]]),
        const SizedBox(height: 12),
        CntEqualHeightRow(gap: 12, children: [cards[2], cards[3]]),
      ],
    );
  }

  Widget _buildControlsCard(BuildContext context, _FireDraft draft) {
    final t = context.cntText;

    return CntSectionCard(
      title: 'Parâmetros da Simulação',
      subtitle: 'Ajuste aportes, renda alvo e retorno real acima da inflação',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntSegmentedTabs<_FirePreset>(
            selected: _preset,
            expand: true,
            onChanged: (p) {
              setState(() => _preset = p);
              final nextReturn = switch (p) {
                _FirePreset.conservador => 5.5,
                _FirePreset.base => 7.5,
                _FirePreset.otimista => 10.0,
              };
              final next = draft.copyWith(expectedRealReturnPct: nextReturn);
              _draftNotifier.value = next;
              _commitToCubit(next);
            },
            items: const [
              (id: _FirePreset.conservador, label: 'Conserv.'),
              (id: _FirePreset.base, label: 'Base'),
              (id: _FirePreset.otimista, label: 'Otimista'),
            ],
          ),
          const SizedBox(height: 16),
          _FireSliderControl(
            label: 'Aporte mensal',
            valueText: AppFormatters.brl(draft.monthlyContributionBrl),
            maskValue: true,
            min: 500,
            max: 30000,
            divisions: 59,
            value: draft.monthlyContributionBrl.clamp(500, 30000),
            onChanged: (v) => _draftNotifier.value =
                draft.copyWith(monthlyContributionBrl: v),
            onChangeEnd: (v) =>
                _commitToCubit(draft.copyWith(monthlyContributionBrl: v)),
          ),
          _FireSliderControl(
            label: 'Renda mensal alvo',
            valueText: AppFormatters.brl(draft.targetMonthlyIncomeBrl),
            maskValue: true,
            min: 2000,
            max: 40000,
            divisions: 76,
            value: draft.targetMonthlyIncomeBrl.clamp(2000, 40000),
            onChanged: (v) => _draftNotifier.value =
                draft.copyWith(targetMonthlyIncomeBrl: v),
            onChangeEnd: (v) =>
                _commitToCubit(draft.copyWith(targetMonthlyIncomeBrl: v)),
          ),
          _FireSliderControl(
            label: 'Retorno real anual',
            valueText:
                '${AppFormatters.percent(draft.expectedRealReturnPct, showPlusSign: false, decimals: 1)} a.a.',
            min: 3.0,
            max: 13.0,
            divisions: 20,
            value: draft.expectedRealReturnPct.clamp(3.0, 13.0),
            onChanged: (v) => _draftNotifier.value =
                draft.copyWith(expectedRealReturnPct: v),
            onChangeEnd: (v) =>
                _commitToCubit(draft.copyWith(expectedRealReturnPct: v)),
          ),
          _FireSliderControl(
            label: 'Taxa de retirada (SWR)',
            valueText:
                '${AppFormatters.percent(draft.swrPct, showPlusSign: false, decimals: 1)} a.a.',
            min: 3.0,
            max: 7.0,
            divisions: 16,
            value: draft.swrPct.clamp(3.0, 7.0),
            onChanged: (v) =>
                _draftNotifier.value = draft.copyWith(swrPct: v),
            onChangeEnd: (v) => _commitToCubit(draft.copyWith(swrPct: v)),
          ),
          const SizedBox(height: 6),
          Material(
            color: Colors.transparent,
            child: SwitchListTile(
              value: _compareScenarios,
              onChanged: (v) => setState(() => _compareScenarios = v),
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                'Comparar 3 cenários no gráfico',
                style: t.label.copyWith(color: context.cnt.textPrimary),
              ),
            ),
          ),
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
    final c = context.cnt;

    return CntSectionCard(
      title: 'Projeção Patrimonial FIRE',
      subtitle: 'Evolução composta em poder de compra de hoje (valores reais)',
      child: Column(
        children: [
          CntFireProjectionChart(
            data: chartPoints,
            fireTargetBrl: fireTargetBrl,
            isMasked: isMasked,
            showScenarios: _compareScenarios,
            height: 310,
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: c.borderSubtle),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              const _LegendDot(
                color: CntColors.chartPortfolioLine,
                label: 'Cenário Base',
              ),
              if (_compareScenarios) ...[
                _LegendDot(color: c.positive, label: 'Otimista (+2 pp)'),
                _LegendDot(
                  color: c.textSecondary,
                  label: 'Conservador (-2 pp)',
                ),
              ],
              _LegendDot(color: c.warning, label: 'Linha Meta FIRE'),
            ],
          ),
        ],
      ),
    );
  }
}

class _FireKpiCard extends StatelessWidget {
  const _FireKpiCard({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.valueWidget,
    this.caption,
    this.captionWidget,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final Widget valueWidget;
  final String? caption;
  final Widget? captionWidget;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.micro,
                ),
              ),
              Icon(icon, size: 15, color: iconColor),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: valueWidget,
          ),
          const SizedBox(height: 4),
          captionWidget ??
              Text(
                caption ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.micro,
              ),
        ],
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
  });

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
                child: Text(
                  label,
                  style: t.label,
                  overflow: TextOverflow.ellipsis,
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

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: context.cntText.micro),
      ],
    );
  }
}

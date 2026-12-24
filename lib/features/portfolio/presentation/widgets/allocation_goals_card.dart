import 'package:comprei_no_topo_app/features/portfolio/domain/entities/target_precision.dart';
import 'package:flutter/foundation.dart' show mapEquals;

import '../widgets/overview_targets.dart';

import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class AllocationGoalsCard extends StatefulWidget {
  const AllocationGoalsCard({
    super.key,
    required this.summary,
    required this.serverTargets,
    required this.isDesktop,
    required this.isWideCards,
  });
  final PortfolioSummaryEntity? summary;
  final Map<AssetClass, double> serverTargets;
  final bool isDesktop, isWideCards;
  @override
  State<AllocationGoalsCard> createState() => _AllocationGoalsCardState();
}

class _AllocationGoalsCardState extends State<AllocationGoalsCard> {
  final TextEditingController _contributionController = TextEditingController(
    text: '5000',
  );

  Map<AssetClass, double>? _draftTargets;
  Map<AssetClass, double>? _syncedServerTargets;
  int? _selectedDonutIndex;

  @override
  void dispose() {
    _contributionController.dispose();
    super.dispose();
  }

  void _ensureDraftSynced(Map<AssetClass, double> serverTargets) {
    if (_draftTargets == null ||
        !mapEquals(_syncedServerTargets, serverTargets)) {
      _syncedServerTargets = Map.of(serverTargets);
      _draftTargets = Map<AssetClass, double>.from(serverTargets);
    }
  }

  double get _draftTargetSum {
    final draft = _draftTargets;
    if (draft == null) return 100;
    return draft.values.fold<double>(0, (sum, v) => sum + v);
  }

  bool _isTargetsDirty(Map<AssetClass, double> serverTargets) {
    final draft = _draftTargets;
    if (draft == null) return false;
    for (final cls in AssetClass.values) {
      final a = draft[cls] ?? 0;
      final b = serverTargets[cls] ?? 0;
      if (targetUnits(a) != targetUnits(b)) return true;
    }
    return false;
  }

  void _normalizeDraftTargets() {
    final draft = _draftTargets;
    if (draft == null) return;
    final sum = _draftTargetSum;
    if (sum <= 0) {
      setState(() {
        _draftTargets = Map<AssetClass, double>.from(
          PortfolioSnapshot.defaultClassTargets,
        );
      });
      return;
    }

    final normalized = distributeUnits(
      draft,
      10000,
    ).map((key, value) => MapEntry(key, value / 100));
    setState(() {
      _draftTargets = normalized;
    });
  }

  void _saveDraftTargets(BuildContext context) {
    final draft = _draftTargets;
    if (draft == null || normalizeTargets(draft) == null) return;
    context.read<PortfolioBloc>().add(
      PortfolioClassTargetsSaved(Map<AssetClass, double>.from(draft)),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget allocationCard({
      Widget? action,
      Widget? child,
      Widget? loadingPlaceholder,
    }) => CntSectionCard(
      title: 'Metas e rebalanceamento',
      subtitle: 'Compare a posição atual com a meta de cada classe. O aporte é uma simulação. Salvar metas não executa operações.',
      action: action,
      loadingPlaceholder: loadingPlaceholder,
      child: child ?? const SizedBox.shrink(),
    );
    final summary = widget.summary;
    final serverTargets = widget.serverTargets;
    final isDesktop = widget.isDesktop, isWideCards = widget.isWideCards;
    if (summary == null) {
      const chart = Center(
        child: SizedBox(
          width: 200,
          height: 200,
          child: ClipOval(child: CntBone(1, 200)),
        ),
      );
      final sliders = Column(
        spacing: 16,
        children: [
          for (var i = 0; i < 4; i++)
            const Column(
              spacing: 10,
              children: [CntBone(.54, 14), CntBone(1, 6)],
            ),
        ],
      );
      return allocationCard(
        loadingPlaceholder: isDesktop
            ? Row(
                spacing: 24,
                children: [
                  chart,
                  Expanded(child: sliders),
                ],
              )
            : Column(spacing: 20, children: [chart, sliders]),
      );
    }
    _ensureDraftSynced(serverTargets);
    final portfolio = context.watch<PortfolioBloc>().state;
    final saving = portfolio.savingTargets;
    final masked = context.watch<PrivacyCubit>().state;
    final c = context.cnt;
    final draft = _draftTargets ?? serverTargets;
    final isDirty = _isTargetsDirty(serverTargets);
    final sum = _draftTargetSum;
    final isSumValid = normalizeTargets(draft) != null;

    final contribution = parseContribution(_contributionController.text);
    final breakdown = _computeRebalanceBreakdown(
      summary: summary,
      draftTargets: draft,
      contributionBrl: isSumValid ? contribution ?? 0 : 0,
    );

    final slices = [
      for (final item in breakdown)
        AllocationSlice(
          label: item.assetClass.label,
          valueBrl: item.currentBrl,
          percentage: item.currentPct,
          color: item.color,
        ),
    ];

    final donutPanel = SizedBox(
      width: isDesktop ? 248 : double.infinity,
      child: Column(
        children: [
          CntAllocationDonutChart(
            slices: slices,
            totalBrl: summary.totalBalanceBrl,
            selectedIndex: _selectedDonutIndex,
            onSliceTapped: (idx) => setState(() => _selectedDonutIndex = idx),
            size: 204,
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.borderSubtle, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aporte planejado (R\$)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                if (masked)
                  const CntMaskedValue('—', placeholder: 'R\$ •••')
                else
                  TextField(
                    controller: _contributionController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    onChanged: (_) => setState(() {}),
                    style: CntTheme.monoNum(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                    decoration: InputDecoration(
                      errorText: contribution == null
                          ? "Use 1.000,00 ou 0"
                          : null,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    final slidersPanel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (portfolio.targetsError != null && isDirty)
          Text(portfolio.targetsError!, style: TextStyle(color: c.negative)),
        if (!isDirty &&
            portfolio.feedbackMessage == 'Metas de alocação salvas.')
          Text(portfolio.feedbackMessage!, style: TextStyle(color: c.positive)),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Soma das metas: ',
                  style: TextStyle(fontSize: 12, color: c.textSecondary),
                ),
                Text(
                  '${CntFormat.decimal(sum, decimals: sum % 1 == 0 ? 0 : 2)}%',
                  style: CntTheme.monoNum(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isSumValid ? c.positive : c.warning,
                  ),
                ),
              ],
            ),
            if (!isSumValid)
              CntPressable(
                onTap: _normalizeDraftTargets,
                haptic: CntHapticLevel.selection,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Text(
                    sum == 0 ? 'Restaurar padrão' : 'Normalizar para 100%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.accent,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (!isSumValid)
          Text(
            'Ajuste a soma para 100% para simular o aporte.',
            style: TextStyle(color: c.warning),
          ),
        if (isWideCards)
          Column(
            children: [
              for (var i = 0; i < breakdown.length; i += 2) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _RebalanceClassCard(
                        item: breakdown[i],
                        isSelected: _selectedDonutIndex == i,
                        onHoverChanged: (hovered) => setState(
                          () => _selectedDonutIndex = hovered ? i : null,
                        ),
                        onTargetChanged: (val) {
                          setState(() {
                            _draftTargets = {
                              ...draft,
                              breakdown[i].assetClass: val,
                            };
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (i + 1 < breakdown.length)
                      Expanded(
                        child: _RebalanceClassCard(
                          item: breakdown[i + 1],
                          isSelected: _selectedDonutIndex == i + 1,
                          onHoverChanged: (hovered) => setState(
                            () => _selectedDonutIndex = hovered ? i + 1 : null,
                          ),
                          onTargetChanged: (val) {
                            setState(() {
                              _draftTargets = {
                                ...draft,
                                breakdown[i + 1].assetClass: val,
                              };
                            });
                          },
                        ),
                      )
                    else
                      const Expanded(child: SizedBox.shrink()),
                  ],
                ),
                if (i + 2 < breakdown.length) const SizedBox(height: 12),
              ],
            ],
          )
        else
          Column(
            children: [
              for (var i = 0; i < breakdown.length; i++) ...[
                _RebalanceClassCard(
                  item: breakdown[i],
                  isSelected: _selectedDonutIndex == i,
                  onHoverChanged: (hovered) =>
                      setState(() => _selectedDonutIndex = hovered ? i : null),
                  onTargetChanged: (val) {
                    setState(() {
                      _draftTargets = {...draft, breakdown[i].assetClass: val};
                    });
                  },
                ),
                if (i < breakdown.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );

    return AbsorbPointer(
      absorbing: saving,
      child: allocationCard(
        action: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (isDirty) ...[
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _draftTargets = Map<AssetClass, double>.from(serverTargets);
                }),
                icon: const Icon(LucideIcons.rotateCcw, size: 14),
                label: const Text('Cancelar edição'),
              ),
              Tooltip(
                message: isSumValid
                    ? 'Salvar metas de alocação'
                    : 'Ajuste a soma para 100% para habilitar o salvamento',
                child: FilledButton(
                  onPressed:
                      !saving &&
                          !portfolio.readFailed &&
                          !portfolio.readInProgress &&
                          isSumValid
                      ? () => _saveDraftTargets(context)
                      : null,
                  child: Text(saving ? 'Salvando…' : 'Salvar metas'),
                ),
              ),
            ],
          ],
        ),
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  donutPanel,
                  const SizedBox(width: 24),
                  Expanded(child: slidersPanel),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  donutPanel,
                  const SizedBox(height: 20),
                  slidersPanel,
                ],
              ),
      ),
    );
  }
}

class _RebalanceClassItem {
  const _RebalanceClassItem({
    required this.assetClass,
    required this.color,
    required this.currentBrl,
    required this.currentPct,
    required this.targetPct,
    required this.diffPp,
    required this.suggestedBuyBrl,
  });

  final AssetClass assetClass;
  final Color color;
  final double currentBrl;
  final double currentPct;
  final double targetPct;
  final double diffPp;
  final double suggestedBuyBrl;
}

class _RebalanceClassCard extends StatelessWidget {
  const _RebalanceClassCard({
    required this.item,
    required this.isSelected,
    required this.onHoverChanged,
    required this.onTargetChanged,
  });

  final _RebalanceClassItem item;
  final bool isSelected;
  final ValueChanged<bool> onHoverChanged;
  final ValueChanged<double> onTargetChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final diffColor = item.diffPp < -0.5
        ? c.warning
        : item.diffPp > 0.5
        ? c.info
        : c.positive;

    return MouseRegion(
      onEnter: (_) => onHoverChanged(true),
      onExit: (_) => onHoverChanged(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: c.elevated.withValues(alpha: isSelected ? 0.68 : 0.28),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? c.borderStrong : c.borderSubtle,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 4,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: item.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.assetClass.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    CntMaskedValue(
                      CntFormat.percent(item.currentPct, decimals: 1),
                      placeholder: '•••%',
                      style: CntTheme.monoNum(
                        fontSize: 12,
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(${item.diffPp > 0 ? '+' : ''}${CntFormat.decimal(item.diffPp, decimals: 1)} pp)',
                      style: CntTheme.monoNum(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: diffColor,
                      ),
                    ),
                  ],
                ),
                if (item.suggestedBuyBrl > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Aportar ',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.positive,
                        ),
                      ),
                      CntMaskedValue(
                        AppFormatters.brl(item.suggestedBuyBrl),
                        placeholder: 'R\$ •••',
                        style: CntTheme.monoNum(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.positive,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    item.diffPp > 0.5
                        ? 'Acima da meta'
                        : item.diffPp < -0.5
                        ? 'Abaixo da meta'
                        : 'Na meta',
                    style: context.cntText.label.copyWith(
                      color: item.diffPp > 1.5 ? c.warning : c.positive,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: CntSlider(
                    min: 0,
                    max: 100,
                    divisions: 100,
                    value: item.targetPct.clamp(0, 100),
                    onChanged: onTargetChanged,
                  ),
                ),
                SizedBox(
                  width: 66,
                  child: Text(
                    CntFormat.percent(
                      item.targetPct,
                      decimals: item.targetPct % 1 == 0 ? 0 : 2,
                    ),
                    textAlign: TextAlign.right,
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pure view-model helpers (deterministic, zero side effects)
// ---------------------------------------------------------------------------

List<_RebalanceClassItem> _computeRebalanceBreakdown({
  required PortfolioSummaryEntity summary,
  required Map<AssetClass, double> draftTargets,
  required double contributionBrl,
}) {
  final total = summary.totalBalanceBrl;
  final projectedTotal = total + contributionBrl;

  final byClass = {for (final e in summary.allocations) e.assetClass: e};

  final deficits = <AssetClass, double>{};

  for (final cls in AssetClass.values) {
    final currentBrl = byClass[cls]?.balanceBrl ?? 0;
    final targetPct = draftTargets[cls] ?? 0;
    final desiredBrl = projectedTotal * (targetPct / 100);
    final deficit = math.max(0.0, desiredBrl - currentBrl);
    deficits[cls] = deficit;
  }

  final cents = distributeUnits(deficits, (contributionBrl * 100).round());
  return [
    for (final cls in AssetClass.values)
      () {
        final currentBrl = byClass[cls]?.balanceBrl ?? 0;
        final currentPct = total > 0 ? (currentBrl / total) * 100 : 0.0;
        final targetPct = draftTargets[cls] ?? 0;
        final buyBrl = cents[cls]! / 100;

        return _RebalanceClassItem(
          assetClass: cls,
          color:
              CntColors.assetClassColors[cls.label] ?? CntColors.dark.primary,
          currentBrl: currentBrl,
          currentPct: currentPct,
          targetPct: targetPct,
          diffPp: currentPct - targetPct,
          suggestedBuyBrl: buyBrl,
        );
      }(),
  ];
}

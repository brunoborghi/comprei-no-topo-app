import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/target_precision.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:flutter/foundation.dart' show mapEquals;

import 'package:comprei_no_topo_app/features/portfolio/domain/services/overview_targets.dart';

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
    this.embedded = false,
  });
  final PortfolioSummaryEntity? summary;
  final Map<AssetClass, double> serverTargets;
  final bool isDesktop, isWideCards, embedded;
  @override
  State<AllocationGoalsCard> createState() => _AllocationGoalsCardState();
}

class _AllocationGoalsCardState extends State<AllocationGoalsCard> {
  final TextEditingController _contributionController = TextEditingController(
    text: '5.000,00',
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
      embedded: widget.embedded,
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
    final portfolio = context.select(
      (PortfolioBloc b) => (
        savingTargets: b.state.savingTargets,
        targetsError: b.state.targetsError,
        feedbackMessage: b.state.feedbackMessage,
        readFailed: b.state.readFailed,
        readInProgress: b.state.readInProgress,
      ),
    );
    final saving = portfolio.savingTargets;
    final masked = context.select((PrivacyCubit c) => c.state);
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
          color: c.assetClassColor(item.assetClass.label),
        ),
    ];

    final donutPanel = SizedBox(
      width: isDesktop ? 248 : double.infinity,
      child: Column(
        children: [
          if (widget.embedded) ...[
            Text('Distribuição atual', style: context.cntText.labelSemiBold),
            const SizedBox(height: 12),
          ],
          CntAllocationDonutChart(
            slices: slices,
            totalBrl: summary.totalBalanceBrl,
            selectedIndex: _selectedDonutIndex,
            onSliceTapped: (idx) => setState(() => _selectedDonutIndex = idx),
            size: 204,
          ),
          const SizedBox(height: 14),
          CntFieldWell(
            label: 'Aporte planejado',
            readOnly: masked,
            prefixText: masked ? null : r'R$',
            errorText: !masked && contribution == null
                ? 'Use 1.000,00 ou 0'
                : null,
            child: masked
                ? const CntMaskedValue('—', placeholder: r'R$ •••')
                : TextField(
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
                    decoration: CntFieldWell.innerDecoration(
                      context,
                      hintText: "0,00",
                    ),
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
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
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
              TextButton(
                onPressed: () {
                  CntHaptics.trigger(CntHapticLevel.selection);
                  _normalizeDraftTargets();
                },
                child: Text(
                  sum == 0 ? 'Restaurar padrão' : 'Normalizar para 100%',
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
        if (widget.embedded)
          LayoutBuilder(
            builder: (context, box) {
              final wide =
                  box.maxWidth >= MediaQuery.textScalerOf(context).scale(690);
              final stacked =
                  box.maxWidth < MediaQuery.textScalerOf(context).scale(340);
              return Column(
                children: [
                  if (wide) _GoalColumns(),
                  for (final (i, item) in breakdown.indexed)
                    MouseRegion(
                      onEnter: (_) => setState(() => _selectedDonutIndex = i),
                      onExit: (_) => setState(() => _selectedDonutIndex = null),
                      child: ColoredBox(
                        color: _selectedDonutIndex == i
                            ? c
                                  .assetClassColor(item.assetClass.label)
                                  .withValues(alpha: .07)
                            : c.card,
                        child: _GoalColumns(
                          item: item,
                          wide: wide,
                          stacked: stacked,
                          onChanged: (value) => setState(() {
                            _draftTargets = {...draft, item.assetClass: value};
                          }),
                        ),
                      ),
                    ),
                ],
              );
            },
          )
        else if (isWideCards)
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
        action: !isDirty
            ? null
            : CntActionBar(
                secondary: CntCancelButton(
                  onPressed: () => setState(() {
                    _draftTargets = Map<AssetClass, double>.from(serverTargets);
                  }),
                  label: 'Cancelar edição',
                ),
                primary: Tooltip(
                  message: isSumValid
                      ? 'Salvar metas de alocação'
                      : 'Ajuste a soma para 100% para habilitar o salvamento',
                  child: FilledButton.icon(
                    onPressed:
                        !saving &&
                            !portfolio.readFailed &&
                            !portfolio.readInProgress &&
                            isSumValid
                        ? () => _saveDraftTargets(context)
                        : null,
                    icon: Icon(saving ? LucideIcons.clock : LucideIcons.check),
                    label: Text(saving ? 'Salvando…' : 'Salvar metas'),
                  ),
                ),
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

/// Shows saved targets only, independent of edits in the allocation form.
class AllocationGaps extends StatelessWidget {
  const AllocationGaps({
    super.key,
    required this.summary,
    required this.targets,
    this.onOpen,
    this.limit = 5,
  });
  final PortfolioSummaryEntity summary;
  final Map<AssetClass, double> targets;

  /// Without it the caller supplies the title and the way to the targets.
  final VoidCallback? onOpen;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final items =
        _computeRebalanceBreakdown(
              summary: summary,
              draftTargets: targets,
              contributionBrl: 0,
            )
            .where(
              (item) => onOpen == null
                  ? item.diffPp.abs() >= .05
                  : item.currentPct != 0 || item.targetPct != 0,
            )
            .toList()
          ..sort((a, b) => b.diffPp.abs().compareTo(a.diffPp.abs()));
    if (onOpen == null && items.isEmpty) {
      return Text('Todas as classes estão na meta.', style: t.body);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onOpen != null)
          Row(
            children: [
              Expanded(child: Text('Diferença da meta', style: t.sectionTitle)),
              TextButton.icon(
                onPressed: onOpen,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                label: const Text('Ver metas'),
                icon: const Icon(LucideIcons.arrowRight, size: 15),
                iconAlignment: IconAlignment.end,
              ),
            ],
          ),
        LayoutBuilder(
          builder: (context, box) {
            final narrow =
                box.maxWidth < MediaQuery.textScalerOf(context).scale(320);
            Widget row([_RebalanceClassItem? item]) {
              Widget number(String value) => Expanded(
                flex: 3,
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: item == null ? t.label : t.tableValue,
                ),
              );
              return Row(
                children: [
                  Expanded(
                    flex: narrow ? 6 : 7,
                    child: item == null
                        ? Text('Classe', style: t.label)
                        : _className(context, item),
                  ),
                  if (!narrow) ...[
                    number(
                      item == null
                          ? 'Atual'
                          : CntFormat.percent(item.currentPct, decimals: 1),
                    ),
                    number(item == null ? 'Meta' : _targetLabel(item)),
                  ],
                  Expanded(
                    flex: 5,
                    child: item == null
                        ? Text(
                            'Diferença',
                            textAlign: TextAlign.end,
                            style: t.label,
                          )
                        : _difference(context, item),
                  ),
                ],
              );
            }

            return Column(
              children: [
                row(),
                const SizedBox(height: 12),
                for (final item in items.take(limit))
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        row(item),
                        if (narrow)
                          Text(
                            'Atual ${CntFormat.percent(item.currentPct, decimals: 1)} · Meta ${_targetLabel(item)}',
                            style: t.label,
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

String _targetLabel(_RebalanceClassItem item) => CntFormat.percent(
  item.targetPct,
  decimals: item.targetPct % 1 == 0 ? 0 : 2,
);

Widget _className(BuildContext context, _RebalanceClassItem item) => Row(
  children: [
    Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: context.cnt.assetClassColor(item.assetClass.label),
        shape: BoxShape.circle,
      ),
    ),
    const SizedBox(width: 8),
    Expanded(
      child: Text(
        item.assetClass.label,
        style: context.cntText.labelSemiBold.copyWith(
          color: context.cnt.textPrimary,
        ),
      ),
    ),
  ],
);

Widget _difference(BuildContext context, _RebalanceClassItem item) {
  final diff = item.diffPp.abs() < .05 ? 0.0 : item.diffPp;
  return Text(
    '${diff > 0 ? '+' : ''}${CntFormat.decimal(diff, decimals: 1)} p.p.',
    textAlign: TextAlign.end,
    style: context.cntText.tableValue.copyWith(
      color: diff.abs() > .5
          ? context.cnt.textPrimary
          : context.cnt.textSecondary,
    ),
  );
}

class _GoalColumns extends StatelessWidget {
  const _GoalColumns({
    this.item,
    this.onChanged,
    this.wide = true,
    this.stacked = false,
  });
  final _RebalanceClassItem? item;
  final ValueChanged<double>? onChanged;
  final bool wide, stacked;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final c = context.cnt;
    final data = item;
    final current = data == null
        ? 'Atual'
        : CntFormat.percent(data.currentPct, decimals: 1);
    final target = data == null ? 'Meta' : _targetLabel(data);
    final suggestion = data == null
        ? 'Aporte sugerido'
        : data.suggestedBuyBrl > 0
        ? AppFormatters.brl(data.suggestedBuyBrl)
        : '—';
    final slider = data == null
        ? const SizedBox.shrink()
        : Semantics(
            label: 'Meta de ${data.assetClass.label}',
            child: CntSlider(
              min: 0,
              max: 100,
              divisions: 100,
              value: data.targetPct.clamp(0, 100),
              onChanged: onChanged!,
            ),
          );
    final style = data == null ? t.label : t.tableValue;
    if (!wide && data != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            if (stacked) ...[
              _className(context, data),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 10,
                  runSpacing: 4,
                  children: [
                    Text('Atual $current', style: t.label),
                    Text('Meta $target', style: t.labelSemiBold),
                    _difference(context, data),
                  ],
                ),
              ),
              slider,
            ] else ...[
              Row(
                children: [
                  Expanded(child: _className(context, data)),
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _difference(context, data),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Flexible(child: Text('Atual $current', style: t.label)),
                  Expanded(child: slider),
                  Flexible(child: Text('Meta $target', style: t.labelSemiBold)),
                ],
              ),
            ],
            if (data.suggestedBuyBrl > 0)
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Aporte sugerido · $suggestion',
                  style: t.labelSemiBold.copyWith(color: c.textPrimary),
                ),
              ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 24,
            child: data == null
                ? Text('Classe', style: t.label)
                : _className(context, data),
          ),
          Expanded(
            flex: 10,
            child: Text(current, textAlign: TextAlign.end, style: style),
          ),
          Expanded(flex: 24, child: slider),
          Expanded(
            flex: 10,
            child: Text(target, textAlign: TextAlign.end, style: style),
          ),
          Expanded(
            flex: 14,
            child: data == null
                ? Text('Desvio', style: t.label, textAlign: TextAlign.end)
                : _difference(context, data),
          ),
          Expanded(
            flex: 20,
            child: Text(
              suggestion,
              textAlign: TextAlign.end,
              style: data != null && data.suggestedBuyBrl > 0
                  ? style.copyWith(color: c.textPrimary)
                  : t.label,
            ),
          ),
        ],
      ),
    );
  }
}

class _RebalanceClassItem {
  const _RebalanceClassItem({
    required this.assetClass,
    required this.currentBrl,
    required this.currentPct,
    required this.targetPct,
    required this.diffPp,
    required this.suggestedBuyBrl,
  });

  final AssetClass assetClass;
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
    final diffColor = item.diffPp.abs() > .5 ? c.textPrimary : c.textSecondary;

    return MouseRegion(
      onEnter: (_) => onHoverChanged(true),
      onExit: (_) => onHoverChanged(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: CntCardSurface.decoration(
          c,
          tone: CntCardTone.inset,
          selected: isSelected,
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
                        color: c.assetClassColor(item.assetClass.label),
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
                      '(${item.diffPp > 0 ? '+' : ''}${CntFormat.decimal(item.diffPp, decimals: 1)} p.p.)',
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
                        'Falta ',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      CntMaskedValue(
                        AppFormatters.brl(item.suggestedBuyBrl),
                        placeholder: 'R\$ •••',
                        style: CntTheme.monoNum(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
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
                      color: item.diffPp > 1.5 ? c.warning : c.textSecondary,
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
          currentBrl: currentBrl,
          currentPct: currentPct,
          targetPct: targetPct,
          diffPp: currentPct - targetPct,
          suggestedBuyBrl: buyBrl,
        );
      }(),
  ];
}

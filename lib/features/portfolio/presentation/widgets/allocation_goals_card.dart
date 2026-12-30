import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_allocation_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_drift_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/target_precision.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/overview_targets.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// O editor de metas por classe, com o aporte simulado.
class AllocationGoalsCard extends StatefulWidget {
  const AllocationGoalsCard({
    super.key,
    required this.summary,
    required this.serverTargets,
    this.footer,
  });
  final PortfolioSummaryEntity summary;
  final Map<AssetClass, double> serverTargets;

  /// Onde a tela mostra a soma e as ações enquanto há edição. Sem edição, ou sem
  /// este lugar, elas ficam no fim do card.
  final ValueNotifier<Widget?>? footer;
  @override
  State<AllocationGoalsCard> createState() => _AllocationGoalsCardState();
}

class _AllocationGoalsCardState extends State<AllocationGoalsCard> {
  double? _contribution = 5000;

  Map<AssetClass, double>? _draftTargets;
  Map<AssetClass, double>? _syncedServerTargets;

  /// Classe em destaque, na barra e na lista. Mudar só refaz as duas: o editor e
  /// o cálculo ficam de fora.
  final _selected = ValueNotifier<AssetClass?>(null);

  @override
  void dispose() {
    _selected.dispose();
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
    // Um número ainda em digitação só entra na meta quando o campo perde o foco.
    FocusManager.instance.primaryFocus?.unfocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
    final draft = _draftTargets;
    if (draft == null || normalizeTargets(draft) == null) return;
    context.read<PortfolioBloc>().add(
      PortfolioClassTargetsSaved(Map<AssetClass, double>.from(draft)),
    );
  }

  /// O rodapé da tela fica fora deste card e só pode mudar depois do quadro.
  void _publish(Widget? footer) {
    final slot = widget.footer;
    if (slot == null || (footer == null && slot.value == null)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) slot.value = footer;
    });
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final serverTargets = widget.serverTargets;
    _ensureDraftSynced(serverTargets);
    final portfolio = context.select(
      (PortfolioBloc b) => (
        savingTargets: b.state.savingTargets,
        targetsError: b.state.targetsError,
        readFailed: b.state.readFailed,
        readInProgress: b.state.readInProgress,
      ),
    );
    final saving = portfolio.savingTargets;
    final masked = context.select((PrivacyCubit c) => c.state);
    final t = context.cntText;
    final draft = _draftTargets ?? serverTargets;
    final isDirty = _isTargetsDirty(serverTargets);
    final sum = _draftTargetSum;
    final isSumValid = normalizeTargets(draft) != null;
    final breakdown = _computeRebalanceBreakdown(
      summary: summary,
      draftTargets: draft,
      contributionBrl: isSumValid ? _contribution ?? 0 : 0,
    );

    final parts = [
      for (final item in breakdown)
        CntAllocationPart(
          label: item.assetClass.label,
          value: item.currentBrl,
          target: item.targetPct,
        ),
    ];
    final allocation = ValueListenableBuilder(
      valueListenable: _selected,
      builder: (_, selected, _) => CntAllocationBar.withTarget(
        parts: parts,
        selected: selected?.label,
        onSelected: (label) => _selected.value = AssetClass.values
            .where((cls) => cls.label == label)
            .firstOrNull,
      ),
    );
    // É dinheiro: com valores ocultos, o campo só diz que existe.
    final contribution = masked
        ? const CntFieldWell(
            label: 'Aporte planejado',
            readOnly: true,
            child: CntMaskedValue('—'),
          )
        : CntNumberField(
            label: 'Aporte planejado',
            value: _contribution,
            max: 999999999999.99,
            reserveMessage: false,
            error: _contribution == null ? 'Use 1.000,00 ou 0.' : null,
            onChanged: (value) => setState(() => _contribution = value),
          );

    final missing = 100 - sum;
    final exact = missing.abs() % 1 < .005 || missing.abs() % 1 > .995;
    final gap =
        '${missing > 0 ? 'Faltam' : 'Sobram'} ${CntFormat.decimal(missing.abs(), decimals: exact ? 0 : 2)} p.p.';
    final total = Wrap(
      spacing: CntSpace.x3,
      runSpacing: CntSpace.x2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Anuncia o que falta para 100% a cada ajuste.
        Semantics(
          container: true,
          liveRegion: true,
          label: 'Soma das metas: ${isSumValid ? '100%' : gap}',
          excludeSemantics: true,
          child: Wrap(
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Soma das metas', style: t.label),
              CntBadge(
                isSumValid ? '100%' : gap,
                tone: isSumValid ? CntTone.positive : CntTone.warning,
              ),
            ],
          ),
        ),
        if (!isSumValid)
          CntButton.ghost(
            label: sum == 0 ? 'Restaurar padrão' : 'Normalizar para 100%',
            size: CntControlSize.sm,
            onPressed: _normalizeDraftTargets,
          ),
      ],
    );

    final footer = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        total,
        if (!isSumValid)
          Text(
            'Ajuste a soma para 100% para simular o aporte e salvar.',
            style: t.caption,
          ),
        if (isDirty)
          CntActionBar(
            secondary: CntButton.quiet(
              onPressed: () => setState(() {
                _draftTargets = Map<AssetClass, double>.from(serverTargets);
              }),
              label: 'Cancelar edição',
            ),
            primary: CntButton(
              label: 'Salvar metas',
              icon: LucideIcons.check,
              loading: saving,
              loadingLabel: 'Salvando…',
              onPressed:
                  !portfolio.readFailed &&
                      !portfolio.readInProgress &&
                      isSumValid
                  ? () => _saveDraftTargets(context)
                  : null,
            ),
          ),
      ],
    );
    final pinned = widget.footer != null && isDirty;
    _publish(pinned ? AbsorbPointer(absorbing: saving, child: footer) : null);

    return BlocListener<PortfolioBloc, PortfolioState>(
      // As metas salvas chegam no aviso do app, que já vibra.
      listenWhen: (before, now) =>
          before.savingTargets &&
          !now.savingTargets &&
          now.targetsError != null,
      listener: (_, _) => CntHaptics.heavy(),
      child: AbsorbPointer(
        absorbing: saving,
        child: CntSectionCard(
          embedded: true,
          title: 'Metas e rebalanceamento',
          subtitle: 'Simulação. Salvar metas não executa operações.',
          footer: pinned ? null : footer,
          child: LayoutBuilder(
            builder: (context, box) {
              final scaler = MediaQuery.textScalerOf(context);
              final width = box.maxWidth / scaler.scale(1);
              // A barra e a legenda param na coluna lateral: o valor de cada
              // classe fica junto do nome.
              const side = CntPageScaffold.asideMax;
              const table = 860.0;
              final beside = width >= side + CntSpace.x8 + table;
              final wide = beside || width >= table;
              final paired = !beside && width >= side + CntSpace.x8 + 240;
              Widget capped(double max, Widget child) => Align(
                alignment: Alignment.topLeft,
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: max),
                  child: child,
                ),
              );
              final overview = Flex(
                direction: paired ? Axis.horizontal : Axis.vertical,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: paired
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.stretch,
                spacing: paired ? CntSpace.x8 : CntSpace.x5,
                children: [
                  SizedBox(
                    width: paired ? scaler.scale(side) : null,
                    child: capped(scaler.scale(side), allocation),
                  ),
                  Flexible(
                    flex: paired ? 1 : 0,
                    child: capped(
                      width < 520 ? double.infinity : scaler.scale(240),
                      contribution,
                    ),
                  ),
                ],
              );
              final goals = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (wide)
                    CntTableHeader(
                      child: _goalColumns(
                        name: const Text('Classe'),
                        current: const Text('Atual'),
                        target: const Text('Meta de 0 a 100%'),
                        gap: Text(CntTerm.desvioDaMeta.shortLabel),
                        contribution: const Text('Aporte sugerido'),
                      ),
                    ),
                  for (final (i, item) in breakdown.indexed)
                    MouseRegion(
                      key: ValueKey('linha-${item.assetClass.name}'),
                      onEnter: (_) => _selected.value = item.assetClass,
                      onExit: (_) => _selected.value = null,
                      child: ValueListenableBuilder(
                        valueListenable: _selected,
                        builder: (_, selected, row) => CntDataRow(
                          divider: i < breakdown.length - 1,
                          selected: selected == item.assetClass,
                          bleed: CntSpace.x3,
                          child: row!,
                        ),
                        child: _GoalRow(
                          key: ValueKey(item.assetClass),
                          item: item,
                          wide: wide,
                          onChanged: (value) => setState(() {
                            _draftTargets = {
                              ...?_draftTargets,
                              item.assetClass: value,
                            };
                          }),
                        ),
                      ),
                    ),
                ],
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x5,
                children: [
                  if (portfolio.targetsError case final error? when isDirty)
                    CntNotice(type: CntNoticeType.error, message: error),
                  // A mesma árvore nas duas formas: o número em digitação não se
                  // perde ao mudar a largura.
                  Flex(
                    direction: beside ? Axis.horizontal : Axis.vertical,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: beside
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.stretch,
                    spacing: beside ? CntSpace.x8 : CntSpace.x5,
                    children: [
                      SizedBox(
                        width: beside ? scaler.scale(side) : null,
                        child: overview,
                      ),
                      Flexible(
                        flex: beside ? 1 : 0,
                        fit: beside ? FlexFit.tight : FlexFit.loose,
                        child: goals,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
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
    final items = [
      for (final item in _computeRebalanceBreakdown(
        summary: summary,
        draftTargets: targets,
        contributionBrl: 0,
      ))
        if (onOpen == null
            ? item.diffPp.abs() >= .05
            : item.currentPct != 0 || item.targetPct != 0)
          CntDriftItem(
            label: item.assetClass.label,
            current: item.currentPct,
            target: item.targetPct,
          ),
    ];
    if (onOpen == null && items.isEmpty) {
      return const CntEmptyState(
        kind: CntEmptyKind.done,
        size: CntStateSize.inline,
        title: 'Todas as classes estão na meta.',
      );
    }
    final chart = CntDriftChart(
      title: '${CntTerm.desvioDaMeta.label} por classe',
      items: items,
      limit: limit,
    );
    if (onOpen == null) return chart;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                CntTerm.desvioDaMeta.label,
                style: context.cntText.sectionTitle,
              ),
            ),
            CntActionLink(label: 'Ver metas', onTap: onOpen),
          ],
        ),
        chart,
      ],
    );
  }
}

/// Colunas da tabela de metas.
Widget _goalColumns({
  required Widget name,
  required Widget current,
  required Widget target,
  required Widget gap,
  required Widget contribution,
}) {
  Widget end(int flex, Widget child) => Expanded(
    flex: flex,
    child: Align(alignment: Alignment.centerRight, child: child),
  );
  return Row(
    spacing: CntSpace.x5,
    children: [
      Expanded(flex: 4, child: name),
      end(2, current),
      Expanded(flex: 5, child: target),
      end(2, gap),
      end(3, contribution),
    ],
  );
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({
    super.key,
    required this.item,
    required this.wide,
    required this.onChanged,
  });

  final _RebalanceClassItem item;
  final bool wide;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final label = item.assetClass.label;
    final name = Row(
      spacing: CntSpace.x2,
      children: [
        Container(
          width: CntSpace.x2,
          height: CntSpace.x2,
          decoration: BoxDecoration(
            color: c.assetClassColor(label),
            shape: BoxShape.circle,
          ),
        ),
        Expanded(child: Text(label, style: t.bodyStrong)),
      ],
    );
    final current = Text(
      CntFormat.percent(item.currentPct, decimals: 1),
      style: t.bodyStrong,
    );
    final target = Semantics(
      container: true,
      label: label,
      child: CntSliderField(
        label: 'Meta',
        min: 0,
        max: 100,
        divisions: 100,
        editable: true,
        value: item.targetPct.clamp(0, 100),
        format: (value) =>
            CntFormat.percent(value, decimals: value % 1 == 0 ? 0 : 2),
        onChangeEnd: onChanged,
      ),
    );
    final gap = CntDelta.points(item.diffPp, neutral: true);
    final contribution = item.suggestedBuyBrl > 0
        ? CntAmount(item.suggestedBuyBrl, size: CntAmountSize.body)
        : Text('Sem aporte', style: t.caption);
    if (wide) {
      return _goalColumns(
        name: name,
        current: current,
        target: target,
        gap: gap,
        contribution: contribution,
      );
    }
    Widget pair(String label, Widget value) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CntSpace.x1_5,
      children: [
        Text(label, style: t.caption),
        Flexible(child: value),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        name,
        target,
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CntSpace.x3,
          runSpacing: CntSpace.x1,
          children: [
            pair('Atual', current),
            pair(CntTerm.desvioDaMeta.shortLabel, gap),
            if (item.suggestedBuyBrl > 0)
              pair('Aporte sugerido', contribution)
            else
              contribution,
          ],
        ),
      ],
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

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Grava os degraus. Nulo quando o servidor confirmou.
typedef SaveIncomeSteps = Future<Failure?> Function(List<IncomeStep> steps);

/// Abre "Editar degraus", a partir do que está gravado em [base]. Só fecha
/// sozinho depois da confirmação: uma falha mantém o que foi digitado.
Future<void> showIncomeStepsEditor(
  BuildContext context, {
  required JourneySettings base,
  required SaveIncomeSteps onSave,
  DateTime Function() now = DateTime.now,
}) {
  final draft = _StepsDraft(base.incomeSteps, onSave, now);
  return showCntRightDrawer<void>(
    context: context,
    title: 'Editar degraus',
    subtitle: 'Despesas do mês que os proventos podem cobrir',
    unsaved: draft.changed,
    body: _StepsEditor(draft),
    footer: _EditorFooter(draft),
  );
}

/// Um degrau em edição. O valor fica nulo até ser digitado.
class _StepRow {
  _StepRow(this.id, {this.label = '', this.value, this.fresh = false});
  final String id;
  String label;
  double? value;

  /// Acabou de ser criado: recebe o foco.
  bool fresh;

  IncomeStep get step =>
      IncomeStep(id: id, label: label.trim(), monthlyBrl: value ?? 0);
}

/// O que está sendo preenchido, à vista do corpo e do rodapé do painel.
class _StepsDraft extends ChangeNotifier {
  _StepsDraft(this._saved, this._onSave, this._now)
    : rows = [
        for (final step in _saved)
          _StepRow(step.id, label: step.label, value: step.monthlyBrl),
      ];

  final List<IncomeStep> _saved;
  final SaveIncomeSteps _onSave;
  final DateTime Function() _now;
  final List<_StepRow> rows;
  final changed = ValueNotifier(false);

  bool saving = false;
  Failure? failure;

  /// Os problemas só aparecem depois da primeira tentativa de salvar.
  bool _checked = false;

  List<IncomeStep> get steps => [for (final row in rows) row.step];
  bool get full => rows.length >= IncomeStep.maxOwn;

  Map<String, Set<IncomeStepIssue>> get issues =>
      _checked ? IncomeStepRules.check(steps) : const {};

  /// Sugestões que ainda não viraram degrau.
  List<String> get suggestions {
    final used = {for (final row in rows) row.label.trim().toLowerCase()};
    return [
      for (final name in IncomeStep.suggestions)
        if (!used.contains(name.toLowerCase())) name,
    ];
  }

  void edit(VoidCallback change) {
    change();
    final now = steps;
    changed.value =
        now.length != _saved.length ||
        now.indexed.any((e) => e.$2 != _saved[e.$1]);
    notifyListeners();
  }

  void add([String label = '']) => edit(
    () => rows.add(
      _StepRow(IncomeStep.newId(steps, _now()), label: label, fresh: true),
    ),
  );

  Future<void> save(BuildContext context) async {
    if (saving) return;
    _checked = true;
    if (issues.isNotEmpty) {
      failure = null;
      notifyListeners();
      return;
    }
    saving = true;
    failure = null;
    notifyListeners();
    final result = await _onSave(steps);
    // O painel foi fechado durante a gravação.
    if (!context.mounted) return;
    saving = false;
    failure = result;
    notifyListeners();
    if (result == null) Navigator.of(context).pop();
  }
}

class _EditorFooter extends StatelessWidget {
  const _EditorFooter(this.draft);
  final _StepsDraft draft;

  @override
  Widget build(BuildContext context) {
    final masked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) => CntActionBar(
        secondary: CntButton.quiet(
          label: 'Cancelar',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        primary: ValueListenableBuilder(
          valueListenable: draft.changed,
          builder: (context, changed, _) => CntButton(
            label: 'Salvar',
            loadingLabel: 'Salvando',
            loading: draft.saving,
            onPressed: masked || !changed ? null : () => draft.save(context),
          ),
        ),
      ),
    );
  }
}

class _StepsEditor extends StatelessWidget {
  const _StepsEditor(this.draft);
  final _StepsDraft draft;

  @override
  Widget build(BuildContext context) {
    final masked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    if (masked) {
      return CntEmptyState(
        kind: CntEmptyKind.masked,
        title: 'Valores ocultos',
        message: 'Mostre os valores para editar os degraus.',
        onAction: () => context.read<PrivacyCubit>().setMasked(false),
      );
    }
    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final issues = draft.issues;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x4,
          children: [
            Text(
              'Os degraus da meta acompanham a meta de independência e não '
              'mudam aqui.',
              style: context.cntText.body.copyWith(
                color: context.cnt.textSecondary,
              ),
            ),
            if (draft.failure case final failure?)
              CntNotice(
                type: CntNoticeType.error,
                title: 'Os degraus não foram gravados',
                message: failure.message,
                action: CntButton.ghost(
                  label: 'Tentar de novo',
                  icon: CntIcons.refresh,
                  size: CntControlSize.sm,
                  onPressed: () => draft.save(context),
                ),
              ),
            for (final (i, row) in draft.rows.indexed)
              _StepFields(
                row,
                key: ValueKey(row.id),
                number: i + 1,
                enabled: !draft.saving,
                issues: issues[row.id] ?? const {},
                onEdit: draft.edit,
                onRemove: () => draft.edit(() => draft.rows.remove(row)),
              ),
            if (draft.full)
              Text(
                'Máximo de ${IncomeStep.maxOwn} degraus próprios.',
                style: context.cntText.label,
              )
            else
              Wrap(
                spacing: CntSpace.x2,
                runSpacing: CntSpace.x2,
                children: [
                  CntButton.secondary(
                    label: 'Adicionar degrau',
                    icon: LucideIcons.plus,
                    size: CntControlSize.sm,
                    onPressed: draft.saving ? null : draft.add,
                  ),
                  for (final name in draft.suggestions)
                    CntButton.ghost(
                      label: name,
                      size: CntControlSize.sm,
                      onPressed: draft.saving ? null : () => draft.add(name),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _StepFields extends StatefulWidget {
  const _StepFields(
    this.row, {
    super.key,
    required this.number,
    required this.enabled,
    required this.issues,
    required this.onEdit,
    required this.onRemove,
  });

  final _StepRow row;
  final int number;
  final bool enabled;
  final Set<IncomeStepIssue> issues;
  final void Function(VoidCallback change) onEdit;
  final VoidCallback onRemove;

  @override
  State<_StepFields> createState() => _StepFieldsState();
}

class _StepFieldsState extends State<_StepFields> {
  late final _label = TextEditingController(text: widget.row.label);
  final _labelFocus = FocusNode(), _valueFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (!widget.row.fresh) return;
    widget.row.fresh = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        (_label.text.isEmpty ? _labelFocus : _valueFocus).requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _label.dispose();
    _labelFocus.dispose();
    _valueFocus.dispose();
    super.dispose();
  }

  String? get _labelError => [
    for (final issue in widget.issues)
      ?switch (issue) {
        IncomeStepIssue.emptyLabel => 'Dê um nome ao degrau',
        IncomeStepIssue.longLabel =>
          'Use até ${IncomeStep.maxLabel} caracteres',
        IncomeStepIssue.duplicateLabel => 'Já existe um degrau com este nome',
        IncomeStepIssue.invalidValue => null,
      },
  ].firstOrNull;

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final label = CntTextField(
      label: 'Nome',
      controller: _label,
      focusNode: _labelFocus,
      hint: 'Conta de luz',
      error: _labelError,
      enabled: widget.enabled,
      textInputAction: TextInputAction.next,
      inputFormatters: [LengthLimitingTextInputFormatter(IncomeStep.maxLabel)],
      onChanged: (text) => widget.onEdit(() => row.label = text),
    );
    final value = CntNumberField(
      label: 'Valor por mês',
      value: row.value,
      focusNode: _valueFocus,
      hint: '250,00',
      error: widget.issues.contains(IncomeStepIssue.invalidValue)
          ? 'Informe um valor maior que zero'
          : null,
      enabled: widget.enabled,
      onChanged: (value) => widget.onEdit(() => row.value = value),
    );
    final name = row.label.trim();
    final remove = Padding(
      // Alinha com o poço, abaixo do rótulo.
      padding: const EdgeInsets.only(top: CntSpace.x5),
      child: CntIconButton(
        icon: LucideIcons.trash2,
        tooltip: 'Remover ${name.isEmpty ? 'degrau ${widget.number}' : name}',
        onPressed: widget.enabled ? widget.onRemove : null,
      ),
    );
    final beside =
        MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min &&
        MediaQuery.textScalerOf(context).scale(1) <= 1.3;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Degrau ${widget.number}',
      child: beside
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x3,
              children: [
                Expanded(flex: 3, child: label),
                Expanded(flex: 2, child: value),
                remove,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                label,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CntSpace.x3,
                  children: [
                    Expanded(child: value),
                    remove,
                  ],
                ),
              ],
            ),
    );
  }
}

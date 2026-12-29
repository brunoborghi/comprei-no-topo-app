import 'package:comprei_no_topo_app/features/portfolio/domain/entities/fire_goal.dart';
import 'package:equatable/equatable.dart';

/// Um degrau da trilha da renda: quanto os proventos de um mês precisam cobrir.
final class IncomeStep extends Equatable {
  const IncomeStep({
    required this.id,
    required this.label,
    required this.monthlyBrl,
    this.custom = true,
  });

  static const maxOwn = 12, maxId = 24, maxLabel = 40;

  /// Nomes que o formulário sugere. O valor é sempre digitado.
  static const suggestions = [
    'Streaming',
    'Internet',
    'Conta de luz',
    'Mercado',
    'Aluguel',
  ];

  static const _goalPrefix = 'goal-';
  static const _goalPcts = [10, 25, 50, 75, 100];
  static const wholeGoalId = '${_goalPrefix}100';
  static bool isGoalId(String id) => id.startsWith(_goalPrefix);
  static String _goalLabel(int pct) =>
      pct == 100 ? 'Independência' : '$pct% da meta';

  /// A escada padrão, em frações da renda mensal da meta. Sem meta, não há.
  static List<IncomeStep> ladder(FireGoal? goal) => [
    if (goal != null && goal.income.isFinite && goal.income > 0)
      for (final pct in _goalPcts)
        IncomeStep(
          id: '$_goalPrefix$pct',
          label: _goalLabel(pct),
          monthlyBrl: goal.income * pct / 100,
          custom: false,
        ),
  ];

  /// Os degraus da meta e os próprios, do menor ao maior.
  static List<IncomeStep> trail(FireGoal? goal, Iterable<IncomeStep> own) =>
      List.unmodifiable(
        <IncomeStep>[...ladder(goal), ...own]..sort((a, b) {
          final byValue = a.monthlyBrl.compareTo(b.monthlyBrl);
          return byValue != 0 ? byValue : a.id.compareTo(b.id);
        }),
      );

  /// Um identificador que outro aparelho não repete.
  static String newId(Iterable<IncomeStep> own, DateTime now) {
    final taken = {for (final step in own) step.id};
    for (var stamp = now.microsecondsSinceEpoch; ; stamp++) {
      final id = 's${stamp.toRadixString(36)}';
      if (!taken.contains(id)) return id;
    }
  }

  final String id;
  final String label;

  /// Maior que zero. Sempre mascarável.
  final double monthlyBrl;

  /// Criado pela pessoa. Falso nos degraus derivados da meta.
  final bool custom;

  /// Dentro dos limites do contrato do Firestore.
  bool get isValidOwn =>
      custom &&
      id.isNotEmpty &&
      id.length <= maxId &&
      !isGoalId(id) &&
      label.trim().isNotEmpty &&
      label.length <= maxLabel &&
      monthlyBrl.isFinite &&
      monthlyBrl > 0;

  @override
  List<Object?> get props => [id, label, monthlyBrl, custom];
}

enum IncomeStepIssue { emptyLabel, longLabel, duplicateLabel, invalidValue }

/// O que impede a gravação dos degraus próprios.
abstract final class IncomeStepRules {
  static String _key(String label) =>
      label.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  static final _reserved = {
    for (final pct in IncomeStep._goalPcts) _key(IncomeStep._goalLabel(pct)),
  };

  static bool withinLimit(Iterable<IncomeStep> steps) =>
      steps.length <= IncomeStep.maxOwn;

  /// Os problemas de cada degrau, por identificador. Vazio, a lista pode ser
  /// gravada. O nome repetido é apontado a partir da segunda vez.
  static Map<String, Set<IncomeStepIssue>> check(Iterable<IncomeStep> steps) {
    final seen = {..._reserved};
    final issues = <String, Set<IncomeStepIssue>>{};
    for (final step in steps) {
      final label = _key(step.label);
      final found = {
        if (label.isEmpty)
          IncomeStepIssue.emptyLabel
        else if (step.label.trim().length > IncomeStep.maxLabel)
          IncomeStepIssue.longLabel
        else if (!seen.add(label))
          IncomeStepIssue.duplicateLabel,
        if (!step.monthlyBrl.isFinite || step.monthlyBrl <= 0)
          IncomeStepIssue.invalidValue,
      };
      if (found.isNotEmpty) issues[step.id] = found;
    }
    return issues;
  }

  /// Aplica sobre [current] só o que mudou de [base] para [edited]. O que outro
  /// aparelho criou ou alterou nesse meio-tempo continua.
  static List<IncomeStep> merge({
    required List<IncomeStep> base,
    required List<IncomeStep> current,
    required List<IncomeStep> edited,
  }) {
    final before = {for (final step in base) step.id: step};
    final after = {for (final step in edited) step.id: step};
    final present = {for (final step in current) step.id};
    return [
      for (final step in current)
        if (after[step.id] case final mine?)
          mine == before[step.id] ? step : mine
        else if (!before.containsKey(step.id))
          step,
      for (final step in edited)
        // Apagado em outro aparelho e não alterado aqui: continua apagado.
        if (!present.contains(step.id) && step != before[step.id]) step,
    ];
  }
}

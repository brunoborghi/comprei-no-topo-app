import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/fire_goal.dart';
import 'package:flutter_test/flutter_test.dart';

IncomeStep own(String id, String label, double value) =>
    IncomeStep(id: id, label: label, monthlyBrl: value);

void main() {
  test('escada padrão em frações da meta', () {
    final ladder = IncomeStep.ladder(const FireGoal(8000, 4, 1));
    expect(
      [for (final s in ladder) (s.id, s.label, s.monthlyBrl, s.custom)],
      [
        ('goal-10', '10% da meta', 800, false),
        ('goal-25', '25% da meta', 2000, false),
        ('goal-50', '50% da meta', 4000, false),
        ('goal-75', '75% da meta', 6000, false),
        ('goal-100', 'Independência', 8000, false),
      ],
    );
    expect(IncomeStep.ladder(null), isEmpty);
    expect(IncomeStep.ladder(const FireGoal(0, 4, 1)), isEmpty);
    expect(IncomeStep.ladder(const FireGoal(double.nan, 4, 1)), isEmpty);
  });

  test('os dois conjuntos juntos, em ordem de valor', () {
    final trail = IncomeStep.trail(const FireGoal(8000, 4, 1), [
      own('a', 'Mercado', 1200),
      own('b', 'Streaming', 55),
    ]);
    expect(
      [for (final s in trail) s.label],
      [
        'Streaming',
        '10% da meta',
        'Mercado',
        '25% da meta',
        '50% da meta',
        '75% da meta',
        'Independência',
      ],
    );
  });

  test('validação: nome vazio, longo ou repetido, valor não positivo', () {
    final issues = IncomeStepRules.check([
      own('ok', 'Conta de luz', 250),
      own('repetido', '  conta  de LUZ ', 90),
      own('vazio', ' ', 10),
      own('longo', 'x' * 41, 10),
      own('zero', 'Internet', 0),
      own('nan', 'Aluguel', double.nan),
      own('da-meta', 'Independência', 10),
    ]);
    expect(issues, {
      'repetido': {IncomeStepIssue.duplicateLabel},
      'vazio': {IncomeStepIssue.emptyLabel},
      'longo': {IncomeStepIssue.longLabel},
      'zero': {IncomeStepIssue.invalidValue},
      'nan': {IncomeStepIssue.invalidValue},
      'da-meta': {IncomeStepIssue.duplicateLabel},
    });
    List<IncomeStep> many(int n) => [
      for (var i = 0; i < n; i++) own('$i', 'Degrau $i', 1),
    ];
    expect(IncomeStepRules.withinLimit(many(12)), isTrue);
    expect(IncomeStepRules.withinLimit(many(13)), isFalse);
  });

  test('identificador novo cabe no contrato e não repete', () {
    final now = DateTime.utc(2026, 12, 29);
    final first = own(IncomeStep.newId(const [], now), 'A', 1);
    final second = own(IncomeStep.newId([first], now), 'B', 1);
    expect(second.id, isNot(first.id));
    expect(first.isValidOwn && second.isValidOwn, isTrue);
  });

  test('a junção aplica só a edição e mantém o outro aparelho', () {
    final base = [own('a', 'A', 1), own('b', 'B', 2), own('c', 'C', 3)];
    final current = [
      own('a', 'A', 10), // alterado lá
      own('b', 'B', 2),
      own('d', 'D', 4), // criado lá, e c apagado lá
    ];
    final edited = [
      own('a', 'A', 1),
      own('c', 'C', 3),
      own('e', 'E', 5), // criado aqui, e b apagado aqui
    ];
    expect(
      IncomeStepRules.merge(base: base, current: current, edited: edited),
      [own('a', 'A', 10), own('d', 'D', 4), own('e', 'E', 5)],
    );
    expect(
      IncomeStepRules.merge(
        base: base,
        current: current,
        edited: [own('a', 'A', 7), own('b', 'B', 2), own('c', 'C', 30)],
      ),
      [own('a', 'A', 7), own('b', 'B', 2), own('d', 'D', 4), own('c', 'C', 30)],
    );
  });
}

import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_year.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_engine.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_year_summary.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/journey_fixture.dart';

void main() {
  JourneyYear summary(JourneyInput input, int year) =>
      summarizeYear(input, JourneyEngine.pins(input), year);

  test('aportes do ano, com os meses e a soma', () {
    final input = journeyInput(
      balances: journeyBalances(
        '2025-11',
        [1, 2, 3, 4],
        contributions: {'2025-12': 100, '2026-01': 200.5, '2026-02': 300},
      ),
    );
    final year = summary(input, 2026);
    expect(year.contributionMonths, {1, 2});
    expect(year.contributionsBrl, closeTo(500.5, .01));
    expect(year.monthsElapsed, 12);
    expect(summary(input, 2025).contributionMonths, {12});
  });

  test('sem nenhuma entrada informada, os aportes não têm dado', () {
    final year = summary(
      journeyInput(balances: journeyBalances('2026-01', [1, 2])),
      2026,
    );
    expect(year.contributionMonths, isNull);
    expect(year.contributionsBrl, isNull);
  });

  test('mais comprado, com empate em ordem alfabética', () {
    final input = journeyInput(
      transactions: [
        journeyTx('2026-01-05', ticker: 'WEGE3'),
        journeyTx('2026-02-05', ticker: 'ITSA4'),
        journeyTx('2026-03-05', ticker: 'wege3'),
        journeyTx('2026-04-05', ticker: 'ITSA4'),
        journeyTx('2026-05-05', ticker: 'BBAS3'),
        journeyTx('2026-05-06', ticker: 'BBAS3', type: TransactionType.venda),
        journeyTx('2025-05-05', ticker: 'BBAS3'),
      ],
    );
    final year = summary(input, 2026);
    expect(year.purchases, 5);
    expect(year.mostBought, (ticker: 'ITSA4', purchases: 2));
    expect(summary(input, 2024).mostBought, isNull);
  });

  test('proventos: soma, melhor mês, maior pagador e a parte dele', () {
    final year = summary(
      journeyInput(
        income: [
          journeyIncome('2025-03-10', 60),
          journeyIncome('2025-03-12', 40, ticker: 'ITSA4'),
          journeyIncome('2025-09-10', 100, ticker: 'ITSA4'),
          journeyIncome('2025-10-10', 500, status: 'A Receber'),
        ],
      ),
      2025,
    );
    expect(year.incomeBrl, closeTo(200, .01));
    expect(year.incomeByMonth[2], closeTo(100, .01));
    expect(year.incomeByMonth[0], isNull);
    expect(year.bestIncomeMonth, 3);
    expect(year.topPayer, 'ITSA4');
    expect(year.topPayerSharePct, closeTo(70, .01));
  });

  test('ano sem proventos não vira zero', () {
    final year = summary(
      journeyInput(income: [journeyIncome('2024-03-10', 60)]),
      2025,
    );
    expect(year.incomeBrl, isNull);
    expect(year.incomeGrowthPct, isNull);
    expect(year.bestIncomeMonth, isNull);
    expect(year.topPayer, isNull);
    expect(year.topPayerSharePct, isNull);
  });

  group('variação dos proventos', () {
    test('ano fechado contra o anterior inteiro', () {
      final input = journeyInput(
        income: [
          journeyIncome('2024-03-10', 100),
          journeyIncome('2025-11-10', 152),
        ],
      );
      expect(summary(input, 2025).incomeGrowthPct, closeTo(52, .01));
    });

    test('sem ano anterior, não existe', () {
      final input = journeyInput(income: [journeyIncome('2025-03-10', 100)]);
      expect(summary(input, 2025).incomeGrowthPct, isNull);
    });

    test('ano corrente incompleto: até o mesmo dia do anterior', () {
      final input = journeyInput(
        now: DateTime.utc(2026, 6, 15),
        income: [
          journeyIncome('2025-02-10', 50),
          journeyIncome('2025-06-15', 50),
          journeyIncome('2025-06-16', 900),
          journeyIncome('2026-05-10', 120),
        ],
      );
      final year = summary(input, 2026);
      expect(year.open, isTrue);
      expect(year.monthsElapsed, 6);
      expect(year.incomeBrl, closeTo(120, .01));
      expect(year.incomeGrowthPct, closeTo(20, .01));
    });
  });

  test('lista cortada pela origem: só o que ela cobre inteiro', () {
    final input = journeyInput(
      incomeMonths: const [
        (month: '2025-03', total: 300),
        (month: '2026-03', total: 100),
      ],
      income: [
        journeyIncome('2026-03-10', 100),
        journeyIncome('2025-03-20', 10),
      ],
      incomeEntriesSince: DateTime.utc(2025, 3, 20),
    );
    expect(summary(input, 2025).incomeBrl, closeTo(300, .01));
    expect(summary(input, 2025).topPayer, isNull);
    expect(summary(input, 2026).topPayer, 'MXRF11');
    // O ano aberto compara dias, que faltam em 2025.
    expect(summary(input, 2026).incomeGrowthPct, isNull);
  });

  test('topos do ano antes de juntar e distância do topo', () {
    final input = journeyInput(
      balances: journeyBalances('2025-09', [
        100, 90, 80, 110, 120, 130, 125, null, 117, //
      ]),
    );
    final year = summary(input, 2026);
    expect(year.summitMonths, {1, 2});
    expect(year.fromSummitPct, closeTo(10, .01));
    expect(year.summitMonth, 2);
    expect(year.wealthByMonth.take(5), [120, 130, 125, null, 117]);
    final before = summary(input, 2025);
    expect(before.summitMonths, {12});
    expect(before.fromSummitPct, 0);
    expect(summary(input, 2024).fromSummitPct, isNull);
  });

  test('o topo de um ano anterior não ganha mês', () {
    final year = summary(
      journeyInput(balances: journeyBalances('2025-11', [100, 200, 150])),
      2026,
    );
    expect(year.fromSummitPct, closeTo(25, .01));
    expect(year.summitMonth, isNull);
  });

  group('a história inteira', () {
    const build = BuildJourney();

    test('anos com transação ou saldo, do primeiro ao corrente', () {
      final journey = build(
        journeyInput(
          transactions: [
            journeyTx('2022-03-15'),
            journeyTx('2024-03-15', type: TransactionType.venda),
          ],
          balances: journeyBalances('2025-12', [1, 2]),
        ),
      );
      expect(journey.years.map((y) => y.year), [2022, 2024, 2025, 2026]);
      expect(journey.initialYear, 2026);
      expect(journey.months, 57);
      expect(journey.years.last.investingYears, 4);
      expect(journey.years.first.investingYears, 0);
    });

    test('em janeiro abre no ano anterior', () {
      final input = journeyInput(
        transactions: [journeyTx('2025-03-15'), journeyTx('2027-01-02')],
        balances: journeyBalances('2026-12', [1]),
        now: DateTime.utc(2027, 1, 10),
      );
      expect(build(input).initialYear, 2026);
    });

    test('em janeiro, carteira nova abre no ano que tem', () {
      final input = journeyInput(
        transactions: [journeyTx('2027-01-02')],
        now: DateTime.utc(2027, 1, 10),
      );
      expect(build(input).initialYear, 2027);
    });

    test('sem transação nem saldo, não há anos', () {
      final journey = build(journeyInput());
      expect(journey.years, isEmpty);
      expect(journey.pins, isEmpty);
      expect(journey.months, isNull);
    });
  });
}

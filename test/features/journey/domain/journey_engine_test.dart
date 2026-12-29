import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/journey_fixture.dart';

void main() {
  List<JourneyPin> pins(JourneyInput input, JourneyKind kind) =>
      JourneyEngine.pins(input).where((pin) => pin.kind == kind).toList();
  DateTime day(int y, int m, int d) => DateTime.utc(y, m, d);

  group('primeira compra', () {
    test('é a compra mais antiga com data válida', () {
      final pin = pins(
        journeyInput(
          transactions: [
            journeyTx('2024-05-02', ticker: 'WEGE3'),
            journeyTx('sem data'),
            journeyTx('2022-01-10', type: TransactionType.aporte),
            journeyTx('2022-02-10', status: 'Cancelado'),
            journeyTx('2023-03-15'),
          ],
        ),
        JourneyKind.start,
      ).single;
      expect(pin.id, 'start');
      expect(pin.date, day(2023, 3, 15));
      expect(pin.ticker, 'ITSA4');
    });

    test('sem compra não existe, nem aniversário', () {
      expect(
        JourneyEngine.pins(
          journeyInput(
            transactions: [
              journeyTx('2022-01-10', type: TransactionType.aporte),
            ],
          ),
        ),
        isEmpty,
      );
    });
  });

  group('primeiro provento', () {
    test('é o primeiro pagamento já recebido', () {
      final pin = pins(
        journeyInput(
          income: [
            journeyIncome('2024-02-10', 10),
            journeyIncome('2023-08-10', 8, ticker: 'KNCR11'),
            journeyIncome('2023-01-10', 8, status: 'A Receber'),
          ],
        ),
        JourneyKind.firstIncome,
      ).single;
      expect(pin.id, 'first-income');
      expect(pin.date, day(2023, 8, 10));
      expect(pin.ticker, 'KNCR11');
    });

    test('no mesmo dia, vale a ordem alfabética', () {
      for (final tickers in [
        ['XPML11', 'HGLG11'],
        ['HGLG11', 'XPML11'],
      ]) {
        final pin = pins(
          journeyInput(
            income: [
              for (final t in tickers)
                journeyIncome('2024-02-10', 10, ticker: t),
            ],
          ),
          JourneyKind.firstIncome,
        ).single;
        expect(pin.ticker, 'HGLG11');
      }
    });

    test('com a lista cortada pela origem, não há primeiro', () {
      expect(
        pins(
          journeyInput(
            income: [journeyIncome('2024-02-10', 10)],
            incomeEntriesSince: day(2024, 2, 10),
          ),
          JourneyKind.firstIncome,
        ),
        isEmpty,
      );
    });
  });

  group('novo topo', () {
    test('só a partir do quarto mês com saldo', () {
      final pin = pins(
        journeyInput(
          balances: journeyBalances('2024-01', [10, 20, 30, 40, 35]),
        ),
        JourneyKind.wealthSummit,
      ).single;
      expect(pin.id, 'summit/2024-04');
      expect(pin.date, day(2024, 4, 30));
      expect(pin.count, 1);
      expect(pin.since, isNull);
    });

    test('meses seguidos viram um, no último', () {
      final found = pins(
        journeyInput(
          balances: journeyBalances('2024-01', [
            10, 9, 8, 7, 11, 12, 13, 12, 14, 14, //
          ]),
        ),
        JourneyKind.wealthSummit,
      );
      expect(found.map((p) => (p.id, p.count)), [
        ('summit/2024-07', 3),
        ('summit/2024-09', 1),
      ]);
      expect(found.first.since, day(2024, 5, 31));
    });

    test('mês sem saldo não é zero e não quebra nem cria sequência', () {
      final found = pins(
        journeyInput(
          balances: journeyBalances('2024-01', [
            10, null, 9, 8, null, 11, null, 12, 5, //
          ]),
        ),
        JourneyKind.wealthSummit,
      );
      expect(found.map((p) => (p.id, p.count)), [('summit/2024-08', 2)]);
      expect(
        pins(
          journeyInput(
            balances: journeyBalances('2024-01', [10, null, null, null, 12]),
          ),
          JourneyKind.wealthSummit,
        ),
        isEmpty,
      );
    });

    test('no mês em andamento, vale o dia do relatório', () {
      final months = journeyBalances('2026-09', [10, 11, 12, 13]);
      final last = months.removeLast();
      final pin = pins(
        journeyInput(
          balances: [
            ...months,
            (
              month: last.month,
              label: last.label,
              date: DateTime(2026, 12, 28),
              wealth: last.wealth,
              invested: last.invested,
              contribution: null,
            ),
          ],
        ),
        JourneyKind.wealthSummit,
      ).single;
      expect(pin.date, day(2026, 12, 28));
    });
  });

  group('mês recorde de proventos', () {
    test('só a partir do sétimo mês desde o primeiro', () {
      final found = pins(
        journeyInput(
          incomeMonths: const [
            (month: '2024-01', total: 10),
            (month: '2024-06', total: 50),
            (month: '2024-07', total: 50),
            (month: '2024-08', total: 60),
            (month: '2024-09', total: 0),
            (month: '2025-02', total: 72),
          ],
        ),
        JourneyKind.incomeRecord,
      );
      expect(found.map((p) => (p.id, p.date, p.amountBrl)), [
        ('income-record/2024-08', day(2024, 8, 31), 60.0),
        ('income-record/2025-02', day(2025, 2, 28), 72.0),
      ]);
    });

    /// Os meses com marco, com o primeiro provento um ano antes.
    List<String> records(List<double> totals) => [
      for (final pin in pins(
        journeyInput(
          incomeMonths: [
            (month: '2023-01', total: 100),
            for (final (i, total) in totals.indexed)
              (month: '2024-0${i + 1}', total: total),
          ],
        ),
        JourneyKind.incomeRecord,
      ))
        pin.id.split('/').last,
    ];

    test('19% acima do recorde anterior não marca; 20% marca', () {
      expect(records([119]), isEmpty);
      expect(records([119.99]), isEmpty);
      expect(records([120]), ['2024-01']);
    });

    test('a comparação é com o maior mês, tenha virado marco ou não', () {
      // Altas de 10%: nenhuma marca, mesmo passando de 120.
      expect(records([110, 121, 133]), isEmpty);
      // 150 é 50% acima do primeiro mês, e só 13% acima do maior.
      expect(records([110, 121, 133, 150]), isEmpty);
      expect(records([110, 121, 133, 90, 160]), ['2024-05']);
    });

    test('no mês corrente, a data não passa de hoje; o futuro não conta', () {
      final found = pins(
        journeyInput(
          incomeMonths: const [
            (month: '2026-01', total: 10),
            (month: '2026-12', total: 20),
            (month: '2027-01', total: 30),
          ],
        ),
        JourneyKind.incomeRecord,
      );
      expect(found.single.date, day(2026, 12, 28));
    });
  });

  group('aniversário', () {
    test('um por ano completo, até hoje', () {
      final found = pins(
        journeyInput(
          transactions: [journeyTx('2023-12-28')],
          now: DateTime.utc(2026, 12, 28),
        ),
        JourneyKind.anniversary,
      );
      expect(found.map((p) => (p.id, p.count)), [
        ('anniversary/1', 1),
        ('anniversary/2', 2),
        ('anniversary/3', 3),
      ]);
      expect(
        pins(
          journeyInput(
            transactions: [journeyTx('2023-12-28')],
            now: DateTime.utc(2026, 12, 27),
          ),
          JourneyKind.anniversary,
        ),
        hasLength(2),
      );
    });

    test('29 de fevereiro vira 28 fora dos bissextos', () {
      final found = pins(
        journeyInput(
          transactions: [journeyTx('2020-02-29')],
          now: DateTime.utc(2024, 3),
        ),
        JourneyKind.anniversary,
      );
      expect(found.map((p) => p.date), [
        day(2021, 2, 28),
        day(2022, 2, 28),
        day(2023, 2, 28),
        day(2024, 2, 29),
      ]);
    });
  });

  test('com leitura incompleta não há marco algum', () {
    expect(
      JourneyEngine.pins(
        journeyInput(
          transactions: [journeyTx('2020-01-10')],
          balances: journeyBalances('2024-01', [1, 2, 3, 4, 5]),
          income: [journeyIncome('2024-02-10', 10)],
          complete: false,
        ),
      ),
      isEmpty,
    );
  });

  test('em ordem de data e, no empate, na ordem dos tipos', () {
    final found = JourneyEngine.pins(
      journeyInput(
        transactions: [journeyTx('2023-04-30')],
        income: [
          journeyIncome('2023-04-30', 5),
          journeyIncome('2024-04-10', 9),
        ],
        balances: journeyBalances('2024-01', [1, 2, 3, 4]),
        now: DateTime.utc(2024, 5),
      ),
    );
    expect(found.map((p) => p.kind), [
      JourneyKind.start,
      JourneyKind.firstIncome,
      JourneyKind.wealthSummit,
      JourneyKind.incomeRecord,
      JourneyKind.anniversary,
    ]);
  });

  test('duas leituras iguais dão os mesmos marcos, sem dado pessoal no id', () {
    JourneyInput read() => journeyInput(
      transactions: [journeyTx('2023-03-15', totalBrl: 98765)],
      income: [
        journeyIncome('2023-08-10', 4321),
        journeyIncome('2024-08-10', 5432),
      ],
      balances: journeyBalances('2024-01', [1, 2, 3, 4, 5, 4, 6]),
    );
    final first = JourneyEngine.pins(read());
    expect(JourneyEngine.pins(read()), first);
    final ids = first.map((p) => p.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    expect(ids.join(), isNot(matches(RegExp('ITSA4|MXRF11|98765|4321|5432'))));
  });
}

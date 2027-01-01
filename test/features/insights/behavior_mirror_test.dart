import 'package:comprei_no_topo_app/features/insights/domain/entities/mirror_reading.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/behavior_mirror.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/journey_fixture.dart';

void main() {
  List<PortfolioTransactionEntity> buys(Map<String, int> counts) => [
    for (final MapEntry(key: ticker, value: count) in counts.entries)
      for (var i = 0; i < count; i++) journeyTx('2026-03-10', ticker: ticker),
  ];
  final twelve = buys({'ITSA4': 12});

  MirrorInput input({
    List<PortfolioTransactionEntity>? transactions,
    List<MirrorMonth> months = const [],
    List<MirrorPosition> positions = const [],
  }) => MirrorInput(
    transactions: transactions ?? twelve,
    months: months,
    positions: positions,
    now: DateTime.utc(2026, 12, 28),
  );

  MirrorReading? reading(
    MirrorReadingId id,
    MirrorInput input, [
    MirrorPrices prices = const MirrorPrices(assessed: 0, nearHigh: 0),
  ]) => BehaviorMirror.read(
    input,
    prices,
  ).where((reading) => reading.id == id).firstOrNull;

  group('histórico curto', () {
    test('com 11 compras não há número; com 12, há', () {
      const prices = MirrorPrices(assessed: 11, nearHigh: 4);
      final eleven = input(transactions: twelve.skip(1).toList());
      expect(BehaviorMirror.read(eleven, prices), isEmpty);
      expect(BehaviorMirror.read(input(), prices), isNotEmpty);
    });

    test('só a compra conta', () {
      final mixed = input(
        transactions: [
          ...twelve.skip(1),
          for (final type in TransactionType.values)
            if (type != TransactionType.compra)
              journeyTx('2026-03-10', type: type),
        ],
      );
      expect(mixed.purchases, 11);
      expect(
        BehaviorMirror.read(
          mixed,
          const MirrorPrices(assessed: 11, nearHigh: 0),
        ),
        isEmpty,
      );
    });
  });

  group('compras perto da máxima', () {
    test('14 de 40 são 35%', () {
      final found = reading(
        MirrorReadingId.nearHigh,
        input(transactions: buys({'ITSA4': 40})),
        const MirrorPrices(assessed: 40, nearHigh: 14),
      )!;
      expect((found.count, found.sample, found.pct), (14, 40, 35));
    });

    test('a amostra é a das avaliadas, e o resto é contado', () {
      final wallet = input(transactions: buys({'ITSA4': 40}));
      const prices = MirrorPrices(assessed: 34, nearHigh: 12);
      expect(reading(MirrorReadingId.nearHigh, wallet, prices)!.sample, 34);
      expect(BehaviorMirror.skipped(wallet, prices), 6);
    });

    test('nenhuma avaliada não é zero: a leitura não existe', () {
      const prices = MirrorPrices(assessed: 0, nearHigh: 0);
      expect(reading(MirrorReadingId.nearHigh, input(), prices), isNull);
      expect(BehaviorMirror.skipped(input(), prices), 12);
    });
  });

  group('aportes depois de alta', () {
    MirrorMonth month(String month, {double? put, double? pct}) =>
        (month: month, contribution: put, returnPct: pct);

    test('só os meses com aporte e com o retorno do mês anterior', () {
      final found = reading(
        MirrorReadingId.afterRise,
        input(
          months: [
            month('2025-11', put: 100, pct: 2),
            month('2025-12', put: 100, pct: -1),
            month('2026-01', put: 100, pct: 0),
            // O mês anterior ficou parado, e não em alta.
            month('2026-02', put: 50, pct: 3),
            // Sem aporte, e com um fluxo que a origem não informa.
            month('2026-03', put: 0, pct: 4),
            month('2026-04', pct: 5),
            month('2026-05', put: 100),
            // O retorno de maio não é conhecido.
            month('2026-06', put: 100, pct: 1),
          ],
        ),
      )!;
      // Com aporte e anterior conhecido: dez, jan, fev e mai.
      expect((found.count, found.sample), (2, 4));
    });

    test('um mês que falta não empresta o retorno do outro', () {
      expect(
        reading(
          MirrorReadingId.afterRise,
          input(
            months: [
              month('2026-01', put: 100, pct: 5),
              month('2026-03', put: 100, pct: 5),
            ],
          ),
        ),
        isNull,
      );
    });
  });

  group('ativos mais comprados', () {
    test('soma os três por número de compras', () {
      final found = reading(
        MirrorReadingId.fewAssets,
        input(transactions: buys({'A': 2, 'B': 9, 'C': 7, 'D': 6, 'E': 1})),
      )!;
      expect((found.count, found.sample), (22, 25));
    });

    test('o mesmo ativo com e sem sufixo é um só', () {
      final found = reading(
        MirrorReadingId.fewAssets,
        input(
          transactions: buys({
            'VALE3': 3,
            'vale3.SA': 3,
            'B': 3,
            'C': 3,
            'D': 1,
          }),
        ),
      )!;
      expect((found.count, found.sample), (12, 13));
    });

    test('compra sem código fica na amostra e fora dos três', () {
      final found = reading(
        MirrorReadingId.fewAssets,
        input(transactions: [...twelve, journeyTx('2026-03-10', ticker: null)]),
      )!;
      expect((found.count, found.sample), (12, 13));
    });
  });

  group('posições sem compra recente', () {
    MirrorInput wallet(List<MirrorPosition> positions) => input(
      transactions: [
        ...twelve,
        journeyTx('2024-01-10', ticker: 'OLD3'),
        // Doze meses completos hoje.
        journeyTx('2024-02-10', ticker: 'EDGE3'),
        journeyTx('2025-12-28', ticker: 'EDGE3'),
        journeyTx('2024-02-10', ticker: 'NEW3'),
        journeyTx('2025-12-29', ticker: 'NEW3'),
      ],
      positions: positions,
    );

    test('pela última compra, com o peso somado', () {
      final found = reading(
        MirrorReadingId.untouched,
        wallet(const [
          (ticker: 'OLD3', weightPct: 10.5),
          (ticker: 'EDGE3', weightPct: 7.5),
          (ticker: 'NEW3', weightPct: 30),
          (ticker: 'ITSA4', weightPct: 52),
        ]),
      )!;
      expect((found.count, found.sample, found.weightPct), (2, 4, 18));
    });

    test('posição sem compra registrada não entra na amostra', () {
      final found = reading(
        MirrorReadingId.untouched,
        wallet(const [
          (ticker: 'OLD3', weightPct: 10),
          (ticker: 'GIFT3', weightPct: 90),
        ]),
      )!;
      expect((found.count, found.sample, found.weightPct), (1, 1, 10));
    });

    test('peso desconhecido não vira zero', () {
      final found = reading(
        MirrorReadingId.untouched,
        wallet(const [
          (ticker: 'OLD3', weightPct: null),
          (ticker: 'EDGE3', weightPct: 7),
        ]),
      )!;
      expect((found.count, found.weightPct), (2, null));
    });

    test('nenhuma parada: zero posições, sem peso', () {
      final found = reading(
        MirrorReadingId.untouched,
        wallet(const [(ticker: 'ITSA4', weightPct: 100)]),
      )!;
      expect((found.count, found.sample, found.weightPct), (0, 1, null));
    });

    test('sem posição, a leitura não existe', () {
      expect(reading(MirrorReadingId.untouched, wallet(const [])), isNull);
    });
  });

  test('a ordem é a da aba, e a mesma carteira dá a mesma leitura', () {
    final wallet = input(
      months: const [
        (month: '2026-01', contribution: 1, returnPct: 1),
        (month: '2026-02', contribution: 1, returnPct: 1),
      ],
      positions: const [(ticker: 'ITSA4', weightPct: 100)],
    );
    const prices = MirrorPrices(assessed: 12, nearHigh: 3);
    final found = BehaviorMirror.read(wallet, prices);
    expect(found.map((reading) => reading.id), MirrorReadingId.values);
    expect(BehaviorMirror.read(wallet, prices), found);
  });
}

import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_crossing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_tops.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_engine.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_tops_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/journey_fixture.dart';
import '../../../support/journey_tops_fixture.dart';

void main() {
  final buy = topsBuy('2025-07-10');
  TickerTops read(Map<String, double> closes, {double quantity = 10}) {
    final asset = tickersWithPurchases(
      [buy],
      [topsAsset('WEGE3', quantity: quantity)],
    ).single;
    return readTickerTops(asset, topsSeries('WEGE3', closes));
  }

  final input = journeyInput(
    transactions: [buy],
    balances: journeyBalances('2025-06', [1, 2, 3, 4, 5, 6, 7, 8]),
  );

  group('redução dos preços', () {
    test('até o limite, nada muda', () {
      expect(samplePrices([1, 2, 3], max: 3), [1, 2, 3]);
      expect(samplePrices([]), isEmpty);
    });

    test('acima dele, passos iguais com o primeiro e o último', () {
      expect(samplePrices([for (var i = 0; i < 9; i++) i * 1.0], max: 5), [
        0, 2, 4, 6, 8, //
      ]);
      final many = samplePrices([for (var i = 0; i < 1250; i++) i * 1.0]);
      expect(many, hasLength(60));
      expect((many.first, many.last), (0, 1249));
      expect(many.toSet(), hasLength(60));
    });

    test('o limite é o da peça do museu', () {
      expect(maxCrossingPoints, CntCrossingFrame.maxPoints);
    });
  });

  group('ativos com velas', () {
    test('do comprado mais recentemente, juntando grafias do ticker', () {
      final found = tickersWithPurchases(
        [
          topsBuy('2025-01-10', ticker: 'VALE3'),
          topsBuy('2025-03-10', ticker: 'ITSA4'),
          topsBuy('2025-02-10', ticker: 'vale3.SA'),
          topsBuy('2025-04-10', ticker: 'VENDIDO3'),
          journeyTx('2025-05-01', ticker: 'BBAS3', type: TransactionType.jcp),
        ],
        [topsAsset('VALE3'), topsAsset('ITSA4', quantity: 0)],
      );
      expect(
        [for (final a in found) (a.ticker, a.purchases, a.holding)],
        [('VENDIDO3', 1, false), ('ITSA4', 1, false), ('VALE3', 2, true)],
      );
    });

    test('sem preço de mercado ou com curva própria, fica fora', () {
      expect(
        tickersWithPurchases(
          [
            topsBuy(
              '2025-01-10',
              ticker: 'CDB',
              assetClass: AssetClass.rendaFixa,
            ),
            topsBuy('2025-01-10', ticker: 'CURVA'),
            topsBuy('2025-01-10', ticker: 'TESOURO'),
          ],
          [
            topsAsset('CURVA', customProductId: 'x'),
            topsAsset('TESOURO', assetClass: AssetClass.tesouro),
          ],
        ),
        isEmpty,
      );
    });
  });

  test('a leitura de um ativo traz a travessia, os preços e a queda', () {
    final tops = read(overcomeCloses);
    final (:crossing, :prices) = tops.crossings.single;
    expect(crossing.status, CrossingStatus.overcome);
    expect(crossing.days, 429);
    expect(prices, [100, 75, 99, 101, 106.2]);
    expect(tops.drops.single.held, isTrue);
    expect(tops.notEvaluated, 0);
    // Encerrada, não vira peça e não guarda preços.
    final closed = read(crossingCloses, quantity: 0).crossings.single;
    expect(closed.crossing.status, CrossingStatus.closed);
    expect(closed.prices, isEmpty);
  });

  group('marcos', () {
    test('sem a leitura das velas, a saída é a de antes', () {
      final before = JourneyEngine.pins(input);
      expect(before.map((pin) => pin.kind).toSet(), {
        JourneyKind.start,
        JourneyKind.wealthSummit,
        JourneyKind.anniversary,
      });
      expect(JourneyEngine.pins(input, tops: [read(crossingCloses)]), before);
    });

    test('topo superado e queda atravessada, com id estável', () {
      final pins = JourneyEngine.pins(input, tops: [read(overcomeCloses)]);
      final added = pins.where((pin) => pin.pct != null).toList();
      expect(added, hasLength(2));
      expect(added[0].id, 'top/WEGE3/2025-07-10/1');
      expect(added[0].kind, JourneyKind.topOvercome);
      expect(added[0].date, DateTime.utc(2026, 9, 12));
      expect(added[0].count, 429);
      expect(added[0].pct, closeTo(6.2, 1e-9));
      expect(added[1].id, 'held/WEGE3/2025-07-10');
      expect(added[1].kind, JourneyKind.heldThroughDrop);
      expect(added[1].pct, closeTo(-25, 1e-9));
      expect(added.every((p) => p.kind.group == JourneyGroup.tops), isTrue);
      expect([...pins]..sort((a, b) => a.date.compareTo(b.date)), pins);
    });

    test('compra durante a queda', () {
      final asset = tickersWithPurchases(
        [buy, topsBuy('2025-12-01', price: 75)],
        [topsAsset('WEGE3')],
      ).single;
      final tops = readTickerTops(asset, topsSeries('WEGE3', overcomeCloses));
      final pin = JourneyEngine.pins(
        input,
        tops: [tops],
      ).singleWhere((pin) => pin.kind == JourneyKind.boughtTheDrop);
      expect((pin.id, pin.count), ('dip/WEGE3/2025-07-10', 1));
    });

    test('com a história incompleta, nenhum', () {
      final partial = journeyInput(transactions: [buy], complete: false);
      expect(
        JourneyEngine.pins(partial, tops: [read(overcomeCloses)]),
        isEmpty,
      );
    });
  });

  test('os números de topos do ano só existem com a avaliação completa', () {
    final tops = [read(overcomeCloses)];
    final partial = const BuildJourney()(input, tops: tops).years.last;
    expect((partial.topsOvercome, partial.longestCrossing), (null, null));
    final years = const BuildJourney()(
      input,
      tops: tops,
      topsKnown: true,
    ).years;
    expect(
      [for (final y in years) (y.year, y.topsOvercome)],
      [(2025, 0), (2026, 1)],
    );
    expect(years.last.longestCrossing?.count, 429);
    expect(years.first.longestCrossing, isNull);
  });
}

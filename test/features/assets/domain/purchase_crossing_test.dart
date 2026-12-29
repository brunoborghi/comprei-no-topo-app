import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_crossing.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2025);
  DateTime on(int day) => start.add(Duration(days: day));
  CandleBarEntity bar(int day, double close) => CandleBarEntity(
    time: on(day).add(const Duration(hours: 13)).millisecondsSinceEpoch ~/ 1000,
    open: close,
    high: close,
    low: close,
    close: close,
    volume: 1,
  );
  PortfolioTransactionEntity tx(
    int day, {
    double price = 100,
    double quantity = 10,
    TransactionType type = TransactionType.compra,
    double? factor,
    CurrencyCode currency = CurrencyCode.brl,
  }) => PortfolioTransactionEntity(
    id: '$day-${type.name}',
    ownerId: 'u',
    date: on(day).toIso8601String().substring(0, 10),
    group: type.defaultGroup,
    type: type,
    ticker: 'ALFA3',
    assetClass: AssetClass.acoesBr,
    quantity: quantity,
    unitPrice: price,
    eventFactor: factor,
    currency: currency,
    totalBrl: 0,
    feesBrl: 0,
    status: '',
    notes: '',
    createdAt: start,
    updatedAt: start,
  );
  List<CandleBarEntity> bars(Map<int, double> closes) => [
    for (final MapEntry(:key, :value) in closes.entries) bar(key, value),
  ];

  group('travessia', () {
    // Antes da compra, de 80 a 100: pagar 100 é perto da máxima.
    const before = {0: 80.0, 5: 100.0, 10: 100.0};
    List<PurchaseCrossing> read(
      Map<int, double> after, {
      List<PortfolioTransactionEntity>? transactions,
      bool holding = true,
    }) {
      final candles = bars({...before, ...after});
      return readCrossings(
        readPurchases(transactions ?? [tx(10)], candles, currency: 'BRL'),
        candles,
        holding: holding,
      );
    }

    test('em travessia: o último fechamento está abaixo do pago', () {
      final crossing = read({20: 105, 40: 90, 60: 88.6}).single;
      expect(crossing.status, CrossingStatus.crossing);
      expect(crossing.days, 50);
      expect(crossing.changePct, closeTo(-11.4, 1e-9));
      expect(crossing.overcomeOn, isNull);
    });

    test('superada: conta até o pregão depois do último abaixo', () {
      final crossing = read({20: 90, 30: 101, 40: 95, 50: 100, 90: 106.2});
      expect(crossing.single.status, CrossingStatus.overcome);
      expect(crossing.single.overcomeOn, on(50));
      expect(crossing.single.days, 40);
      expect(crossing.single.changePct, closeTo(6.2, 1e-9));
    });

    test('nunca ficou abaixo', () {
      expect(read({20: 100, 40: 110}).single.status, CrossingStatus.held);
      // A diferença de ponto flutuante não é queda.
      expect(read({20: 100 - 1e-12}).single.status, CrossingStatus.held);
    });

    test('voltar em menos de 30 dias não é travessia, em 30 é', () {
      expect(read({20: 90, 39: 101}).single.status, CrossingStatus.held);
      expect(read({20: 90, 40: 101}).single.status, CrossingStatus.overcome);
    });

    test('posição encerrada abaixo do pago', () {
      expect(
        read({40: 90}, holding: false).single.status,
        CrossingStatus.closed,
      );
      // A que já voltou continua superada.
      expect(
        read({40: 90, 50: 101}, holding: false).single.status,
        CrossingStatus.overcome,
      );
    });

    test('sem avaliação fica fora', () {
      expect(
        read(
          {40: 90},
          transactions: [
            tx(-1), // antes da primeira vela
            tx(10, currency: CurrencyCode.usd),
            tx(10, price: 900), // longe do preço do dia
            tx(10, price: 81), // avaliada, mas longe da máxima
          ],
        ),
        isEmpty,
      );
    });

    test('compra de hoje, sem pregão depois', () {
      final crossing = read({}).single;
      expect(crossing.status, CrossingStatus.held);
      expect((crossing.days, crossing.changePct), (0, 0));
    });

    test('desdobramento entre a compra e hoje', () {
      final crossing = read(
        {40: 90, 60: 104},
        transactions: [
          tx(10, price: 200),
          tx(30, type: TransactionType.desdobramento, factor: 2),
        ],
      ).single;
      expect(crossing.status, CrossingStatus.overcome);
      expect((crossing.price, crossing.paid), (200, 100));
      expect(crossing.changePct, closeTo(4, 1e-9));
    });

    test('compras do mesmo dia têm ordem, contando as que ficam fora', () {
      final crossings = read(
        {40: 90},
        transactions: [tx(10), tx(10, price: 81), tx(10, price: 99)],
      );
      expect([for (final c in crossings) c.order], [1, 3]);
    });
  });

  group('quedas', () {
    List<RecoveredDrop> read(
      Map<int, double> closes, [
      List<PortfolioTransactionEntity> more = const [],
    ]) => readDrops([tx(0), ...more], bars(closes));
    const dip = {0: 90.0, 10: 100.0, 20: 85.0, 30: 75.0, 40: 90.0, 50: 100.0};

    test('caiu 25%, voltou e não houve venda', () {
      final drop = read(dip).single;
      expect((drop.peakOn, drop.recoveredOn), (on(10), on(50)));
      expect(drop.depthPct, closeTo(-25, 1e-9));
      expect(drop.days, 40);
      expect((drop.held, drop.boughtDuring), (true, 0));
    });

    test('queda de 20% conta, e menor que isso não', () {
      expect(read({0: 100, 10: 80, 20: 100}), hasLength(1));
      expect(read({0: 100, 10: 80.01, 20: 100}), isEmpty);
    });

    test('queda aberta não gera nada', () {
      expect(read({0: 100, 10: 70, 20: 99}), isEmpty);
    });

    test('venda parcial no meio', () {
      final drop = read(dip, [
        tx(25, type: TransactionType.venda, quantity: 1),
      ]).single;
      expect(drop.held, isFalse);
    });

    test('venda fora da queda não conta', () {
      for (final day in [5, 10, 50, 60]) {
        expect(
          read(dip, [
            tx(day, type: TransactionType.venda, quantity: 1),
          ]).single.held,
          isTrue,
          reason: 'dia $day',
        );
      }
      // Tudo vendido no dia em que o preço voltou.
      expect(
        read(dip, [tx(50, type: TransactionType.venda)]).single.held,
        isTrue,
      );
    });

    test('zerar a posição encerra a queda', () {
      final sale = tx(35, type: TransactionType.venda);
      expect(read(dip, [sale]), isEmpty);
      expect(read(dip, [sale, tx(40)]), isEmpty);
    });

    test('compra durante a queda, só em pregão fundo', () {
      final drop = read(dip, [tx(20), tx(30), tx(30), tx(31), tx(40)]).single;
      expect((drop.boughtDuring, drop.held), (2, true));
    });

    test('duas quedas seguidas', () {
      final drops = read({...dip, 60: 110, 70: 80, 80: 111, 90: 112});
      expect([for (final d in drops) d.peakOn], [on(10), on(60)]);
      expect([for (final d in drops) d.recoveredOn], [on(50), on(80)]);
      expect(drops.last.depthPct, closeTo((80 / 110 - 1) * 100, 1e-9));
    });

    test('o pico é de quando já havia posição', () {
      expect(readDrops([tx(25)], bars(dip)), isEmpty);
    });

    test('venda depois de desdobramento usa a quantidade nova', () {
      final drop = read(dip, [
        tx(12, type: TransactionType.desdobramento, factor: 2),
        tx(25, type: TransactionType.venda),
      ]).single;
      expect(drop.held, isFalse);
    });
  });
}

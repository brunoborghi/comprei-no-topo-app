import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/trade_groups.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2025);
  CandleBarEntity bar(int day, {double low = 10, double high = 40}) =>
      CandleBarEntity(
        time:
            start.add(Duration(days: day, hours: 13)).millisecondsSinceEpoch ~/
            1000,
        open: low,
        high: high,
        low: low,
        close: high,
        volume: 1,
      );
  PortfolioTransactionEntity tx(
    int day, {
    double? price = 30,
    double? quantity = 10,
    TransactionType type = TransactionType.compra,
    double? factor,
    CurrencyCode currency = CurrencyCode.brl,
  }) => PortfolioTransactionEntity(
    id: '$day',
    ownerId: 'u',
    date: start.add(Duration(days: day)).toIso8601String().substring(0, 10),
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
  // A faixa anterior é de 10 a 40: o terço de cima começa em 30.
  final candles = [for (var i = 0; i < 20; i++) bar(i)];
  TradeMark only(PurchaseReading reading) => reading.purchases.single;

  test('compra no terço superior', () {
    final reading = readPurchases([tx(10, price: 35)], candles);
    expect(only(reading).nearTop, isTrue);
    expect((reading.nearTop, reading.assessed, reading.total), (1, 1, 1));
  });

  test('compra no limite do terço conta, e abaixo dele não', () {
    expect(only(readPurchases([tx(10)], candles)).nearTop, isTrue);
    expect(
      only(readPurchases([tx(10, price: 29.99)], candles)).nearTop,
      isFalse,
    );
    expect(topThird(10, 40), 30);
  });

  test('a faixa é a anterior ao dia da compra', () {
    // No próprio dia, o preço foi a 100. A compra a 90 estava acima de tudo que
    // veio antes, e a 30 seguiria no terço da faixa antiga.
    final spike = [...candles.take(10), bar(10, high: 100)];
    expect(only(readPurchases([tx(10)], spike)).nearTop, isTrue);
  });

  test('só as 52 semanas anteriores contam', () {
    final old = [bar(0, low: 1, high: 90), bar(500), bar(501)];
    // Com a máxima antiga de 90, 30 ficaria no terço de baixo.
    expect(only(readPurchases([tx(501)], old)).nearTop, isTrue);
  });

  test('compra anterior ao histórico fica fora da contagem', () {
    final reading = readPurchases([tx(-5), tx(0), tx(10)], candles);
    expect([for (final p in reading.purchases) p.nearTop], [null, null, true]);
    expect((reading.assessed, reading.total), (1, 3));
  });

  test('sem velas, nada é avaliado', () {
    final reading = readPurchases([tx(10)], const []);
    expect(only(reading).nearTop, isNull);
    expect(only(reading).changePct, isNull);
    expect((reading.low, reading.high, reading.price), (null, null, null));
    expect(reading.best, isNull);
  });

  test('faixa sem variação não tem terço de cima', () {
    final flat = [for (var i = 0; i < 20; i++) bar(i, low: 30, high: 30)];
    expect(only(readPurchases([tx(10)], flat)).nearTop, isFalse);
  });

  test('variação desde a compra, melhor e pior', () {
    final reading = readPurchases(
      [tx(5, price: 20), tx(10, price: 40), tx(12, price: null)],
      candles,
      price: 30,
    );
    expect(reading.best!.changePct, closeTo(50, .001));
    expect(reading.worst!.changePct, closeTo(-25, .001));
    expect((reading.low, reading.high), (10, 40));
  });

  test('desdobramento e grupamento levam o preço para a escala de hoje', () {
    final reading = readPurchases(
      [
        tx(10, price: 60),
        tx(11, type: TransactionType.desdobramento, factor: 4),
        tx(12, type: TransactionType.grupamento, factor: 2),
      ],
      candles,
      price: 30,
    );
    expect(only(reading).price, 60);
    expect(only(reading).adjustedPrice, 30);
    expect(only(reading).changePct, closeTo(0, .001));
    expect(only(reading).nearTop, isTrue);
  });

  test('preço longe da vela do dia e outra moeda não são avaliados', () {
    expect(only(readPurchases([tx(10, price: 300)], candles)).nearTop, isNull);
    final other = readPurchases(
      [tx(10, currency: CurrencyCode.usd)],
      candles,
      currency: 'BRL',
    );
    expect(only(other).nearTop, isNull);
    expect(only(other).changePct, isNull);
  });

  test('vendas e proventos entram sem avaliação', () {
    final reading = readPurchases([
      tx(3, type: TransactionType.venda),
      tx(4, type: TransactionType.jcp),
      tx(5, type: TransactionType.taxaCorretagem),
    ], candles);
    expect(
      [for (final m in reading.marks) m.kind],
      [TradeKind.sale, TradeKind.income],
    );
    expect(reading.total, 0);
  });

  test('até 24 compras, uma marca por compra', () {
    final marks = readPurchases([
      for (var i = 0; i < 24; i++) tx(i),
    ], candles).purchases;
    expect(groupPurchases(marks), hasLength(24));
  });

  test('acima de 24, vizinhas se agrupam com a contagem', () {
    final marks = readPurchases(
      [
        for (var i = 0; i < 48; i++)
          tx(i, price: i == 1 ? 40 : 20, quantity: i == 1 ? 10 : 30),
      ],
      [for (var i = 0; i < 60; i++) bar(i)],
      price: 25,
    ).purchases;
    final groups = groupPurchases(marks);
    expect(groups.length, lessThanOrEqualTo(24));
    expect(groups.fold<int>(0, (sum, g) => sum + g.count), 48);
    final first = groups.first;
    expect((first.count, first.nearTopCount, first.nearTop), (2, 1, true));
    // Média ponderada: 30 a 20 e 10 a 40.
    expect((first.quantity, first.price), (40, 25));
    expect(first.changePct, closeTo(0, .001));
    expect(
      (first.date, first.until),
      (start, start.add(const Duration(days: 1))),
    );
    expect(groups.last.nearTop, isFalse);
  });
}

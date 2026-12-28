import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/trade_groups.dart';
import 'package:flutter_test/flutter_test.dart';

CandleBarEntity _bar(DateTime at) => CandleBarEntity(
  time: at.millisecondsSinceEpoch ~/ 1000,
  open: 10,
  high: 11,
  low: 9,
  close: 10,
  volume: 1,
);

TradeMark _mark(int day, {TradeKind kind = TradeKind.purchase}) => TradeMark(
  kind: kind,
  date: DateTime.utc(2026, 3, day),
  quantity: 10,
  price: 10,
);

void main() {
  int time(int day, [int hour = 0]) =>
      DateTime.utc(2026, 3, day, hour).millisecondsSinceEpoch ~/ 1000;
  // Segunda a sexta, 2 a 6 e 9 a 13.
  final daily = [
    for (final day in [2, 3, 4, 5, 6, 9, 10, 11, 12, 13])
      _bar(DateTime.utc(2026, 3, day)),
  ];

  test('cada movimento vai à vela do dia, ou à anterior sem pregão', () {
    final placed = tradesOnBars([_mark(4), _mark(7), _mark(20)], daily);
    expect([for (final t in placed) t.time], [time(4), time(6), time(13)]);
  });

  test('antes da primeira vela fica fora', () {
    expect(tradesOnBars([_mark(1)], daily), isEmpty);
    expect(tradesOnBars([_mark(4)], const []), isEmpty);
  });

  test('no intradiário, a primeira vela do dia', () {
    final bars = [
      for (final day in [4, 5])
        for (final hour in [13, 14, 15]) _bar(DateTime.utc(2026, 3, day, hour)),
    ];
    expect(tradesOnBars([_mark(5)], bars).single.time, time(5, 13));
  });

  test('na mesma vela, junta os do mesmo tipo e separa os demais', () {
    final placed = tradesOnBars([
      _mark(6),
      _mark(7),
      _mark(7, kind: TradeKind.sale),
    ], daily);
    expect(placed, hasLength(2));
    final buys = placed.firstWhere((t) => t.mark.kind == TradeKind.purchase);
    expect(buys.mark.count, 2);
    expect(buys.mark.quantity, 20);
  });
}

import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';

/// Acima de [limit] compras, as vizinhas viram uma só: o período é dividido em
/// [limit] partes iguais.
List<TradeMark> groupPurchases(
  Iterable<TradeMark> purchases, {
  int limit = 24,
}) {
  final sorted = purchases.toList()..sort((a, b) => a.date.compareTo(b.date));
  if (sorted.length <= limit) return sorted;
  final from = sorted.first.date;
  final span = sorted.last.date.difference(from).inDays + 1;
  final groups = <int, List<TradeMark>>{};
  for (final mark in sorted) {
    final slot = mark.date.difference(from).inDays * limit ~/ span;
    (groups[slot] ??= []).add(mark);
  }
  return [for (final group in groups.values) mergeTrades(group)];
}

/// Uma marca para movimentos vizinhos do mesmo tipo, em ordem de data.
TradeMark mergeTrades(List<TradeMark> group) {
  if (group.length == 1) return group.single;
  double? average(double? Function(TradeMark mark) of) {
    var sum = 0.0, weight = 0.0;
    for (final mark in group) {
      final value = of(mark), quantity = mark.quantity;
      if (value == null || quantity == null || quantity <= 0) return null;
      sum += value * quantity;
      weight += quantity;
    }
    return sum / weight;
  }

  final known = group.where((mark) => mark.nearTop != null);
  final adjusted = average((mark) => mark.adjustedPrice);
  // O preço de agora, tirado de qualquer compra comparada.
  final now = switch (group.where((m) => m.changePct != null).firstOrNull) {
    TradeMark(:final adjustedPrice?, :final changePct?) =>
      adjustedPrice * (1 + changePct / 100),
    _ => null,
  };
  return TradeMark(
    kind: group.first.kind,
    date: group.first.date,
    until: group.last.until ?? group.last.date,
    quantity: group.every((mark) => mark.quantity != null)
        ? group.fold<double>(0, (sum, mark) => sum + mark.quantity!)
        : null,
    price: average((mark) => mark.price),
    adjustedPrice: adjusted,
    nearTop: known.isEmpty ? null : known.any((mark) => mark.nearTop!),
    changePct: adjusted == null || now == null
        ? null
        : (now / adjusted - 1) * 100,
    count: group.fold(0, (sum, mark) => sum + mark.count),
    nearTopCount: group.fold(0, (sum, mark) => sum + mark.nearTopCount),
  );
}

/// Um movimento, ou vários do mesmo tipo, na vela que começa em [time].
typedef TradeOnBar = ({int time, TradeMark mark});

/// Leva cada movimento à vela do dia dele: a primeira do dia ou, sem pregão, a
/// anterior. O que é de antes da primeira vela fica fora.
List<TradeOnBar> tradesOnBars(
  Iterable<TradeMark> marks,
  List<CandleBarEntity> bars,
) {
  if (bars.isEmpty) return const [];
  DateTime day(int time) {
    final at = DateTime.fromMillisecondsSinceEpoch(time * 1000, isUtc: true);
    return DateTime.utc(at.year, at.month, at.day);
  }

  // Só a primeira vela de cada dia.
  final days = <DateTime>[], times = <int>[];
  for (final bar in bars) {
    final at = day(bar.time);
    if (days.isNotEmpty && days.last == at) continue;
    days.add(at);
    times.add(bar.time);
  }
  int? timeOf(TradeMark mark) {
    var low = 0, high = days.length;
    while (low < high) {
      final middle = (low + high) >> 1;
      days[middle].isAfter(mark.date) ? high = middle : low = middle + 1;
    }
    return low == 0 ? null : times[low - 1];
  }

  final visible = marks.where((mark) => timeOf(mark) != null).toList();
  final grouped = [
    ...groupPurchases(visible.where((m) => m.kind == TradeKind.purchase)),
    ...visible.where((m) => m.kind != TradeKind.purchase),
  ];
  final onBars = <(int, TradeKind), List<TradeMark>>{};
  for (final mark in grouped) {
    (onBars[(timeOf(mark)!, mark.kind)] ??= []).add(mark);
  }
  return [
    for (final MapEntry(key: (time, _), value: group) in onBars.entries)
      (time: time, mark: mergeTrades(group)),
  ]..sort((a, b) => a.time.compareTo(b.time));
}

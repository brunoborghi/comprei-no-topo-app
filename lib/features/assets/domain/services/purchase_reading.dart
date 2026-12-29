import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';

/// O que as compras de um ativo dizem contra o preço dele: quais foram perto da
/// máxima e quanto cada uma variou.
final class PurchaseReading extends Equatable {
  const PurchaseReading({
    required this.marks,
    required this.low,
    required this.high,
    required this.price,
  });

  /// Movimentos em ordem de data: compras, vendas e proventos.
  final List<TradeMark> marks;

  /// Faixa das últimas 52 semanas e o preço de agora. Nulos sem velas.
  final double? low, high, price;

  Iterable<TradeMark> get purchases =>
      marks.where((mark) => mark.kind == TradeKind.purchase);
  Iterable<TradeMark> get _assessed =>
      purchases.where((mark) => mark.nearTop != null);

  int get total => purchases.length;
  int get assessed => _assessed.length;
  int get nearTop => _assessed.where((mark) => mark.nearTop!).length;

  TradeMark? get best => _extreme((a, b) => a > b);
  TradeMark? get worst => _extreme((a, b) => a < b);

  TradeMark? _extreme(bool Function(double a, double b) wins) {
    TradeMark? found;
    for (final mark in purchases) {
      final change = mark.changePct;
      if (change == null) continue;
      if (found == null || wins(change, found.changePct!)) found = mark;
    }
    return found;
  }

  @override
  List<Object?> get props => [marks, low, high, price];
}

/// Parte de baixo do terço superior de uma faixa.
double topThird(double low, double high) => low + (high - low) * 2 / 3;

/// O preço de uma compra é o de um pregão. Longe da vela do dia, há um
/// desdobramento que a carteira não conhece, e comparar daria uma conclusão
/// falsa.
const _priceTolerance = .2;

/// Folga relativa ao comparar preços. É só a do ponto flutuante.
const priceSlack = 1e-9;
const _year = Duration(days: 364);

/// [transactions] são as do ativo. [candles] são diárias, na moeda [currency] e
/// na escala de hoje. Sem elas, os movimentos saem sem avaliação.
PurchaseReading readPurchases(
  Iterable<PortfolioTransactionEntity> transactions,
  List<CandleBarEntity> candles, {
  String? currency,
  double? price,
}) {
  final bars = [
    for (final bar in candles)
      if (bar.high.isFinite && bar.low.isFinite && bar.low > 0)
        (day: candleDay(bar), low: bar.low, high: bar.high, close: bar.close),
  ]..sort((a, b) => a.day.compareTo(b.day));
  final now = price ?? bars.lastOrNull?.close;

  ({double low, double high})? range(DateTime from, DateTime before) {
    double? low, high;
    for (final bar in bars) {
      if (bar.day.isBefore(from) || !bar.day.isBefore(before)) continue;
      low = low == null || bar.low < low ? bar.low : low;
      high = high == null || bar.high > high ? bar.high : high;
    }
    return low == null ? null : (low: low, high: high!);
  }

  final dated = datedTransactions(transactions);

  bool? nearTop(DateTime day, double paid) {
    final of = range(day.subtract(_year), day);
    if (of == null) return null;
    final session = bars.lastWhere((bar) => !bar.day.isAfter(day));
    if (paid < session.low * (1 - _priceTolerance) ||
        paid > session.high * (1 + _priceTolerance)) {
      return null;
    }
    final line = topThird(of.low, of.high);
    // O limite do terço conta. A folga é só a do ponto flutuante.
    return of.high > of.low && paid >= line - line * priceSlack;
  }

  final marks = <TradeMark>[];
  for (final (:tx, :day) in dated) {
    final kind = switch (tx.type) {
      TransactionType.compra => TradeKind.purchase,
      TransactionType.venda => TradeKind.sale,
      final type when type.isIncome => TradeKind.income,
      _ => null,
    };
    if (kind == null) continue;
    final paid = tx.unitPrice;
    final valid = paid != null && paid.isFinite && paid > 0;
    if (kind == TradeKind.income || !valid) {
      marks.add(TradeMark(kind: kind, date: day, quantity: tx.quantity));
      continue;
    }
    final adjusted = paid / splitsSince(dated, day);
    final comparable =
        currency == null || currency.toUpperCase() == tx.currency.code;
    final near = kind == TradeKind.purchase && comparable
        ? nearTop(day, adjusted)
        : null;
    marks.add(
      TradeMark(
        kind: kind,
        date: day,
        quantity: tx.quantity?.abs(),
        price: paid,
        adjustedPrice: comparable ? adjusted : null,
        nearTop: near,
        changePct:
            kind == TradeKind.purchase && comparable && now != null && now > 0
            ? (now / adjusted - 1) * 100
            : null,
        nearTopCount: near == true ? 1 : 0,
      ),
    );
  }
  final end = bars.lastOrNull?.day.add(const Duration(days: 1));
  final year = end == null ? null : range(end.subtract(_year), end);
  return PurchaseReading(
    marks: List.unmodifiable(marks),
    low: year?.low,
    high: year?.high,
    price: now,
  );
}

/// O dia do pregão de uma vela, em UTC.
DateTime candleDay(CandleBarEntity bar) {
  final at = DateTime.fromMillisecondsSinceEpoch(bar.time * 1000, isUtc: true);
  return DateTime.utc(at.year, at.month, at.day);
}

typedef DatedTransaction = ({PortfolioTransactionEntity tx, DateTime day});

/// As transações com data, da mais antiga à mais recente. No mesmo dia, vale a
/// ordem em que vieram.
List<DatedTransaction> datedTransactions(
  Iterable<PortfolioTransactionEntity> transactions,
) {
  final dated =
      [
        for (final (i, tx) in transactions.indexed)
          if (tx.parsedDate case final date?)
            (i, (tx: tx, day: DateTime.utc(date.year, date.month, date.day))),
      ]..sort((a, b) {
        final byDay = a.$2.day.compareTo(b.$2.day);
        return byDay != 0 ? byDay : a.$1.compareTo(b.$1);
      });
  return [for (final (_, row) in dated) row];
}

/// Quantas unidades de hoje valem uma da data de [day]. No mesmo dia, a compra
/// vem antes do evento, como na conta da posição.
double splitsSince(List<DatedTransaction> dated, DateTime day) {
  var factor = 1.0;
  for (final (:tx, day: at) in dated) {
    final f = tx.eventFactor;
    if (at.isBefore(day) || f == null || f <= 0) continue;
    if (tx.type == TransactionType.desdobramento) factor *= f;
    if (tx.type == TransactionType.grupamento) factor *= f < 1 ? f : 1 / f;
  }
  return factor;
}

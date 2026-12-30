import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';

import 'purchase_reading.dart';

enum CrossingStatus {
  /// O último fechamento está abaixo do preço pago.
  crossing,

  /// Ficou abaixo do preço pago e voltou, em 30 dias ou mais.
  overcome,

  /// Nunca fechou abaixo, ou voltou em menos de 30 dias.
  held,

  /// Está abaixo do preço pago, sem posição.
  closed,
}

/// O que aconteceu depois de uma compra perto da máxima.
final class PurchaseCrossing extends Equatable {
  const PurchaseCrossing({
    required this.status,
    required this.boughtOn,
    required this.order,
    required this.price,
    required this.paid,
    required this.days,
    required this.changePct,
    this.overcomeOn,
  });

  final CrossingStatus status;

  /// Dia em UTC.
  final DateTime boughtOn;

  /// Entre as compras do mesmo dia, a partir de 1, na ordem do histórico.
  final int order;

  /// O preço pago, como no registro.
  final double price;

  /// [price] na escala das velas.
  final double paid;

  /// Dias corridos da compra à volta ao preço pago ou, sem ela, à última vela.
  final int days;

  /// Do preço pago ao último fechamento.
  final double changePct;

  /// O primeiro pregão depois do último fechamento abaixo do preço pago.
  final DateTime? overcomeOn;

  @override
  List<Object?> get props => [
    status,
    boughtOn,
    order,
    price,
    paid,
    days,
    changePct,
    overcomeOn,
  ];
}

/// Uma queda de 20% ou mais que já voltou ao pico, com a posição em carteira.
final class RecoveredDrop extends Equatable {
  const RecoveredDrop({
    required this.peakOn,
    required this.recoveredOn,
    required this.depthPct,
    required this.held,
    required this.boughtDuring,
  });

  final DateTime peakOn, recoveredOn;

  /// Do pico ao menor fechamento. Negativo.
  final double depthPct;

  /// Não houve venda entre o pico e a recuperação.
  final bool held;

  /// Compras em pregão que fechou em 80% do pico ou menos.
  final int boughtDuring;

  int get days => recoveredOn.difference(peakOn).inDays;

  @override
  List<Object?> get props => [
    peakOn,
    recoveredOn,
    depthPct,
    held,
    boughtDuring,
  ];
}

/// Voltar antes disto é oscilação, e não travessia.
const _shortestCrossing = 30;
const _dropLevel = .8;

typedef DailyClose = ({DateTime day, double close});

/// Os fechamentos válidos, em ordem.
List<DailyClose> dailyCloses(List<CandleBarEntity> candles) => [
  for (final bar in candles)
    if (bar.close.isFinite && bar.close > 0)
      (day: candleDay(bar), close: bar.close),
]..sort((a, b) => a.day.compareTo(b.day));

bool _below(double price, double level) => price < level - level * priceSlack;

/// A travessia de cada compra perto da máxima de [reading], contra as mesmas
/// [candles]. Compra que não deu para avaliar fica fora. [holding] diz se ainda
/// há posição no ativo.
List<PurchaseCrossing> readCrossings(
  PurchaseReading reading,
  List<CandleBarEntity> candles, {
  required bool holding,
}) {
  final closes = dailyCloses(candles);
  final sameDay = <DateTime, int>{};
  final crossings = <PurchaseCrossing>[];
  for (final mark in reading.purchases) {
    final order = sameDay.update(mark.date, (n) => n + 1, ifAbsent: () => 1);
    final price = mark.price, paid = mark.adjustedPrice;
    if (mark.nearTop != true || price == null || paid == null) continue;
    final after = [
      for (final bar in closes)
        if (bar.day.isAfter(mark.date)) bar,
    ];
    final lastBelow = after.lastIndexWhere((bar) => _below(bar.close, paid));
    int until(DateTime day) => day.difference(mark.date).inDays;
    DateTime? overcomeOn;
    final CrossingStatus status;
    if (lastBelow < 0) {
      status = CrossingStatus.held;
    } else if (lastBelow == after.length - 1) {
      status = holding ? CrossingStatus.crossing : CrossingStatus.closed;
    } else {
      final back = after[lastBelow + 1].day;
      if (until(back) >= _shortestCrossing) {
        overcomeOn = back;
        status = CrossingStatus.overcome;
      } else {
        status = CrossingStatus.held;
      }
    }
    crossings.add(
      PurchaseCrossing(
        status: status,
        boughtOn: mark.date,
        order: order,
        price: price,
        paid: paid,
        days: after.isEmpty ? 0 : until(overcomeOn ?? after.last.day),
        changePct: after.isEmpty ? 0 : (after.last.close / paid - 1) * 100,
        overcomeOn: overcomeOn,
      ),
    );
  }
  return List.unmodifiable(crossings);
}

/// Há quantos dias dura a compra em travessia mais antiga. Nulo sem nenhuma.
int? oldestCrossingDays(Iterable<PurchaseCrossing> crossings) {
  int? oldest;
  for (final crossing in crossings) {
    if (crossing.status == CrossingStatus.crossing &&
        (oldest == null || crossing.days > oldest)) {
      oldest = crossing.days;
    }
  }
  return oldest;
}

/// As quedas que um ativo atravessou com posição em carteira. Só as que já
/// voltaram ao pico: uma queda aberta não conta nada. Zerar a posição encerra a
/// queda em andamento, e a compra seguinte começa outro pico.
///
/// [transactions] são as do ativo. [candles] são diárias, na escala de hoje.
List<RecoveredDrop> readDrops(
  Iterable<PortfolioTransactionEntity> transactions,
  List<CandleBarEntity> candles,
) {
  // No mesmo dia, a compra vem antes do evento, e a venda por último.
  final dated = datedTransactions(transactions);
  final moves =
      [for (final (i, row) in dated.indexed) (i, _rank(row.tx.type), row)]
        ..sort((a, b) {
          final byDay = a.$3.day.compareTo(b.$3.day);
          if (byDay != 0) return byDay;
          return a.$2 != b.$2 ? a.$2.compareTo(b.$2) : a.$1.compareTo(b.$1);
        });
  final drops = <RecoveredDrop>[];
  DailyClose? peak;
  var lowest = double.infinity, quantity = 0.0, bought = 0, next = 0;
  var open = false, sold = false;

  void restart(DailyClose? from) {
    peak = from;
    lowest = double.infinity;
    bought = 0;
    open = sold = false;
  }

  for (final bar in dailyCloses(candles)) {
    final top = peak;
    final deep = top != null && !_below(top.close * _dropLevel, bar.close);
    final recovered = top != null && open && !_below(bar.close, top.close);
    var soldBefore = false, boughtToday = 0;
    while (next < moves.length && !moves[next].$3.day.isAfter(bar.day)) {
      final (:tx, :day) = moves[next++].$3;
      final before = quantity;
      quantity = _apply(quantity, tx);
      if (tx.type == TransactionType.compra && day == bar.day) boughtToday++;
      if (top == null || !day.isAfter(top.day)) continue;
      // Vender no dia em que o preço volta não é vender na queda.
      if (day == bar.day && recovered) continue;
      if (tx.type == TransactionType.venda) soldBefore = true;
      if (before > 0 && quantity <= 0) {
        // Uma compra depois, antes do próximo pregão, já é outra posição.
        restart(null);
        soldBefore = false;
      }
    }
    final from = peak;
    if (from == null) {
      if (quantity > 0) restart(bar);
      continue;
    }
    sold = sold || soldBefore;
    if (recovered) {
      drops.add(
        RecoveredDrop(
          peakOn: from.day,
          recoveredOn: bar.day,
          depthPct: (lowest / from.close - 1) * 100,
          held: !sold,
          boughtDuring: bought,
        ),
      );
      restart(quantity > 0 ? bar : null);
      continue;
    }
    if (quantity <= 0) {
      restart(null);
      continue;
    }
    if (!open && !_below(bar.close, from.close)) {
      restart(bar);
      continue;
    }
    if (bar.close < lowest) lowest = bar.close;
    if (deep) {
      open = true;
      bought += boughtToday;
    }
  }
  return List.unmodifiable(drops);
}

int _rank(TransactionType type) => switch (type) {
  TransactionType.compra || TransactionType.aporte => 0,
  TransactionType.venda || TransactionType.retirada => 2,
  _ => 1,
};

/// A quantidade depois de [tx], na escala do dia dela. Aqui só importa se há
/// posição, então os eventos são aplicados em ordem.
double _apply(double quantity, PortfolioTransactionEntity tx) {
  final moved = (tx.quantity ?? 0).abs(), factor = tx.eventFactor;
  final split = factor != null && factor > 0;
  final after = switch (tx.type) {
    TransactionType.compra ||
    TransactionType.aporte ||
    TransactionType.bonificacao => quantity + moved,
    TransactionType.venda || TransactionType.retirada => quantity - moved,
    TransactionType.desdobramento when quantity > 0 =>
      split ? quantity * factor : quantity + moved,
    TransactionType.grupamento when quantity > 0 =>
      split ? quantity * (factor < 1 ? factor : 1 / factor) : quantity - moved,
    _ => quantity,
  };
  // O resto de uma venda total é só arredondamento.
  return after > quantity * 1e-9 ? after : 0;
}

import 'package:equatable/equatable.dart';

enum TradeKind { purchase, sale, income }

/// Um movimento do titular sobre as velas, ou um grupo de compras vizinhas. O
/// Mercado não conhece a carteira: quem a conhece entrega estes pontos.
final class TradeMark extends Equatable {
  const TradeMark({
    required this.kind,
    required this.date,
    this.until,
    this.quantity,
    this.price,
    this.adjustedPrice,
    this.nearTop,
    this.changePct,
    this.count = 1,
    this.nearTopCount = 0,
  });

  final TradeKind kind;

  /// O dia do movimento. Num grupo, o do primeiro.
  final DateTime date;

  /// O dia do último movimento de um grupo.
  final DateTime? until;

  /// Num grupo, a soma. [price] é então a média ponderada.
  final double? quantity, price;

  /// [price] na escala das velas, depois de desdobramentos e grupamentos.
  final double? adjustedPrice;

  /// Pago no terço de cima das 52 semanas anteriores. Nulo quando não deu para
  /// avaliar. Num grupo, basta uma das compras.
  final bool? nearTop;

  /// Quanto o preço mudou desde a compra.
  final double? changePct;
  final int count, nearTopCount;

  @override
  List<Object?> get props => [
    kind,
    date,
    until,
    quantity,
    price,
    adjustedPrice,
    nearTop,
    changePct,
    count,
    nearTopCount,
  ];
}

import 'package:equatable/equatable.dart';

/// Um número antes e depois da compra. [before] é nulo quando ainda não existe,
/// como o preço médio na primeira compra.
typedef PurchaseChange = ({double? before, double after});

/// O que a compra digitada muda na carteira. O que não se sabe é nulo, e nunca
/// zero.
final class PurchasePreview extends Equatable {
  const PurchasePreview({
    required this.ticker,
    required this.assetWeightPct,
    this.className,
    this.classWeightPct,
    this.classTargetPct,
    this.averagePriceBrl,
    this.belowHighPct,
    this.magicNumberPct,
    this.crossesWeightLimit = false,
    this.nearHigh = false,
  });

  final String ticker;
  final PurchaseChange assetWeightPct;
  final String? className;
  final PurchaseChange? classWeightPct;
  final double? classTargetPct;
  final PurchaseChange? averagePriceBrl;

  /// Quanto o preço digitado está abaixo da máxima de 52 semanas, em porcento.
  /// Negativo acima dela.
  final double? belowHighPct;

  /// Progresso do Magic Number. Revelaria a quantidade: aparece mascarado.
  final PurchaseChange? magicNumberPct;

  /// A compra leva o ativo de menos do limite acompanhado para ele ou mais.
  final bool crossesWeightLimit;

  /// O preço digitado está perto da máxima de 52 semanas.
  final bool nearHigh;

  @override
  List<Object?> get props => [
    ticker,
    assetWeightPct,
    className,
    classWeightPct,
    classTargetPct,
    averagePriceBrl,
    belowHighPct,
    magicNumberPct,
    crossesWeightLimit,
    nearHigh,
  ];
}

import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_crossing.dart';
import 'package:equatable/equatable.dart';

/// Uma compra perto da máxima. [prices] são os fechamentos do dia dela até o
/// último, já reduzidos, na escala do preço pago. Só há preços quando a compra
/// está em travessia ou foi superada.
typedef JourneyCrossing = ({PurchaseCrossing crossing, List<double> prices});

/// O que as velas de um ativo disseram das compras dele.
final class TickerTops extends Equatable {
  const TickerTops({
    required this.ticker,
    required this.currency,
    required this.crossings,
    required this.drops,
    required this.notEvaluated,
  });

  final String ticker;

  /// Código da moeda das velas.
  final String currency;
  final List<JourneyCrossing> crossings;
  final List<RecoveredDrop> drops;

  /// Compras sem preço da época para comparar.
  final int notEvaluated;

  @override
  List<Object?> get props => [
    ticker,
    currency,
    for (final (:crossing, :prices) in crossings) ...[crossing, prices],
    drops,
    notEvaluated,
  ];
}

/// A avaliação das compras contra os preços, terminada ou não.
final class JourneyEvaluation extends Equatable {
  const JourneyEvaluation({
    required this.tops,
    required this.failed,
    required this.done,
    required this.total,
    required this.notEvaluated,
  });

  /// Os ativos já avaliados.
  final List<TickerTops> tops;

  /// Ativos cujos preços não vieram.
  final Set<String> failed;

  /// Ativos com resposta, entre [total].
  final int done, total;

  /// Compras sem avaliação, por qualquer motivo. Zero até terminar.
  final int notEvaluated;

  bool get finished => done >= total;

  @override
  List<Object?> get props => [tops, failed, done, total, notEvaluated];
}

import 'package:comprei_no_topo_app/features/insights/domain/entities/mirror_reading.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/behavior_mirror.dart';
import 'package:equatable/equatable.dart';

/// A aba Espelho.
final class MirrorView extends Equatable {
  const MirrorView({
    required this.purchases,
    this.readings = const [],
    this.skipped = 0,
  });

  /// A partir de quantas compras há o que ler.
  static const minPurchases = BehaviorMirror.minPurchases;

  /// Todas as compras da carteira.
  final int purchases;
  final List<MirrorReading> readings;

  /// Compras sem a faixa de preço de 52 semanas.
  final int skipped;

  bool get short => purchases < minPurchases;

  @override
  List<Object?> get props => [purchases, readings, skipped];
}

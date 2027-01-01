import 'package:equatable/equatable.dart';

/// As leituras do histórico de compras, na ordem da aba.
enum MirrorReadingId {
  nearHigh('near_high'),
  afterRise('after_rise'),
  fewAssets('few_assets'),
  untouched('untouched');

  const MirrorReadingId(this.id);
  final String id;
}

/// Quantos casos de uma amostra. Descreve e não qualifica.
final class MirrorReading extends Equatable {
  const MirrorReading({
    required this.id,
    required this.count,
    required this.sample,
    this.weightPct,
  }) : assert(sample > 0 && count >= 0 && count <= sample);

  final MirrorReadingId id;
  final int count, sample;

  /// O peso somado das posições contadas em [MirrorReadingId.untouched].
  final double? weightPct;

  double get pct => count * 100 / sample;

  @override
  List<Object?> get props => [id, count, sample, weightPct];
}

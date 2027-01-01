part of 'mirror_cubit.dart';

sealed class MirrorState extends Equatable {
  const MirrorState();

  @override
  List<Object?> get props => const [];
}

/// Falta a carteira ou a faixa de preço dos ativos.
final class MirrorLoading extends MirrorState {
  const MirrorLoading();
}

final class MirrorFailure extends MirrorState {
  const MirrorFailure();
}

final class MirrorReady extends MirrorState {
  const MirrorReady({
    required this.purchases,
    required this.readings,
    this.skipped = 0,
  });

  final int purchases;
  final List<MirrorReading> readings;

  /// Compras que não puderam ser avaliadas.
  final int skipped;

  @override
  List<Object?> get props => [purchases, readings, skipped];
}

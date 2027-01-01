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

/// A carteira não pôde ser lida.
final class MirrorFailure extends MirrorState {
  const MirrorFailure();
}

/// A carteira veio sem a história inteira.
final class MirrorPartial extends MirrorState {
  const MirrorPartial();
}

/// A carteira não tem compras.
final class MirrorEmpty extends MirrorState {
  const MirrorEmpty();
}

final class MirrorReady extends MirrorState {
  const MirrorReady({
    required this.purchases,
    required this.readings,
    this.skipped = 0,
    this.failedPrices = 0,
    this.stale = false,
    this.retrying = false,
  });

  final int purchases;
  final List<MirrorReading> readings;

  /// Compras que não puderam ser avaliadas.
  final int skipped;

  /// Ativos cujos preços não vieram.
  final int failedPrices;

  /// A releitura da carteira falhou.
  final bool stale;

  /// Os preços que falharam estão sendo pedidos de novo.
  final bool retrying;

  MirrorReady copyWith({bool? stale, bool? retrying}) => MirrorReady(
    purchases: purchases,
    readings: readings,
    skipped: skipped,
    failedPrices: failedPrices,
    stale: stale ?? this.stale,
    retrying: retrying ?? this.retrying,
  );

  @override
  List<Object?> get props => [
    purchases,
    readings,
    skipped,
    failedPrices,
    stale,
    retrying,
  ];
}

import 'package:equatable/equatable.dart';

/// As chamadas à IA do titular no dia.
final class AiBudget extends Equatable {
  const AiBudget({
    required this.used,
    required this.limit,
    this.totalExhausted = false,
  });

  final int used, limit;

  /// A plataforma atingiu o teto dela: ninguém pode pedir hoje.
  final bool totalExhausted;

  int get remaining => totalExhausted || used >= limit ? 0 : limit - used;

  @override
  List<Object?> get props => [used, limit, totalExhausted];
}

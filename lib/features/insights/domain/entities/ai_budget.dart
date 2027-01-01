import 'package:equatable/equatable.dart';

/// As chamadas à IA do titular no dia.
final class AiBudget extends Equatable {
  const AiBudget({required this.used, required this.limit});

  final int used, limit;

  int get remaining => used >= limit ? 0 : limit - used;

  @override
  List<Object?> get props => [used, limit];
}

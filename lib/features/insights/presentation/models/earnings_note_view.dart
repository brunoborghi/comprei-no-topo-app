import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:equatable/equatable.dart';

/// O bloco do último balanço.
final class EarningsNoteView extends Equatable {
  const EarningsNoteView({
    this.note,
    this.weightPct,
    this.ai = const InsightAi(),
  });

  /// Nulo antes do pedido, ou enquanto ele não chega.
  final EarningsNote? note;

  /// Peso do ativo na carteira. Nulo fora dela.
  final double? weightPct;
  final InsightAi ai;

  @override
  List<Object?> get props => [note, weightPct, ai];
}

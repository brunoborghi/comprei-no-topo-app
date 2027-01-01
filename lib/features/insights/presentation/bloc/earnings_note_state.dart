part of 'earnings_note_cubit.dart';

sealed class EarningsNoteState extends Equatable {
  const EarningsNoteState();

  @override
  List<Object?> get props => const [];
}

/// O resumo ainda não foi pedido.
final class EarningsNoteIdle extends EarningsNoteState {
  const EarningsNoteIdle();
}

/// O pedido está em curso, foi recusado ou falhou.
final class EarningsNotePending extends EarningsNoteState {
  const EarningsNotePending(this.ai);

  final InsightAi ai;

  @override
  List<Object?> get props => [ai];
}

/// Não há balanço trimestral deste ativo: o bloco não existe.
final class EarningsNoteAbsent extends EarningsNoteState {
  const EarningsNoteAbsent();
}

final class EarningsNoteReady extends EarningsNoteState {
  const EarningsNoteReady(this.note);

  final EarningsNote note;

  @override
  List<Object?> get props => [note];
}

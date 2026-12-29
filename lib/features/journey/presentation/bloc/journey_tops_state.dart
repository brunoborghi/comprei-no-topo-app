part of 'journey_tops_cubit.dart';

sealed class JourneyTopsState extends Equatable {
  const JourneyTopsState();

  @override
  List<Object?> get props => const [];
}

/// A carteira ainda não chegou inteira. A página mostra o próprio estado.
final class JourneyTopsWaiting extends JourneyTopsState {
  const JourneyTopsWaiting();
}

/// Há o que mostrar, com ou sem os preços.
sealed class JourneyTopsLoaded extends JourneyTopsState {
  const JourneyTopsLoaded(this.content);
  final JourneyTopsContent content;
}

/// Os preços estão chegando.
final class JourneyTopsEvaluating extends JourneyTopsLoaded {
  const JourneyTopsEvaluating(
    super.content, {
    required this.done,
    required this.total,
  });

  final int done, total;

  @override
  List<Object?> get props => [content, done, total];
}

/// A avaliação terminou. [failed] são os ativos cujos preços não vieram.
final class JourneyTopsEvaluated extends JourneyTopsLoaded {
  const JourneyTopsEvaluated(super.content, {this.failed = 0});
  final int failed;

  @override
  List<Object?> get props => [content, failed];
}

/// O conteúdo das abas. A mesma instância passa de um estado a outro enquanto
/// nenhuma resposta traz novidade, para o progresso não refazer as listas.
final class JourneyTopsContent {
  JourneyTopsContent({
    required this.journey,
    required this.line,
    required this.tops,
  });

  /// A história com os marcos de topos, para a Retrospectiva.
  final Journey journey;
  final JourneyLineView line;
  final JourneyTopsView tops;

  late final JourneyView view = JourneyView.of(journey);
}

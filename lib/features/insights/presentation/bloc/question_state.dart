part of 'question_cubit.dart';

/// A explicação de uma resposta e o pedido dela.
typedef QuestionAi = ({InsightAi ai, QuestionExplanation? explanation});

sealed class QuestionState extends Equatable {
  const QuestionState();

  @override
  List<Object?> get props => const [];
}

/// Falta a carteira.
final class QuestionLoading extends QuestionState {
  const QuestionLoading();
}

final class QuestionFailure extends QuestionState {
  const QuestionFailure();
}

final class QuestionReady extends QuestionState {
  const QuestionReady(this.questions, {this.explanations = const {}});

  /// As seis, na ordem da lista.
  final List<Question> questions;
  final Map<QuestionId, QuestionAi> explanations;

  @override
  List<Object?> get props => [questions, explanations];
}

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

/// A carteira veio sem a história inteira: nenhuma conta seria verdadeira.
final class QuestionPartial extends QuestionState {
  const QuestionPartial();
}

final class QuestionFailure extends QuestionState {
  const QuestionFailure();
}

final class QuestionReady extends QuestionState {
  QuestionReady(
    this.solved, {
    this.explanations = const {},
    this.remaining,
    this.stale = false,
  });

  /// As seis, na ordem da lista.
  final List<SolvedQuestion> solved;
  final Map<QuestionId, QuestionAi> explanations;

  /// Chamadas à IA que restam hoje. Nulo quando não se sabe.
  final int? remaining;

  /// A última leitura da carteira falhou, e estas respostas são de antes.
  final bool stale;

  /// Carteira sem posição e sem provento: a lista seria só de motivos.
  bool get nothingToAsk => solved.every(
    (item) =>
        item.question.gap == QuestionGap.noPositions ||
        item.question.gap == QuestionGap.noIncome ||
        item.question.gap == QuestionGap.shortHistory,
  );

  static const _off = (
    ai: InsightAi(status: InsightAiStatus.off),
    explanation: null,
  );

  /// Escrita uma vez por estado: a aba recebe sempre a mesma instância.
  late final QuestionsView _view = questionsView(solved, aiOf: _aiOf);
  QuestionAi _aiOf(QuestionId id) {
    final item = explanations[id];
    return (
      ai: InsightAi(
        status: item?.ai.status ?? InsightAiStatus.ready,
        remaining: remaining,
      ),
      explanation: item?.explanation,
    );
  }

  late final QuestionsView _withoutAi = questionsView(
    solved,
    aiOf: (_) => _off,
  );

  QuestionsView view({required bool aiEnabled}) =>
      aiEnabled ? _view : _withoutAi;

  @override
  List<Object?> get props => [solved, explanations, remaining, stale];
}

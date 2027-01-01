import 'package:equatable/equatable.dart';

/// As perguntas que a Bússola responde por cálculo, na ordem da lista. É uma
/// lista fechada. [id] vai no pedido de explicação: não muda.
enum QuestionId {
  incomeSources('income_sources'),
  concentration('concentration'),
  goalGap('goal_gap'),
  monthMovers('month_movers'),
  versusIndexes('versus_indexes'),
  marketDrop('market_drop');

  const QuestionId(this.id);
  final String id;
}

/// Por que uma pergunta não pode ser respondida agora.
enum QuestionGap { noIncome, noPositions, noGoals, noClosedMonth, shortHistory }

/// Um número da resposta. Percentual, ponto percentual ou contagem.
final class QuestionFact extends Equatable {
  const QuestionFact(this.id, this.value, {this.subject});

  final String id;
  final double value;

  /// Código do ativo, classe ou índice do número.
  final String? subject;

  @override
  List<Object?> get props => [id, value, subject];
}

/// Uma pergunta e a resposta calculada, ou o que falta para ela.
final class Question extends Equatable {
  const Question.answered(this.id, {required this.facts}) : gap = null;
  const Question.unanswered(this.id, QuestionGap this.gap) : facts = const [];

  final QuestionId id;

  /// O conjunto fechado que a explicação pode citar.
  final List<QuestionFact> facts;
  final QuestionGap? gap;

  @override
  List<Object?> get props => [id, facts, gap];
}

/// A explicação da IA para uma resposta.
final class QuestionExplanation extends Equatable {
  const QuestionExplanation({
    required this.question,
    required this.text,
    required this.generatedAt,
  });

  final QuestionId question;
  final String text;
  final DateTime generatedAt;

  @override
  List<Object?> get props => [question, text, generatedAt];
}

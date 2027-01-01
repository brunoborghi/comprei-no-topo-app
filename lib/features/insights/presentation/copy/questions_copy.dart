import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';

abstract final class QuestionsCopy {
  static const list = 'Perguntas';
  static const explain = 'Explicar';
  static const explanation = 'Explicação';
  static const explanationSubject = 'a explicação';
  static const noneTitle = 'Nenhuma pergunta com resposta';
  static const noneMessage =
      'As respostas saem da carteira. Registre compras e proventos para '
      'começar.';

  static String text(QuestionId id) => switch (id) {
    QuestionId.incomeSources => 'De onde vem minha renda?',
    QuestionId.concentration => 'Onde estou concentrado?',
    QuestionId.goalGap => 'Quanto falta para minhas metas por classe?',
    QuestionId.monthMovers => 'O que mais subiu e mais caiu no mês?',
    QuestionId.versusIndexes => 'Como fui contra CDI, IPCA e Ibovespa?',
    QuestionId.marketDrop => 'O que acontece se a bolsa cair 20%?',
  };

  static String gap(QuestionGap gap) => switch (gap) {
    QuestionGap.noIncome => 'Sem proventos recebidos em 12 meses',
    QuestionGap.noPositions => 'Sem posições com preço',
    QuestionGap.noGoals => 'Sem meta definida por classe',
    QuestionGap.noClosedMonth => 'Sem mês fechado com retorno',
    QuestionGap.shortHistory => 'Menos de 12 meses de histórico',
  };
}

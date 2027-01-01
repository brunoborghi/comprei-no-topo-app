import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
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
    QuestionGap.noIncome => 'Sem proventos de 12 meses nesta leitura',
    QuestionGap.noPositions => 'Sem posições com preço',
    QuestionGap.noGoals => 'Sem meta definida por classe',
    QuestionGap.noClosedMonth => 'Sem mês fechado com retorno',
    QuestionGap.shortHistory => 'Sem 12 meses fechados de retorno',
  };

  static const topThree = 'Três maiores';

  static const topPayer = 'Maior pagador';
  static const received = 'Recebido em 12 meses';
  static const incomeNote = 'Proventos recebidos nos últimos 12 meses.';
  static String topPayers(int count) =>
      count < 5 ? 'Maiores pagadores' : 'Cinco maiores pagadores';

  static const topPosition = 'Maior posição';
  static const topClass = 'Maior classe';
  static const topSector = 'Maior setor';
  static const concentrationNote = 'Pesos pelo preço de hoje.';
  static String topPositions(int count) =>
      count < 5 ? 'Maiores posições' : 'Cinco maiores posições';

  static const aboveGoal = 'Mais acima da meta';
  static const belowGoal = 'Mais abaixo da meta';
  static const onGoal = 'Distância da meta';
  static String goalNote(int withoutGoal) => [
    'Peso de hoje diante da meta de cada classe.',
    if (withoutGoal > 0)
      withoutGoal == 1
          ? 'Fica de fora 1 classe sem meta.'
          : 'Ficam de fora $withoutGoal classes sem meta.',
  ].join(' ');

  static const topRise = 'Maior alta';
  static const topFall = 'Maior baixa';
  static const noMove = 'Variação no mês';
  static String moversNote(String month, int skipped) => [
    'Último mês fechado: $month. Posições com 1% ou mais da carteira.',
    if (skipped > 0)
      'Sem retorno no mês: ${CntFormat.plural(skipped, 'ativo', 'ativos')}.',
  ].join(' ');

  static const portfolio = 'Carteira';
  static const cdi = 'CDI';
  static const ipca = 'IPCA';
  static const ibov = 'Ibovespa';
  static String indexesNote({
    required String from,
    required String through,
    List<String> missing = const [],
  }) => [
    'Retorno acumulado em 12 meses, de $from a $through.',
    if (missing.isNotEmpty) 'Sem dado do período: ${missing.join(', ')}.',
  ].join(' ');

  static const dropEffect = 'Efeito na carteira';
  static const equity = 'Em renda variável';
  static const afterDrop = 'Patrimônio depois';
  static const dropNote =
      'Queda de 20% em toda a renda variável. É uma conta, não previsão.';

  /// Uma posição sem preço fica fora da conta, e a resposta diz.
  static String withUnpriced(String note, int unpriced) => unpriced == 0
      ? note
      : '$note Fora da conta: '
            '${CntFormat.plural(unpriced, 'posição', 'posições')} sem preço.';

  /// "PETR4, ITUB4 e HGLG11".
  static String names(Iterable<({String name, double pct})> items) {
    final all = [for (final item in items) item.name];
    return all.length < 2
        ? all.join()
        : '${all.take(all.length - 1).join(', ')} e ${all.last}';
  }
}

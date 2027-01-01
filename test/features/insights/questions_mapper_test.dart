import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/portfolio_questions.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_mapper.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../support/questions_fixture.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  AnswerView view(QuestionId id, QuestionInput input) =>
      answerView(PortfolioQuestions.answer(id, input).answer!);
  List<(String, String?)> labels(AnswerView view) => [
    for (final figure in view.figures) (figure.label, figure.caption),
  ];

  test('no máximo quatro números, e reais só no que a máscara cobre', () {
    final input = questionInput(
      questionSnapshot(),
      benchmarks: questionBovespa(),
      sectors: const [ExposureSlice('Bancos', 30)],
    );
    for (final id in QuestionId.values) {
      final answer = view(id, input);
      expect(answer.figures.length, inInclusiveRange(1, 4), reason: id.id);
      // A nota fica visível com os valores ocultos.
      expect(answer.note, isNot(contains(r'R$')));
    }
    expect(labels(view(QuestionId.concentration, input)), [
      ('Maior posição', 'PETR4'),
      ('Três maiores', null),
      ('Maior classe', 'Ações BR'),
      ('Maior setor', 'Bancos'),
    ]);
    expect(view(QuestionId.marketDrop, input).figures.last, isA<AnswerMoney>());
  });

  test('a renda nomeia os três maiores pagadores', () {
    final answer = view(
      QuestionId.incomeSources,
      questionInput(questionSnapshot()),
    );
    expect(labels(answer)[1], ('Três maiores', 'PETR4, HGLG11 e ITUB4'));
    expect((answer.chart as AnswerShares).topTitle, 'Maiores pagadores');
  });

  test('metas: só o lado que existe', () {
    AnswerView goals(Map<AssetClass, double> goals) =>
        view(QuestionId.goalGap, questionInput(questionSnapshot(goals: goals)));
    expect(labels(goals(questionGoals)), [
      ('Mais acima da meta', 'Ações BR'),
      ('Mais abaixo da meta', 'Renda Fixa'),
    ]);
    final one = goals(const {AssetClass.acoesBr: 50});
    expect(labels(one), [('Mais acima da meta', 'Ações BR')]);
    expect(one.note, contains('2 classes sem meta'));
    expect(labels(goals(const {AssetClass.acoesBr: 60})), [
      ('Distância da meta', null),
    ]);
  });

  test('o que ficou de fora aparece na nota', () {
    final input = questionInput(questionSnapshot());
    expect(
      view(QuestionId.versusIndexes, input).note,
      contains('Sem dado do período: Ibovespa.'),
    );
    expect(
      view(QuestionId.monthMovers, input).note,
      contains('Sem retorno no mês: 1 ativo.'),
    );
    final unpriced = questionInput(
      questionSnapshot(
        assets: [
          questionAsset('PETR4', AssetClass.acoesBr, 100),
          questionAsset('XPTO3', AssetClass.acoesBr, 0, priced: false),
        ],
      ),
    );
    for (final id in [
      QuestionId.concentration,
      QuestionId.goalGap,
      QuestionId.marketDrop,
    ]) {
      expect(
        view(id, unpriced).note,
        contains('Fora da conta: 1 posição sem preço.'),
      );
    }
  });

  test('o mês sem variação não inventa alta nem baixa', () {
    final answer = view(
      QuestionId.monthMovers,
      questionInput(
        questionSnapshot(report: questionReport(movers: const {'PETR4': 0})),
      ),
    );
    expect(labels(answer), [('Variação no mês', null)]);
    expect((answer.chart as AnswerMovers).movers, isEmpty);
  });
}

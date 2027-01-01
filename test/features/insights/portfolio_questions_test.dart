import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/portfolio_questions.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/question_facts.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/questions_fixture.dart';

void main() {
  T solve<T extends QuestionAnswer>(QuestionId id, QuestionInput input) =>
      PortfolioQuestions.answer(id, input).answer! as T;
  QuestionGap? gap(QuestionId id, QuestionInput input) {
    final solved = PortfolioQuestions.answer(id, input);
    expect(solved.answer, isNull);
    expect(solved.question.facts, isEmpty);
    return solved.question.gap;
  }

  Map<String, double> facts(QuestionAnswer answer) => {
    for (final fact in answer.facts) fact.id: fact.value,
  };

  group('De onde vem minha renda', () {
    const id = QuestionId.incomeSources;

    test('parte de 12 meses, e não a de toda a história', () {
      final answer = solve<IncomeSources>(
        id,
        questionInput(questionSnapshot()),
      );
      expect(answer.totalBrl, 1000);
      expect(answer.byClass, [
        (name: 'Ações BR', pct: 70.0),
        (name: 'FIIs', pct: 30.0),
      ]);
      // ANTIGO3 não pagou nos 12 meses. TAEE11 pagou e já não está na carteira.
      expect(answer.payers, [
        (name: 'PETR4', pct: 50.0),
        (name: 'HGLG11', pct: 30.0),
        (name: 'ITUB4', pct: 15.0),
        (name: 'TAEE11', pct: 5.0),
      ]);
      expect(facts(answer), {
        'class1Pct': 70,
        'class2Pct': 30,
        'asset1Pct': 50,
        'asset2Pct': 30,
        'asset3Pct': 15,
        'asset4Pct': 5,
        'topThreePct': 95,
      });
    });

    test('com três pagadores, a soma dos três não diz nada', () {
      final answer = solve<IncomeSources>(
        id,
        questionInput(
          questionSnapshot(
            income: questionIncome([
              questionPayer('PETR4', AssetClass.acoesBr, 60),
              questionPayer('HGLG11', AssetClass.fiis, 40),
            ]),
          ),
        ),
      );
      expect(facts(answer), isNot(contains('topThreePct')));
    });

    test('sem provento, ou sem a lista, não há resposta', () {
      for (final snapshot in [
        questionSnapshot(withIncome: false),
        questionSnapshot(income: questionIncome(const [])),
        questionSnapshot(
          income: questionIncome([
            questionPayer('PETR4', AssetClass.acoesBr, 0),
          ]),
        ),
      ]) {
        expect(gap(id, questionInput(snapshot)), QuestionGap.noIncome);
      }
    });
  });

  group('Onde estou concentrado', () {
    const id = QuestionId.concentration;

    test('maior posição, três maiores, classe e setor', () {
      final answer = solve<Concentration>(
        id,
        questionInput(
          questionSnapshot(),
          sectors: const [
            ExposureSlice('Bancos', 15),
            ExposureSlice('Petróleo', 31.04),
          ],
        ),
      );
      expect(answer.positions.first, (name: 'PETR4', pct: 31.0));
      expect(answer.byClass.first.name, 'Ações BR');
      expect(answer.sector?.name, 'Petróleo');
      expect(facts(answer)['topThreePct'], 70.2);
      // O fato tem o mesmo arredondamento da tela.
      expect(facts(answer)['sectorPct'], 31);
      expect(answer.unpriced, 0);
    });

    test('em carteira de renda fixa, o maior setor é um setor de verdade', () {
      Concentration of(List<ExposureSlice> sectors) => solve<Concentration>(
        id,
        questionInput(
          questionSnapshot(
            assets: [
              questionAsset('CDB1', AssetClass.rendaFixa, 700),
              questionAsset('HGLG11', AssetClass.fiis, 180),
              questionAsset('PETR4', AssetClass.acoesBr, 120),
            ],
          ),
          sectors: sectors,
        ),
      );
      const groups = [
        ExposureSlice('Renda Fixa', 70),
        ExposureSlice('FIIs', 18),
        ExposureSlice('Caixa', 13),
        ExposureSlice('Sem classificação', 12.5),
      ];

      final answer = of(const [...groups, ExposureSlice('Petróleo', 12)]);
      expect(answer.byClass.first, (name: 'Renda Fixa', pct: 70.0));
      expect(answer.sector, (name: 'Petróleo', pct: 12.0));
      // O que vai à explicação é o setor filtrado, com o peso dele.
      final payload = questionFactsPayload(id, answer.facts);
      expect(payload['sectorPct'], 12);
      expect(
        answer.facts.singleWhere((fact) => fact.id == 'sectorPct').subject,
        'Petróleo',
      );

      final none = of(groups);
      expect(none.sector, isNull);
      expect(
        questionFactsPayload(id, none.facts),
        isNot(contains('sectorPct')),
      );
    });

    test('sem setor, responde sem ele; posição sem preço é contada', () {
      final answer = solve<Concentration>(
        id,
        questionInput(
          questionSnapshot(
            assets: [
              questionAsset('PETR4', AssetClass.acoesBr, 100),
              questionAsset('XPTO3', AssetClass.acoesBr, 0, priced: false),
            ],
          ),
        ),
      );
      expect(answer.sector, isNull);
      expect(facts(answer), isNot(contains('sectorPct')));
      expect(answer.positions, [(name: 'PETR4', pct: 100.0)]);
      expect(answer.unpriced, 1);
    });

    test('sem posição com preço, não há resposta', () {
      expect(
        gap(id, questionInput(questionSnapshot(assets: const []))),
        QuestionGap.noPositions,
      );
    });
  });

  group('Quanto falta para minhas metas', () {
    const id = QuestionId.goalGap;

    test('peso, meta e desvio, do mais acima ao mais abaixo', () {
      final answer = solve<GoalGap>(id, questionInput(questionSnapshot()));
      expect(
        [for (final item in answer.classes) item.name],
        ['Ações BR', 'FIIs', 'Renda Fixa'],
      );
      // Os fatos vão da classe mais distante à mais próxima.
      expect(answer.facts.first.subject, 'Renda Fixa');
      expect(facts(answer), {
        'class1Pct': 15,
        'class1TargetPct': 40,
        'class1GapPp': -25,
        'class2Pct': 60,
        'class2TargetPct': 40,
        'class2GapPp': 20,
        'class3Pct': 25,
        'class3TargetPct': 20,
        'class3GapPp': 5,
      });
      expect(answer.withoutGoal, 0);
    });

    test('classe com saldo e sem meta fica fora e é contada', () {
      final answer = solve<GoalGap>(
        id,
        questionInput(questionSnapshot(goals: const {AssetClass.acoesBr: 100})),
      );
      expect(answer.classes, hasLength(1));
      expect(answer.withoutGoal, 2);
    });

    test('a meta sugerida não é da pessoa', () {
      const suggested = PortfolioSnapshot.defaultClassTargets;
      QuestionInput input(int revision) => questionInput(
        questionSnapshot(goals: suggested, targetRevision: revision),
      );
      expect(gap(id, input(0)), QuestionGap.noGoals);
      // Gravada pela pessoa, a mesma meta vale.
      expect(solve<GoalGap>(id, input(1)).classes, isNotEmpty);
      expect(
        gap(id, questionInput(questionSnapshot(goals: const {}))),
        QuestionGap.noGoals,
      );
    });
  });

  group('O que mais subiu e caiu no mês', () {
    const id = QuestionId.monthMovers;

    test('último mês fechado, só posições com 1% ou mais', () {
      final answer = solve<MonthMovers>(id, questionInput(questionSnapshot()));
      expect(answer.month, '2026-11');
      // KNRI11 subiu 40%, com 0,8% da carteira.
      expect(answer.risers, [
        (name: 'ITUB4', pct: 8.4),
        (name: 'PETR4', pct: 5.25),
      ]);
      expect(answer.fallers, [
        (name: 'VALE3', pct: -6.1),
        (name: 'HGLG11', pct: -1.2),
      ]);
      // O CDB não tem retorno no relatório.
      expect(answer.skipped, 1);
      expect(facts(answer).keys, [
        'riser1Pct',
        'riser2Pct',
        'faller1Pct',
        'faller2Pct',
      ]);
    });

    test('até três de cada lado, e o empate se resolve pelo nome', () {
      final answer = solve<MonthMovers>(
        id,
        questionInput(
          questionSnapshot(
            assets: [
              for (final name in ['E', 'D', 'C', 'B', 'A'])
                questionAsset(name, AssetClass.acoesBr, 100),
            ],
            report: questionReport(
              movers: const {'A': 2, 'B': 2, 'C': 2, 'D': 2, 'E': 0},
            ),
          ),
        ),
      );
      expect([for (final item in answer.risers) item.name], ['A', 'B', 'C']);
      expect(answer.fallers, isEmpty);
    });

    test('o mês que fecha no dia da leitura só vale quando acaba', () {
      final snapshot = questionSnapshot(
        report: questionReport(
          through: '2026-12-31',
          movers: const {'PETR4': 3},
        ),
      );
      MonthMovers at(DateTime now) =>
          solve(id, questionInput(snapshot, now: now));
      expect(at(DateTime.utc(2026, 12, 31)).month, '2026-11');
      expect(at(DateTime.utc(2027)).month, '2026-12');
    });

    test('sem relatório ou sem retorno no mês, não há resposta', () {
      final snapshot = questionSnapshot();
      for (final report in [
        questionReport(movers: const {'PETR4': null}),
        questionReport(through: '2026-09-10', movers: const {'PETR4': 3}),
      ]) {
        expect(
          gap(id, questionInput(questionSnapshot(report: report))),
          QuestionGap.noClosedMonth,
        );
      }
      expect(
        gap(
          id,
          questionInput(
            PortfolioSnapshot(revision: 7, assets: snapshot.assets),
          ),
        ),
        QuestionGap.noClosedMonth,
      );
    });
  });

  group('Como fui contra CDI, IPCA e Ibovespa', () {
    const id = QuestionId.versusIndexes;
    double year(double monthly) => (math.pow(1 + monthly / 100, 12) - 1) * 100;

    test('doze meses fechados, compostos, com os três índices', () {
      final answer = solve<VersusIndexes>(
        id,
        questionInput(questionSnapshot(), benchmarks: questionBovespa()),
      );
      expect(answer.months, hasLength(12));
      expect(answer.months.first.month, '2025-12');
      // O mês corrente, com 50%, não entra.
      expect(answer.months.last.month, '2026-11');
      expect(answer.months.last.portfolioPct, closeTo(year(1), 1e-9));
      expect(answer.months.last.cdiPct, closeTo(year(.9), 1e-9));
      expect(answer.months.last.ipcaPct, closeTo(year(.4), 1e-9));
      expect(answer.months.last.ibovPct, closeTo(year(.5), 1e-9));
      expect(facts(answer), {
        'portfolioPct': 12.7,
        'cdiPct': 11.4,
        'ipcaPct': 4.9,
        'ibovPct': 6.2,
        'months': 12,
      });
    });

    test('sem o IPCA do último mês, recua um mês e mantém os três', () {
      final answer = solve<VersusIndexes>(
        id,
        questionInput(
          questionSnapshot(report: questionReport(ipcaLag: 1)),
          benchmarks: questionBovespa(),
        ),
      );
      expect(answer.months.last.month, '2026-10');
      expect(answer.months.last.ipcaPct, isNotNull);
    });

    test('índice ausente fica fora, e não vira zero', () {
      for (final benchmarks in [
        questionBovespa(currency: 'USD'),
        const <String, ({String currency, Map<String, double> returnsPct})>{},
      ]) {
        final answer = solve<VersusIndexes>(
          id,
          questionInput(
            questionSnapshot(report: questionReport(cdi: false)),
            benchmarks: benchmarks,
          ),
        );
        expect(answer.months.last.cdiPct, isNull);
        expect(answer.months.last.ibovPct, isNull);
        expect(facts(answer).keys, ['portfolioPct', 'ipcaPct', 'months']);
      }
    });

    test('com menos de doze meses fechados, não há resposta', () {
      for (final months in [3, 11]) {
        expect(
          gap(
            id,
            questionInput(
              questionSnapshot(report: questionReport(months: months)),
            ),
          ),
          QuestionGap.shortHistory,
        );
      }
    });
  });

  group('O que acontece se a bolsa cair 20%', () {
    const id = QuestionId.marketDrop;

    test('a mesma conta do simulador de estresse', () {
      final input = questionInput(questionSnapshot());
      final answer = solve<MarketDrop>(id, input);
      final page = RiskCerradoService.simulate(
        rows: const RiskCerradoService()
            .compute(
              assets: input.snapshot.assets,
              cerradoNotes: const {'PETR4': 9},
            )
            .cerradoAllocations,
        total: input.summary.totalBalanceBrl,
        equityShock: -.2,
      );
      expect(answer.projectedBrl, page.projected);
      expect(answer.projectedBrl, closeTo(8300, 1e-6));
      // A renda fixa não muda, e as perdas fecham com o impacto.
      expect(
        [for (final loss in answer.losses) loss.name],
        ['Ações BR', 'FIIs'],
      );
      expect(
        answer.losses.fold(0.0, (sum, loss) => sum + loss.brl),
        closeTo(page.impact, 1e-6),
      );
      expect(facts(answer), {
        'shockPct': -20,
        'portfolioPct': -17,
        'equityPct': 85,
      });
    });

    test('só com renda fixa, o efeito é zero', () {
      final answer = solve<MarketDrop>(
        id,
        questionInput(
          questionSnapshot(
            assets: [questionAsset('CDB', AssetClass.rendaFixa, 100)],
          ),
        ),
      );
      expect(answer.losses, isEmpty);
      expect(answer.projectedBrl, 100);
      expect(facts(answer)['portfolioPct'], 0);
    });

    test('sem saldo, não há resposta', () {
      expect(
        gap(id, questionInput(questionSnapshot(assets: const []))),
        QuestionGap.noPositions,
      );
    });
  });

  test('os fatos cabem no pedido e nenhum leva reais', () {
    final crowded = questionSnapshot(
      assets: [
        for (final (i, item) in AssetClass.values.indexed)
          questionAsset('ATVA$i', item, 7919.37 + i),
      ],
      goals: {for (final item in AssetClass.values) item: 10},
      income: questionIncome([
        for (final (i, item) in AssetClass.values.indexed)
          questionPayer('ATVA$i', item, 4273.91 + i),
      ]),
      report: questionReport(
        movers: {
          for (var i = 0; i < AssetClass.values.length; i++) 'ATVA$i': i - 4.5,
        },
      ),
    );
    final solved = PortfolioQuestions.solve(
      questionInput(
        crowded,
        benchmarks: questionBovespa(),
        sectors: const [ExposureSlice('Bancos', 20)],
      ),
    );
    expect([for (final item in solved) item.question.id], QuestionId.values);
    // Um fato que o pedido descarta deixa a explicação sem o número.
    for (final SolvedQuestion(:question) in solved) {
      expect(
        questionFactsPayload(question.id, question.facts).keys,
        containsAll([for (final fact in question.facts) fact.id]),
        reason: question.id.id,
      );
    }
    final shape = RegExp(
      r'^(class[1-8](Pct|TargetPct|GapPp)|asset[1-5]Pct|(riser|faller)[1-3]Pct'
      r'|topThreePct|sectorPct|portfolioPct|cdiPct|ipcaPct|ibovPct|months'
      r'|shockPct|equityPct)$',
    );
    for (final item in solved) {
      final facts = item.question.facts;
      expect(facts, isNotEmpty);
      expect(
        questionFactsPayload(item.question.id, facts).length,
        lessThanOrEqualTo(24),
      );
      for (final fact in facts) {
        expect(fact.id, matches(shape));
        expect(fact.value.abs(), lessThanOrEqualTo(100), reason: fact.id);
      }
    }
  });
}

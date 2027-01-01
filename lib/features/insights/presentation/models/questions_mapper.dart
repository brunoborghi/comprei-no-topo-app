import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart'
    show BenchmarkReturnPoint;
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/portfolio_questions.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/questions_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_view.dart';

/// Quantos nomes cabem na lista ao lado das classes.
const _topNames = 5;

/// Escreve as contas como a aba as mostra. [aiOf] diz em que pé está a
/// explicação de cada uma.
QuestionsView questionsView(
  List<SolvedQuestion> solved, {
  required ({InsightAi ai, QuestionExplanation? explanation}) Function(
    QuestionId id,
  )
  aiOf,
}) => QuestionsView([
  for (final item in solved)
    switch (item.answer) {
      null => QuestionView.unanswered(item.question.id, item.question.gap!),
      final answer => QuestionView.answered(
        item.question.id,
        answerView(answer),
        ai: aiOf(item.question.id).ai,
        explanation: aiOf(item.question.id).explanation,
      ),
    },
]);

AnswerView answerView(QuestionAnswer answer) => switch (answer) {
  IncomeSources() => _income(answer),
  Concentration() => _concentration(answer),
  GoalGap() => _goals(answer),
  MonthMovers() => _movers(answer),
  VersusIndexes() => _indexes(answer),
  MarketDrop() => _drop(answer),
};

AnswerView _income(IncomeSources answer) {
  final top = answer.payers.first, three = topThreePct(answer.payers);
  return AnswerView(
    figures: [
      AnswerPercent(QuestionsCopy.topPayer, top.pct, caption: top.name),
      if (three != null)
        AnswerPercent(
          QuestionsCopy.topThree,
          three,
          caption: QuestionsCopy.names(answer.payers.take(3)),
        ),
      AnswerMoney(QuestionsCopy.received, answer.totalBrl),
    ],
    chart: AnswerShares(
      byClass: answer.byClass,
      top: answer.payers.take(_topNames).toList(),
      topTitle: QuestionsCopy.topPayers(answer.payers.length),
      of: 'dos proventos',
    ),
    note: QuestionsCopy.incomeNote,
  );
}

AnswerView _concentration(Concentration answer) {
  final top = answer.positions.first, three = topThreePct(answer.positions);
  final group = answer.byClass.first;
  return AnswerView(
    figures: [
      AnswerPercent(QuestionsCopy.topPosition, top.pct, caption: top.name),
      if (three != null) AnswerPercent(QuestionsCopy.topThree, three),
      AnswerPercent(QuestionsCopy.topClass, group.pct, caption: group.name),
      if (answer.sector case final sector?)
        AnswerPercent(
          QuestionsCopy.topSector,
          sector.pct,
          caption: sector.name,
        ),
    ],
    chart: AnswerShares(
      byClass: answer.byClass,
      top: answer.positions.take(_topNames).toList(),
      topTitle: QuestionsCopy.topPositions(answer.positions.length),
      of: 'da carteira',
    ),
    note: QuestionsCopy.withUnpriced(
      QuestionsCopy.concentrationNote,
      answer.unpriced,
    ),
  );
}

AnswerView _goals(GoalGap answer) {
  // Do mais acima ao mais abaixo.
  final above = answer.classes.first, below = answer.classes.last;
  final over = GoalGap.gapOf(above), under = GoalGap.gapOf(below);
  return AnswerView(
    figures: [
      if (over > 0)
        AnswerPoints(QuestionsCopy.aboveGoal, over, caption: above.name),
      if (under < 0)
        AnswerPoints(QuestionsCopy.belowGoal, under, caption: below.name),
      if (over <= 0 && under >= 0) const AnswerPoints(QuestionsCopy.onGoal, 0),
    ],
    chart: AnswerGoals(answer.classes),
    note: QuestionsCopy.withUnpriced(
      QuestionsCopy.goalNote(answer.withoutGoal),
      answer.unpriced,
    ),
  );
}

AnswerView _movers(MonthMovers answer) {
  final month = CntFormat.monthKey(answer.month);
  final up = answer.risers.firstOrNull, down = answer.fallers.firstOrNull;
  return AnswerView(
    figures: [
      if (up != null)
        AnswerPercent(
          QuestionsCopy.topRise,
          up.pct,
          caption: up.name,
          signed: true,
        ),
      if (down != null)
        AnswerPercent(
          QuestionsCopy.topFall,
          down.pct,
          caption: down.name,
          signed: true,
        ),
      if (up == null && down == null)
        const AnswerPercent(QuestionsCopy.noMove, 0),
    ],
    chart: AnswerMovers(
      month: month,
      movers: [...answer.risers, ...answer.fallers.reversed],
    ),
    note: QuestionsCopy.moversNote(month, answer.skipped),
  );
}

AnswerView _indexes(VersusIndexes answer) {
  final last = answer.months.last;
  final indexes = <(String, double?)>[
    (QuestionsCopy.cdi, last.cdiPct),
    (QuestionsCopy.ipca, last.ipcaPct),
    (QuestionsCopy.ibov, last.ibovPct),
  ];
  return AnswerView(
    figures: [
      AnswerPercent(QuestionsCopy.portfolio, last.portfolioPct, signed: true),
      for (final (name, pct) in indexes)
        if (pct != null) AnswerPercent(name, pct, signed: true),
    ],
    chart: AnswerIndexes([
      for (final point in answer.months)
        BenchmarkReturnPoint(
          label: CntFormat.monthKey(point.month),
          personalPct: point.portfolioPct,
          cdiPct: point.cdiPct ?? double.nan,
          ipcaPct: point.ipcaPct ?? double.nan,
          ibovPct: point.ibovPct ?? double.nan,
          ifixPct: double.nan,
          sp500Pct: double.nan,
        ),
    ]),
    note: QuestionsCopy.indexesNote(
      from: CntFormat.monthKey(answer.months.first.month),
      through: CntFormat.monthKey(last.month),
      missing: [
        for (final (name, pct) in indexes)
          if (pct == null) name,
      ],
    ),
  );
}

AnswerView _drop(MarketDrop answer) => AnswerView(
  figures: [
    AnswerPercent(QuestionsCopy.dropEffect, answer.portfolioPct, signed: true),
    AnswerPercent(QuestionsCopy.equity, answer.equityPct),
    AnswerMoney(QuestionsCopy.afterDrop, answer.projectedBrl),
  ],
  chart: AnswerDrop(todayBrl: answer.todayBrl, losses: answer.losses),
  note: QuestionsCopy.withUnpriced(QuestionsCopy.dropNote, answer.unpriced),
);

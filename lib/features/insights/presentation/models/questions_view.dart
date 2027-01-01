import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart'
    show BenchmarkReturnPoint;
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:equatable/equatable.dart';

/// Um número da resposta.
sealed class AnswerFigure extends Equatable {
  const AnswerFigure(this.label, this.value, {this.caption});

  final String label;
  final double value;

  /// De quem é o número: "PETR4".
  final String? caption;

  @override
  List<Object?> get props => [label, value, caption];
}

/// Percentual. Fica visível com os valores ocultos.
final class AnswerPercent extends AnswerFigure {
  const AnswerPercent(
    super.label,
    super.value, {
    super.caption,
    this.signed = false,
  });

  /// Variação, com sinal. Sem isso, é uma parte do total.
  final bool signed;

  @override
  List<Object?> get props => [...super.props, signed];
}

/// Diferença em pontos percentuais, com sinal.
final class AnswerPoints extends AnswerFigure {
  const AnswerPoints(super.label, super.value, {super.caption});
}

/// Reais. Some com os valores ocultos.
final class AnswerMoney extends AnswerFigure {
  const AnswerMoney(super.label, super.value, {super.caption});
}

/// A parte de um nome em um total, em porcento.
typedef AnswerShare = ({String name, double pct});

/// Um valor em reais com nome.
typedef AnswerAmount = ({String name, double brl});

/// Peso e meta de uma classe, em porcento.
typedef AnswerGoal = ({String name, double actualPct, double targetPct});

/// O desenho de uma resposta.
sealed class AnswerChart extends Equatable {
  const AnswerChart();
}

/// A divisão por classe e os maiores nomes.
final class AnswerShares extends AnswerChart {
  const AnswerShares({
    required this.byClass,
    required this.top,
    required this.topTitle,
    required this.of,
  });

  final List<AnswerShare> byClass;

  /// Do maior ao menor, até cinco.
  final List<AnswerShare> top;
  final String topTitle;

  /// De que total: "da carteira".
  final String of;

  @override
  List<Object?> get props => [byClass, top, topTitle, of];
}

/// O peso de cada classe diante da meta.
final class AnswerGoals extends AnswerChart {
  const AnswerGoals(this.classes);

  final List<AnswerGoal> classes;

  @override
  List<Object?> get props => [classes];
}

/// Altas e baixas do mês, em porcento.
final class AnswerMovers extends AnswerChart {
  const AnswerMovers({required this.month, required this.movers});

  /// "dez/2026".
  final String month;
  final List<AnswerShare> movers;

  @override
  List<Object?> get props => [month, movers];
}

/// A carteira e os índices, acumulados.
final class AnswerIndexes extends AnswerChart {
  const AnswerIndexes(this.points);

  final List<BenchmarkReturnPoint> points;

  @override
  List<Object?> get props => [points];
}

/// O patrimônio de hoje e o que cada classe perde na queda.
final class AnswerDrop extends AnswerChart {
  const AnswerDrop({required this.todayBrl, required this.losses});

  final double todayBrl;

  /// Negativos.
  final List<AnswerAmount> losses;

  @override
  List<Object?> get props => [todayBrl, losses];
}

/// A resposta calculada: até quatro números e um desenho.
final class AnswerView extends Equatable {
  const AnswerView({required this.figures, required this.chart, this.note})
    : assert(figures.length > 0 && figures.length <= 4);

  final List<AnswerFigure> figures;
  final AnswerChart chart;

  /// O período ou o critério da conta.
  final String? note;

  @override
  List<Object?> get props => [figures, chart, note];
}

/// Uma pergunta da lista, com a resposta ou com o que falta.
final class QuestionView extends Equatable {
  const QuestionView.answered(
    this.id,
    AnswerView this.answer, {
    this.ai = const InsightAi(),
    this.explanation,
  }) : gap = null;

  const QuestionView.unanswered(this.id, QuestionGap this.gap)
    : answer = null,
      explanation = null,
      ai = const InsightAi();

  final QuestionId id;
  final AnswerView? answer;
  final QuestionGap? gap;
  final InsightAi ai;
  final QuestionExplanation? explanation;

  @override
  List<Object?> get props => [id, answer, gap, ai, explanation];
}

/// A aba Perguntas.
final class QuestionsView extends Equatable {
  const QuestionsView(this.questions);

  final List<QuestionView> questions;

  /// A que abre a aba. Nula quando nenhuma tem resposta.
  QuestionId? get first =>
      questions.where((question) => question.answer != null).firstOrNull?.id;

  @override
  List<Object?> get props => [questions];
}

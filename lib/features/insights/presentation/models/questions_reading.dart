import 'package:comprei_no_topo_app/features/insights/domain/services/portfolio_questions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';

/// Os campos da carteira que mudam alguma resposta.
Object questionsFields(PortfolioView view) => (
  view.snapshot.revision,
  view.snapshot.assets,
  view.snapshot.classTargets,
  view.snapshot.targetRevision,
  view.snapshot.returnReport,
  view.snapshot.dividendsSummary,
  view.summary?.totalBalanceBrl,
  view.summary?.allocations,
);

/// Traduz a leitura da carteira para as contas. [now] é o instante atual. Nula
/// enquanto a carteira não chegou.
QuestionInput? questionsReading(
  PortfolioView view, {
  required DateTime now,
  BenchmarkHistory benchmarks = const {},
  List<ExposureSlice> sectors = const [],
}) {
  final summary = view.summary;
  return summary == null
      ? null
      : QuestionInput(
          snapshot: view.snapshot,
          summary: summary,
          // O dia é o de Brasília, como na Travessia.
          now: now.toUtc().subtract(const Duration(hours: 3)),
          benchmarks: benchmarks,
          sectors: sectors,
        );
}

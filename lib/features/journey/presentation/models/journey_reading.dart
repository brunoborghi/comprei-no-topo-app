import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';

/// A API devolve no máximo tantos proventos, do mais recente ao mais antigo.
const _entriesLimit = 500;

/// Os campos da carteira que alimentam a Travessia. A página só avisa o BLoC
/// quando um deles muda.
Object journeyFields(PortfolioView view) => (
  view.ownerId,
  view.isAuthenticated,
  view.pending,
  view.unavailable,
  view.snapshot.revision,
  view.snapshot.transactions,
  view.snapshot.consolidatedHistory,
  view.snapshot.returnReport,
  view.snapshot.dividendsSummary,
  view.snapshot.fire?.goal,
  view.snapshot.assets.any((asset) => asset.lacksValuation),
  view.summary?.totalBalanceBrl,
  view.summary?.totalInvestedBrl,
);

/// Traduz a leitura da carteira para o motor. [now] é o instante atual, e
/// [ownSteps] e [closings], os degraus e os fechamentos gravados na conta.
JourneyPortfolioChanged journeyReading(
  PortfolioView view, {
  DateTime? now,
  List<IncomeStep> ownSteps = const [],
  List<MonthClosing> closings = const [],
}) {
  final instant = now ?? DateTime.now();
  return JourneyPortfolioChanged(
    ownerId: view.ownerId,
    authenticated: view.isAuthenticated,
    pending: view.pending,
    unavailable: view.unavailable,
    input: view.summary == null
        ? null
        : _input(view, instant, ownSteps, closings),
  );
}

JourneyInput _input(
  PortfolioView view,
  DateTime now,
  List<IncomeStep> ownSteps,
  List<MonthClosing> closings,
) {
  final snapshot = view.snapshot, dividends = snapshot.dividendsSummary;
  final entries = dividends?.entries ?? const [];
  return JourneyInput(
    transactions: snapshot.transactions,
    balances: WealthHistory.ofSnapshot(
      snapshot,
      balance: view.summary?.totalBalanceBrl,
      invested: view.summary?.totalInvestedBrl,
      now: now,
    ),
    incomeMonths: [
      for (final point in dividends?.monthlySeries ?? const [])
        (month: point.month, total: point.totalBrl),
    ],
    incomeEntries: [
      for (final entry in entries)
        (
          date: entry.date,
          ticker: entry.ticker,
          totalBrl: entry.netTotalBrl,
          status: entry.status,
        ),
    ],
    incomeEntriesSince: entries.length < _entriesLimit
        ? null
        : JourneyInput.dayOf(entries.last.date),
    incomeSteps: IncomeStep.trail(snapshot.fire?.goal, ownSteps),
    closings: closings,
    // A leitura só recebe revisão quando a API confirma a cobertura
    // (`coverage.complete`). Sem ela, a história pode estar cortada.
    complete: snapshot.revision != null,
    // O dia é o de Brasília, como no saldo do mês corrente.
    now: now.toUtc().subtract(const Duration(hours: 3)),
  );
}

import 'package:comprei_no_topo_app/features/journey/domain/entities/income_trail_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_habits.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:equatable/equatable.dart';

/// Um próximo passo da Travessia, sem o texto: a apresentação escolhe a frase.
sealed class JourneyNext extends Equatable {
  const JourneyNext();

  @override
  List<Object?> get props => const [];
}

/// O mês que acabou por último ainda pode ser fechado.
final class NextClosing extends JourneyNext {
  const NextClosing(this.month);

  /// `AAAA-MM`.
  final String month;

  @override
  List<Object?> get props => [month];
}

/// A renda está perto de cobrir o próximo degrau.
final class NextIncomeStep extends JourneyNext {
  const NextIncomeStep({
    required this.label,
    required this.missingPct,
    required this.fromGoal,
  });

  final String label;
  final int missingPct;

  /// Derivado da meta, e não criado pela pessoa.
  final bool fromGoal;

  @override
  List<Object?> get props => [label, missingPct, fromGoal];
}

/// O mês corrente ainda não teve aporte, com uma sequência de pé.
final class NextContribution extends JourneyNext {
  const NextContribution();
}

/// Uma compra em travessia está perto do preço pago. Não é convite a comprar.
final class NextTop extends JourneyNext {
  const NextTop({required this.ticker, required this.distancePct});

  final String ticker;

  /// Quanto o último fechamento está abaixo do preço pago, sem sinal.
  final double distancePct;

  @override
  List<Object?> get props => [ticker, distancePct];
}

/// Uma compra em travessia. [changePct] vai do preço pago ao último fechamento.
typedef OpenCrossing = ({String ticker, double changePct});

const _maxSteps = 2;
const _nearStepPct = 80;
const _lastQuietDay = 20;
const _shortestStreak = 3;
const _nearTopPct = 5;

/// Os próximos passos, no máximo dois, do mais ao menos importante. Função pura.
///
/// Cada origem é opcional, e o que falta não vira passo: [habits] traz o
/// fechamento e a constância; [trail] só é passado quando todos os degraus foram
/// lidos; [crossings], quando os preços terminaram de chegar.
/// [contributedThisMonth] nulo é "não se sabe", e não "sem aporte".
List<JourneyNext> journeyNext({
  JourneyHabits? habits,
  bool? contributedThisMonth,
  IncomeTrailReading? trail,
  Iterable<OpenCrossing> crossings = const [],
}) => List.unmodifiable(
  <JourneyNext>[
    if (habits?.closings?.latest case final draft?) NextClosing(draft.month),
    if (trail?.next case final next? when next.percent >= _nearStepPct)
      NextIncomeStep(
        label: next.step.label,
        missingPct: 100 - next.percent,
        fromGoal: !next.step.custom,
      ),
    if (habits != null &&
        contributedThisMonth == false &&
        habits.today.day > _lastQuietDay &&
        habits.contributions.length >= _shortestStreak)
      const NextContribution(),
    ?_nearest(crossings),
  ].take(_maxSteps),
);

NextTop? _nearest(Iterable<OpenCrossing> crossings) {
  NextTop? best;
  for (final (:ticker, :changePct) in crossings) {
    final distance = changePct.abs();
    if (!distance.isFinite || distance > _nearTopPct) continue;
    if (best == null ||
        distance < best.distancePct ||
        distance == best.distancePct && ticker.compareTo(best.ticker) < 0) {
      best = NextTop(ticker: ticker, distancePct: distance);
    }
  }
  return best;
}

/// Se o mês de [today] já teve aporte. Nulo quando o relatório não informa o
/// fluxo dele.
bool? contributedInMonth(ReturnReport? report, DateTime today) {
  final month = ClosingMonths.key(today.year * 12 + today.month - 1);
  final contribution = WealthHistory.wallet(
    const [],
    report,
  ).where((point) => point.month == month).firstOrNull?.contribution;
  return contribution == null ? null : contribution > 0;
}

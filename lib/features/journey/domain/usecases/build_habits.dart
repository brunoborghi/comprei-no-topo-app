import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/closing_streaks.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/contribution_streak.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/prepare_month_closing.dart';
import 'package:equatable/equatable.dart';

/// O fechamento de hoje e as sequências, a partir do que está gravado.
final class ClosingsReading extends Equatable {
  const ClosingsReading({
    required this.month,
    required this.closed,
    required this.latest,
    required this.previous,
    required this.closedRun,
    required this.balancedRun,
    required this.taxRun,
  });

  /// `AAAA-MM` do mês que acabou por último. Nulo se a carteira é mais nova.
  final String? month;
  final bool closed;

  /// O roteiro de [month] e o do mês anterior a ele, quando podem ser fechados.
  final MonthClosingDraft? latest, previous;
  final ClosingRun? closedRun, balancedRun, taxRun;

  @override
  List<Object?> get props => [
    month,
    closed,
    latest,
    previous,
    closedRun,
    balancedRun,
    taxRun,
  ];
}

/// O que a aba Hábitos conta.
final class JourneyHabits extends Equatable {
  const JourneyHabits({
    required this.today,
    required this.contributions,
    required this.closings,
  });

  final DateTime today;
  final ContributionStreak contributions;

  /// Nulo quando os fechamentos não puderam ser lidos.
  final ClosingsReading? closings;

  @override
  List<Object?> get props => [today, contributions, closings];
}

final class BuildHabits {
  const BuildHabits(this._prepare);
  final PrepareMonthClosing _prepare;

  /// Sem [closingsKnown], a constância continua e o fechamento não é oferecido:
  /// o mês pode já estar fechado.
  JourneyHabits call(
    JourneyInput input,
    ClosingPortfolio portfolio, {
    required bool closingsKnown,
  }) => JourneyHabits(
    today: input.now,
    contributions: ContributionStreak.of(input.balances, input.now),
    closings: closingsKnown ? _closings(input, portfolio) : null,
  );

  ClosingsReading _closings(JourneyInput input, ClosingPortfolio portfolio) {
    final closings = input.closings, now = input.now;
    final latest = ClosingMonths.latest(now);
    final month = ClosingMonths.key(latest);
    ClosingRun? run(bool Function(MonthClosing) test) =>
        currentClosingRun(closings, test, now);
    return ClosingsReading(
      month: PrepareMonthClosing.startedBy(input, month) ? month : null,
      closed: closings.any((closing) => closing.month == month),
      latest: _prepare(input, portfolio, month),
      previous: _prepare(input, portfolio, ClosingMonths.key(latest - 1)),
      closedRun: run(closingAny),
      balancedRun: run(closingBalanced),
      taxRun: run(closingTaxClear),
    );
  }
}

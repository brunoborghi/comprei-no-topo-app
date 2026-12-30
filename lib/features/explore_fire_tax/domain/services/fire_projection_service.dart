import 'dart:math' as math;

import 'package:equatable/equatable.dart';

export 'package:comprei_no_topo_app/features/portfolio/domain/entities/fire_goal.dart';

final class FireYearPoint extends Equatable {
  const FireYearPoint({
    required this.year,
    required this.conservativeBrl,
    required this.baseBrl,
    required this.optimisticBrl,
  });

  final int year;
  final double conservativeBrl;
  final double baseBrl;
  final double optimisticBrl;

  @override
  List<Object?> get props => [year, conservativeBrl, baseBrl, optimisticBrl];
}

final class FireProjectionResult extends Equatable {
  const FireProjectionResult({
    required this.fireNumberBrl,
    required this.currentProgressPct,
    required this.yearsToFireConservative,
    required this.yearsToFireBase,
    required this.yearsToFireOptimistic,
    required this.trajectory,
  });

  final double fireNumberBrl;
  final double currentProgressPct;
  final double? yearsToFireConservative;
  final double? yearsToFireBase;
  final double? yearsToFireOptimistic;
  final List<FireYearPoint> trajectory;

  @override
  List<Object?> get props => [
    fireNumberBrl,
    currentProgressPct,
    yearsToFireConservative,
    yearsToFireBase,
    yearsToFireOptimistic,
    trajectory,
  ];
}

/// De que é feito o saldo no fim do prazo, no cenário base, e o retorno dos outros
/// dois cenários.
final class FireOutcomeSummary extends Equatable {
  const FireOutcomeSummary({
    required this.investedBrl,
    required this.yieldBrl,
    required this.finalMonthlyIncomeBrl,
    required this.conservativeRatePct,
    required this.optimisticRatePct,
  });

  final double investedBrl;
  final double yieldBrl;
  final double finalMonthlyIncomeBrl;
  final double conservativeRatePct;
  final double optimisticRatePct;

  @override
  List<Object?> get props => [
    investedBrl,
    yieldBrl,
    finalMonthlyIncomeBrl,
    conservativeRatePct,
    optimisticRatePct,
  ];
}

final class FireProjectionService {
  /// Distância do cenário base, em pontos percentuais ao ano.
  static const scenarioSpreadPct = 2.0;

  static double realRate(double nominalPct, double inflationPct) {
    if (!nominalPct.isFinite ||
        !inflationPct.isFinite ||
        inflationPct <= -100 ||
        nominalPct <= -100) {
      throw ArgumentError('Taxas inválidas');
    }
    return ((1 + nominalPct / 100) / (1 + inflationPct / 100) - 1) * 100;
  }

  const FireProjectionService();

  /// Recebe as mesmas premissas que geraram [result].
  FireOutcomeSummary summarize(
    FireProjectionResult result, {
    required double currentBalanceBrl,
    required double monthlyContributionBrl,
    required double expectedRealReturnPct,
    required double swrPct,
  }) {
    final end = result.trajectory.last;
    final invested = monthlyContributionBrl * 12 * end.year;
    return FireOutcomeSummary(
      investedBrl: invested,
      yieldBrl: end.baseBrl - invested - currentBalanceBrl,
      finalMonthlyIncomeBrl: end.baseBrl * (swrPct / 100) / 12,
      conservativeRatePct: expectedRealReturnPct - scenarioSpreadPct,
      optimisticRatePct: expectedRealReturnPct + scenarioSpreadPct,
    );
  }

  FireProjectionResult project({
    required double currentBalanceBrl,
    required double monthlyContributionBrl,
    required double targetMonthlyIncomeBrl,
    double expectedRealReturnPct = 6.0,
    double swrPct = 4.0,
    int horizonYears = 30,
  }) {
    if (![
          currentBalanceBrl,
          monthlyContributionBrl,
          targetMonthlyIncomeBrl,
          expectedRealReturnPct,
          swrPct,
        ].every((x) => x.isFinite) ||
        swrPct <= 0 ||
        targetMonthlyIncomeBrl <= 0 ||
        expectedRealReturnPct <= -98 ||
        expectedRealReturnPct > 100 ||
        horizonYears < 1 ||
        horizonYears > 100) {
      throw ArgumentError('Premissas FIRE inválidas');
    }
    final safeSwr = swrPct;
    final fireNumber = (targetMonthlyIncomeBrl * 12.0) / (safeSwr / 100.0);
    final safeCurrent = currentBalanceBrl > 0 ? currentBalanceBrl : 0.0;
    final safeContrib = monthlyContributionBrl > 0
        ? monthlyContributionBrl
        : 0.0;

    final progressPct = fireNumber > 0
        ? (safeCurrent / fireNumber * 100.0).clamp(0.0, 100.0)
        : 0.0;

    final conservativeRate = expectedRealReturnPct - scenarioSpreadPct;
    final baseRate = expectedRealReturnPct;
    final optimisticRate = expectedRealReturnPct + scenarioSpreadPct;

    final consSim = _simulateScenario(
      initial: safeCurrent,
      monthlyContrib: safeContrib,
      annualRealReturnPct: conservativeRate,
      fireNumber: fireNumber,
      maxYears: horizonYears,
    );
    final baseSim = _simulateScenario(
      initial: safeCurrent,
      monthlyContrib: safeContrib,
      annualRealReturnPct: baseRate,
      fireNumber: fireNumber,
      maxYears: horizonYears,
    );
    final optSim = _simulateScenario(
      initial: safeCurrent,
      monthlyContrib: safeContrib,
      annualRealReturnPct: optimisticRate,
      fireNumber: fireNumber,
      maxYears: horizonYears,
    );

    final trajectory = List<FireYearPoint>.generate(
      horizonYears + 1,
      (y) => FireYearPoint(
        year: y,
        conservativeBrl: consSim.yearlyBalances[y],
        baseBrl: baseSim.yearlyBalances[y],
        optimisticBrl: optSim.yearlyBalances[y],
      ),
    );

    return FireProjectionResult(
      fireNumberBrl: fireNumber,
      currentProgressPct: progressPct,
      yearsToFireConservative: consSim.yearsToFire,
      yearsToFireBase: baseSim.yearsToFire,
      yearsToFireOptimistic: optSim.yearsToFire,
      trajectory: trajectory,
    );
  }

  ({List<double> yearlyBalances, double? yearsToFire}) _simulateScenario({
    required double initial,
    required double monthlyContrib,
    required double annualRealReturnPct,
    required double fireNumber,
    required int maxYears,
  }) {
    final monthlyRate =
        math.pow(1.0 + annualRealReturnPct / 100.0, 1.0 / 12.0).toDouble() -
        1.0;

    var balance = initial;
    final yearly = <double>[balance];
    double? yearsToFire = balance >= fireNumber - 1e-8 ? 0.0 : null;

    for (var m = 1; m <= maxYears * 12; m++) {
      balance = (balance * (1.0 + monthlyRate)) + monthlyContrib;
      if (yearsToFire == null && balance >= fireNumber - 1e-8) {
        yearsToFire = m / 12.0;
      }
      if (m % 12 == 0) {
        yearly.add(balance);
      }
    }

    return (yearlyBalances: yearly, yearsToFire: yearsToFire);
  }
}

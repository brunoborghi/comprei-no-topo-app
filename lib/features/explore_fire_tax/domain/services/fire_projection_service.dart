import 'dart:math' as math;

import 'package:equatable/equatable.dart';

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

/// Single source of truth for default FIRE target parameters shared across
/// `Visão Geral`, `Proventos e Extrato`, and `Simulador FIRE`.
final class FireTargetDefaults {
  const FireTargetDefaults._();

  static const double monthlyIncomeBrl = 8000.0;
  static const double swrPct = 4.0;
  static const double targetPatrimonyBrl =
      (monthlyIncomeBrl * 12.0) / (swrPct / 100.0); // R$ 2.400.000,00

  static double progressPct(double balanceBrl) {
    if (targetPatrimonyBrl <= 0) return 0;
    return (balanceBrl / targetPatrimonyBrl * 100.0).clamp(0.0, 100.0);
  }
}

/// Pure Dart FIRE (Financial Independence, Retire Early) simulator per
/// `openspec/specs/explore-fire-and-tax/spec.md`.
final class FireGoal {
  const FireGoal(this.income, this.swr, this.revision);
  final double income, swr;
  final int? revision;
  double get capital => income * 1200 / swr;
  double progress(double balance) =>
      (balance / capital * 100).clamp(0, 100).toDouble();
  static FireGoal read(Map? reference) {
    final raw = reference?['goal'];
    if (raw is Map) {
      final amount = raw['monthlyIncomeBrl'],
          rate = raw['swrPct'],
          version = raw['revision'];
      if (amount is num &&
          amount > 0 &&
          amount <= 1e9 &&
          rate is num &&
          rate >= 3 &&
          rate <= 7 &&
          version is int &&
          version > 0) {
        return FireGoal(amount.toDouble(), rate.toDouble(), version);
      }
    }
    return const FireGoal(
      FireTargetDefaults.monthlyIncomeBrl,
      FireTargetDefaults.swrPct,
      null,
    );
  }
}

final class FireProjectionService {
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

    final conservativeRate = expectedRealReturnPct - 2.0;
    final baseRate = expectedRealReturnPct;
    final optimisticRate = expectedRealReturnPct + 2.0;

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

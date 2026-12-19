import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:equatable/equatable.dart';

final class YieldCurveAccrualResult extends Equatable {
  const YieldCurveAccrualResult({
    required this.principalBrl,
    required this.accruedBalanceBrl,
    required this.profitBrl,
    required this.returnPct,
    required this.effectiveAnnualRatePct,
    required this.businessDays,
    required this.sparkline,
  });

  final double principalBrl;
  final double accruedBalanceBrl;
  final double profitBrl;
  final double returnPct;
  final double effectiveAnnualRatePct;
  final int businessDays;
  final List<double> sparkline;

  @override
  List<Object?> get props => [
        principalBrl,
        accruedBalanceBrl,
        profitBrl,
        returnPct,
        effectiveAnnualRatePct,
        businessDays,
        sparkline,
      ];
}

/// Pure Dart engine for daily compounding of annualized yield curves (252 business days/year).
///
/// Covers `prefixado`, `pct_cdi`, `ipca_plus`, and `cdi_plus` per
/// `openspec/specs/assets-and-custom-curves/spec.md`.
final class CustomCurveEngine {
  const CustomCurveEngine();

  static const double businessDaysPerYear = 252.0;

  /// Returns the effective annual rate as a decimal (e.g. `0.112925` for 11.2925% a.a.).
  double effectiveAnnualRateDecimal(YieldCurveConfig config) {
    final rate = config.rateValue / 100.0;
    final cdi = config.cdiReferencePct / 100.0;
    final ipca = config.ipcaReferencePct / 100.0;

    return switch (config.curveType) {
      YieldCurveType.prefixado => rate,
      YieldCurveType.pctCdi => cdi * rate,
      YieldCurveType.ipcaPlus => ((1.0 + ipca) * (1.0 + rate)) - 1.0,
      YieldCurveType.cdiPlus => ((1.0 + cdi) * (1.0 + rate)) - 1.0,
    };
  }

  /// Counts weekday business days strictly after [startDate] up to [endDate].
  int countBusinessDays(DateTime startDate, DateTime endDate) {
    final start = DateTime.utc(startDate.year, startDate.month, startDate.day);
    final end = DateTime.utc(endDate.year, endDate.month, endDate.day);
    if (!end.isAfter(start)) return 0;

    var count = 0;
    var cursor = start.add(const Duration(days: 1));
    while (!cursor.isAfter(end)) {
      if (cursor.weekday != DateTime.saturday &&
          cursor.weekday != DateTime.sunday) {
        count++;
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return count;
  }

  /// Compounds [principalBrl] from [contributionDate] to [asOfDate] using 252 business days/year
  /// and generates an evenly spaced growth sparkline without querying stock exchanges.
  YieldCurveAccrualResult accrue({
    required double principalBrl,
    required DateTime contributionDate,
    required YieldCurveConfig curve,
    DateTime? asOfDate,
    int sparklinePoints = 12,
  }) {
    final safePrincipal = principalBrl < 0 ? 0.0 : principalBrl;
    final end = asOfDate ?? DateTime.now().toUtc();
    final bDays = countBusinessDays(contributionDate, end);
    final annualRate = effectiveAnnualRateDecimal(curve);

    final factor = bDays == 0 || annualRate <= -1.0
        ? 1.0
        : math.pow(1.0 + annualRate, bDays / businessDaysPerYear).toDouble();
    final balance = safePrincipal * factor;
    final profit = balance - safePrincipal;
    final returnPct = safePrincipal > 0 ? (profit / safePrincipal) * 100.0 : 0.0;

    final pointsCount = sparklinePoints.clamp(2, 30);
    final sparkline = List<double>.generate(pointsCount, (index) {
      final progress = index / (pointsCount - 1);
      final stepDays = bDays * progress;
      final stepFactor = stepDays == 0 || annualRate <= -1.0
          ? 1.0
          : math.pow(1.0 + annualRate, stepDays / businessDaysPerYear).toDouble();
      return double.parse((safePrincipal * stepFactor).toStringAsFixed(2));
    });

    return YieldCurveAccrualResult(
      principalBrl: safePrincipal,
      accruedBalanceBrl: balance,
      profitBrl: profit,
      returnPct: returnPct,
      effectiveAnnualRatePct: annualRate * 100.0,
      businessDays: bDays,
      sparkline: sparkline,
    );
  }
}

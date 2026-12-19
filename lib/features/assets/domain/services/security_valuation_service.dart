import 'dart:math' as math;

import 'package:equatable/equatable.dart';

final class SecurityValuationResult extends Equatable {
  const SecurityValuationResult({
    required this.currentPrice,
    this.grahamPrice,
    this.grahamMarginPct,
    this.bazinPrice,
    this.bazinMarginPct,
    required this.desiredDyPct,
  });

  final double currentPrice;
  final double? grahamPrice;
  final double? grahamMarginPct;
  final double? bazinPrice;
  final double? bazinMarginPct;
  final double desiredDyPct;

  @override
  List<Object?> get props => [
        currentPrice,
        grahamPrice,
        grahamMarginPct,
        bazinPrice,
        bazinMarginPct,
        desiredDyPct,
      ];
}

/// Pure Dart valuation formulas (Graham & Bazin) per
/// `openspec/specs/assets-and-custom-curves/spec.md`.
final class SecurityValuationService {
  const SecurityValuationService();

  SecurityValuationResult compute({
    required double currentPrice,
    double? lpa,
    double? vpa,
    double? avgDps5y,
    double desiredDyPct = 6.0,
  }) {
    double? grahamPrice;
    double? grahamMarginPct;
    if (lpa != null && vpa != null && lpa > 0 && vpa > 0) {
      grahamPrice = math.sqrt(22.5 * lpa * vpa);
      if (currentPrice > 0) {
        grahamMarginPct = ((grahamPrice - currentPrice) / currentPrice) * 100.0;
      }
    }

    double? bazinPrice;
    double? bazinMarginPct;
    if (avgDps5y != null && avgDps5y > 0 && desiredDyPct > 0) {
      bazinPrice = avgDps5y / (desiredDyPct / 100.0);
      if (currentPrice > 0) {
        bazinMarginPct = ((bazinPrice - currentPrice) / currentPrice) * 100.0;
      }
    }

    return SecurityValuationResult(
      currentPrice: currentPrice,
      grahamPrice: grahamPrice,
      grahamMarginPct: grahamMarginPct,
      bazinPrice: bazinPrice,
      bazinMarginPct: bazinMarginPct,
      desiredDyPct: desiredDyPct,
    );
  }
}

import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';

class AccrueYieldCurveUseCase {
  const AccrueYieldCurveUseCase(this._engine);

  final CustomCurveEngine _engine;

  YieldCurveAccrualResult call({
    required double principalBrl,
    required DateTime contributionDate,
    required YieldCurveConfig curve,
    DateTime? asOfDate,
    int sparklinePoints = 12,
  }) {
    return _engine.accrue(
      principalBrl: principalBrl,
      contributionDate: contributionDate,
      curve: curve,
      asOfDate: asOfDate,
      sparklinePoints: sparklinePoints,
    );
  }
}

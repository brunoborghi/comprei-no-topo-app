import 'package:comprei_no_topo_app/core/config/remote_defaults/platform_defaults.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';

typedef SecurityChecklist = ({
  bool yieldOk,
  bool bazinOk,
  bool grahamOk,
  bool profitOk,
  bool concentrationOk,
  int passed,
  int score,
});
typedef SecurityAssessment = ({
  double? price,
  double? dy,
  double? lpa,
  double? vpa,
  double? pvp,
  double? avgDps5y,
  SecurityValuationResult? valuation,
  SecurityChecklist? checklist,
});

class ComputeValuationUseCase {
  const ComputeValuationUseCase(this._service);

  final SecurityValuationService _service;

  SecurityAssessment assess(
    PortfolioAssetEntity asset,
    DynamicAssetProfileEntity? profile,
    double desiredDyPct, {
    double grahamFactor = PlatformDefaults.grahamFactor,
  }) {
    double? positive(double? v) => v != null && v.isFinite && v > 0 ? v : null;
    final price =
        (!asset.lacksValuation ? positive(asset.currentPrice) : null) ??
        (profile?.priceAvailable == true ? positive(profile?.price) : null);
    final dy =
        positive(asset.dy12m) ??
        positive(profile?.dy12m ?? profile?.fundamentals.dividendYieldPct);
    final lpa = positive(profile?.fundamentals.lpa),
        vpa = positive(profile?.fundamentals.vpa);
    final dps =
        profile?.annualDps5y.where((v) => positive(v) != null).toList() ??
        const <double>[];
    final avg = dps.isEmpty
        ? null
        : positive(dps.reduce((a, b) => a + b) / dps.length);
    final display = asset.effectiveDisplayProfile;
    final valuation = display.hasValuation && price != null
        ? call(
            currentPrice: price,
            lpa: lpa,
            vpa: vpa,
            avgDps5y: avg,
            desiredDyPct: desiredDyPct,
            grahamFactor: grahamFactor,
          )
        : null;
    final bazin = valuation?.bazinMarginPct,
        graham = valuation?.grahamMarginPct;
    SecurityChecklist? checklist;
    if (display.hasScore && bazin != null && graham != null && dy != null) {
      final yieldOk = dy >= 5,
          bazinOk = bazin > 0,
          grahamOk = graham > 0,
          profitOk = asset.profitPct >= 0,
          concentrationOk = asset.weightPct <= 15;
      final checks = [yieldOk, bazinOk, grahamOk, profitOk, concentrationOk];
      final passed = checks.where((ok) => ok).length;
      checklist = (
        yieldOk: yieldOk,
        bazinOk: bazinOk,
        grahamOk: grahamOk,
        profitOk: profitOk,
        concentrationOk: concentrationOk,
        passed: passed,
        score: ((passed / checks.length) * 100).round().clamp(45, 96),
      );
    }
    return (
      price: price,
      dy: dy,
      lpa: lpa,
      vpa: vpa,
      pvp: price != null && vpa != null ? positive(price / vpa) : null,
      avgDps5y: avg,
      valuation: valuation,
      checklist: checklist,
    );
  }

  SecurityValuationResult call({
    required double currentPrice,
    double? lpa,
    double? vpa,
    double? avgDps5y,
    double desiredDyPct = PlatformDefaults.desiredDyPct,
    double grahamFactor = PlatformDefaults.grahamFactor,
  }) {
    return _service.compute(
      currentPrice: currentPrice,
      lpa: lpa,
      vpa: vpa,
      avgDps5y: avgDps5y,
      desiredDyPct: desiredDyPct,
      grahamFactor: grahamFactor,
    );
  }
}

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';

extension PositionReference on PortfolioAssetEntity {
  bool get lacksValuation => pricing != null && pricing!['valueBrl'] == null;

  bool get showPricingContext =>
      hasPricingGap ||
      pricing?['asOf'] != null ||
      const {'curve', 'monthly_close', 'manual'}.contains(pricing?['method']);

  // Cost is a reference only. Never use it for returns, weights or orders.
  double? get referenceBrl {
    if (!hasPricingGap) return balanceBrl;
    if (pricing?['reason'] == 'contract_conflict') return null;
    final value = pricing?[lacksValuation ? 'costBrl' : 'valueBrl'];
    return value is num && value.isFinite ? value.toDouble() : null;
  }

  bool get canSuggestQuote =>
      currentPrice.isFinite &&
      currentPrice > 0 &&
      !lacksValuation &&
      !const {'curve', 'manual', 'monthly_close'}.contains(pricing?['method']);
}

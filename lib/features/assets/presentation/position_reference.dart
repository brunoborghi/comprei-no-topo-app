import 'package:comprei_no_topo_app/features/assets/domain/services/position_insights.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';

final _date = RegExp(r'^\d{2}/\d{2}/\d{4}');

extension PositionReference on PortfolioAssetEntity {
  bool get showPricingContext =>
      hasPricingGap ||
      pricing?['asOf'] != null ||
      const {'curve', 'monthly_close', 'manual'}.contains(pricing?['method']);

  /// What sets this price apart from the rest of the list, or null when the
  /// day at the top already tells everything.
  String? pricingNote(DateTime? listDay) {
    if (!showPricingContext) return null;
    final parts = pricingLabel.split(' · ')..remove('BRL');
    if (hasPricingGap) return parts.join(' · ');
    final note = [
      for (final part in parts)
        if (_date.hasMatch(part)) ...[
          if (pricingDay != listDay)
            pricedByQuote ? 'Cotação de ${part.substring(0, 10)}' : part,
        ] else if (!pricedByQuote || part != parts.first)
          part,
    ];
    return note.isEmpty ? null : note.join(' · ');
  }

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
      !const {
        'curve',
        'manual',
        'monthly_close',
        'plan_quote',
      }.contains(pricing?['method']);
}

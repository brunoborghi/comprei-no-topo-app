import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_memory.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_engine.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_tops_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

/// Escolhe a lembrança da Visão geral, sem velas e sem requisição.
abstract final class JourneyRecall {
  static const _recentDays = 7, _anniversarySlack = 3;

  /// Menos que isto apareceria como 0,0%.
  static const _smallestGain = .05;

  /// No máximo uma. Um marco dos últimos sete dias vem antes do aniversário de
  /// uma compra. O que está em [seen] não volta.
  static JourneyMemory? pick(
    JourneyInput input, {
    required Iterable<JourneyPin> pins,
    required Iterable<PortfolioAssetEntity> assets,
    required Set<String> seen,
  }) {
    if (!input.complete) return null;
    JourneyPin? recent;
    for (final pin in pins) {
      final age = input.now.difference(pin.date).inDays;
      if (pin.date.isAfter(input.now) || age > _recentDays) continue;
      if (seen.contains(pin.id)) continue;
      if (recent == null || !pin.date.isBefore(recent.date)) recent = pin;
    }
    if (recent != null) return PinMemory(recent);
    return _anniversary(input, assets, seen);
  }

  static PurchaseMemory? _anniversary(
    JourneyInput input,
    Iterable<PortfolioAssetEntity> assets,
    Set<String> seen,
  ) {
    PurchaseMemory? best;
    var closest = _anniversarySlack + 1;
    for (final asset in assets) {
      final price = asset.currentPrice, ticker = journeyTicker(asset.ticker);
      if (asset.quantity <= 0 ||
          asset.lacksValuation ||
          asset.isCustomCurveAsset ||
          !asset.effectiveDisplayProfile.hasLiveChart ||
          !price.isFinite ||
          price <= 0) {
        continue;
      }
      final dated = datedTransactions([
        for (final (_, tx) in input.settled)
          if (journeyTicker(tx.ticker) == ticker) tx,
      ]);
      // As compras do mesmo dia dizem a mesma frase: valem uma lembrança, com a
      // de menor ganho.
      final days = <DateTime, ({String id, double gain})>{};
      for (final (:tx, :day) in dated) {
        final paid = tx.unitPrice;
        if (tx.type != TransactionType.compra ||
            tx.currency != asset.currency ||
            paid == null ||
            !paid.isFinite ||
            paid <= 0) {
          continue;
        }
        final gain = (price / (paid / splitsSince(dated, day)) - 1) * 100;
        final same = days[day];
        days[day] = (
          id: same?.id ?? tx.id,
          gain: same == null || gain < same.gain ? gain : same.gain,
        );
      }
      for (final MapEntry(key: day, value: (:id, :gain)) in days.entries) {
        if (gain < _smallestGain) continue;
        final years =
            input.now.add(const Duration(days: _anniversarySlack)).year -
            day.year;
        for (final n in [years - 1, years]) {
          if (n < 1) continue;
          final distance = JourneyEngine.addMonths(
            day,
            n * 12,
          ).difference(input.now).inDays.abs();
          final memory = PurchaseMemory(
            'bought/$id/$n',
            ticker: ticker,
            years: n,
            gainPct: gain,
          );
          if (distance > _anniversarySlack || seen.contains(memory.id)) {
            continue;
          }
          if (distance < closest ||
              distance == closest && gain > (best?.gainPct ?? 0)) {
            best = memory;
            closest = distance;
          }
        }
      }
    }
    return best;
  }
}

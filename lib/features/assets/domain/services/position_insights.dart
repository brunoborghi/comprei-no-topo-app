import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

typedef AllocationGap = ({double actual, double goal, double gap});
typedef Asset = PortfolioAssetEntity;

enum PositionOrder {
  ticker('Ativo e peso'),
  session('Pregão'),
  cost('Custo'),
  result('Resultado'),
  variation('Resultado %'),
  profitability('Rentabilidade'),
  balance('Saldo');

  const PositionOrder(this.label);
  final String label;
}

/// A market move is measured in the listed currency, never against the cost basis.
extension AssetMarket on PortfolioAssetEntity {
  bool get listed =>
      !isCustomCurveAsset &&
      quantity > 0 &&
      manualBalanceBrl == null &&
      !const {
        AssetClass.rendaFixa,
        AssetClass.tesouro,
        AssetClass.previdenciaOutros,
      }.contains(assetClass);
  double? get sessionMove =>
      listed && dailyChangePct?.isFinite == true ? dailyChangePct : null;
  double? get comparableGain => hasPricingGap ? null : profitBrl;
  double? get observedVariation =>
      hasPricingGap && variationPct == null ? null : effectiveVariationPct;
  double? get displayCost =>
      pricing != null && pricing!['costBrl'] == null ? null : investedBrl;

  /// Local day of the price behind the balance.
  DateTime? get pricingDay {
    final date = DateTime.tryParse('${pricing?['asOf']}')?.toLocal();
    return date == null ? null : DateTime(date.year, date.month, date.day);
  }

  /// Priced by a quote, not by a curve, a plan or a
  /// statement, nor a balance the investor typed.
  bool get pricedByQuote =>
      pricing != null &&
      !hasPricingGap &&
      !const {
        'curve',
        'manual',
        'monthly_close',
        'redemption',
        'plan_quote',
        'bank_statement',
      }.contains(pricing!['method']);
}

class PositionInsights {
  PositionInsights(
    PortfolioSnapshot snapshot,
    List<Asset> selection, {
    this.quotes = const {},
  }) : classGoals = snapshot.classTargets {
    final selectedClasses = <AssetClass>{};
    for (final a in selection) {
      selectedClasses.add(a.assetClass);
      visibleBalance += a.balanceBrl;
      if (a.lacksValuation) unpriced++;
      if (a.hasPricingGap) {
        partial = true;
      } else {
        cost += a.investedBrl;
        result += a.profitBrl;
        comparable++;
      }
      final move = a.sessionMove;
      if (move == null) continue;
      if (move > 0) {
        rising++;
        if (move > (leader?.sessionMove ?? 0)) leader = a;
      } else if (move < 0) {
        falling++;
        if (move < (laggard?.sessionMove ?? 0)) laggard = a;
      } else {
        unchanged++;
      }
    }
    final balances = <AssetClass, double>{};
    var total = 0.0;
    final days = <DateTime, int>{};
    for (final a in snapshot.assets) {
      final day = a.pricedByQuote ? a.pricingDay : null;
      if (day != null) {
        final count = days[day] = (days[day] ?? 0) + 1;
        final most = days[quotesDay] ?? 0;
        if (count > most || count == most && day.isAfter(quotesDay!)) {
          quotesDay = day;
        }
      }
      if (a.pricing != null && a.pricing!['valueBrl'] == null) {
        incompleteWeights = true;
        continue;
      }
      total += a.balanceBrl;
      balances[a.assetClass] = (balances[a.assetClass] ?? 0) + a.balanceBrl;
    }
    if (total > 0) {
      for (final c in selectedClasses) {
        final goal = classGoals[c];
        if (goal == null) continue;
        final actual = (balances[c] ?? 0) * 100 / total;
        classes[c] = (actual: actual, goal: goal, gap: actual - goal);
      }
      for (final a in selection) {
        if (a.targetPct <= 0 ||
            (a.pricing != null && a.pricing!['valueBrl'] == null)) {
          continue;
        }
        final actual = a.balanceBrl * 100 / total;
        individual[a.id] = (
          actual: actual,
          goal: a.targetPct,
          gap: actual - a.targetPct,
        );
      }
    }
  }

  final Map<String, LiveQuoteEntity> quotes;
  final Map<AssetClass, double> classGoals;
  double visibleBalance = 0, cost = 0, result = 0;
  int unpriced = 0, comparable = 0, rising = 0, falling = 0, unchanged = 0;
  int get observed => rising + falling + unchanged;
  Asset? leader, laggard;

  /// Day shared by most quotes. The list states it once, at the top.
  DateTime? quotesDay;
  bool partial = false, incompleteWeights = false;
  final classes = <AssetClass, AllocationGap>{};
  final individual = <String, AllocationGap>{};

  LiveQuoteEntity? quoteFor(Asset a) {
    if (!a.listed) return null;
    final key = a.ticker.trim().toUpperCase();
    final q = quotes[key] ?? quotes['$key.SA'];
    if (q == null || !q.price.isFinite || q.price <= 0) return null;
    if (q.currency.toUpperCase() != a.currency.code &&
        !(a.assetClass == AssetClass.cripto &&
            q.currency.toUpperCase() == 'USD')) {
      return null;
    }
    return q;
  }

  List<Asset> ordered(
    List<Asset> assets,
    PositionOrder order,
    bool descending,
  ) {
    double? metric(Asset a) => switch (order) {
      PositionOrder.ticker => null,
      PositionOrder.session => a.sessionMove,
      PositionOrder.cost => a.displayCost,
      PositionOrder.result => a.comparableGain,
      PositionOrder.balance =>
        a.pricing != null && a.pricing!['valueBrl'] == null
            ? null
            : a.balanceBrl,
      PositionOrder.variation => a.observedVariation,
      PositionOrder.profitability => a.observedReturn,
    };
    return [...assets]..sort((a, b) {
      final left = metric(a), right = metric(b);
      if (left == null && right != null) return 1;
      if (left != null && right == null) return -1;
      final name = a.ticker.compareTo(b.ticker);
      final diff = order == PositionOrder.ticker
          ? name
          : left?.compareTo(right!) ?? 0;
      if (diff != 0) return descending ? -diff : diff;
      final balance = b.balanceBrl.compareTo(a.balanceBrl);
      return balance != 0 ? balance : name;
    });
  }
}

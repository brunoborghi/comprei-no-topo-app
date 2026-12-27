import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:equatable/equatable.dart';

/// Consolidated summary for a single [AssetClass] group in the portfolio
/// carrying both simple Variation (`profitPct`) and cumulative TWR (`profitabilityPct`).
final class AssetClassGroupSummary extends Equatable {
  const AssetClassGroupSummary({
    required this.assetClass,
    required this.assets,
    required this.totalBalanceBrl,
    required this.totalInvestedBrl,
    required this.profitBrl,
    required this.profitPct,
    required this.profitabilityPct,
    required this.portfolioWeightPct,
    required this.weightedDy12mPct,
  });

  final AssetClass assetClass;
  final List<PortfolioAssetEntity> assets;
  final double totalBalanceBrl;
  final double totalInvestedBrl;
  final double profitBrl;

  /// Null when no position has both a value and a cost.
  final double? profitPct;

  /// Null when no position has an observed return.
  final double? profitabilityPct;
  final double portfolioWeightPct;
  final double weightedDy12mPct;

  int get assetCount => assets.length;
  int get unpricedCount => assets.where((a) => a.lacksValuation).length;
  bool get hasValue => unpricedCount < assetCount;

  @override
  List<Object?> get props => [
        assetClass,
        assets,
        totalBalanceBrl,
        totalInvestedBrl,
        profitBrl,
        profitPct,
        profitabilityPct,
        portfolioWeightPct,
        weightedDy12mPct,
      ];
}

/// Pure domain service that aggregates portfolio assets by [AssetClass]
/// and consumes BFF class-level performance summaries when available.
final class AssetClassSummaryService {
  const AssetClassSummaryService();

  List<AssetClassGroupSummary> groupByClass(
    List<PortfolioAssetEntity> assets, {
    double? portfolioTotalBrl,
    List<AssetClassPerformanceSummaryEntity> bffClassSummaries = const [],
  }) {
    if (assets.isEmpty) return const [];

    final bffByClass = <AssetClass, AssetClassPerformanceSummaryEntity>{
      for (final s in bffClassSummaries) s.assetClass: s,
    };

    final grouped = <AssetClass, List<PortfolioAssetEntity>>{};
    double computedTotal = 0;
    for (final asset in assets) {
      grouped.putIfAbsent(asset.assetClass, () => <PortfolioAssetEntity>[]).add(
            asset,
          );
      computedTotal += asset.balanceBrl;
    }

    final denominator =
        (portfolioTotalBrl != null && portfolioTotalBrl > 0)
            ? portfolioTotalBrl
            : computedTotal;

    final summaries = <AssetClassGroupSummary>[];
    for (final entry in grouped.entries) {
      final sortedAssets = List<PortfolioAssetEntity>.of(entry.value)
        ..sort((a, b) => b.balanceBrl.compareTo(a.balanceBrl));

      double classBalance = 0;
      double classInvested = 0;
      double dyWeightedSum = 0;
      double profWeightedSum = 0;
      double profWeightBase = 0;
      double comparableCost = 0;
      double comparableProfit = 0;
      var comparable = 0;
      var missingReturn = false;

      for (final a in sortedAssets) {
        classBalance += a.balanceBrl;
        classInvested += a.investedBrl;
        dyWeightedSum += a.balanceBrl * (a.dy12m ?? 0);
        if (!a.hasPricingGap) {
          comparable++;
          comparableCost += a.investedBrl;
          comparableProfit += a.balanceBrl - a.investedBrl;
        }
        final observed = a.observedReturn;
        if (observed == null) {
          missingReturn = true;
          continue;
        }
        final w = a.balanceBrl > a.investedBrl ? a.balanceBrl : a.investedBrl;
        profWeightedSum += w * observed;
        profWeightBase += w;
      }

      // A class total from the BFF covers every position. With a gap it would
      // count an unpriced position as a loss, or a variation as a return.
      final bff = bffByClass[entry.key];
      final double? profitPct = comparable == 0
          ? null
          : comparable == sortedAssets.length && bff != null
          ? bff.variationPct
          : (comparableCost > 0
                ? (comparableProfit / comparableCost) * 100
                : 0.0);
      final double? profitabilityPct = !missingReturn && bff != null
          ? bff.profitabilityPct
          : (profWeightBase > 0 ? profWeightedSum / profWeightBase : null);
      final weightPct =
          denominator > 0 ? (classBalance / denominator) * 100 : 0.0;
      final weightedDy = classBalance > 0 ? dyWeightedSum / classBalance : 0.0;

      summaries.add(
        AssetClassGroupSummary(
          assetClass: entry.key,
          assets: List<PortfolioAssetEntity>.unmodifiable(sortedAssets),
          totalBalanceBrl: classBalance,
          totalInvestedBrl: classInvested,
          profitBrl: comparableProfit,
          profitPct: profitPct,
          profitabilityPct: profitabilityPct,
          portfolioWeightPct: weightPct,
          weightedDy12mPct: weightedDy,
        ),
      );
    }

    summaries.sort((a, b) => b.totalBalanceBrl.compareTo(a.totalBalanceBrl));
    return List<AssetClassGroupSummary>.unmodifiable(summaries);
  }
}

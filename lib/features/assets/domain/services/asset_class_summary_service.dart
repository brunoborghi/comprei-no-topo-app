import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:equatable/equatable.dart';

/// Consolidated summary for a single [AssetClass] group in the portfolio
/// (Status Invest-style class breakdown computed 100% client-side).
final class AssetClassGroupSummary extends Equatable {
  const AssetClassGroupSummary({
    required this.assetClass,
    required this.assets,
    required this.totalBalanceBrl,
    required this.totalInvestedBrl,
    required this.profitBrl,
    required this.profitPct,
    required this.portfolioWeightPct,
    required this.weightedDy12mPct,
  });

  final AssetClass assetClass;
  final List<PortfolioAssetEntity> assets;
  final double totalBalanceBrl;
  final double totalInvestedBrl;
  final double profitBrl;
  final double profitPct;
  final double portfolioWeightPct;
  final double weightedDy12mPct;

  int get assetCount => assets.length;

  @override
  List<Object?> get props => [
        assetClass,
        assets,
        totalBalanceBrl,
        totalInvestedBrl,
        profitBrl,
        profitPct,
        portfolioWeightPct,
        weightedDy12mPct,
      ];
}

/// Pure domain service that aggregates portfolio assets by [AssetClass]
/// and computes class-level financial summaries.
final class AssetClassSummaryService {
  const AssetClassSummaryService();

  List<AssetClassGroupSummary> groupByClass(
    List<PortfolioAssetEntity> assets, {
    double? portfolioTotalBrl,
  }) {
    if (assets.isEmpty) return const [];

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

      for (final a in sortedAssets) {
        classBalance += a.balanceBrl;
        classInvested += a.investedBrl;
        dyWeightedSum += a.balanceBrl * (a.dy12m ?? 0);
      }

      final profitBrl = classBalance - classInvested;
      final profitPct =
          classInvested > 0 ? (profitBrl / classInvested) * 100 : 0.0;
      final weightPct =
          denominator > 0 ? (classBalance / denominator) * 100 : 0.0;
      final weightedDy = classBalance > 0 ? dyWeightedSum / classBalance : 0.0;

      summaries.add(
        AssetClassGroupSummary(
          assetClass: entry.key,
          assets: List<PortfolioAssetEntity>.unmodifiable(sortedAssets),
          totalBalanceBrl: classBalance,
          totalInvestedBrl: classInvested,
          profitBrl: profitBrl,
          profitPct: profitPct,
          portfolioWeightPct: weightPct,
          weightedDy12mPct: weightedDy,
        ),
      );
    }

    summaries.sort((a, b) => b.totalBalanceBrl.compareTo(a.totalBalanceBrl));
    return List<AssetClassGroupSummary>.unmodifiable(summaries);
  }
}

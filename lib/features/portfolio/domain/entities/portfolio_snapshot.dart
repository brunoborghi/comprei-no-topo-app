import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';

final class MonthlyWealthPointEntity extends Equatable {
  const MonthlyWealthPointEntity({
    required this.month,
    required this.label,
    required this.wealthBrl,
    required this.investedBrl,
  });

  /// ISO year-month (`YYYY-MM`), e.g. `2020-04`.
  final String month;

  /// Human label in pt-BR, e.g. `Abr/20`.
  final String label;
  final double wealthBrl;
  final double investedBrl;

  @override
  List<Object?> get props => [month, label, wealthBrl, investedBrl];
}

final class AssetClassPerformanceSummaryEntity extends Equatable {
  const AssetClassPerformanceSummaryEntity({
    required this.assetClass,
    required this.assetCount,
    required this.balanceBrl,
    required this.investedBrl,
    required this.weightPct,
    required this.variationPct,
    required this.profitabilityPct,
  });

  final AssetClass assetClass;
  final int assetCount;
  final double balanceBrl;
  final double investedBrl;
  final double weightPct;
  final double variationPct;
  final double profitabilityPct;

  @override
  List<Object?> get props => [
        assetClass,
        assetCount,
        balanceBrl,
        investedBrl,
        weightPct,
        variationPct,
        profitabilityPct,
      ];
}

final class MonthlyProfitabilityPointEntity extends Equatable {
  const MonthlyProfitabilityPointEntity({
    required this.month,
    required this.label,
    required this.portfolioTwrPct,
    required this.cdiTwrPct,
  });

  final String month;
  final String label;
  final double portfolioTwrPct;
  final double cdiTwrPct;

  @override
  List<Object?> get props => [month, label, portfolioTwrPct, cdiTwrPct];
}

/// Full reactive snapshot of a user's portfolio state.
final class PortfolioSnapshot extends Equatable {
  const PortfolioSnapshot({
    this.assets = const [],
    this.transactions = const [],
    this.customProducts = const [],
    this.classTargets = defaultClassTargets,
    this.consolidatedHistory = const [],
    this.totalVariationPct,
    this.totalProfitabilityPct,
    this.classSummaries = const [],
    this.monthlyProfitability = const [],
  });

  static const Map<AssetClass, double> defaultClassTargets = {
    AssetClass.acoesBr: 25.0,
    AssetClass.fiis: 25.0,
    AssetClass.bdrs: 5.0,
    AssetClass.stocksEua: 15.0,
    AssetClass.cripto: 5.0,
    AssetClass.tesouro: 10.0,
    AssetClass.rendaFixa: 10.0,
    AssetClass.previdenciaOutros: 5.0,
  };

  final List<PortfolioAssetEntity> assets;
  final List<PortfolioTransactionEntity> transactions;
  final List<CustomProductEntity> customProducts;
  final Map<AssetClass, double> classTargets;
  final List<MonthlyWealthPointEntity> consolidatedHistory;
  final double? totalVariationPct;
  final double? totalProfitabilityPct;
  final List<AssetClassPerformanceSummaryEntity> classSummaries;
  final List<MonthlyProfitabilityPointEntity> monthlyProfitability;

  PortfolioSnapshot copyWith({
    List<PortfolioAssetEntity>? assets,
    List<PortfolioTransactionEntity>? transactions,
    List<CustomProductEntity>? customProducts,
    Map<AssetClass, double>? classTargets,
    List<MonthlyWealthPointEntity>? consolidatedHistory,
    double? totalVariationPct,
    double? totalProfitabilityPct,
    List<AssetClassPerformanceSummaryEntity>? classSummaries,
    List<MonthlyProfitabilityPointEntity>? monthlyProfitability,
  }) {
    return PortfolioSnapshot(
      assets: assets ?? this.assets,
      transactions: transactions ?? this.transactions,
      customProducts: customProducts ?? this.customProducts,
      classTargets: classTargets ?? this.classTargets,
      consolidatedHistory: consolidatedHistory ?? this.consolidatedHistory,
      totalVariationPct: totalVariationPct ?? this.totalVariationPct,
      totalProfitabilityPct:
          totalProfitabilityPct ?? this.totalProfitabilityPct,
      classSummaries: classSummaries ?? this.classSummaries,
      monthlyProfitability: monthlyProfitability ?? this.monthlyProfitability,
    );
  }

  @override
  List<Object?> get props => [
        assets,
        transactions,
        customProducts,
        classTargets,
        consolidatedHistory,
        totalVariationPct,
        totalProfitabilityPct,
        classSummaries,
        monthlyProfitability,
      ];
}

final class ClassAllocationEntry extends Equatable {
  const ClassAllocationEntry({
    required this.assetClass,
    required this.balanceBrl,
    required this.actualPct,
    required this.targetPct,
    required this.deviationPp,
  });

  final AssetClass assetClass;
  final double balanceBrl;
  final double actualPct;
  final double targetPct;
  final double deviationPp;

  @override
  List<Object?> get props => [
        assetClass,
        balanceBrl,
        actualPct,
        targetPct,
        deviationPp,
      ];
}

final class PortfolioSummaryEntity extends Equatable {
  const PortfolioSummaryEntity({
    required this.totalBalanceBrl,
    required this.totalInvestedBrl,
    required this.totalProfitBrl,
    required this.totalProfitPct,
    required this.weightedDy12mPct,
    required this.projectedAnnualDividendsBrl,
    required this.weightedFundamentalScore,
    required this.estimatedVolatilityPct,
    required this.estimatedSharpe,
    required this.top3ConcentrationPct,
    required this.allocations,
    required this.topGainers,
    required this.topLosers,
    required this.topPositions,
  });

  final double totalBalanceBrl;
  final double totalInvestedBrl;
  final double totalProfitBrl;
  final double totalProfitPct;
  final double weightedDy12mPct;
  final double projectedAnnualDividendsBrl;
  final double weightedFundamentalScore;
  final double estimatedVolatilityPct;
  final double estimatedSharpe;
  final double top3ConcentrationPct;
  final List<ClassAllocationEntry> allocations;
  final List<PortfolioAssetEntity> topGainers;
  final List<PortfolioAssetEntity> topLosers;
  final List<PortfolioAssetEntity> topPositions;

  @override
  List<Object?> get props => [
        totalBalanceBrl,
        totalInvestedBrl,
        totalProfitBrl,
        totalProfitPct,
        weightedDy12mPct,
        projectedAnnualDividendsBrl,
        weightedFundamentalScore,
        estimatedVolatilityPct,
        estimatedSharpe,
        top3ConcentrationPct,
        allocations,
        topGainers,
        topLosers,
        topPositions,
      ];
}

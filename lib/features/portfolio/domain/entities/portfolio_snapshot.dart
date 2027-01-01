import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';

import 'management_report.dart';
import 'wealth_daily.dart';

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
  // Null when no position of the class is priced.
  final double? variationPct;
  final double? profitabilityPct;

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

final class ConsolidatedDividendEntryEntity extends Equatable {
  const ConsolidatedDividendEntryEntity({
    required this.id,
    required this.date,
    required this.exDate,
    required this.ticker,
    required this.assetClass,
    required this.type,
    required this.quantity,
    required this.unitAmountNative,
    required this.currency,
    required this.fxRate,
    required this.netTotalBrl,
    required this.source,
    required this.label,
    this.status = 'Pago',
  });

  final String id;
  final String date;
  final String exDate;
  final String ticker;
  final AssetClass assetClass;
  final String type;
  final double quantity;
  final double unitAmountNative;
  final String currency;
  final double fxRate;
  final double netTotalBrl;
  final String source;
  final String label;
  final String status;

  @override
  List<Object?> get props => [
    id,
    date,
    exDate,
    ticker,
    assetClass,
    type,
    quantity,
    unitAmountNative,
    currency,
    fxRate,
    netTotalBrl,
    source,
    label,
    status,
  ];
}

final class ConsolidatedDividendsByTickerEntity extends Equatable {
  const ConsolidatedDividendsByTickerEntity({
    required this.ticker,
    required this.assetClass,
    required this.totalAllTimeBrl,
    required this.total12mBrl,
    required this.sharePct,
    required this.eventsCount,
  });

  final String ticker;
  final AssetClass assetClass;
  final double totalAllTimeBrl;
  final double total12mBrl;
  final double sharePct;
  final int eventsCount;

  @override
  List<Object?> get props => [
    ticker,
    assetClass,
    totalAllTimeBrl,
    total12mBrl,
    sharePct,
    eventsCount,
  ];
}

final class ConsolidatedMonthlyDividendEntity extends Equatable {
  const ConsolidatedMonthlyDividendEntity({
    required this.month,
    required this.totalBrl,
    required this.byClass,
  });

  final String month;
  final double totalBrl;
  final Map<AssetClass, double> byClass;

  @override
  List<Object?> get props => [month, totalBrl, byClass];
}

final class DividendsConsolidatedSummaryEntity extends Equatable {
  const DividendsConsolidatedSummaryEntity({
    required this.totalAllTimeBrl,
    required this.total12mBrl,
    required this.monthlyAverage12mBrl,
    required this.yoyGrowthPct,
    required this.projectedAnnualBrl,
    required this.monthlySeries,
    required this.byTicker,
    required this.entries,
    this.upcomingTotalBrl = 0.0,
    this.incomeBook,
  });

  final double totalAllTimeBrl;
  final double total12mBrl;
  final double monthlyAverage12mBrl;
  final double yoyGrowthPct;
  final double projectedAnnualBrl;
  final List<ConsolidatedMonthlyDividendEntity> monthlySeries;
  final List<ConsolidatedDividendsByTickerEntity> byTicker;
  final List<ConsolidatedDividendEntryEntity> entries;
  final double upcomingTotalBrl;
  final IncomeBook? incomeBook;

  /// The API then reports the announced payments as the annual amount.
  bool get announcedOnly =>
      projectedAnnualBrl > 0 && incomeBook?.projectionMethod == 'announced';

  @override
  List<Object?> get props => [
    totalAllTimeBrl,
    total12mBrl,
    monthlyAverage12mBrl,
    yoyGrowthPct,
    projectedAnnualBrl,
    monthlySeries,
    byTicker,
    entries,
    upcomingTotalBrl,
    incomeBook,
  ];
}

/// Aviso da API sobre os proventos de um ativo. Não muda nenhum valor.
final class SourceNotice extends Equatable {
  const SourceNotice({
    required this.ticker,
    required this.reason,
    required this.count,
    required this.lastExDate,
  });

  final String ticker;
  final String reason;

  /// Proventos divergentes.
  final int count;

  /// Data-ex do mais recente, `YYYY-MM-DD`.
  final String lastExDate;

  @override
  List<Object?> get props => [ticker, reason, count, lastExDate];
}

/// Full reactive snapshot of a user's portfolio state.
final class PortfolioSnapshot extends Equatable {
  final String? resetPreview;
  final int importEpoch;
  final String? restoreId;
  final int? revision;
  final FireReference? fire;
  final int targetRevision;
  final int? projectionRevision;
  final String? lastProjectionAt;
  final String? recoveredOperation;

  /// Da série diária do servidor. Nulos quando ele não os publicou.
  final WealthPeak? wealthPeak;
  final MaxDrawdown? maxDrawdown;

  /// Saldo atual contra o de [wealthPeak], em porcento. Zero ou negativo.
  final double? fromPeakPct;

  /// O servidor já avisou que não há série: nem vale pedir.
  final bool wealthDailyUnavailable;

  /// A revisão a que a série diária tem de corresponder.
  int? get wealthRevision => projectionRevision ?? revision;

  const PortfolioSnapshot({
    this.resetPreview,
    this.importEpoch = 0,
    this.restoreId,
    this.revision,
    this.fire,
    this.targetRevision = 0,
    this.projectionRevision,
    this.lastProjectionAt,
    this.recoveredOperation,
    this.wealthPeak,
    this.maxDrawdown,
    this.fromPeakPct,
    this.wealthDailyUnavailable = false,
    this.assets = const [],
    this.transactions = const [],
    this.customProducts = const [],
    this.corporateEventOverrides = const [],
    this.classTargets = defaultClassTargets,
    this.returnReport,
    this.consolidatedHistory = const [],
    this.totalVariationPct,
    this.totalProfitabilityPct,
    this.classSummaries = const [],
    this.monthlyProfitability = const [],
    this.dividendsSummary,
    this.sourceNotices = const [],
  });

  static const Map<AssetClass, double> defaultClassTargets = {
    AssetClass.acoesBr: 25.0,
    AssetClass.fiis: 25.0,
    AssetClass.etfs: 0,
    AssetClass.fundosListados: 0,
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
  final List<Map<String, Object?>> corporateEventOverrides;
  final Map<AssetClass, double> classTargets;

  /// As metas são da pessoa. Quem nunca gravou recebe as sugeridas, que não são
  /// dela: nenhuma tela as chama de meta da pessoa.
  bool get hasOwnTargets =>
      classTargets.values.any((target) => target > 0) &&
      (targetRevision > 0 ||
          AssetClass.values.any(
            (item) =>
                (classTargets[item] ?? 0) != (defaultClassTargets[item] ?? 0),
          ));

  final ReturnReport? returnReport;
  // The report has its own revision. Never cross-link it to the ledger's
  // integer revision or to a previous snapshot when an optional field vanishes.
  ManagementReport get managementReturns =>
      returnReport?.management ?? const ManagementReport.empty();
  final List<MonthlyWealthPointEntity> consolidatedHistory;
  final double? totalVariationPct;
  final double? totalProfitabilityPct;
  final List<AssetClassPerformanceSummaryEntity> classSummaries;
  final List<MonthlyProfitabilityPointEntity> monthlyProfitability;
  final DividendsConsolidatedSummaryEntity? dividendsSummary;
  final List<SourceNotice> sourceNotices;

  PortfolioSnapshot copyWith({
    ReturnReport? returnReport,
    String? recoveredOperation,
    List<PortfolioAssetEntity>? assets,
    List<PortfolioTransactionEntity>? transactions,
    List<CustomProductEntity>? customProducts,
    int? targetRevision,
    Map<AssetClass, double>? classTargets,
    List<MonthlyWealthPointEntity>? consolidatedHistory,
    double? totalVariationPct,
    double? totalProfitabilityPct,
    List<AssetClassPerformanceSummaryEntity>? classSummaries,
    List<MonthlyProfitabilityPointEntity>? monthlyProfitability,
    DividendsConsolidatedSummaryEntity? dividendsSummary,
  }) {
    return PortfolioSnapshot(
      resetPreview: resetPreview,
      importEpoch: importEpoch,
      restoreId: restoreId,
      revision: revision,
      fire: fire,
      targetRevision: targetRevision ?? this.targetRevision,
      projectionRevision: projectionRevision,
      lastProjectionAt: lastProjectionAt,
      recoveredOperation: recoveredOperation,
      wealthPeak: wealthPeak,
      maxDrawdown: maxDrawdown,
      fromPeakPct: fromPeakPct,
      wealthDailyUnavailable: wealthDailyUnavailable,
      assets: assets ?? this.assets,
      transactions: transactions ?? this.transactions,
      customProducts: customProducts ?? this.customProducts,
      corporateEventOverrides: corporateEventOverrides,
      classTargets: classTargets ?? this.classTargets,
      returnReport: returnReport ?? this.returnReport,
      consolidatedHistory: consolidatedHistory ?? this.consolidatedHistory,
      totalVariationPct: totalVariationPct ?? this.totalVariationPct,
      totalProfitabilityPct:
          totalProfitabilityPct ?? this.totalProfitabilityPct,
      classSummaries: classSummaries ?? this.classSummaries,
      monthlyProfitability: monthlyProfitability ?? this.monthlyProfitability,
      dividendsSummary: dividendsSummary ?? this.dividendsSummary,
      sourceNotices: sourceNotices,
    );
  }

  @override
  List<Object?> get props => [
    resetPreview,
    importEpoch,
    restoreId,
    revision,
    fire,
    targetRevision,
    projectionRevision,
    lastProjectionAt,
    recoveredOperation,
    wealthPeak,
    maxDrawdown,
    fromPeakPct,
    wealthDailyUnavailable,
    assets,
    transactions,
    customProducts,
    corporateEventOverrides,
    classTargets,
    returnReport,
    consolidatedHistory,
    totalVariationPct,
    totalProfitabilityPct,
    classSummaries,
    monthlyProfitability,
    dividendsSummary,
    sourceNotices,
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
    this.costBasis,
    required this.weightedDy12mPct,
    required this.projectedAnnualDividendsBrl,
    this.upcomingDividendsBrl = 0.0,
    this.weightedFundamentalScore,
    this.estimatedVolatilityPct,
    this.estimatedSharpe,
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

  /// Positions with both a valuation and a known remaining cost.
  final ({int count, double investedBrl, int ptaxCount})? costBasis;
  final double weightedDy12mPct;
  final double projectedAnnualDividendsBrl;
  final double upcomingDividendsBrl;
  final double? weightedFundamentalScore;
  final double? estimatedVolatilityPct;
  final double? estimatedSharpe;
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
    costBasis,
    weightedDy12mPct,
    projectedAnnualDividendsBrl,
    upcomingDividendsBrl,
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

import 'dart:collection';

import 'package:equatable/equatable.dart';

final class CandleBarEntity extends Equatable {
  const CandleBarEntity({
    required this.time,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  final int time;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;

  @override
  List<Object?> get props => [time, open, high, low, close, volume];
}

final class CandleSeriesEntity extends Equatable {
  const CandleSeriesEntity({
    required this.symbol,
    required this.resolvedSymbol,
    required this.name,
    required this.exchange,
    required this.currency,
    required this.range,
    required this.interval,
    required this.isIntraday,
    required this.bars,
    required this.fetchedAt,
    this.regularMarketPrice,
    this.clock = const {},
    this.seriesChangePct,
    this.previousClose,
    this.changePct,
    this.dayHigh,
    this.dayLow,
  });

  final String symbol;
  final String resolvedSymbol;
  final String name;
  final String exchange;
  final String currency;
  final double? regularMarketPrice, seriesChangePct;
  final Map<String, dynamic> clock;
  final double? previousClose;
  final double? changePct;
  final double? dayHigh;
  final double? dayLow;
  final String range;
  final String interval;
  final bool isIntraday;
  final List<CandleBarEntity> bars;
  final DateTime fetchedAt;

  @override
  List<Object?> get props => [
    symbol,
    resolvedSymbol,
    name,
    exchange,
    currency,
    regularMarketPrice,
    clock,
    seriesChangePct,
    previousClose,
    changePct,
    dayHigh,
    dayLow,
    range,
    interval,
    isIntraday,
    bars,
    fetchedAt,
  ];
}

final class FeedItems<T> extends UnmodifiableListView<T> {
  FeedItems(super.source, {required this.partial});
  final bool partial;
}

final class NewsItemEntity extends Equatable {
  const NewsItemEntity({
    required this.id,
    required this.title,
    required this.publisher,
    this.collectedAt,
    this.language,
    required this.link,
    required this.publishedAt,
    required this.category,
    required this.relatedTickers,
    required this.source,
  });

  final String id;
  final String title;
  final String publisher;
  final DateTime? collectedAt;
  final String? language;
  final String link;
  final DateTime? publishedAt;
  final String category;
  final List<String> relatedTickers;
  final String source;

  @override
  List<Object?> get props => [
    id,
    title,
    publisher,
    collectedAt,
    language,
    link,
    publishedAt,
    category,
    relatedTickers,
    source,
  ];
}

final class FocusBulletinEntity extends Equatable {
  const FocusBulletinEntity({
    required this.indicators,
    required this.source,
    required this.updatedAt,
  });

  final List<FocusIndicatorEntity> indicators;
  final String source;
  final String updatedAt;

  @override
  List<Object?> get props => [indicators, source, updatedAt];
}

final class FocusIndicatorEntity extends Equatable {
  const FocusIndicatorEntity({
    required this.name,
    required this.unit,
    required this.value2026,
    required this.value2027,
    this.value2028,
    this.value2029,
    required this.trend4Weeks,
    this.weekly = const {},
  });

  final String name;
  final String unit;
  final double? value2026;
  final double? value2027;
  final double? value2028;
  final double? value2029;
  final List<double> trend4Weeks;
  final Map<String, List<({String date, double median})>> weekly;

  /// Use the same ordered observations for the snapshot and the two charts.
  Map<String, List<({String date, double median})>> get publishedWeeks {
    final result = <String, List<({String date, double median})>>{};
    for (final year in weekly.keys.toList()..sort()) {
      final points =
          weekly[year]!
              .where(
                (p) => p.median.isFinite && DateTime.tryParse(p.date) != null,
              )
              .toList()
            ..sort((a, b) => a.date.compareTo(b.date));
      if (points.isNotEmpty) result[year] = points;
    }
    return result;
  }

  List<({String year, double value})> get visibleHorizons {
    final series = publishedWeeks;
    if (series.isNotEmpty) {
      return [
        for (final e in series.entries)
          (year: e.key, value: e.value.last.median),
      ];
    }
    return [
      if (value2026 != null) (year: '2026', value: value2026!),
      if (value2027 != null) (year: '2027', value: value2027!),
      if (value2028 != null) (year: '2028', value: value2028!),
      if (value2029 != null) (year: '2029', value: value2029!),
    ];
  }

  @override
  List<Object?> get props => [
    name,
    unit,
    value2026,
    value2027,
    value2028,
    value2029,
    trend4Weeks,
    weekly,
  ];
}

final class MarketEventEntity extends Equatable {
  const MarketEventEntity({
    required this.id,
    required this.date,
    this.source,
    this.confirmation,
    this.recordDate,
    this.exDate,
    this.paymentDate,
    required this.title,
    required this.category,
    this.ticker,
  });

  final String id;
  final String date;
  final String? source, confirmation, recordDate, exDate, paymentDate;
  final String title;

  /// `Balanços`, `Copom`, `Fed`, `Datas-Com`
  final String category;
  final String? ticker;

  @override
  List<Object?> get props => [
    id,
    date,
    title,
    category,
    ticker,
    source,
    confirmation,
    recordDate,
    exDate,
    paymentDate,
  ];
}

/// Enum aligned 1:1 with `AlertRuleType` in `openspec/contracts/firestore-contract.json`.
enum AlertRuleType {
  belowPrice('below_price', 'Preço abaixo de'),
  abovePrice('above_price', 'Preço acima de'),
  belowBazin('below_bazin', 'Abaixo do Preço Bazin'),
  belowGraham('below_graham', 'Abaixo do Preço Graham'),
  pvpBelow('pvp_below', 'P/VP abaixo de');

  const AlertRuleType(this.contractValue, this.label);
  final String contractValue;
  final String label;

  static AlertRuleType fromContract(String? raw) {
    return values.firstWhere(
      (e) => e.contractValue == raw,
      orElse: () => AlertRuleType.belowPrice,
    );
  }
}

/// Domain entity for `/users/{userId}/priceAlerts/{alertId}`.
final class PriceAlertEntity extends Equatable {
  const PriceAlertEntity({
    required this.id,
    required this.ownerId,
    required this.ticker,
    required this.ruleType,
    required this.targetValue,
    required this.note,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String ticker;
  final AlertRuleType ruleType;
  final double targetValue;
  final String note;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;

  PriceAlertEntity copyWith({
    String? id,
    String? ownerId,
    String? ticker,
    AlertRuleType? ruleType,
    double? targetValue,
    String? note,
    bool? active,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PriceAlertEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      ticker: ticker ?? this.ticker,
      ruleType: ruleType ?? this.ruleType,
      targetValue: targetValue ?? this.targetValue,
      note: note ?? this.note,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    ownerId,
    ticker,
    ruleType,
    targetValue,
    note,
    active,
    createdAt,
    updatedAt,
  ];
}

// ---------------------------------------------------------------------------
// Dados de Mercado — Acessos Públicos Gov.BR, Dumps .jsonl.zip & CVM 10 Anos
// ---------------------------------------------------------------------------

final class MacroCurrentRatesEntity extends Equatable {
  const MacroCurrentRatesEntity({
    required this.selicPct,
    required this.cdiPct,
    required this.ipca12mPct,
    required this.usdBrl,
  });

  final double? selicPct;
  final double? cdiPct;
  final double? ipca12mPct;
  final double? usdBrl;

  @override
  List<Object?> get props => [selicPct, cdiPct, ipca12mPct, usdBrl];
}

final class MacroFocusRowEntity extends Equatable {
  const MacroFocusRowEntity({
    required this.id,
    required this.indicator,
    required this.unit,
    required this.y2026,
    required this.y2027,
    this.y2028,
    this.y2029,
    required this.weeklyDelta,
    required this.trend4w,
  });

  final String id;
  final String indicator;
  final String unit;
  final double? y2026;
  final double? y2027;
  final double? y2028;
  final double? y2029;
  final double? weeklyDelta;
  final String trend4w;

  @override
  List<Object?> get props => [
    id,
    indicator,
    unit,
    y2026,
    y2027,
    y2028,
    y2029,
    weeklyDelta,
    trend4w,
  ];
}

final class YieldCurvePointEntity extends Equatable {
  const YieldCurvePointEntity({
    required this.maturityMonths,
    required this.label,
    required this.preRatePct,
    required this.ipcaRealRatePct,
    required this.impliedInflationPct,
    this.provenance = const {},
  });

  final int maturityMonths;
  final String label;
  final double preRatePct;
  final double ipcaRealRatePct;
  final double impliedInflationPct;
  final Map<String, dynamic> provenance;

  @override
  List<Object?> get props => [
    maturityMonths,
    label,
    preRatePct,
    ipcaRealRatePct,
    impliedInflationPct,
    provenance,
  ];
}

final class MacroHistoryPointEntity extends Equatable {
  const MacroHistoryPointEntity({
    required this.week,
    required this.ipca2026,
    required this.ipca2027,
    required this.selic2026,
    required this.selic2027,
    required this.pib2026,
    required this.pib2027,
    required this.cambio2026,
    required this.cambio2027,
  });

  final String week;
  final double ipca2026;
  final double ipca2027;
  final double selic2026;
  final double selic2027;
  final double pib2026;
  final double pib2027;
  final double cambio2026;
  final double cambio2027;

  @override
  List<Object?> get props => [
    week,
    ipca2026,
    ipca2027,
    selic2026,
    selic2027,
    pib2026,
    pib2027,
    cambio2026,
    cambio2027,
  ];
}

final class MacroSnapshotEntity extends Equatable {
  const MacroSnapshotEntity({
    required this.source,
    required this.updatedAt,
    required this.referenceDate,
    required this.currentRates,
    this.rateSources = const {},
    required this.focus,
    required this.yieldCurves,
    required this.history8w,
  });

  final String source;
  final String updatedAt;
  final String referenceDate;
  final MacroCurrentRatesEntity currentRates;
  final Map<String, dynamic> rateSources;
  final List<MacroFocusRowEntity> focus;
  final List<YieldCurvePointEntity> yieldCurves;
  final List<MacroHistoryPointEntity> history8w;

  @override
  List<Object?> get props => [
    source,
    updatedAt,
    referenceDate,
    currentRates,
    rateSources,
    focus,
    yieldCurves,
    history8w,
  ];
}

final class TreasuryBondEntity extends Equatable {
  const TreasuryBondEntity({
    required this.id,
    required this.name,
    required this.category,
    required this.maturityDate,
    this.provenance = const {},
    required this.annualRateLabel,
    required this.annualRatePct,
    required this.unitPriceBrl,
    required this.minInvestmentBrl,
    required this.liquidity,
    required this.indexer,
    this.priceKind = 'reference',
  });

  final String id;
  final String name;
  final String category;
  final String maturityDate;
  final Map<String, dynamic> provenance;
  final String annualRateLabel;
  final double annualRatePct;
  final double unitPriceBrl;
  final double minInvestmentBrl;
  final String liquidity;
  final String indexer;
  final String priceKind;

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    maturityDate,
    provenance,
    annualRateLabel,
    annualRatePct,
    unitPriceBrl,
    minInvestmentBrl,
    liquidity,
    indexer,
    priceKind,
  ];
}

final class TreasurySnapshotEntity extends Equatable {
  const TreasurySnapshotEntity({
    required this.source,
    required this.updatedAt,
    required this.bonds,
  });

  final String source;
  final String updatedAt;
  final List<TreasuryBondEntity> bonds;

  @override
  List<Object?> get props => [source, updatedAt, bonds];
}

final class InvestorFlowTotalsEntity extends Equatable {
  const InvestorFlowTotalsEntity({
    required this.foreignMn,
    required this.institutionalMn,
    required this.individualMn,
    required this.othersMn,
  });

  final double foreignMn;
  final double institutionalMn;
  final double individualMn;
  final double othersMn;

  @override
  List<Object?> get props => [
    foreignMn,
    institutionalMn,
    individualMn,
    othersMn,
  ];
}

final class InvestorFlowPointEntity extends Equatable {
  const InvestorFlowPointEntity({
    required this.date,
    required this.foreignMn,
    required this.institutionalMn,
    required this.individualMn,
    required this.othersMn,
  });

  final String date;
  final double foreignMn;
  final double institutionalMn;
  final double individualMn;
  final double othersMn;

  @override
  List<Object?> get props => [
    date,
    foreignMn,
    institutionalMn,
    individualMn,
    othersMn,
  ];
}

final class InvestorFlowEntity extends Equatable {
  const InvestorFlowEntity({
    required this.source,
    required this.range,
    required this.updatedAt,
    required this.totalsMn,
    this.complete = false,
    this.retained = false,
    this.frequency = 'unknown',
    this.referenceDate = '',
    this.sessionCount = 0,
    required this.series,
  });

  final String source;
  final String range;
  final String updatedAt;
  final InvestorFlowTotalsEntity totalsMn;
  final String referenceDate;
  final int sessionCount;
  final bool complete, retained;
  final String frequency;
  final List<InvestorFlowPointEntity> series;

  @override
  List<Object?> get props => [
    source,
    range,
    updatedAt,
    totalsMn,
    complete,
    retained,
    frequency,
    referenceDate,
    sessionCount,
    series,
  ];
}

final class CvmRatiosEntity extends Equatable {
  const CvmRatiosEntity({
    this.fiscalYear,
    this.reasons = const {},
    this.roePct,
    this.roicPct,
    this.netMarginPct,
    this.ebitdaMarginPct,
    this.netDebtToEbitda,
    this.currentLiquidity,
    this.cagrRevenue5yPct,
    this.cagrNetIncome5yPct,
  });

  final double? roePct;
  final int? fiscalYear;
  final Map<String, String> reasons;
  final double? roicPct;
  final double? netMarginPct;
  final double? ebitdaMarginPct;
  final double? netDebtToEbitda;
  final double? currentLiquidity;
  final double? cagrRevenue5yPct;
  final double? cagrNetIncome5yPct;

  @override
  List<Object?> get props => [
    roePct,
    roicPct,
    fiscalYear,
    reasons,
    netMarginPct,
    ebitdaMarginPct,
    netDebtToEbitda,
    currentLiquidity,
    cagrRevenue5yPct,
    cagrNetIncome5yPct,
  ];
}

final class CvmIncomeRowEntity extends Equatable {
  const CvmIncomeRowEntity({
    required this.year,
    required this.period,
    required this.revenueBn,
    this.grossProfitBn,
    this.ebitdaBn,
    this.ebitBn,
    required this.netIncomeBn,
    required this.netMarginPct,
  });

  final int year;
  final String period;
  final double revenueBn;
  final double? grossProfitBn;
  final double? ebitdaBn;
  final double? ebitBn;
  final double netIncomeBn;
  final double? netMarginPct;

  @override
  List<Object?> get props => [
    year,
    period,
    revenueBn,
    grossProfitBn,
    ebitdaBn,
    ebitBn,
    netIncomeBn,
    netMarginPct,
  ];
}

final class CvmBalanceRowEntity extends Equatable {
  const CvmBalanceRowEntity({
    required this.year,
    required this.totalAssetsBn,
    required this.cashAndEquivalentsBn,
    required this.grossDebtBn,
    required this.netDebtBn,
    required this.equityBn,
  });

  final int year;
  final double? totalAssetsBn;
  final double? cashAndEquivalentsBn;
  final double? grossDebtBn;
  final double? netDebtBn;
  final double? equityBn;

  @override
  List<Object?> get props => [
    year,
    totalAssetsBn,
    cashAndEquivalentsBn,
    grossDebtBn,
    netDebtBn,
    equityBn,
  ];
}

final class CvmCashFlowRowEntity extends Equatable {
  const CvmCashFlowRowEntity({
    required this.year,
    required this.operatingCfBn,
    required this.investingCfBn,
    required this.financingCfBn,
    required this.freeCashFlowBn,
  });

  final int year;
  final double operatingCfBn;
  final double investingCfBn;
  final double financingCfBn;
  final double freeCashFlowBn;

  @override
  List<Object?> get props => [
    year,
    operatingCfBn,
    investingCfBn,
    financingCfBn,
    freeCashFlowBn,
  ];
}

final class CvmDocumentItemEntity extends Equatable {
  const CvmDocumentItemEntity({
    required this.id,
    required this.date,
    required this.category,
    required this.title,
    this.url,
  });

  final String id;
  final String date;
  final String category;
  final String title;
  final String? url;

  @override
  List<Object?> get props => [id, date, category, title, url];
}

final class CvmFinancialsEntity extends Equatable {
  const CvmFinancialsEntity({
    required this.ticker,
    required this.companyName,
    this.cvmCode,
    required this.source,
    required this.updatedAt,
    required this.ratios,
    required this.incomes,
    required this.balances,
    required this.cashFlows,
    required this.documents,
  });

  final String ticker;
  final String companyName;
  final int? cvmCode;
  final String source;
  final String updatedAt;
  final CvmRatiosEntity ratios;
  final List<CvmIncomeRowEntity> incomes;
  final List<CvmBalanceRowEntity> balances;
  final List<CvmCashFlowRowEntity> cashFlows;
  final List<CvmDocumentItemEntity> documents;

  @override
  List<Object?> get props => [
    ticker,
    companyName,
    cvmCode,
    source,
    updatedAt,
    ratios,
    incomes,
    balances,
    cashFlows,
    documents,
  ];
}

final class DumpDatasetMetaEntity extends Equatable {
  const DumpDatasetMetaEntity({
    required this.key,
    required this.label,
    required this.description,
    required this.expectedFilePrefix,
    required this.loaded,
    this.fileName,
    this.ingestedAt,
    required this.recordCount,
    required this.tickersIndexed,
    required this.bytesStored,
  });

  final String key;
  final String label;
  final String description;
  final String expectedFilePrefix;
  final bool loaded;
  final String? fileName;
  final String? ingestedAt;
  final int recordCount;
  final int tickersIndexed;
  final int bytesStored;

  @override
  List<Object?> get props => [
    key,
    label,
    description,
    expectedFilePrefix,
    loaded,
    fileName,
    ingestedAt,
    recordCount,
    tickersIndexed,
    bytesStored,
  ];
}

final class DumpStatusSummaryEntity extends Equatable {
  const DumpStatusSummaryEntity({
    required this.dadosDeMercadoConfigured,
    required this.loadedCount,
    required this.totalSupported,
    required this.totalRecordsIndexed,
    required this.updatedAt,
    required this.datasets,
  });

  final bool dadosDeMercadoConfigured;
  final int loadedCount;
  final int totalSupported;
  final int totalRecordsIndexed;
  final String updatedAt;
  final List<DumpDatasetMetaEntity> datasets;

  @override
  List<Object?> get props => [
    dadosDeMercadoConfigured,
    loadedCount,
    totalSupported,
    totalRecordsIndexed,
    updatedAt,
    datasets,
  ];
}

final class DumpIngestResultEntity extends Equatable {
  const DumpIngestResultEntity({
    required this.ok,
    required this.fileName,
    required this.dataset,
    required this.recordCount,
    required this.tickersIndexed,
    required this.bytesStored,
    required this.status,
  });

  final bool ok;
  final String fileName;
  final String dataset;
  final int recordCount;
  final int tickersIndexed;
  final int bytesStored;
  final DumpStatusSummaryEntity status;

  @override
  List<Object?> get props => [
    ok,
    fileName,
    dataset,
    recordCount,
    tickersIndexed,
    bytesStored,
    status,
  ];
}

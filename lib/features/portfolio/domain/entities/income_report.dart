import 'package:equatable/equatable.dart';

final class IncomeRight extends Equatable {
  const IncomeRight({
    this.eventId,
    this.installment,
    this.ticker,
    this.type,
    this.source,
    this.announcement,
    this.recordDate,
    this.exDate,
    this.paymentDate,
    this.currency,
    this.fxSource,
    this.fxMonth,
    this.status,
    this.transactionId,
    this.overrideId,
    this.revision,
    this.quantity,
    this.unitNative,
    this.grossNative,
    this.withholdingNative,
    this.feesNative,
    this.netNative,
    this.fx,
    this.netBrl,
    this.estimatedTax,
  });
  final String? eventId,
      installment,
      ticker,
      type,
      source,
      announcement,
      recordDate,
      exDate,
      paymentDate,
      currency,
      fxSource,
      fxMonth,
      status,
      transactionId,
      overrideId;
  final int? revision;
  final double? quantity,
      unitNative,
      grossNative,
      withholdingNative,
      feesNative,
      netNative,
      fx,
      netBrl;
  final bool? estimatedTax;

  @override
  List<Object?> get props => [
    eventId,
    installment,
    ticker,
    type,
    source,
    announcement,
    recordDate,
    exDate,
    paymentDate,
    currency,
    fxSource,
    fxMonth,
    status,
    transactionId,
    overrideId,
    revision,
    quantity,
    unitNative,
    grossNative,
    withholdingNative,
    feesNative,
    netNative,
    fx,
    netBrl,
    estimatedTax,
  ];
}

final class IncomeBook extends Equatable {
  IncomeBook({
    this.version,
    this.fromExclusive,
    this.through,
    this.projectionMethod,
    this.complete,
    Iterable<IncomeRight> rights = const [],
    this.rightsTotal,
    Iterable<IncomeRight>? unresolved,
  }) : rights = List.unmodifiable(rights),
       unresolved = unresolved == null ? null : List.unmodifiable(unresolved);
  final String? version, fromExclusive, through, projectionMethod;
  final bool? complete;
  final List<IncomeRight> rights;

  /// Rights before the cut applied to [rights].
  final int? rightsTotal;

  /// Rights of the whole history that still wait for a date, a rate or a review.
  /// Null when the API does not publish the list, which differs from an empty one.
  final List<IncomeRight>? unresolved;

  @override
  List<Object?> get props => [
    version,
    fromExclusive,
    through,
    projectionMethod,
    complete,
    rights,
    rightsTotal,
    unresolved,
  ];
}

final class IncomeEvent extends Equatable {
  IncomeEvent({
    this.ticker,
    this.isin,
    this.kind,
    this.eligibilityDay,
    this.pay,
    this.currency,
    this.status,
    this.rate,
    this.quantity,
    this.estimatedGross,
    Iterable<String> sources = const [],
  }) : sources = List.unmodifiable(sources);
  final String? ticker, isin, kind, eligibilityDay, pay, currency, status;
  final double? rate, quantity, estimatedGross;
  final List<String> sources;

  @override
  List<Object?> get props => [
    ticker,
    isin,
    kind,
    eligibilityDay,
    pay,
    currency,
    status,
    rate,
    quantity,
    estimatedGross,
    sources,
  ];
}

final class IncomeContribution extends Equatable {
  const IncomeContribution({
    this.ticker,
    this.pay,
    this.fxDay,
    this.basisGap,
    this.fxRate,
    this.grossBrl,
    this.percentagePoints,
  });
  final String? ticker, pay, fxDay, basisGap;
  final double? fxRate, grossBrl, percentagePoints;

  @override
  List<Object?> get props => [
    ticker,
    pay,
    fxDay,
    basisGap,
    fxRate,
    grossBrl,
    percentagePoints,
  ];
}

final class StockPayment extends Equatable {
  const StockPayment({this.ticker, this.date, this.netBrl});
  final String? ticker, date;
  final double? netBrl;

  @override
  List<Object?> get props => [ticker, date, netBrl];
}

final class PaymentDay extends Equatable {
  PaymentDay({
    this.ticker,
    this.date,
    this.netBrl,
    this.count,
    this.dated,
    this.blocked,
    this.principal,
    Iterable<double?> installments = const [],
  }) : installments = List.unmodifiable(installments);
  final String? ticker, date;
  final double? netBrl;
  final int? count;
  final bool? dated, blocked, principal;
  final List<double?> installments;

  @override
  List<Object?> get props => [
    ticker,
    date,
    netBrl,
    count,
    dated,
    blocked,
    principal,
    installments,
  ];
}

final class PaymentHistory extends Equatable {
  PaymentHistory({
    this.from,
    this.through,
    Iterable<String> symbols = const [],
    Iterable<PaymentDay> days = const [],
  }) : symbols = List.unmodifiable(symbols),
       days = List.unmodifiable(days);
  final String? from, through;
  final List<String> symbols;
  final List<PaymentDay> days;

  @override
  List<Object?> get props => [from, through, symbols, days];
}

final class GrossMonth extends Equatable {
  const GrossMonth({this.ticker, this.month, this.returnPct, this.grossBrl});
  final String? ticker, month;
  final double? returnPct, grossBrl;

  @override
  List<Object?> get props => [ticker, month, returnPct, grossBrl];
}

final class LiquidationBreakdown extends Equatable {
  const LiquidationBreakdown({
    this.fractionPaymentDay,
    this.fractionDocument,
    this.document,
    this.estimatedFractionBrl,
    this.fraction,
    this.cashPerUnit,
    this.assetsPerUnit,
    this.totalPerUnit,
    this.receiptFactor,
    this.wholeUnits,
    this.grossCash,
    this.grossAssets,
    this.fractionUnitBrl,
    this.fiscalCostConfirmed,
    this.fractionCreditConfirmed,
  });
  final String? fractionPaymentDay, fractionDocument, document;
  final double? estimatedFractionBrl,
      fraction,
      cashPerUnit,
      assetsPerUnit,
      totalPerUnit,
      receiptFactor,
      wholeUnits,
      grossCash,
      grossAssets,
      fractionUnitBrl;
  final bool? fiscalCostConfirmed, fractionCreditConfirmed;

  @override
  List<Object?> get props => [
    fractionPaymentDay,
    fractionDocument,
    document,
    estimatedFractionBrl,
    fraction,
    cashPerUnit,
    assetsPerUnit,
    totalPerUnit,
    receiptFactor,
    wholeUnits,
    grossCash,
    grossAssets,
    fractionUnitBrl,
    fiscalCostConfirmed,
    fractionCreditConfirmed,
  ];
}

final class InstrumentObservation extends Equatable {
  InstrumentObservation({
    this.symbol,
    this.day,
    Iterable<List<String>> identities = const [],
  }) : identities = List.unmodifiable(
         identities.map(List<String>.unmodifiable),
       );
  final String? symbol, day;
  final List<List<String>> identities;

  @override
  List<Object?> get props => [symbol, day, identities];
}

final class InstrumentChange extends Equatable {
  InstrumentChange({
    this.issuer,
    Iterable<String> last = const [],
    Iterable<String> first = const [],
  }) : last = List.unmodifiable(last),
       first = List.unmodifiable(first);
  final String? issuer;
  final List<String> last, first;

  @override
  List<Object?> get props => [issuer, last, first];
}

/// Management evidence for one ledger revision, with its own coverage date.
final class IncomeEvidence extends Equatable {
  IncomeEvidence({
    this.through,
    this.version,
    this.parent,
    this.configuredPriceVersion,
    this.configuredMonthVersion,
    this.equityVersion,
    this.revision,
    this.managementOnly,
    Iterable<IncomeEvent> evidence = const [],
    Iterable<IncomeContribution> contributions = const [],
    Iterable<StockPayment> stockPayments = const [],
    Iterable<GrossMonth>? estimatedGrossMonths,
    Iterable<LiquidationBreakdown> liquidations = const [],
    this.paymentHistory,
    Iterable<InstrumentObservation> instruments = const [],
    Iterable<InstrumentChange> transitions = const [],
    Iterable<String> review = const [],
  }) : evidence = List.unmodifiable(evidence),
       contributions = List.unmodifiable(contributions),
       stockPayments = List.unmodifiable(stockPayments),
       estimatedGrossMonths = estimatedGrossMonths == null
           ? null
           : List.unmodifiable(estimatedGrossMonths),
       liquidations = List.unmodifiable(liquidations),
       instruments = List.unmodifiable(instruments),
       transitions = List.unmodifiable(transitions),
       review = List.unmodifiable(review);
  final String? through,
      version,
      parent,
      configuredPriceVersion,
      configuredMonthVersion,
      equityVersion;
  final int? revision;
  final bool? managementOnly;
  final List<IncomeEvent> evidence;
  final List<IncomeContribution> contributions;
  final List<StockPayment> stockPayments;
  final List<GrossMonth>? estimatedGrossMonths;
  final List<LiquidationBreakdown> liquidations;
  final PaymentHistory? paymentHistory;
  final List<InstrumentObservation> instruments;
  final List<InstrumentChange> transitions;
  final List<String> review;

  @override
  List<Object?> get props => [
    through,
    version,
    parent,
    configuredPriceVersion,
    configuredMonthVersion,
    equityVersion,
    revision,
    managementOnly,
    evidence,
    contributions,
    stockPayments,
    estimatedGrossMonths,
    liquidations,
    paymentHistory,
    instruments,
    transitions,
    review,
  ];
}

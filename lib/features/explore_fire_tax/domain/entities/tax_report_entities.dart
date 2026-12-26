import 'package:equatable/equatable.dart';

/// Monthly sales summary displayed in the Tax Report calendar overview.
final class TaxCalendarMonthEntity extends Equatable {
  const TaxCalendarMonthEntity({
    required this.month,
    required this.sales,
    this.recordedBrl,
  });

  final int month;
  final int sales;
  final num? recordedBrl;

  @override
  List<Object?> get props => [month, sales, recordedBrl];
}

/// Individual sale record attached to a variable-income row origin.
final class TaxSaleDetailEntity extends Equatable {
  const TaxSaleDetailEntity({
    required this.date,
    this.recordedBrl,
    this.feesBrl,
    this.status = '',
  });

  final String date;
  final num? recordedBrl;
  final num? feesBrl;
  final String status;

  @override
  List<Object?> get props => [date, recordedBrl, feesBrl, status];
}

/// Origin metadata describing the source asset/event for a tax report row.
final class TaxRowOriginEntity extends Equatable {
  const TaxRowOriginEntity({
    this.ticker,
    this.product,
    this.kind,
    this.institution,
    this.contract,
    this.date,
    this.month,
    this.mode,
    this.payer,
    this.statement,
    this.recordedBrl,
    this.recordedIncome,
    this.sales = const <TaxSaleDetailEntity>[],
  });

  final String? ticker;
  final String? product;
  final String? kind;
  final String? institution;
  final String? contract;
  final String? date;
  final int? month;
  final String? mode;
  final String? payer;
  final String? statement;
  final num? recordedBrl;
  final num? recordedIncome;
  final List<TaxSaleDetailEntity> sales;

  @override
  List<Object?> get props => [
    ticker,
    product,
    kind,
    institution,
    contract,
    date,
    month,
    mode,
    payer,
    statement,
    recordedBrl,
    recordedIncome,
    sales,
  ];
}

/// Asset property metadata used by Copy & Paste templates and reconciled balances.
final class TaxRowPropertyEntity extends Equatable {
  const TaxRowPropertyEntity({
    this.name,
    this.issuer,
    this.currency,
    this.units,
    this.opening,
    this.closing,
  });

  final String? name;
  final String? issuer;
  final String? currency;
  final num? units;
  final num? opening;
  final num? closing;

  bool get isEmpty =>
      name == null &&
      issuer == null &&
      currency == null &&
      units == null &&
      opening == null &&
      closing == null;

  bool get isNotEmpty => !isEmpty;

  @override
  List<Object?> get props => [name, issuer, currency, units, opening, closing];
}

/// A single line item inside a section of the IRPF report.
final class TaxSectionRowEntity extends Equatable {
  const TaxSectionRowEntity({
    required this.title,
    this.status,
    this.detail = '',
    this.copy = '',
    this.documentUrl,
    this.recordedIncome,
    this.origin = const TaxRowOriginEntity(),
    this.property = const TaxRowPropertyEntity(),
  });

  final String title;
  final String? status;
  final String detail;
  final String copy;
  final String? documentUrl;
  final num? recordedIncome;
  final TaxRowOriginEntity origin;
  final TaxRowPropertyEntity property;

  @override
  List<Object?> get props => [
    title,
    status,
    detail,
    copy,
    documentUrl,
    recordedIncome,
    origin,
    property,
  ];
}

/// A logical tab/section of the IRPF report (e.g., Renda variável, Bens e Direitos).
final class TaxSectionEntity extends Equatable {
  const TaxSectionEntity({
    required this.title,
    this.empty = '',
    this.csv = '',
    this.rows = const <TaxSectionRowEntity>[],
  });

  final String title;
  final String empty;
  final String csv;
  final List<TaxSectionRowEntity> rows;

  @override
  List<Object?> get props => [title, empty, csv, rows];
}

/// Monthly calculation breakdown for a single modality (`common`, `day_trade`, `fii`).
final class TaxModeBalanceEntity extends Equatable {
  const TaxModeBalanceEntity({
    required this.mode,
    this.sales,
    this.cost,
    this.fees,
    this.result,
    this.exempt,
    this.prior,
    this.used,
    this.remaining,
    this.base,
    this.estimate,
    this.assumedOpening = false,
    this.estimatedFees = false,
  });

  final String mode;
  final num? sales;
  final num? cost;
  final num? fees;
  final num? result;
  final num? exempt;
  final num? prior;
  final num? used;
  final num? remaining;
  final num? base;
  final num? estimate;
  final bool assumedOpening;
  final bool estimatedFees;

  @override
  List<Object?> get props => [
    mode,
    sales,
    cost,
    fees,
    result,
    exempt,
    prior,
    used,
    remaining,
    base,
    estimate,
    assumedOpening,
    estimatedFees,
  ];
}

/// Monthly IRRF & DARF 6015 settlement projection.
final class TaxSettlementEntity extends Equatable {
  const TaxSettlementEntity({
    this.withheld,
    this.creditUsed,
    this.creditBalance,
    this.previousSmall,
    this.deferred,
    this.principal,
    this.paid,
    this.outstanding,
  });

  final num? withheld;
  final num? creditUsed;
  final num? creditBalance;
  final num? previousSmall;
  final num? deferred;
  final num? principal;
  final num? paid;
  final num? outstanding;

  @override
  List<Object?> get props => [
    withheld,
    creditUsed,
    creditBalance,
    previousSmall,
    deferred,
    principal,
    paid,
    outstanding,
  ];
}

/// Monthly assessment summary across modalities.
final class TaxPeriodAssessmentEntity extends Equatable {
  const TaxPeriodAssessmentEntity({
    required this.month,
    this.warnings = const <String>[],
    this.settlement,
    this.result,
    this.remaining,
    this.estimate,
    this.balances = const <TaxModeBalanceEntity>[],
  });

  final int month;
  final List<String> warnings;
  final TaxSettlementEntity? settlement;
  final num? result;
  final num? remaining;
  final num? estimate;
  final List<TaxModeBalanceEntity> balances;

  @override
  List<Object?> get props => [
    month,
    warnings,
    settlement,
    result,
    remaining,
    estimate,
    balances,
  ];
}

/// Equity/exchange holding computed for year-end IRPF declaration.
final class TaxHoldingEntity extends Equatable {
  const TaxHoldingEntity({
    required this.product,
    required this.ticker,
    this.name,
    this.currency,
    this.units,
    this.opening,
    this.closing,
    this.average,
  });

  final String product;
  final String ticker;
  final String? name;
  final String? currency;
  final num? units;
  final num? opening;
  final num? closing;
  final num? average;

  @override
  List<Object?> get props => [
    product,
    ticker,
    name,
    currency,
    units,
    opening,
    closing,
    average,
  ];
}

/// Execution candidate available for fee/broker override in fiscal settings.
final class TaxExecutionChoiceEntity extends Equatable {
  const TaxExecutionChoiceEntity({
    required this.transaction,
    required this.label,
    this.recordedFee,
    this.sameDay = false,
  });

  final String transaction;
  final String label;
  final num? recordedFee;
  final bool sameDay;

  @override
  List<Object?> get props => [transaction, label, recordedFee, sameDay];
}

/// User-supplied prior-year opening accumulated loss per modality.
final class TaxOpeningLossEntity extends Equatable {
  const TaxOpeningLossEntity({
    required this.year,
    required this.mode,
    required this.loss,
  });

  final int year;
  final String mode;
  final num loss;

  @override
  List<Object?> get props => [year, mode, loss];
}

/// User-supplied brokerage note override for an execution.
final class TaxExecutionOverrideEntity extends Equatable {
  const TaxExecutionOverrideEntity({
    required this.transaction,
    this.fees,
    this.broker,
    this.order,
  });

  final String transaction;
  final num? fees;
  final String? broker;
  final int? order;

  @override
  List<Object?> get props => [transaction, fees, broker, order];
}

/// User-supplied monthly IRRF withholding and DARF payment receipts.
final class TaxReceiptInputEntity extends Equatable {
  const TaxReceiptInputEntity({
    required this.year,
    required this.month,
    this.common,
    this.dayTrade,
    this.fii,
    this.paid,
    this.openingSmall,
  });

  final int year;
  final int month;
  final num? common;
  final num? dayTrade;
  final num? fii;
  final num? paid;
  final num? openingSmall;

  @override
  List<Object?> get props => [
    year,
    month,
    common,
    dayTrade,
    fii,
    paid,
    openingSmall,
  ];
}

/// Subscription right movement recorded manually in fiscal settings.
final class TaxRightMovementEntity extends Equatable {
  const TaxRightMovementEntity({
    required this.reference,
    required this.date,
    required this.ticker,
    required this.kind,
    required this.quantity,
    required this.gross,
    required this.fees,
  });

  final String reference;
  final String date;
  final String ticker;
  final String kind;
  final int quantity;
  final num gross;
  final num fees;

  @override
  List<Object?> get props => [
    reference,
    date,
    ticker,
    kind,
    quantity,
    gross,
    fees,
  ];
}

/// Persistent fiscal inputs attached to an assessment.
final class TaxInputsEntity extends Equatable {
  const TaxInputsEntity({
    this.version = 0,
    this.estimateFees = false,
    this.openings = const <TaxOpeningLossEntity>[],
    this.executions = const <TaxExecutionOverrideEntity>[],
    this.receipts = const <TaxReceiptInputEntity>[],
    this.rights = const <TaxRightMovementEntity>[],
  });

  final int version;
  final bool estimateFees;
  final List<TaxOpeningLossEntity> openings;
  final List<TaxExecutionOverrideEntity> executions;
  final List<TaxReceiptInputEntity> receipts;
  final List<TaxRightMovementEntity> rights;

  @override
  List<Object?> get props => [
    version,
    estimateFees,
    openings,
    executions,
    receipts,
    rights,
  ];
}

/// Full stock-exchange fiscal assessment block (2025/2026 rules).
final class TaxAssessmentEntity extends Equatable {
  const TaxAssessmentEntity({
    this.rules,
    this.suggestedRights,
    this.periods = const <TaxPeriodAssessmentEntity>[],
    this.holdings = const <TaxHoldingEntity>[],
    this.choices = const <TaxExecutionChoiceEntity>[],
    this.inputs = const TaxInputsEntity(),
  });

  final String? rules;
  final int? suggestedRights;
  final List<TaxPeriodAssessmentEntity> periods;
  final List<TaxHoldingEntity> holdings;
  final List<TaxExecutionChoiceEntity> choices;
  final TaxInputsEntity inputs;

  @override
  List<Object?> get props => [
    rules,
    suggestedRights,
    periods,
    holdings,
    choices,
    inputs,
  ];
}

/// Top-level immutable IRPF tax report entity.
final class TaxReportEntity extends Equatable {
  const TaxReportEntity({
    required this.year,
    required this.exercise,
    this.years = const <int>[],
    this.revision,
    this.version,
    this.asOf,
    this.notice,
    this.reconciliationTemplate,
    this.annualSalesBrl,
    this.calendar,
    this.sections = const <TaxSectionEntity>[],
    this.assessment,
  });

  final int year;
  final int exercise;
  final List<int> years;
  final int? revision;
  final String? version;
  final String? asOf;
  final String? notice;
  final String? reconciliationTemplate;
  final num? annualSalesBrl;
  final List<TaxCalendarMonthEntity>? calendar;
  final List<TaxSectionEntity> sections;
  final TaxAssessmentEntity? assessment;

  @override
  List<Object?> get props => [
    year,
    exercise,
    years,
    revision,
    version,
    asOf,
    notice,
    reconciliationTemplate,
    annualSalesBrl,
    calendar,
    sections,
    assessment,
  ];
}

/// Input parameters for independent monthly IR scenario simulation.
final class TaxScenarioRequestEntity extends Equatable {
  const TaxScenarioRequestEntity({
    required this.year,
    required this.month,
    required this.category,
    required this.sales,
    required this.cost,
    required this.sellingFees,
    required this.priorLoss,
  });

  final int year;
  final int month;
  final String category;
  final num sales;
  final num cost;
  final num sellingFees;
  final num priorLoss;

  @override
  List<Object?> get props => [
    year,
    month,
    category,
    sales,
    cost,
    sellingFees,
    priorLoss,
  ];
}

/// Output result from the independent monthly IR scenario simulator.
final class TaxScenarioResultEntity extends Equatable {
  const TaxScenarioResultEntity({
    required this.result,
    required this.exemptGain,
    required this.appliedLoss,
    required this.remainingLoss,
    required this.basis,
    required this.ratePercent,
    required this.estimatedBeforeCredits,
  });

  final num result;
  final num exemptGain;
  final num appliedLoss;
  final num remainingLoss;
  final num basis;
  final num ratePercent;
  final num estimatedBeforeCredits;

  @override
  List<Object?> get props => [
    result,
    exemptGain,
    appliedLoss,
    remainingLoss,
    basis,
    ratePercent,
    estimatedBeforeCredits,
  ];
}

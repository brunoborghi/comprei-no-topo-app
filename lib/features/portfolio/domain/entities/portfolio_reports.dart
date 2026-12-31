import 'package:equatable/equatable.dart';

import 'management_report.dart';
import 'income_report.dart';
import 'risk_report.dart';
export 'income_report.dart';
export 'risk_report.dart';
export 'fire_reference.dart';

final class ReturnInput extends Equatable {
  const ReturnInput({
    this.month,
    this.gap,
    this.source,
    this.estimate,
    this.fxEvidence,
    this.balance,
    this.capital,
    this.flow,
    this.weightedFlow,
    this.income,
    this.cdiPct,
  });
  final String? month, gap, source, estimate, fxEvidence;
  final double? balance, capital, flow, weightedFlow, income, cdiPct;

  @override
  List<Object?> get props => [
    month,
    gap,
    source,
    estimate,
    fxEvidence,
    balance,
    capital,
    flow,
    weightedFlow,
    income,
    cdiPct,
  ];
}

final class ReturnPoint extends Equatable {
  const ReturnPoint({
    required this.input,
    this.changeBrl,
    this.resultBrl,
    this.returnPct,
    this.linkedPct,
    this.commonPortfolioPct,
    this.commonCdiPct,
    this.gap,
    this.quality,
    this.linkedQuality,
    this.linkedEstimate,
  });
  final ReturnInput input;
  final double? changeBrl,
      resultBrl,
      returnPct,
      linkedPct,
      commonPortfolioPct,
      commonCdiPct;
  final String? gap, quality, linkedQuality;
  final bool? linkedEstimate;

  @override
  List<Object?> get props => [
    input,
    changeBrl,
    resultBrl,
    returnPct,
    linkedPct,
    commonPortfolioPct,
    commonCdiPct,
    gap,
    quality,
    linkedQuality,
    linkedEstimate,
  ];
}

final class ReturnWindow extends Equatable {
  const ReturnWindow({this.from, this.through});
  final String? from, through;

  @override
  List<Object?> get props => [from, through];
}

final class ReturnSeries extends Equatable {
  ReturnPoint? latestAt(String? through) {
    final last = points.lastOrNull;
    final month = last?.input.month;
    return month != null &&
            month.length == 7 &&
            through?.startsWith('$month-') == true
        ? last
        : null;
  }

  ReturnSeries({
    this.scope,
    this.key,
    Iterable<ReturnPoint> points = const [],
    Iterable<ReturnWindow> windows = const [],
  }) : points = List.unmodifiable(points),
       windows = List.unmodifiable(windows);
  final String? scope, key;
  final List<ReturnPoint> points;
  final List<ReturnWindow> windows;

  @override
  List<Object?> get props => [scope, key, points, windows];
}

/// The rate of one month with the known payments, as declared by the API. It fills
/// only a month without a confirmed rate.
final class EstimatedMonth extends Equatable {
  EstimatedMonth({
    required this.month,
    required this.returnPct,
    this.reason,
    Iterable<String> estimates = const [],
  }) : estimates = List.unmodifiable(estimates);

  /// "AAAA-MM".
  final String month;
  final double returnPct;

  /// Why the confirmed series has no rate, and what this one assumes.
  final String? reason;
  final List<String> estimates;

  @override
  List<Object?> get props => [month, returnPct, reason, estimates];
}

/// Management cumulative return of one held instrument, as declared by the API.
/// A blocker leaves [linkedPct] empty; the app never recomputes it.
final class InstrumentReturn extends Equatable {
  InstrumentReturn({
    required this.key,
    this.linkedPct,
    this.linkedQuality,
    this.from,
    this.months = 0,
    Map<String, int> estimates = const {},
    this.blocker,
    this.blockerMonth,
    Iterable<EstimatedMonth> estimatedMonths = const [],
  }) : estimates = Map<String, int>.unmodifiable(estimates),
       estimatedMonths = List.unmodifiable(estimatedMonths);
  final String key;
  final double? linkedPct;
  final String? linkedQuality, from, blocker, blockerMonth;
  final int months;
  final Map<String, int> estimates;

  /// Months the confirmed series leaves without a rate. Empty in older reports.
  final List<EstimatedMonth> estimatedMonths;

  @override
  List<Object?> get props => [
    key,
    linkedPct,
    linkedQuality,
    from,
    months,
    estimates,
    blocker,
    blockerMonth,
    estimatedMonths,
  ];
}

/// Management cumulative return of one asset class, as declared by the API. A blocked
/// month is skipped and counted; the app never recomputes the rate.
final class ClassReturn extends Equatable {
  ClassReturn({
    required this.key,
    this.linkedPct,
    this.linkedQuality,
    this.from,
    this.months = 0,
    this.blockedMonths = 0,
    Map<String, int> estimates = const {},
    this.blocker,
    this.blockerMonth,
  }) : estimates = Map<String, int>.unmodifiable(estimates);
  final String key;
  final double? linkedPct;
  final String? linkedQuality, from, blocker, blockerMonth;
  final int months, blockedMonths;
  final Map<String, int> estimates;

  @override
  List<Object?> get props => [
    key,
    linkedPct,
    linkedQuality,
    from,
    months,
    blockedMonths,
    estimates,
    blocker,
    blockerMonth,
  ];
}

/// One response only. Risk follows the return revision. Evidence follows the ledger.
final class ReturnReport extends Equatable {
  ReturnReport({
    this.version,
    this.revision,
    this.through,
    this.quality,
    this.method,
    this.qualityVersion,
    this.portfolio,
    Iterable<ReturnSeries> classes = const [],
    Iterable<ReturnSeries> instruments = const [],
    Iterable<InstrumentReturn> instrumentReturns = const [],
    Iterable<ClassReturn>? classReturns,
    required this.management,
    required this.legacy,
    this.risk,
    this.incomeEvidence,
    this.incomeEvidenceUnavailable,
  }) : classes = List.unmodifiable(classes),
       instruments = List.unmodifiable(instruments),
       instrumentReturns = List.unmodifiable(instrumentReturns),
       classReturns = classReturns == null
           ? null
           : List.unmodifiable(classReturns);
  final String? version, revision, through, quality, method;
  final int? qualityVersion;
  final ReturnSeries? portfolio;
  final List<ReturnSeries> classes, instruments;

  /// Empty for reports written before the API published the per-instrument summary.
  final List<InstrumentReturn> instrumentReturns;

  /// Null for reports written before the API published the per-class summary.
  final List<ClassReturn>? classReturns;

  /// The declared return of the class with this label, when the API published one.
  ClassReturn? classReturn(String label) {
    for (final item in classReturns ?? const <ClassReturn>[]) {
      if (item.key == label) return item;
    }
    return null;
  }

  final ManagementReport management;
  final bool legacy;
  final RiskReport? risk;
  final IncomeEvidence? incomeEvidence;
  final bool? incomeEvidenceUnavailable;
  ReturnReport withIncomeEvidence(IncomeEvidence? evidence) => ReturnReport(
    version: version,
    revision: revision,
    through: through,
    quality: quality,
    method: method,
    qualityVersion: qualityVersion,
    portfolio: portfolio,
    classes: classes,
    instruments: instruments,
    instrumentReturns: instrumentReturns,
    classReturns: classReturns,
    management: management,
    legacy: legacy,
    risk: risk,
    incomeEvidence: evidence,
    incomeEvidenceUnavailable: evidence == null ? true : null,
  );
  @override
  List<Object?> get props => [
    version,
    revision,
    through,
    quality,
    method,
    qualityVersion,
    portfolio,
    classes,
    instruments,
    instrumentReturns,
    classReturns,
    management,
    legacy,
    risk,
    incomeEvidence,
    incomeEvidenceUnavailable,
  ];
}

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
    required this.management,
    required this.legacy,
    this.risk,
    this.incomeEvidence,
    this.incomeEvidenceUnavailable,
  }) : classes = List.unmodifiable(classes),
       instruments = List.unmodifiable(instruments);
  final String? version, revision, through, quality, method;
  final int? qualityVersion;
  final ReturnSeries? portfolio;
  final List<ReturnSeries> classes, instruments;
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
    management,
    legacy,
    risk,
    incomeEvidence,
    incomeEvidenceUnavailable,
  ];
}

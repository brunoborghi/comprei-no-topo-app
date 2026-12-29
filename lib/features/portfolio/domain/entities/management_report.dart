import 'package:equatable/equatable.dart';

/// Selector and figures declared for the latest month by the API.
/// Charts still use the validated series, including any gaps.
typedef ManagementPrimary = ({
  String series,
  String method,
  String scope,
  String month,
  double? returnPct,
  double? linkedPct,
  String? quality,
  bool? provisional,
  String? comparisonMethod,
  double? comparisonPct,
  double? comparisonLinkedPct,
});

/// A management-only view of one return report. Never sourced from
/// managementComparison, whose membership varies from month to month.
final class ManagementReport extends Equatable {
  @override
  List<Object?> get props => [daily, dietz, prefersDaily, selector];
  const ManagementReport(
    this.daily,
    this.dietz,
    this.prefersDaily, {
    this.selector,
  });
  final ManagementPrimary? selector;
  final bool? prefersDaily;
  ManagementWindow? get primary => switch (prefersDaily) {
    true => daily,
    false => dietz,
    null => null,
  };
  final ManagementWindow? daily;
  final ManagementWindow? dietz;

  const ManagementReport.empty() : this(null, null, null);

  static int? monthIndex(Object? value) {
    if (value is! String ||
        !RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(value)) {
      return null;
    }
    return int.parse(value.substring(0, 4)) * 12 +
        int.parse(value.substring(5)) -
        1;
  }
}

typedef PaymentComparison = ({
  int matched,
  int referenceOnly,
  int bookOnly,
  int differentAmount,
});

final class ManagementMonth extends Equatable {
  ManagementMonth({
    required this.month,
    required this.quality,
    this.linkedQuality,
    this.provisional = false,
    this.paymentComparison,
    List<String> missingCdiDates = const [],
    Map<String, int> estimates = const {},
    Map<String, int> blockers = const {},
    Map<String, int> evidence = const {},
    this.returnPct,
    this.linkedPct,
    this.dietzLinkedPct,
    this.dietzPct,
    this.ipcaPct,
    this.closingBalanceBrl,
    this.performanceBalanceBrl,
    this.commonPortfolioPct,
    this.commonCdiPct,
    this.instruments,
    this.deferredRdb,
  }) : missingCdiDates = List.unmodifiable(missingCdiDates),
       estimates = Map<String, int>.unmodifiable(estimates),
       blockers = Map<String, int>.unmodifiable(blockers),
       evidence = Map<String, int>.unmodifiable(evidence);

  ManagementMonth.gap(String month)
    : this(
        month: month,
        quality: 'unavailable',
        blockers: const {'missing_month': 1},
      );
  final double? closingBalanceBrl,
      performanceBalanceBrl,
      commonPortfolioPct,
      commonCdiPct;
  final int? instruments, deferredRdb;
  final double? ipcaPct;
  final PaymentComparison? paymentComparison;
  final List<String> missingCdiDates;
  final String month, quality;
  final String? linkedQuality;
  final bool provisional;
  final Map<String, int> estimates, blockers;

  /// Documents behind the figures, counted like [estimates]. They never make the
  /// month an estimate. Empty when the API does not publish them.
  final Map<String, int> evidence;
  final double? returnPct, linkedPct, dietzPct, dietzLinkedPct;
  bool get available =>
      returnPct != null && quality != 'unavailable' && blockers.isEmpty;
  bool get estimated =>
      quality != 'verified' || estimates.isNotEmpty || provisional;

  @override
  List<Object?> get props => [
    month,
    quality,
    linkedQuality,
    provisional,
    paymentComparison,
    missingCdiDates,
    estimates,
    blockers,
    evidence,
    returnPct,
    linkedPct,
    dietzLinkedPct,
    dietzPct,
    ipcaPct,
    closingBalanceBrl,
    performanceBalanceBrl,
    commonPortfolioPct,
    commonCdiPct,
    instruments,
    deferredRdb,
  ];
}

final class ManagementWindow extends Equatable {
  @override
  List<Object?> get props => [
    revision,
    through,
    daily,
    fromOrigin,
    rdbSource,
    lastQuoteDate,
    lastCdiDate,
    lastPtaxDate,
    referencePaymentsThrough,
    closingAdjustmentsBrl,
    months,
  ];

  ManagementWindow({
    required this.revision,
    required this.through,
    required this.daily,
    required this.rdbSource,
    required this.lastQuoteDate,
    required this.lastCdiDate,
    required this.lastPtaxDate,
    required this.referencePaymentsThrough,
    Map<String, double>? closingAdjustmentsBrl,
    required Iterable<ManagementMonth> months,
    required this.fromOrigin,
  }) : closingAdjustmentsBrl = closingAdjustmentsBrl == null
           ? null
           : Map<String, double>.unmodifiable(closingAdjustmentsBrl),
       months = List.unmodifiable(months);
  final Map<String, double>? closingAdjustmentsBrl;
  final String revision, through;
  final bool daily, fromOrigin;
  final String? rdbSource,
      lastQuoteDate,
      lastCdiDate,
      lastPtaxDate,
      referencePaymentsThrough;
  final List<ManagementMonth> months;
  late final List<double?> accumulated = List.unmodifiable(_link());
  late final List<double?> dietzAccumulated = List.unmodifiable(
    _link(compare: true),
  );
  String get statusLabel => accumulated.lastOrNull == null
      ? 'Indisponível'
      : estimated
      ? 'Estimado'
      : 'Atualizado';
  String get label => daily ? 'Cálculo diário' : 'Método mensal, sem RDB';
  bool get estimated => months.any(
    (m) => m.estimated || (fromOrigin && m.linkedQuality == 'estimated'),
  );

  ManagementWindow select(int? limit) {
    if (limit == null || limit >= months.length) return this;
    if (limit <= 0) throw ArgumentError.value(limit, 'limit');
    return ManagementWindow(
      revision: revision,
      through: through,
      daily: daily,
      rdbSource: rdbSource,
      lastQuoteDate: lastQuoteDate,
      lastCdiDate: lastCdiDate,
      lastPtaxDate: lastPtaxDate,
      referencePaymentsThrough: referencePaymentsThrough,
      closingAdjustmentsBrl: closingAdjustmentsBrl,
      months: months.skip(months.length - limit),
      fromOrigin: false,
    );
  }

  Iterable<double?> _link({bool compare = false}) sync* {
    double? result = 0;
    for (final m in months) {
      final rate = compare ? m.dietzPct : m.returnPct;
      if (!m.available || result == null || rate == null) {
        result = null;
      } else if (fromOrigin) {
        result = compare
            ? m.dietzLinkedPct
            : m.linkedQuality == 'unavailable'
            ? null
            : m.linkedPct;
      } else {
        result = _next(result, rate);
      }
      yield result;
    }
  }

  static double? _next(double prior, double rate) {
    final next = ((1 + prior / 100) * (1 + rate / 100) - 1) * 100;
    return next.isFinite ? next : null;
  }

  static double? compound(Iterable<ManagementMonth> months) {
    double? result;
    int? previous;
    for (final m in months) {
      final index = ManagementReport.monthIndex(m.month)!;
      if (!m.available || (previous != null && index != previous + 1)) {
        return null;
      }
      result = _next(result ?? 0, m.returnPct!);
      if (result == null) return null;
      previous = index;
    }
    return result;
  }
}

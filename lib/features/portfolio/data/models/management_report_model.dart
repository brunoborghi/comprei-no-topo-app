import '../../domain/entities/management_report.dart';

String? _isoDate(Object? value) =>
    value is String &&
        RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) &&
        DateTime.tryParse(value)?.toIso8601String().substring(0, 10) == value
    ? value
    : null;

ManagementReport decodeManagementReport(Map? report) {
  final revision = report?['revision'];
  final through = report?['through'];
  if (revision is! String ||
      revision.trim().isEmpty ||
      through is! String ||
      !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(through) ||
      DateTime.tryParse(through)?.toIso8601String().substring(0, 10) !=
          through) {
    return const ManagementReport.empty();
  }
  final end = ManagementReport.monthIndex(through.substring(0, 7))!;
  ManagementWindow? readSeries(bool daily) {
    final raw = report?[daily ? 'dailyTwr' : 'managementScope'];
    if (raw is! Map ||
        raw['managementOnly'] != true ||
        raw['scope'] !=
            (daily ? 'portfolio_including_rdb' : 'portfolio_ex_rdb') ||
        (daily && raw['method'] != 'daily_twr') ||
        (raw['revision'] != null && raw['revision'] != revision) ||
        (raw['through'] != null && raw['through'] != through) ||
        raw['months'] is! List) {
      return null;
    }
    final byMonth = <int, ManagementMonth>{};
    for (final entry in raw['months'] as List) {
      if (entry is! Map) return null;
      final index = ManagementReport.monthIndex(entry['month']);
      if (index == null ||
          index > end ||
          byMonth.containsKey(index) ||
          (entry['through'] != null && entry['through'] != through) ||
          (entry['revision'] != null && entry['revision'] != revision)) {
        return null;
      }
      byMonth[index] = _month(entry, daily);
    }
    final first = byMonth.keys.fold(end, (a, b) => a < b ? a : b);
    final months = [
      if (byMonth.isNotEmpty)
        for (int i = first; i <= end; i++)
          byMonth[i] ??
              ManagementMonth.gap(
                '${(i ~/ 12).toString().padLeft(4, '0')}-${(i % 12 + 1).toString().padLeft(2, '0')}',
              ),
    ];
    return ManagementWindow(
      revision: revision,
      through: through,
      daily: daily,
      lastQuoteDate: daily ? _isoDate(raw['lastQuoteDate']) : null,
      lastCdiDate: daily ? _isoDate(raw['lastCdiDate']) : null,
      lastPtaxDate: daily ? _isoDate(raw['lastPtaxDate']) : null,
      referencePaymentsThrough: daily
          ? _isoDate(raw['referencePaymentsThrough'])
          : null,
      rdbSource: daily && raw['rdbSource'] is String
          ? raw['rdbSource'] as String
          : null,
      closingAdjustmentsBrl: daily
          ? _adjustments(raw['closingAdjustmentsBrl'])
          : null,
      months: months,
      fromOrigin: true,
    );
  }

  final rawSelector = report?['primaryManagement'];
  final selector = _primary(rawSelector, revision, through);
  final preferred = rawSelector == null
      ? (report?['dailyTwr'] != null)
      : selector == null
      ? null
      : selector.series == 'dailyTwr';
  return ManagementReport(
    readSeries(true),
    readSeries(false),
    preferred,
    selector: selector,
  );
}

ManagementPrimary? _primary(Object? raw, String revision, String through) {
  if (raw is! Map ||
      raw['month'] != through.substring(0, 7) ||
      (raw['revision'] != null && raw['revision'] != revision) ||
      (raw['through'] != null && raw['through'] != through)) {
    return null;
  }
  final series = _text(raw['series']),
      method = _text(raw['method']),
      scope = _text(raw['scope']);
  if (series == null || method == null || scope == null) {
    return null;
  }
  final valid = switch ((series, method, scope)) {
    ('dailyTwr', 'daily_twr', 'portfolio_including_rdb') ||
    ('managementScope', 'modified_dietz_monthly', 'portfolio_ex_rdb') => true,
    _ => false,
  };
  if (!valid) return null;
  return (
    series: series,
    method: method,
    scope: scope,
    month: through.substring(0, 7),
    returnPct: _number(raw['returnPct']),
    linkedPct: _number(raw['linkedPct']),
    quality: _text(raw['quality']),
    provisional: raw['provisional'] is bool ? raw['provisional'] as bool : null,
    comparisonMethod: _text(raw['comparisonMethod']),
    comparisonPct: _number(raw['comparisonPct']),
    comparisonLinkedPct: _number(raw['comparisonLinkedPct']),
  );
}

Map<String, double>? _adjustments(Object? raw) => raw is Map
    ? {
        for (final e in raw.entries)
          if ((e.key, _number(e.value)) case (final String key, final value?))
            key: value,
      }
    : null;

String? _text(Object? value) => value is String ? value : null;

PaymentComparison? _payments(Object? raw) => switch (raw) {
  {
    'matched': int matched,
    'referenceOnly': int referenceOnly,
    'bookOnly': int bookOnly,
    'differentAmount': int differentAmount,
  }
      when matched >= 0 &&
          referenceOnly >= 0 &&
          bookOnly >= 0 &&
          differentAmount >= 0 =>
    (
      matched: matched,
      referenceOnly: referenceOnly,
      bookOnly: bookOnly,
      differentAmount: differentAmount,
    ),
  _ => null,
};

ManagementMonth _month(Map data, bool daily) => ManagementMonth(
  month: data['month'] as String,
  quality: _text(data['quality']) ?? 'unknown',
  linkedQuality: _text(data['linkedQuality']),
  provisional: data['provisional'] == true,
  paymentComparison: daily ? _payments(data['paymentComparison']) : null,
  missingCdiDates: (<String>{
    if (daily && data['missingCdiDates'] is List)
      for (final raw in data['missingCdiDates'] as List)
        if (_isoDate(raw) case final String date)
          if (date.substring(0, 7) == data['month']) date,
  }.toList()..sort()),
  estimates: _counts(data['estimates']),
  blockers: _counts(data['blockers']),
  evidence: _counts(data['evidence']),
  returnPct: _number(data['returnPct']),
  linkedPct: _number(data['linkedPct']),
  dietzLinkedPct: daily ? _number(data['dietzLinkedPct']) : null,
  dietzPct: daily ? _number(data['dietzPct']) : null,
  ipcaPct: daily ? _number(data['ipcaPct']) : null,
  closingBalanceBrl: daily ? _number(data['closingBalanceBrl']) : null,
  performanceBalanceBrl: daily ? _number(data['performanceBalanceBrl']) : null,
  commonPortfolioPct: daily ? null : _number(data['commonPortfolioPct']),
  commonCdiPct: daily ? null : _number(data['commonCdiPct']),
  instruments: !daily && data['instruments'] is int
      ? data['instruments'] as int
      : null,
  deferredRdb: !daily && data['deferredRdb'] is int
      ? data['deferredRdb'] as int
      : null,
);
double? _number(Object? value) =>
    value is num && value.isFinite ? value.toDouble() : null;
Map<String, int> _counts(Object? raw) => {
  if (raw is Map)
    for (final e in raw.entries)
      if (e.value is int && (e.value as int) > 0)
        e.key.toString(): e.value as int,
};

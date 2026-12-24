String? _isoDate(dynamic value) =>
    value is String &&
        RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) &&
        DateTime.tryParse(value)?.toIso8601String().substring(0, 10) == value
    ? value
    : null;

/// A management-only view of one return report. Never sourced from
/// managementComparison, whose membership varies from month to month.
final class ManagementReport {
  const ManagementReport._(this.daily, this.dietz, this.prefersDaily);
  final bool? prefersDaily;
  ManagementWindow? get primary => switch (prefersDaily) {
    true => daily,
    false => dietz,
    null => null,
  };
  final ManagementWindow? daily;
  final ManagementWindow? dietz;

  factory ManagementReport.read(Map<String, dynamic>? report) {
    final revision = report?['revision'];
    final through = report?['through'];
    if (revision is! String ||
        revision.trim().isEmpty ||
        through is! String ||
        !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(through) ||
        DateTime.tryParse(through)?.toIso8601String().substring(0, 10) !=
            through) {
      return const ManagementReport._(null, null, null);
    }
    final end = _monthIndex(through.substring(0, 7))!;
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
        final index = _monthIndex(entry['month']);
        if (index == null ||
            index > end ||
            byMonth.containsKey(index) ||
            (entry['through'] != null && entry['through'] != through) ||
            (entry['revision'] != null && entry['revision'] != revision)) {
          return null;
        }
        byMonth[index] = ManagementMonth._read(entry, daily);
      }
      final first = byMonth.keys.fold(end, (a, b) => a < b ? a : b);
      final months = [
        if (byMonth.isNotEmpty)
          for (int i = first; i <= end; i++)
            byMonth[i] ??
                ManagementMonth._gap(
                  '${(i ~/ 12).toString().padLeft(4, '0')}-${(i % 12 + 1).toString().padLeft(2, '0')}',
                ),
      ];
      return ManagementWindow._(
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
        months: List.unmodifiable(months),
        fromOrigin: true,
      );
    }

    final selector = report?['primaryManagement'];
    bool? preferred() {
      if (selector == null) return report?['dailyTwr'] != null;
      if (selector is! Map || selector['month'] != through.substring(0, 7)) {
        return null;
      }
      return switch ((
        selector['series'],
        selector['method'],
        selector['scope'],
      )) {
        ('dailyTwr', 'daily_twr', 'portfolio_including_rdb') => true,
        ('managementScope', 'modified_dietz_monthly', 'portfolio_ex_rdb') =>
          false,
        _ => null,
      };
    }

    return ManagementReport._(readSeries(true), readSeries(false), preferred());
  }

  static int? _monthIndex(dynamic value) {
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

PaymentComparison? _payments(dynamic raw) => switch (raw) {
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

final class ManagementMonth {
  ManagementMonth._read(Map data, bool daily)
    : month = data['month'] as String,
      quality = data['quality']?.toString() ?? 'unknown',
      linkedQuality = data['linkedQuality']?.toString(),
      provisional = data['provisional'] == true,
      paymentComparison = daily ? _payments(data['paymentComparison']) : null,
      missingCdiDates = List.unmodifiable(
        (<String>{
          if (daily && data['missingCdiDates'] is List)
            for (final raw in data['missingCdiDates'] as List)
              if (_isoDate(raw) case final String date)
                if (date.substring(0, 7) == data['month']) date,
        }.toList()..sort()),
      ),
      estimates = _counts(data['estimates']),
      blockers = _counts(data['blockers']),
      returnPct = _number(data['returnPct']),
      linkedPct = _number(data['linkedPct']),
      dietzLinkedPct = daily ? _number(data['dietzLinkedPct']) : null,
      dietzPct = daily ? _number(data['dietzPct']) : null;

  ManagementMonth._gap(String month)
    : this._read({
        'month': month,
        'quality': 'unavailable',
        'blockers': {'missing_month': 1},
      }, false);

  final PaymentComparison? paymentComparison;
  final List<String> missingCdiDates;
  final String month, quality;
  final String? linkedQuality;
  final bool provisional;
  final Map<String, int> estimates, blockers;
  final double? returnPct, linkedPct, dietzPct, dietzLinkedPct;
  bool get available =>
      returnPct != null && quality != 'unavailable' && blockers.isEmpty;
  bool get estimated =>
      quality != 'verified' || estimates.isNotEmpty || provisional;
  static double? _number(dynamic value) =>
      value is num && value.isFinite ? value.toDouble() : null;
  static Map<String, int> _counts(dynamic raw) => Map.unmodifiable({
    if (raw is Map)
      for (final e in raw.entries)
        if (e.value is int && (e.value as int) > 0)
          e.key.toString(): e.value as int,
  });
}

final class ManagementWindow {
  ManagementWindow._({
    required this.revision,
    required this.through,
    required this.daily,
    required this.rdbSource,
    required this.lastQuoteDate,
    required this.lastCdiDate,
    required this.lastPtaxDate,
    required this.referencePaymentsThrough,
    required this.months,
    required this.fromOrigin,
  });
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
  String get label => daily ? 'TWR diário · com RDB' : 'Dietz mensal · sem RDB';
  bool get estimated => months.any(
    (m) => m.estimated || (fromOrigin && m.linkedQuality == 'estimated'),
  );

  ManagementWindow select(int? limit) {
    if (limit == null || limit >= months.length) return this;
    if (limit <= 0) throw ArgumentError.value(limit, 'limit');
    return ManagementWindow._(
      revision: revision,
      through: through,
      daily: daily,
      rdbSource: rdbSource,
      lastQuoteDate: lastQuoteDate,
      lastCdiDate: lastCdiDate,
      lastPtaxDate: lastPtaxDate,
      referencePaymentsThrough: referencePaymentsThrough,
      months: List.unmodifiable(months.skip(months.length - limit)),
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
      final index = ManagementReport._monthIndex(m.month)!;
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

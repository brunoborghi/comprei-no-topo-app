import '../../domain/entities/wealth_daily.dart';

/// Os nomes dos campos do patrimônio diário ficam só neste arquivo. Todo campo é
/// opcional e o desconhecido é ignorado.
typedef WealthSummary = ({
  WealthPeak? peak,
  MaxDrawdown? drawdown,
  double? fromPeakPct,
  bool unavailable,
});

double? _number(Object? value) =>
    value is num && value.isFinite ? value.toDouble() : null;

final _iso = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Só `AAAA-MM-DD` de um dia que existe.
DateTime? _date(Object? value) {
  if (value is! String || !_iso.hasMatch(value)) return null;
  final date = DateTime.tryParse(value);
  return date == null || wealthDate(date) != value ? null : date;
}

/// `AAAA-MM-DD`, para a consulta.
String wealthDate(DateTime date) => [
  '${date.year}'.padLeft(4, '0'),
  '${date.month}'.padLeft(2, '0'),
  '${date.day}'.padLeft(2, '0'),
].join('-');

WealthDailySeries decodeWealthDaily(Map<String, Object?> raw) {
  final byDate = <DateTime, WealthDay>{};
  final items = raw['days'];
  for (final item in items is List ? items.whereType<Map>() : const <Map>[]) {
    final date = _date(item['date']);
    final balance = _number(item['balanceBrl']);
    if (date == null || balance == null) continue;
    byDate[date] = WealthDay(
      date: date,
      balanceBrl: balance,
      netFlowBrl: _number(item['netFlowBrl']),
      estimated: item['estimated'] == true,
      adjusted: item['adjusted'] == true,
    );
  }
  final revision = raw['revision'];
  return WealthDailySeries(
    revision: revision is int ? revision : null,
    from: _date(raw['from']),
    through: _date(raw['through']),
    unavailable: raw['unavailable'] == true || byDate.isEmpty,
    days: byDate.values.toList()..sort((a, b) => a.date.compareTo(b.date)),
  );
}

/// Do `consolidatedSummary` da carteira.
WealthSummary decodeWealthSummary(Object? raw) {
  if (raw is! Map) {
    return (peak: null, drawdown: null, fromPeakPct: null, unavailable: false);
  }
  return (
    peak: _peak(raw['wealthPeak']),
    drawdown: _drawdown(raw['maxDrawdown']),
    fromPeakPct: _number(raw['fromPeakPct']),
    unavailable: raw['wealthDailyUnavailable'] == true,
  );
}

WealthPeak? _peak(Object? raw) {
  if (raw is! Map) return null;
  final date = _date(raw['date']);
  final balance = _number(raw['balanceBrl']);
  return date == null || balance == null
      ? null
      : WealthPeak(
          date: date,
          balanceBrl: balance,
          estimated: raw['estimated'] == true,
        );
}

MaxDrawdown? _drawdown(Object? raw) {
  if (raw is! Map) return null;
  final pct = _number(raw['pct']);
  final peak = _date(raw['peakDate']), trough = _date(raw['troughDate']);
  return pct == null || peak == null || trough == null
      ? null
      : MaxDrawdown(
          // A queda vale o mesmo com ou sem o sinal de menos.
          pct: pct.abs(),
          peakDate: peak,
          troughDate: trough,
          estimated: raw['estimated'] == true,
          partial: raw['partial'] == true,
        );
}

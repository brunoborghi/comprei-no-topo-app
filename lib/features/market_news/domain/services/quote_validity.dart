enum QuoteCondition { current, closed, expired, unconfirmed }

/// Matches the 24-hour bound in MarketTime.Clock. A recent download alone
/// cannot certify the trade, and a closed session is not a network failure.
final class QuoteValidity {
  const QuoteValidity._(this._origin, this._condition);
  final DateTime? _origin;
  final QuoteCondition _condition;
  static const lifetime = Duration(hours: 24);

  factory QuoteValidity.fromClock(
    Map<String, dynamic>? fields, {
    DateTime? received,
  }) {
    DateTime? instant(String key) {
      final raw = fields?[key];
      return raw is String ? DateTime.tryParse(raw)?.toUtc() : null;
    }

    final trade = instant('tradedAt');
    final collected = instant('collectedAt') ?? received?.toUtc();
    final session = fields?['session'];
    final invalid =
        trade == null || collected == null || trade.isAfter(collected);
    final status = invalid
        ? QuoteCondition.unconfirmed
        : const {'CLOSED', 'PRE', 'POST'}.contains(session)
        ? QuoteCondition.closed
        : session == 'REGULAR' && fields?['operational'] == true
        ? QuoteCondition.current
        : QuoteCondition.unconfirmed;
    return QuoteValidity._(invalid ? collected : trade, status);
  }

  DateTime? get deadline => _origin?.add(lifetime);
  QuoteCondition at(DateTime now) {
    final stamp = _origin;
    if (stamp == null || now.isBefore(stamp)) return QuoteCondition.unconfirmed;
    return now.difference(stamp) > lifetime
        ? QuoteCondition.expired
        : _condition;
  }
}

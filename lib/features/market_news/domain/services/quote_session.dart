/// Session label for a listed quote. The percentage itself stays the API change.
enum QuoteSession { open, closed }

final class QuoteSessionClock {
  const QuoteSessionClock._();

  static QuoteSession forTicker(String ticker, DateTime nowUtc) {
    final symbol = ticker.trim().toUpperCase();
    if (symbol.contains('BTC') || symbol.endsWith('-USD')) {
      return QuoteSession.open;
    }
    if (symbol.startsWith('^') ||
        symbol.contains('=X') ||
        symbol.endsWith('=F') ||
        RegExp(r'^[A-Z]{1,5}$').hasMatch(symbol.replaceAll('.SA', ''))) {
      return _weekdaySession(
        nowUtc,
        offsetHours: -5,
        openMinutes: 9 * 60 + 30,
        closeMinutes: 16 * 60,
      );
    }
    return _weekdaySession(
      nowUtc,
      offsetHours: -3,
      openMinutes: 10 * 60,
      closeMinutes: 17 * 60,
    );
  }

  static String label(QuoteSession session) =>
      session == QuoteSession.open ? 'dia' : 'fech.';

  static QuoteSession _weekdaySession(
    DateTime nowUtc, {
    required int offsetHours,
    required int openMinutes,
    required int closeMinutes,
  }) {
    final local = nowUtc.toUtc().add(Duration(hours: offsetHours));
    if (local.weekday == DateTime.saturday || local.weekday == DateTime.sunday) {
      return QuoteSession.closed;
    }
    final minutes = local.hour * 60 + local.minute;
    if (minutes >= openMinutes && minutes < closeMinutes) {
      return QuoteSession.open;
    }
    return QuoteSession.closed;
  }
}

/// Brazilian business days, with the same national holidays the API uses.
abstract final class BrazilBusinessDays {
  static const _fixed = {
    (1, 1),
    (4, 21),
    (5, 1),
    (9, 7),
    (10, 12),
    (11, 2),
    (11, 15),
    (12, 25),
  };

  /// Carnival Monday and Tuesday, Good Friday and Corpus Christi.
  static const _fromEaster = {-48, -47, -2, 60};

  static bool isBusinessDay(DateTime date) {
    if (date.weekday > DateTime.friday ||
        _fixed.contains((date.month, date.day)) ||
        (date.year >= 2024 && date.month == 11 && date.day == 20)) {
      return false;
    }
    final day = DateTime.utc(date.year, date.month, date.day);
    return !_fromEaster.contains(day.difference(_easter(date.year)).inDays);
  }

  /// Business days after [from], up to and including [through].
  static int between(DateTime from, DateTime through) {
    final end = DateTime.utc(through.year, through.month, through.day);
    var day = DateTime.utc(from.year, from.month, from.day);
    var count = 0;
    while (day.isBefore(end)) {
      day = day.add(const Duration(days: 1));
      if (isBusinessDay(day)) count++;
    }
    return count;
  }

  /// Gregorian Easter (Meeus/Jones/Butcher).
  static DateTime _easter(int y) {
    final a = y % 19, b = y ~/ 100, c = y % 100;
    final g = (b - (b + 8) ~/ 25 + 1) ~/ 3;
    final h = (19 * a + b - b ~/ 4 - g + 15) % 30;
    final l = (32 + 2 * (b % 4) + 2 * (c ~/ 4) - h - c % 4) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final n = h + l - 7 * m + 114;
    return DateTime.utc(y, n ~/ 31, n % 31 + 1);
  }
}

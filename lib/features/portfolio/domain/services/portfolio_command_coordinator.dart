import 'dart:async';

typedef PortfolioLock = Future<T> Function<T>(
  String owner,
  Future<T> Function() intent,
);

abstract interface class PortfolioDailyAttempts {
  Future<bool> reserve(String owner, String day);
}

/// One lane per owner shared by the portfolio and import flows. A failed
/// Future releases the lane without changing the caller's error.
final class PortfolioCommandCoordinator {
  PortfolioCommandCoordinator([this._daily, this._lock]);

  final PortfolioLock? _lock;

  final PortfolioDailyAttempts? _daily;
  final _tails = <String, Future<void>>{};
  final _days = <String, String>{};

  Future<T> run<T>(String owner, Future<T> Function() intent) async {
    final previous = _tails[owner];
    final done = Completer<void>();
    _tails[owner] = done.future;
    try {
      if (previous != null) await previous;
      final lock = _lock;
      if (lock != null && owner != 'guest') return await lock(owner, intent);
      return await intent();
    } finally {
      if (identical(_tails[owner], done.future)) {
        _tails.removeWhere((id, _) => id == owner);
      }
      done.complete();
    }
  }

  Future<void>? pending(String owner) => _tails[owner];

  Future<bool> reserveDaily(String owner, String day) async {
    if (_days[owner] == day) return false;
    _days[owner] = day;
    return await _daily?.reserve(owner, day) ?? true;
  }
}

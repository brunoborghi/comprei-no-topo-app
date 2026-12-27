/// Cancellation belongs to one logical read, never to the shared repository.
/// Unregister completed pages so long searches retain no transport objects.
final class MarketRead {
  final _listeners = <void Function()>{};
  bool _cancelled = false;
  bool get cancelled => _cancelled;
  void Function() onCancel(void Function() listener) {
    if (_cancelled) {
      listener();
    } else {
      _listeners.add(listener);
    }
    return () => _listeners.remove(listener);
  }

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    for (final listener in _listeners.toList()) {
      listener();
    }
    _listeners.clear();
  }
}

/// Only the most recent read for this particular consumer can publish.
final class LatestMarketRead {
  MarketRead? _active;
  MarketRead start() {
    cancel();
    return _active = MarketRead();
  }

  void cancel() {
    _active?.cancel();
    _active = null;
  }
}

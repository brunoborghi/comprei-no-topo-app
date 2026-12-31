/// Cancellation belongs to one logical read, never to the shared repository.
/// Unregister completed pages so long searches retain no transport objects.
final class CancellationSignal {
  CancellationSignal({this.fresh = false});

  /// O pedido de quem atualiza: a resposta guardada não serve.
  final bool fresh;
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

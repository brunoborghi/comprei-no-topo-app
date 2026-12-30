/// Se o app alcança a rede, pelo que as últimas consultas mostraram. Não há
/// sonda: a queda só aparece na consulta seguinte, e a volta também.
abstract interface class ConnectionSignal {
  bool get offline;

  /// Só as mudanças de [offline].
  Stream<bool> get changes;
}

/// Um valor que não muda, para o catálogo e os testes.
final class FixedConnection implements ConnectionSignal {
  const FixedConnection({required this.offline});

  @override
  final bool offline;

  @override
  Stream<bool> get changes => const Stream.empty();
}

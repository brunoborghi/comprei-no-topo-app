/// O texto digitado de uma tese, e a versão gravada que estava na tela.
typedef ThesisDraft = ({String text, int? baseVersion});

/// As teses digitadas e ainda não gravadas. Só em memória: nada vai para o disco
/// nem para a API. Valem para o titular e a entrada em que foram digitadas.
final class ThesisDrafts {
  ThesisDrafts({required this.generation});

  /// Muda a cada entrada, mesmo a do mesmo titular.
  final int Function() generation;

  (String, int)? _session;
  final _drafts = <String, ThesisDraft>{};

  ThesisDraft? of(String ownerId, String ticker) => _of(ownerId)[_code(ticker)];

  void keep(String ownerId, String ticker, ThesisDraft draft) =>
      _of(ownerId)[_code(ticker)] = draft;

  void drop(String ownerId, String ticker) =>
      _of(ownerId).remove(_code(ticker));

  /// Outra sessão apaga o que a anterior digitou.
  Map<String, ThesisDraft> _of(String ownerId) {
    final session = (ownerId, generation());
    if (session != _session) {
      _session = session;
      _drafts.clear();
    }
    return _drafts;
  }

  static String _code(String ticker) => ticker.trim().toUpperCase();
}

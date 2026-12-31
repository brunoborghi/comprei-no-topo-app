import 'package:comprei_no_topo_app/features/admin/domain/entities/platform_usage.dart';

/// As classes de uso da BRAPI, na ordem do gráfico e da tabela.
enum UsageClass {
  quote('Cotação'),
  history('Histórico'),
  events('Eventos'),
  profile('Perfil'),
  detail('Detalhe');

  const UsageClass(this.label);
  final String label;

  int? of(UsageByClass? counts) => switch (this) {
    quote => counts?.quote,
    history => counts?.history,
    events => counts?.events,
    profile => counts?.profile,
    detail => counts?.detail,
  };
}

/// A soma do que se conhece. Nula quando não se conhece nada.
int? sumKnown(Iterable<int?> counts) {
  int? sum;
  for (final count in counts) {
    if (count != null) sum = (sum ?? 0) + count;
  }
  return sum;
}

int? refusedTotal(UsageDay day) =>
    sumKnown([for (final kind in UsageClass.values) kind.of(day.refused)]);

/// O total do dia que nenhuma classe explica. Nulo quando não falta nada, ou
/// quando nem o total se conhece.
int? undetailed(UsageDay day) {
  final total = day.total;
  if (total == null) return null;
  final known =
      sumKnown([for (final kind in UsageClass.values) kind.of(day.sent)]) ?? 0;
  return total > known ? total - known : null;
}

/// Dias seguidos, do primeiro ao último com registro. O dia sem registro entra
/// vazio, e não como zero: o gráfico não encosta dias que não são vizinhos.
class UsageTimeline<T> {
  UsageTimeline(Iterable<T> rows, DateTime Function(T row) dayOf)
    : _rows = {for (final row in rows) _slot(dayOf(row)): row} {
    if (_rows.isEmpty) {
      days = const [];
      return;
    }
    final slots = _rows.keys.toList()..sort();
    days = [
      for (var at = slots.first; at <= slots.last; at++)
        DateTime.utc(1970, 1, 1 + at),
    ];
  }

  static int _slot(DateTime day) => DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(1970)).inDays;

  final Map<int, T> _rows;
  late final List<DateTime> days;

  T? at(int index) => _rows[_slot(days[index])];

  /// Os dias com registro, do mais recente ao mais antigo.
  List<T> get newestFirst => [
    for (var i = days.length - 1; i >= 0; i--) ?at(i),
  ];
}

/// As análises por IA somadas por rota e modelo no período.
List<AiUsageEntry> aiByRoute(AiUsage usage) {
  final groups = <(String, String), List<AiUsageEntry>>{};
  for (final day in usage.days) {
    for (final entry in day.entries) {
      (groups[(entry.route, entry.model)] ??= []).add(entry);
    }
  }
  return [
    for (final MapEntry(:key, value: entries) in groups.entries)
      AiUsageEntry(
        route: key.$1,
        model: key.$2,
        calls: entries.fold(0, (sum, e) => sum + e.calls),
        fallbacks: entries.fold(0, (sum, e) => sum + e.fallbacks),
        failures: entries.fold(0, (sum, e) => sum + e.failures),
        promptTokens: sumKnown(entries.map((e) => e.promptTokens)),
        outputTokens: sumKnown(entries.map((e) => e.outputTokens)),
      ),
  ]..sort((a, b) => b.calls.compareTo(a.calls));
}

int routeCalls(AiUsageDay day, String route) => day.entries
    .where((entry) => entry.route == route)
    .fold(0, (sum, entry) => sum + entry.calls);

String routeName(String route) => switch (route) {
  'market-briefing' => 'Resumo do mercado',
  'analyze-asset' => 'Análise de ativo',
  'analyze-import' => 'Leitura de arquivo',
  _ => route,
};

/// A semana ISO de [instant] em Brasília, `AAAA-Sww`, como a API identifica a
/// carta. O ano é o da semana, e não o do dia: 01/01/2027 é `2026-S53`.
String letterWeek(DateTime instant) {
  // Sem horário de verão desde 2019.
  final local = instant.toUtc().subtract(const Duration(hours: 3));
  // A semana é do ano em que cai a quinta-feira dela.
  final thursday = DateTime.utc(
    local.year,
    local.month,
    local.day + DateTime.thursday - local.weekday,
  );
  final number =
      thursday.difference(DateTime.utc(thursday.year)).inDays ~/ 7 + 1;
  return '${thursday.year}-S${'$number'.padLeft(2, '0')}';
}

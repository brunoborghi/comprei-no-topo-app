/// Leitura tolerante do JSON das leituras de fundamentos: o que falta ou vem com
/// tipo inesperado fica nulo, nunca zero.
double? jsonNumber(Object? raw) =>
    raw is num && raw.isFinite ? raw.toDouble() : null;

int? jsonCount(Object? raw) => raw is num && raw.isFinite ? raw.toInt() : null;

String? jsonText(Object? raw) =>
    raw is String && raw.trim().isNotEmpty ? raw.trim() : null;

DateTime? jsonDate(Object? raw) =>
    raw is String ? DateTime.tryParse(raw) : null;

Map<String, Object?> jsonMap(Object? raw) => raw is Map
    ? raw.map((key, value) => MapEntry('$key', value))
    : const <String, Object?>{};

List<Map<String, Object?>> jsonRows(Object? raw) => raw is List
    ? raw.whereType<Map<Object?, Object?>>().map(jsonMap).toList()
    : const [];

List<String> jsonTexts(Object? raw) =>
    raw is List ? raw.map(jsonText).nonNulls.toList() : const [];

/// Campos sem os quais a resposta não faz sentido.
String requiredText(Object? raw, String field) =>
    jsonText(raw) ?? (throw FormatException('Campo ausente: $field'));

DateTime requiredDate(Object? raw, String field) =>
    jsonDate(raw) ?? (throw FormatException('Data ausente: $field'));

/// Os números de [raw] cujas chaves são nomes de [keys]. Chave nova da API é
/// ignorada.
Map<K, double> jsonMetrics<K extends Enum>(
  Object? raw,
  Iterable<K> keys, [
  double? Function(Object?) read = jsonNumber,
]) {
  final source = jsonMap(raw);
  return {for (final key in keys) key: ?read(source[key.name])};
}

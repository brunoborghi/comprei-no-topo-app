import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';

/// A situação da data de um evento, a partir do `confirmation` da API. O que não
/// for `confirmed` nunca se lê como confirmado.
String calendarConfirmation(String value) => switch (value) {
  'confirmed' => 'Data confirmada',
  'scheduled' => 'Agendado',
  'estimated' => 'Data estimada',
  _ => 'A confirmar',
};

String? _earningsStatus(EarningsStatus? status) => switch (status) {
  EarningsStatus.published => 'Publicado',
  EarningsStatus.overdue => 'Atrasado',
  // A situação da data já diz.
  EarningsStatus.scheduled || null => null,
};

/// A situação da data e, em balanço, se ele já saiu. Publicado dispensa dizer
/// que a data estava confirmada.
List<String> eventSituation(MarketEventEntity event) => [
  if (event.confirmation case final value?
      when value != 'confirmed' || event.status != EarningsStatus.published)
    calendarConfirmation(value),
  ?_earningsStatus(event.status),
];

final _before = RegExp(r'^(.+?)\s*\(antes: (\d{2}/\d{2}(?:/\d{4})?)\)$');

/// Separa a data anterior de um resultado remarcado, que a API só manda no
/// título: "Balanço XXXX3 (antes: 20/02)".
({String title, String? before}) rescheduledTitle(String title) {
  final match = _before.firstMatch(title.trim());
  return match == null
      ? (title: title, before: null)
      : (title: match[1]!, before: match[2]);
}

final _period = RegExp(r'^(?:FY|Q([1-4]))(\d{4})$');

/// `FY2026` e `Q12027` por extenso. Um código novo não aparece.
String? fiscalPeriodLabel(String? code) {
  final match = _period.firstMatch(code ?? '');
  if (match == null) return null;
  final quarter = match[1], year = match[2];
  return quarter == null
      ? 'Exercício de $year'
      : '$quarterº trimestre de $year';
}

final _firstWord = RegExp(r'^\p{L}+', unicode: true);

/// O título do evento. No provento a API repassa o tipo como a fonte escreve,
/// "RENDIMENTO" ou "Dividend", e às vezes com a última letra dobrada.
String calendarTitle(String title) => title.trim().replaceFirstMapped(
  _firstWord,
  (match) => switch (match[0]!.toUpperCase()) {
    'RENDIMENTO' => 'Rendimento',
    'DIVIDEND' || 'DIVIDENDO' || 'DIVIDENDOO' => 'Dividendo',
    'AMORTIZACAO' || 'AMORTIZAÇÃO' => 'Amortização',
    _ => match[0]!,
  },
);

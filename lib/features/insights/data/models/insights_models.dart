import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/network/json_values.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/ai_budget.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/domain/repositories/insights_repository.dart';

/// Os DTOs de `/api/v1/ai/*`. Campo obrigatório ausente ou de outro tipo
/// invalida a resposta inteira: meia carta ou uma tese a menos pareceriam dado.

Map<String, Object?> _object(Object? raw, String field) =>
    raw is Map ? jsonMap(raw) : throw FormatException('Objeto ausente: $field');

List<T> _list<T>(Object? raw, String field, T Function(Object?) read) =>
    raw is List
    ? List.unmodifiable(raw.map(read))
    : throw FormatException('Lista ausente: $field');

List<String> _texts(Object? raw, String field) =>
    _list(raw, field, (value) => requiredText(value, field));

int _count(Object? raw, String field) =>
    raw is num && raw.isFinite && raw >= 0 && raw == raw.truncate()
    ? raw.toInt()
    : throw FormatException('Número ausente: $field');

bool _flag(Object? raw, String field) =>
    raw is bool ? raw : throw FormatException('Marca ausente: $field');

/// O instante, no fuso do aparelho.
DateTime _moment(Object? raw, String field) =>
    requiredDate(raw, field).toLocal();

AiBudget aiBudgetFromJson(Object? raw) {
  final json = _object(raw, 'budget');
  return AiBudget(
    used: _count(json['used'], 'used'),
    limit: _count(json['limit'], 'limit'),
    totalExhausted: _flag(json['totalExhausted'], 'totalExhausted'),
  );
}

Set<String> seenFindingsFromJson(Object? raw) =>
    Set.unmodifiable(_texts(_object(raw, 'seen')['ids'], 'ids'));

List<Letter> lettersFromJson(Object? raw) =>
    _list(_object(raw, 'letters')['letters'], 'letters', letterFromJson);

Letter letterFromJson(Object? raw) {
  final json = _object(raw, 'letter');
  final week = requiredText(json['week'], 'week');
  return Letter(
    week: week,
    weekStart: _monday(week),
    generatedAt: _moment(json['generatedAt'], 'generatedAt'),
    opening: requiredText(json['opening'], 'opening'),
    items: _list(json['items'], 'items', (raw) {
      final item = _object(raw, 'item');
      return LetterItem(
        findingId: requiredText(item['findingId'], 'findingId'),
        text: requiredText(item['text'], 'text'),
      );
    }),
    findingIds: _texts(json['findingIds'], 'findingIds'),
    closing: requiredText(json['closing'], 'closing'),
  );
}

/// A segunda-feira da semana ISO `AAAA-Sww`.
DateTime _monday(String week) {
  final match = RegExp(r'^(\d{4})-S(\d{2})$').firstMatch(week);
  if (match != null) {
    final year = int.parse(match[1]!), number = int.parse(match[2]!);
    // O dia 4 de janeiro está sempre na primeira semana.
    final first = 4 - (DateTime(year, 1, 4).weekday - DateTime.monday);
    final monday = DateTime(year, 1, first + (number - 1) * 7);
    // O ano da semana é o da quinta-feira dela.
    final thursday = DateTime(monday.year, monday.month, monday.day + 3);
    if (number > 0 && thursday.year == year) return monday;
  }
  throw FormatException('Semana inválida: $week');
}

AiAnswer<Letter?> letterAnswerFromJson(Object? raw) {
  final json = _object(raw, 'answer');
  final stored = _flag(json['stored'], 'stored');
  if (json['letter'] == null && json['reason'] == 'nothing_to_say') {
    return (value: null, stored: stored);
  }
  return (value: letterFromJson(json['letter']), stored: stored);
}

AiAnswer<QuestionExplanation> explanationFromJson(
  Object? raw,
  QuestionId question,
) {
  final json = _object(raw, 'explanation');
  return (
    value: QuestionExplanation(
      question: question,
      text: requiredText(json['text'], 'text'),
      generatedAt: _moment(json['generatedAt'], 'generatedAt'),
    ),
    stored: _flag(json['stored'], 'stored'),
  );
}

List<Thesis> thesesFromJson(Object? raw) =>
    _list(_object(raw, 'theses')['theses'], 'theses', thesisFromJson);

Thesis thesisFromJson(Object? raw) {
  final json = _object(raw, 'thesis');
  return Thesis(
    ticker: requiredText(json['ticker'], 'ticker').toUpperCase(),
    text: requiredText(json['text'], 'text'),
    version: _count(json['version'], 'version'),
    updatedAt: _moment(json['updatedAt'], 'updatedAt'),
    check: json['verdict'] == null ? null : _thesisCheck(json),
  );
}

ThesisCheck _thesisCheck(Map<String, Object?> json) {
  final status = switch (json['verdict']) {
    'standing' => ThesisStatus.standing,
    'doubt' => ThesisStatus.doubtful,
    'broken' => ThesisStatus.broken,
    'unknown' => ThesisStatus.noData,
    _ => throw const FormatException('Situação desconhecida: verdict'),
  };
  final checkedAt = _moment(json['checkedAt'], 'checkedAt');
  if (status == ThesisStatus.noData) {
    return ThesisCheck(status: status, checkedAt: checkedAt);
  }
  return ThesisCheck(
    status: status,
    checkedAt: checkedAt,
    reason: requiredText(json['reason'], 'reason'),
    referencePeriod: _period(requiredDate(json['reference'], 'reference')),
  );
}

/// "3T26" no fim de um trimestre. O dado de um fundo é mensal e vem no primeiro
/// dia do mês: "dez/2026".
String _period(DateTime day) =>
    day.day == 1 ? CntFormat.month(day) : _quarter(day);

String _quarter(DateTime end) =>
    '${(end.month + 2) ~/ 3}T${(end.year % 100).toString().padLeft(2, '0')}';

EarningsNote earningsNoteFromJson(Object? raw) {
  final json = _object(_object(raw, 'answer')['note'], 'note');
  final changes = _texts(json['changes'], 'changes');
  if (changes.length != 3) throw const FormatException('São três mudanças');
  return EarningsNote(
    ticker: requiredText(json['ticker'], 'ticker').toUpperCase(),
    quarter: _quarter(requiredDate(json['endDate'], 'endDate')),
    generatedAt: _moment(json['generatedAt'], 'generatedAt'),
    headline: requiredText(json['headline'], 'headline'),
    changes: changes,
    attention: requiredText(json['watch'], 'watch'),
  );
}

Map<String, Object?> letterRequestJson({
  required List<InsightDigestItem> findings,
  required JourneyDigest? journey,
  required bool playful,
}) => {
  'findings': [
    for (final finding in findings)
      {
        'id': finding.id,
        'kind': finding.kind.id,
        if (finding.subject.isNotEmpty) 'subject': finding.subject,
        'otherSubject': ?finding.otherSubject,
        'metrics': finding.metrics,
      },
  ],
  'journey': ?(journey == null ? null : journeyDigestJson(journey)),
  'playful': playful,
};

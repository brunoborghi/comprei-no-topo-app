import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/utils/ai_text_rules.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';

/// Por que um texto da IA não pode aparecer.
enum AiTextIssue { empty, tooLong, money, advice, percent }

/// O tamanho de cada campo, o mesmo da API.
abstract final class AiTextLimit {
  static const letterEdge = 200,
      letterItem = 280,
      explanation = 400,
      thesisReason = 280,
      noteHeadline = 120,
      noteLine = 200;
}

/// Confere um texto da IA. Nunca corrige nem corta. [allowed] são os números
/// enviados no pedido. Nulo quando o app não os tem: a regra do percentual fica
/// só com a API, que os tinha ao escrever.
AiTextIssue? aiTextIssue(
  String text, {
  required int max,
  Iterable<num>? allowed,
}) {
  if (text.trim().isEmpty) return AiTextIssue.empty;
  if (text.length > max) return AiTextIssue.tooLong;
  if (mentionsMoney(text)) return AiTextIssue.money;
  if (mentionsAdvice(text) || _moreAdvice.hasMatch(text)) {
    return AiTextIssue.advice;
  }
  return allowed == null || _percentsWithin(text, allowed)
      ? null
      : AiTextIssue.percent;
}

/// A carta sem os itens reprovados, ou nula se ela não pode aparecer. [allowed] e
/// [sentIds] são os do pedido, e só valem para a carta escrita nele.
Letter? checkedLetter(
  Letter letter, {
  Iterable<num>? allowed,
  Set<String>? sentIds,
}) {
  bool passes(String text, int max) =>
      aiTextIssue(text, max: max, allowed: allowed) == null;
  if (!passes(letter.opening, AiTextLimit.letterEdge) ||
      !passes(letter.closing, AiTextLimit.letterEdge)) {
    return null;
  }
  final known = sentIds ?? letter.findingIds.toSet();
  final items = [
    for (final item in letter.items)
      if (known.contains(item.findingId) &&
          passes(item.text, AiTextLimit.letterItem))
        item,
  ];
  if (items.length == letter.items.length) return letter;
  // Sem item desde a origem, a carta fala só da Travessia e vale.
  if (items.isEmpty) return null;
  return Letter(
    week: letter.week,
    weekStart: letter.weekStart,
    generatedAt: letter.generatedAt,
    opening: letter.opening,
    items: List.unmodifiable(items),
    findingIds: letter.findingIds,
    closing: letter.closing,
  );
}

/// A tese com a situação. O motivo reprovado some, e a situação fica.
Thesis checkedThesis(Thesis thesis) {
  final check = thesis.check;
  final reason = check?.reason;
  if (check == null ||
      reason == null ||
      aiTextIssue(reason, max: AiTextLimit.thesisReason) == null) {
    return thesis;
  }
  return Thesis(
    ticker: thesis.ticker,
    text: thesis.text,
    version: thesis.version,
    updatedAt: thesis.updatedAt,
    check: ThesisCheck(
      status: check.status,
      checkedAt: check.checkedAt,
      referencePeriod: check.referencePeriod,
    ),
  );
}

bool earningsNotePasses(EarningsNote note) =>
    aiTextIssue(note.headline, max: AiTextLimit.noteHeadline) == null &&
    [
      ...note.changes,
      note.attention,
    ].every((text) => aiTextIssue(text, max: AiTextLimit.noteLine) == null);

/// Todos os números do pedido da carta.
Iterable<num> letterNumbers(
  Iterable<InsightDigestItem> findings,
  JourneyDigest? journey,
) => [
  for (final finding in findings) ...finding.metrics.values,
  if (journey != null) ...[
    for (final pin in journey.pins) ...[?pin.pct, ?pin.count],
    ?journey.crossing,
    ?journey.overcome,
    ?journey.streakMonths,
    ?journey.nextStepPct,
  ],
];

final _moreAdvice = aiWords(
  '$aiWordStart(?:mantenha|reduza|aumente\\s+(?:a|sua)\\s+posição|'
  'vale\\s+(?:a\\s+pena\\s+)?(?:comprar|vender))$aiWordEnd',
);

final _percent = RegExp(
  r'([\d.,]*\d)\s*(?:%|p\.\s*p\.?|p{2}(?![\p{L}\p{N}]))',
  caseSensitive: false,
  unicode: true,
);
final _thousands = RegExp(r'^\d{1,3}(?:\.\d{3})+$');
final _plain = RegExp(r'^(\d*)(?:\.(\d+))?$');

/// Cada percentual é um número enviado, com 0, 1 ou 2 casas e sem o sinal.
bool _percentsWithin(String text, Iterable<num> allowed) {
  final found = _percent.allMatches(text);
  if (found.isEmpty) return true;
  final known = {
    for (final number in allowed)
      if (number.isFinite && number.abs() < 1e12)
        for (var places = 0; places <= 2; places++)
          _roundedHundredths(number.abs().toDouble(), places),
  };
  return found.every((match) => known.contains(_readHundredths(match[1]!)));
}

/// Em centésimos inteiros, sem o erro da conta binária: 31,45 com uma casa é
/// 31,5, como na API.
int _roundedHundredths(double value, int places) {
  if (value < 1e-6) return 0;
  final parts = value.toStringAsPrecision(15).split('.');
  final decimals = (parts.length == 2 ? parts[1] : '').padRight(3, '0');
  final kept = int.parse('${parts[0]}${decimals.substring(0, places)}');
  final up = decimals.codeUnitAt(places) >= 0x35 ? 1 : 0;
  return (kept + up) * const [100, 10, 1][places];
}

/// Nulo no que não é número ou tem mais de duas casas. Em português o ponto
/// separa milhares. Fora desse formato ele é decimal, que o modelo às vezes
/// escreve.
int? _readHundredths(String raw) {
  final text = raw.contains(',') || _thousands.hasMatch(raw)
      ? raw.replaceAll('.', '').replaceAll(',', '.')
      : raw;
  final match = _plain.firstMatch(text);
  if (match == null) return null;
  final decimals = (match[2] ?? '').replaceFirst(RegExp(r'0+$'), '');
  final whole = match[1]!.replaceFirst(RegExp('^0+'), '');
  if (decimals.length > 2 || whole.length > 13) return null;
  return int.parse('${whole}0') * 10 + int.parse(decimals.padRight(2, '0'));
}

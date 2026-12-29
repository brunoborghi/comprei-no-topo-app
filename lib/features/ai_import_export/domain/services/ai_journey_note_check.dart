/// Por que a nota da Travessia foi descartada. É uma resposta inválida só da
/// nota: o boletim continua válido, e não há cota nem indisponibilidade.
enum AiJourneyNoteIssue { notText, empty, tooLong, money, advice }

/// A nota que pode ser exibida, ou o motivo do descarte. Os dois nulos: a
/// resposta não trouxe nota, como na API anterior.
typedef AiJourneyNoteCheck = ({String? note, AiJourneyNoteIssue? issue});

const maxJourneyNote = 280;

/// Confere a nota que veio na resposta do boletim. Nunca corrige nem corta: o
/// que não passa inteiro é descartado.
AiJourneyNoteCheck checkAiJourneyNote(Object? raw) {
  AiJourneyNoteCheck reject(AiJourneyNoteIssue issue) =>
      (note: null, issue: issue);
  if (raw == null) return (note: null, issue: null);
  if (raw is! String) return reject(AiJourneyNoteIssue.notText);
  final note = raw.trim();
  if (note.isEmpty) return reject(AiJourneyNoteIssue.empty);
  if (note.length > maxJourneyNote) return reject(AiJourneyNoteIssue.tooLong);
  if (_money.hasMatch(note)) return reject(AiJourneyNoteIssue.money);
  if (_advice.hasMatch(note)) return reject(AiJourneyNoteIssue.advice);
  return (note: note, issue: null);
}

RegExp _words(String pattern) =>
    RegExp(pattern, caseSensitive: false, unicode: true);

/// Início e fim de palavra, também com acento.
const _start = r'(?<![\p{L}\p{N}])', _end = r'(?![\p{L}\p{N}])';

const _numeral =
    r'(?:[\d.,]*\d|um|uma|dois|duas|três|quatro|cinco|seis|sete|oito|nove|dez|'
    'onze|doze|treze|quatorze|catorze|quinze|dezesseis|dezessete|dezoito|'
    'dezenove|vinte|trinta|quarenta|cinquenta|sessenta|setenta|oitenta|noventa|'
    'cem|cento|duzentos|trezentos|quatrocentos|quinhentos|seiscentos|'
    'setecentos|oitocentos|novecentos|mil|milhão|milhões|bilhão|bilhões|mi|bi)';

const _currency =
    '(?:real|reais|dólar|dólares|dolar|dolares|centavo|centavos|brl|usd)';

/// O cifrão reprova sozinho. O nome da moeda, só junto de um número: "ganhos
/// reais" não é dinheiro.
final _money = _words(
  r'\$'
  '|$_start$_numeral'
  r'\s*(?:de\s+)?'
  '$_currency$_end'
  '|$_start$_currency'
  r'\s*'
  '$_numeral$_end',
);

final _advice = _words(
  '$_start(?:compre|venda|recomendo|recomendamos|'
  r'deve\s+comprar|deve\s+vender|preço[\s\-\u2010-\u2015]*alvo)'
  '$_end',
);

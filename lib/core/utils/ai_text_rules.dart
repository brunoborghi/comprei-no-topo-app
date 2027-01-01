/// As expressões que reprovam um texto da IA em qualquer tela. A API usa as
/// mesmas, em `AiTextRules.cs`: uma mudança aqui pede a mesma mudança lá.
library;

/// Valor em dinheiro.
bool mentionsMoney(String text) => _money.hasMatch(text);

/// Recomendação de compra ou venda.
bool mentionsAdvice(String text) => _advice.hasMatch(text);

RegExp aiWords(String pattern) =>
    RegExp(pattern, caseSensitive: false, unicode: true);

/// Início e fim de palavra, também com acento.
const aiWordStart = r'(?<![\p{L}\p{N}])', aiWordEnd = r'(?![\p{L}\p{N}])';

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
final _money = aiWords(
  r'\$'
  '|$aiWordStart$_numeral'
  r'\s*(?:de\s+)?'
  '$_currency$aiWordEnd'
  '|$aiWordStart$_currency'
  r'\s*'
  '$_numeral$aiWordEnd',
);

final _advice = aiWords(
  '$aiWordStart(?:compre|venda|recomendo|recomendamos|'
  r'deve\s+comprar|deve\s+vender|preço[\s\-\u2010-\u2015]*alvo)'
  '$aiWordEnd',
);

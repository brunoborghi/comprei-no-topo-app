/// Códigos da B3, dos EUA e de cripto: `B3SA3`, `HGLG11`, `BRK.B`, `BTC`.
final _market = RegExp(
  r'^(?:[A-Z][A-Z0-9]{3}\d{1,2}[A-Z]?|[A-Z]{1,5}(?:[.-][A-Z]{1,3})?)$',
);

/// O nome de um título ou produto próprio é texto da pessoa e não vai à IA.
bool isMarketCode(String code) => _market.hasMatch(code.trim().toUpperCase());

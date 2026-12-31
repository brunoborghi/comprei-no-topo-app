/// O mercado que decide o ritmo de recarga de um símbolo. A regra é a da API
/// (`recargas-e-configuracao`, D1A.5).
enum MarketKind {
  b3,
  us,
  fx,
  crypto;

  /// Índices da B3 pedidos pelo código, com ou sem `^` na frente.
  static const _b3Indexes = {'BVSP', 'IBOV', 'IFIX', 'IDIV', 'SMLL'};

  // Quatro caracteres de emissor, como em B3SA3, e um ou dois de espécie.
  static final _b3Code = RegExp(r'^[A-Z][A-Z0-9]{3}\d{1,2}$');

  static MarketKind of(String symbol) {
    final code = symbol.trim().toUpperCase();
    if (code.endsWith('-USD')) return crypto;
    if (code.contains('=X') || code.endsWith('=F')) return fx;
    if (code.endsWith('.SA') ||
        _b3Indexes.contains(code.startsWith('^') ? code.substring(1) : code) ||
        _b3Code.hasMatch(code)) {
      return b3;
    }
    return us;
  }
}

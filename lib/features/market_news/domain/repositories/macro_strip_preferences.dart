/// Symbols displayed on this device, in the order selected by the user.
abstract interface class MacroStripPreferences {
  static const defaultSymbols = <String>[
    '^BVSP',
    '^GSPC',
    'USDBRL=X',
    'IFIX.SA',
    'BTC-USD',
  ];

  static List<String> normalize(Iterable<String> symbols) {
    final clean = List<String>.unmodifiable(
      symbols
          .map((symbol) => symbol.trim())
          .where((symbol) => symbol.isNotEmpty),
    );
    return clean.isEmpty ? defaultSymbols : clean;
  }

  List<String> read();
  Future<void> write(List<String> symbols);
}

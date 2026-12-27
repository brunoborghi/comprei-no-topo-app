import 'package:comprei_no_topo_app/core/error/result.dart';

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

  Future<Result<List<String>>> read();
  Future<Result<void>> write(List<String> symbols);
}

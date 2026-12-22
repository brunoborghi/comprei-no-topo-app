import 'package:shared_preferences/shared_preferences.dart';

/// Device preference for the Live Market macro strip symbols.
final class MacroStripStore {
  const MacroStripStore._();

  static const prefsKey = 'live_market_macro_strip_v1';

  static const defaultSymbols = <String>[
    '^BVSP',
    '^GSPC',
    'USDBRL=X',
    'IFIX.SA',
    'BTC-USD',
  ];

  static List<String> read(SharedPreferences prefs) {
    final stored = prefs.getStringList(prefsKey);
    if (stored == null || stored.isEmpty) return defaultSymbols;
    return stored
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }

  static Future<void> write(
    SharedPreferences prefs,
    List<String> symbols,
  ) {
    final clean = symbols
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    return prefs.setStringList(
      prefsKey,
      clean.isEmpty ? defaultSymbols : clean,
    );
  }
}

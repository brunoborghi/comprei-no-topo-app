import 'package:comprei_no_topo_app/core/preferences/device_preferences_store.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device preference for the Live Market macro strip symbols.
@lazySingleton
final class MacroStripStore {
  const MacroStripStore(this._store);

  factory MacroStripStore.fromSharedPreferences(SharedPreferences prefs) =>
      MacroStripStore(SharedPreferencesDeviceStore(prefs));

  final DevicePreferencesStore _store;

  static const prefsKey = 'live_market_macro_strip_v1';

  static const defaultSymbols = <String>[
    '^BVSP',
    '^GSPC',
    'USDBRL=X',
    'IFIX.SA',
    'BTC-USD',
  ];

  List<String> readSymbols() {
    final stored = _store.getStringList(prefsKey);
    if (stored == null || stored.isEmpty) return defaultSymbols;
    return stored
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }

  Future<void> writeSymbols(List<String> symbols) {
    final clean = symbols
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    return _store.setStringList(
      prefsKey,
      clean.isEmpty ? defaultSymbols : clean,
    );
  }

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

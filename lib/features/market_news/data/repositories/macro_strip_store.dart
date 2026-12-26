import 'package:comprei_no_topo_app/features/market_news/domain/repositories/macro_strip_preferences.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: MacroStripPreferences)
final class MacroStripStore implements MacroStripPreferences {
  const MacroStripStore(this._preferences);

  final SharedPreferences _preferences;
  static const _key = 'live_market_macro_strip_v1';

  @override
  List<String> read() {
    final value = _preferences.get(_key);
    return MacroStripPreferences.normalize(
      value is List ? value.whereType<String>() : const <String>[],
    );
  }

  @override
  Future<void> write(List<String> symbols) async {
    await _preferences.setStringList(
      _key,
      MacroStripPreferences.normalize(symbols),
    );
  }
}

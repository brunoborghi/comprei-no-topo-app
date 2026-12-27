import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/macro_strip_preferences.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: MacroStripPreferences)
final class MacroStripStore implements MacroStripPreferences {
  const MacroStripStore(this._preferences);

  final SharedPreferences _preferences;
  static const _key = 'live_market_macro_strip_v1';

  @override
  Future<Result<List<String>>> read() async {
    try {
      final value = _preferences.get(_key);
      return Success(
        MacroStripPreferences.normalize(
          value is List ? value.whereType<String>() : const <String>[],
        ),
      );
    } catch (_) {
      return const Err(
        PreferencesFailure(message: 'Falha ao ler os índices salvos.'),
      );
    }
  }

  @override
  Future<Result<void>> write(List<String> symbols) async {
    try {
      if (await _preferences.setStringList(
        _key,
        MacroStripPreferences.normalize(symbols),
      )) {
        return const Success(null);
      }
    } catch (_) {
      // The platform may throw or report false for an unsuccessful write.
    }
    return const Err(
      PreferencesFailure(message: 'Falha ao salvar os índices.'),
    );
  }
}

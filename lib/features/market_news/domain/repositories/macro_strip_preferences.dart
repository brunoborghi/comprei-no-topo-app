import 'package:comprei_no_topo_app/core/config/remote_defaults/platform_defaults.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';

/// Symbols displayed on this device, in the order selected by the user.
abstract interface class MacroStripPreferences {
  /// A faixa padrão, em um lugar só: o padrão de `RemoteSettings.defaultStrip`.
  static const defaults = PlatformDefaults.strip;

  static List<String> normalize(Iterable<String> symbols) {
    final clean = List<String>.unmodifiable(
      symbols
          .map((symbol) => symbol.trim())
          .where((symbol) => symbol.isNotEmpty),
    );
    return clean.isEmpty ? defaults : clean;
  }

  Future<Result<List<String>>> read();
  Future<Result<void>> write(List<String> symbols);
}

import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';

/// Padrões da recarga por mercado. Dona: onda 1A de `recargas-e-configuracao`.
abstract final class RefreshDefaults {
  /// As chaves que o app já usa. Fora daqui, o valor da API é ignorado.
  static const adopted = <String>{};

  static const b3 = Duration(seconds: 15);
  static const us = Duration(seconds: 15);
  static const continuous = Duration(seconds: 15);
  static const cards = Duration(seconds: 15);
  static const closed = Duration(seconds: 15);
  static const chartMin = Duration(seconds: 15);
  static const b3Hours = MarketHours.b3;
  static const usHours = MarketHours.us;
}

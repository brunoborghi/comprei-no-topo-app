import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';

/// Padrões da recarga por mercado. Dona: onda 1A de `recargas-e-configuracao`.
abstract final class RefreshDefaults {
  /// As chaves que o app já usa. Fora daqui, o valor da API é ignorado.
  static const adopted = <String>{
    'refresh.b3Seconds',
    'refresh.usSeconds',
    'refresh.continuousSeconds',
    'refresh.cardsSeconds',
    'refresh.closedSeconds',
    'refresh.chartMinSeconds',
    'session.b3.open',
    'session.b3.close',
    'session.b3.graceMinutes',
    'session.b3.extraClosedDates',
    'session.us.open',
    'session.us.close',
    'session.us.closedDates',
  };

  static const b3 = Duration(seconds: 60);
  static const us = Duration(seconds: 60);
  static const continuous = Duration(seconds: 60);
  static const cards = Duration(seconds: 300);

  /// Zero: com o mercado fechado, nenhuma recarga até a abertura.
  static const closed = Duration.zero;
  static const chartMin = Duration(seconds: 15);
  static const b3Hours = MarketHours.b3;
  static const usHours = MarketHours.us;
}

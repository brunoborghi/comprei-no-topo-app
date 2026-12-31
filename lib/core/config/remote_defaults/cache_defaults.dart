/// Prazos da guarda de leitura. Zero é sem guarda. Dona: onda 1B de
/// `recargas-e-configuracao`.
abstract final class CacheDefaults {
  /// As chaves que o app já usa. Fora daqui, o valor da API é ignorado.
  static const adopted = <String>{
    'clientCache.newsSeconds',
    'clientCache.macroSeconds',
    'clientCache.profileSeconds',
    'clientCache.historySeconds',
    'clientCache.eventsSeconds',
    'clientCache.financialsSeconds',
  };

  static const news = Duration(seconds: 300);
  static const macro = Duration(seconds: 900);
  static const profile = Duration(seconds: 600);
  static const history = Duration(seconds: 3600);
  static const events = Duration(seconds: 3600);
  static const financials = Duration(seconds: 3600);
}

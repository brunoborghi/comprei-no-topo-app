/// Prazos da guarda de leitura. Zero é sem guarda. Dona: onda 1B de
/// `recargas-e-configuracao`.
abstract final class CacheDefaults {
  /// As chaves que o app já usa. Fora daqui, o valor da API é ignorado.
  static const adopted = <String>{};

  static const news = Duration.zero;
  static const macro = Duration.zero;
  static const profile = Duration.zero;
  static const history = Duration.zero;
  static const events = Duration.zero;
  static const financials = Duration.zero;
}

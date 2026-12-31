/// Chaves, listas, limites e padrões financeiros. Dona: onda 1D de
/// `recargas-e-configuracao`.
abstract final class PlatformDefaults {
  /// As chaves que o app já usa. Fora daqui, o valor da API é ignorado.
  static const adopted = <String>{};

  static const strip = ['^BVSP', '^GSPC', 'USDBRL=X', 'IFIX.SA', 'BTC-USD'];
  static const highlights = ['^907600-USD-STRD', '^BR20', 'WIBRA.FGI', 'EWZ'];
  static const priceAlertsLimit = 100;

  static const cdiFallbackPct = 11.25;
  static const ipcaFallbackPct = 4.5;
  static const fireMonthlyIncome = 8000.0;
  static const fireWithdrawalPct = 4.0;
  static const fireContribution = 3000.0;
  static const fireRealReturnPct = 6.5;
  static const grahamFactor = 22.5;
  static const desiredDyPct = 6.0;
}

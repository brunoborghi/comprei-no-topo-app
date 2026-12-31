import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:flutter_test/flutter_test.dart';

/// Como o app lê a API: só com as chaves adotadas de verdade.
RemoteSettings _read(Map<String, Object?> values) =>
    RemoteSettings.read(values);

/// O campo, o valor da API e o que o app passa a usar.
final _keys = <String, (Object? Function(RemoteSettings), Object, Object)>{
  'lists.defaultStrip': ((s) => s.defaultStrip, ['^IXIC'], ['^IXIC']),
  'lists.highlights': ((s) => s.highlights, ['EWZ'], ['EWZ']),
  'limits.priceAlerts': ((s) => s.priceAlertsLimit, 50, 50),
  'finance.cdiFallbackPct': ((s) => s.cdiFallbackPct, 13, 13.0),
  'finance.ipcaFallbackPct': ((s) => s.ipcaFallbackPct, 5, 5.0),
  'finance.fire.monthlyIncome': ((s) => s.fireMonthlyIncome, 9000, 9000.0),
  'finance.fire.withdrawalPct': ((s) => s.fireWithdrawalPct, 3.5, 3.5),
  'finance.fire.contribution': ((s) => s.fireContribution, 0, 0.0),
  'finance.fire.realReturnPct': ((s) => s.fireRealReturnPct, 5, 5.0),
  'finance.valuation.grahamFactor': ((s) => s.grahamFactor, 20, 20.0),
  'finance.valuation.desiredDyPct': ((s) => s.desiredDyPct, 7, 7.0),
  'flags.maintenance': ((s) => s.maintenance, true, true),
  'flags.pauseImports': ((s) => s.pauseImports, true, true),
  'flags.pauseTransactions': ((s) => s.pauseTransactions, true, true),
  'flags.aiEnabled': ((s) => s.aiEnabled, false, false),
  'flags.newsEnabled': ((s) => s.newsEnabled, false, false),
  'flags.riskEnabled': ((s) => s.riskEnabled, false, false),
  'flags.fireEnabled': ((s) => s.fireEnabled, false, false),
  'flags.fundamentalsEnabled': ((s) => s.fundamentalsEnabled, false, false),
};

void main() {
  for (final MapEntry(:key, value: (field, sent, used)) in _keys.entries) {
    test('$key vale o que a API manda e, sem ela, o padrão', () {
      expect(field(_read({key: sent})), used);
      expect(field(_read(const {})), field(RemoteSettings.defaults));
    });
  }

  test('sem taxa oficial, o CDI usa a referência de 12,15%', () {
    expect(RemoteSettings.defaults.cdiFallbackPct, 12.15);
    expect(RemoteSettings.defaults.ipcaFallbackPct, 4.5);
  });
}

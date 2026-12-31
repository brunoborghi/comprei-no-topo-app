import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<int> keeps(RemoteSettings s) => [
    for (final keep in [
      s.keepNews,
      s.keepMacro,
      s.keepProfile,
      s.keepHistory,
      s.keepEvents,
      s.keepFinancials,
    ])
      keep.inSeconds,
  ];

  test('os prazos padrão da guarda de leitura', () {
    expect(keeps(RemoteSettings.defaults), [300, 900, 600, 3600, 3600, 3600]);
  });

  test('os prazos da API valem, e o inválido cai no padrão', () {
    final settings = RemoteSettings.read(const {
      'clientCache.newsSeconds': 60,
      'clientCache.macroSeconds': 61,
      'clientCache.profileSeconds': 62,
      'clientCache.historySeconds': 301,
      'clientCache.eventsSeconds': 302,
      'clientCache.financialsSeconds': 299,
    });
    expect(keeps(settings), [60, 61, 62, 301, 302, 3600]);
  });
}

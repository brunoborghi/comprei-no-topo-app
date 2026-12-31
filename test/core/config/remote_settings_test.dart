import 'package:comprei_no_topo_app/core/config/remote_defaults/platform_defaults.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/macro_strip_preferences.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/brazil_reference.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Um valor aceito e diferente do padrão, para cada chave do app.
const _changed = <String, Object?>{
  'refresh.b3Seconds': 120,
  'refresh.usSeconds': 121,
  'refresh.continuousSeconds': 122,
  'refresh.cardsSeconds': 123,
  'refresh.closedSeconds': 300,
  'refresh.chartMinSeconds': 30,
  'session.b3.open': '09:00',
  'session.b3.close': '17:55',
  'session.b3.graceMinutes': 5,
  'session.b3.extraClosedDates': ['2027-01-25'],
  'session.us.open': '09:00',
  'session.us.close': '13:00',
  'session.us.closedDates': ['2027-07-05'],
  'clientCache.newsSeconds': 60,
  'clientCache.macroSeconds': 61,
  'clientCache.profileSeconds': 62,
  'clientCache.historySeconds': 301,
  'clientCache.eventsSeconds': 302,
  'clientCache.financialsSeconds': 303,
  'lists.defaultStrip': ['^IXIC'],
  'lists.highlights': ['EWZ', 'FLBR'],
  'limits.priceAlerts': 50,
  'finance.cdiFallbackPct': 12.15,
  'finance.ipcaFallbackPct': 5,
  'finance.fire.monthlyIncome': 9000,
  'finance.fire.withdrawalPct': 3.5,
  'finance.fire.contribution': 0,
  'finance.fire.realReturnPct': 5,
  'finance.valuation.grahamFactor': 20,
  'finance.valuation.desiredDyPct': 7,
  'flags.maintenance': true,
  'flags.pauseImports': true,
  'flags.pauseTransactions': true,
  'flags.aiEnabled': false,
  'flags.newsEnabled': false,
  'flags.riskEnabled': false,
  'flags.fireEnabled': false,
  'flags.fundamentalsEnabled': false,
};

RemoteSettings _read(Map<String, Object?> values) =>
    RemoteSettings.read(values, adopted: _changed.keys.toSet());

void main() {
  test('os padrões são os valores de hoje', () {
    const s = RemoteSettings.defaults;
    const today = Duration(seconds: 15);
    expect([
      s.b3Refresh,
      s.usRefresh,
      s.continuousRefresh,
      s.cardsRefresh,
      s.closedRefresh,
      s.chartMinRefresh,
    ], everyElement(today));
    expect([
      s.keepNews,
      s.keepMacro,
      s.keepProfile,
      s.keepHistory,
      s.keepEvents,
      s.keepFinancials,
    ], everyElement(Duration.zero));
    expect((s.b3Hours, s.usHours), (MarketHours.b3, MarketHours.us));
    expect(s.priceAlertsLimit, 100);
    expect(
      (
        s.fireMonthlyIncome,
        s.fireWithdrawalPct,
        s.fireContribution,
        s.fireRealReturnPct,
      ),
      (8000, 4, 3000, 6.5),
    );
    expect((s.grahamFactor, s.desiredDyPct), (22.5, 6));
    expect([
      s.maintenance,
      s.pauseImports,
      s.pauseTransactions,
    ], everyElement(isFalse));
    expect([
      s.aiEnabled,
      s.newsEnabled,
      s.riskEnabled,
      s.fireEnabled,
      s.fundamentalsEnabled,
    ], everyElement(isTrue));
  });

  test('as listas padrão são as que as telas já mostram', () {
    expect(
      MacroStripPreferences.defaults,
      same(RemoteSettings.defaults.defaultStrip),
    );
    expect(RemoteSettings.defaults.defaultStrip, [
      for (final spec in GlobalIndexSpec.values) spec.symbol,
    ]);
    expect(RemoteSettings.defaults.highlights, [
      for (final item in BrazilReference.sections['Destaques']!) item.symbol,
    ]);
  });

  test('nenhuma chave da API vale antes da onda dona', () {
    expect(
      RemoteSettings.read({
        for (final MapEntry(:key, :value) in _changed.entries)
          if (!PlatformDefaults.adopted.contains(key)) key: value,
      }, revision: 7),
      const RemoteSettings(revision: 7),
    );
  });

  test('cada chave adotada chega ao campo dela', () {
    final s = RemoteSettings.read(
      _changed,
      revision: 3,
      adopted: _changed.keys.toSet(),
    );
    expect(
      s,
      const RemoteSettings(
        revision: 3,
        b3Refresh: Duration(seconds: 120),
        usRefresh: Duration(seconds: 121),
        continuousRefresh: Duration(seconds: 122),
        cardsRefresh: Duration(seconds: 123),
        closedRefresh: Duration(seconds: 300),
        chartMinRefresh: Duration(seconds: 30),
        b3Hours: MarketHours(
          open: Duration(hours: 9),
          close: Duration(hours: 17, minutes: 55),
          grace: Duration(minutes: 5),
          closedDates: ['2027-01-25'],
        ),
        usHours: MarketHours(
          open: Duration(hours: 9),
          close: Duration(hours: 13),
          closedDates: ['2027-07-05'],
        ),
        keepNews: Duration(seconds: 60),
        keepMacro: Duration(seconds: 61),
        keepProfile: Duration(seconds: 62),
        keepHistory: Duration(seconds: 301),
        keepEvents: Duration(seconds: 302),
        keepFinancials: Duration(seconds: 303),
        defaultStrip: ['^IXIC'],
        highlights: ['EWZ', 'FLBR'],
        priceAlertsLimit: 50,
        cdiFallbackPct: 12.15,
        ipcaFallbackPct: 5,
        fireMonthlyIncome: 9000,
        fireWithdrawalPct: 3.5,
        fireContribution: 0,
        fireRealReturnPct: 5,
        grahamFactor: 20,
        desiredDyPct: 7,
        maintenance: true,
        pauseImports: true,
        pauseTransactions: true,
        aiEnabled: false,
        newsEnabled: false,
        riskEnabled: false,
        fireEnabled: false,
        fundamentalsEnabled: false,
      ),
    );
  });

  test('uma chave adotada sozinha não solta as outras', () {
    final s = RemoteSettings.read(_changed, adopted: {'refresh.b3Seconds'});
    expect(s, const RemoteSettings(b3Refresh: Duration(seconds: 120)));
  });

  test('valor inválido vale o padrão só na chave dele', () {
    final bad = <String, List<Object?>>{
      'refresh.b3Seconds': [29, 901, '60', 60.5, null, true, double.nan],
      'refresh.closedSeconds': [-1, 1, 299, 3601],
      'clientCache.newsSeconds': [0, 59, 3601],
      'limits.priceAlerts': [9, 201],
      'finance.cdiFallbackPct': [-0.1, 40.1, '12,15', double.infinity],
      'flags.maintenance': [1, 'true', null],
      'lists.defaultStrip': [
        <String>[],
        ['PETR4', 3],
        ['petr4'],
        ['A B'],
        [for (var i = 0; i < 9; i++) 'AB$i'],
        '^BVSP',
      ],
      'session.b3.open': ['25:00', '9:00', '18:00', 10],
      'session.b3.graceMinutes': [-1, 61],
      'session.b3.extraClosedDates': [
        ['2027-02-31'],
        ['01/01/2027'],
        '2027-01-01',
      ],
    };
    for (final MapEntry(:key, value: values) in bad.entries) {
      for (final value in values) {
        expect(
          _read({key: value, 'refresh.usSeconds': 90}),
          const RemoteSettings(usRefresh: Duration(seconds: 90)),
          reason: '$key = $value',
        );
      }
    }
  });

  test('zero desliga a recarga com o mercado fechado', () {
    expect(_read({'refresh.closedSeconds': 0}).closedRefresh, Duration.zero);
  });

  test('chave desconhecida é ignorada', () {
    expect(_read({'refresh.outra': 60}), RemoteSettings.defaults);
  });
}

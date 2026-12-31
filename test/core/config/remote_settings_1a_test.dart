import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('recarga: um minuto aberto, cinco nos cartões e nenhuma fechado', () {
    const s = RemoteSettings.defaults;
    const minute = Duration(minutes: 1);
    expect(
      [s.b3Refresh, s.usRefresh, s.continuousRefresh],
      [minute, minute, minute],
    );
    expect(s.cardsRefresh, const Duration(minutes: 5));
    expect(s.closedRefresh, Duration.zero);
    expect(s.chartMinRefresh, const Duration(seconds: 15));
  });

  test('os valores da API para recarga e pregão são usados', () {
    final s = RemoteSettings.read({
      'refresh.b3Seconds': 120,
      'refresh.usSeconds': 90,
      'refresh.continuousSeconds': 30,
      'refresh.cardsSeconds': 600,
      'refresh.closedSeconds': 300,
      'refresh.chartMinSeconds': 30,
      'session.b3.open': '09:00',
      'session.b3.close': '17:00',
      'session.b3.graceMinutes': 0,
      'session.b3.extraClosedDates': ['2027-01-25'],
      'session.us.open': '10:00',
      'session.us.close': '15:00',
      'session.us.closedDates': ['2027-07-05'],
    });
    expect(
      [
        s.b3Refresh,
        s.usRefresh,
        s.continuousRefresh,
        s.cardsRefresh,
        s.closedRefresh,
        s.chartMinRefresh,
      ].map((d) => d.inSeconds),
      [120, 90, 30, 600, 300, 30],
    );
    expect(s.b3Hours.open, const Duration(hours: 9));
    expect(s.b3Hours.close, const Duration(hours: 17));
    expect(s.b3Hours.grace, Duration.zero);
    expect(s.b3Hours.closedDates, ['2027-01-25']);
    expect(s.usHours.open, const Duration(hours: 10));
    expect(s.usHours.close, const Duration(hours: 15));
    expect(s.usHours.closedDates, ['2027-07-05']);
  });

  test('B3 abaixo de 30 s volta ao padrão, sem mexer nas demais', () {
    final s = RemoteSettings.read({
      'refresh.b3Seconds': 15,
      'refresh.usSeconds': 15,
    });
    expect(s.b3Refresh, RemoteSettings.defaults.b3Refresh);
    expect(s.usRefresh, const Duration(seconds: 15));
  });
}

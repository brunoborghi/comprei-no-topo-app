import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const kinds = {
    'PETR4': MarketKind.b3,
    ' petr4 ': MarketKind.b3,
    'MXRF11': MarketKind.b3,
    'PETR4.SA': MarketKind.b3,
    'IFIX.SA': MarketKind.b3,
    'B3SA3': MarketKind.b3,
    '^BVSP': MarketKind.b3,
    'IFIX': MarketKind.b3,
    '^IFIX': MarketKind.b3,
    'SMLL': MarketKind.b3,
    'AAPL': MarketKind.us,
    'O': MarketKind.us,
    '^GSPC': MarketKind.us,
    '^BR20': MarketKind.us,
    '^907600-USD-STRD': MarketKind.us,
    'USDBRL=X': MarketKind.fx,
    'GC=F': MarketKind.fx,
    'BTC-USD': MarketKind.crypto,
  };
  for (final MapEntry(:key, :value) in kinds.entries) {
    test('$key é ${value.name}', () => expect(MarketKind.of(key), value));
  }

  group('regra de reserva', () {
    MarketSessions at(String utc) => MarketSessions.local(DateTime.parse(utc));
    MarketSession session(bool open, String next) =>
        MarketSession(open: open, nextChangeAt: DateTime.parse(next));

    test('B3 abre às 10h, fecha às 18h20 e pula o fim de semana', () {
      // Sexta, 8 de janeiro de 2027.
      expect(
        at('2027-01-08T12:59:59Z').b3,
        session(false, '2027-01-08T13:00:00Z'),
      );
      expect(
        at('2027-01-08T13:00:00Z').b3,
        session(true, '2027-01-08T21:20:00Z'),
      );
      expect(at('2027-01-08T21:10:00Z').b3.open, isTrue);
      expect(
        at('2027-01-08T21:20:00Z').b3,
        session(false, '2027-01-11T13:00:00Z'),
      );
      expect(
        at('2027-01-10T15:00:00Z').b3,
        session(false, '2027-01-11T13:00:00Z'),
      );
    });

    test('o dia da B3 é o de Brasília, não o de UTC', () {
      // Domingo 23h em Brasília já é segunda em UTC.
      expect(
        at('2027-01-11T02:00:00Z').b3,
        session(false, '2027-01-11T13:00:00Z'),
      );
    });

    test('EUA seguem o horário de verão de Nova York', () {
      expect(
        at('2027-12-06T14:00:00Z').us,
        session(false, '2027-12-06T14:30:00Z'),
      );
      expect(
        at('2027-07-06T14:00:00Z').us,
        session(true, '2027-07-06T20:00:00Z'),
      );
      // A mudança é no domingo 14 de março: a próxima abertura já usa a nova.
      expect(
        at('2027-03-12T21:00:00Z').us,
        session(false, '2027-03-15T13:30:00Z'),
      );
      // E volta no domingo 7 de novembro.
      expect(
        at('2027-11-05T20:00:00Z').us,
        session(false, '2027-11-08T14:30:00Z'),
      );
    });

    test('câmbio de segunda a sexta em UTC e cripto sempre', () {
      expect(
        at('2027-01-08T23:59:00Z').fx,
        session(true, '2027-01-09T00:00:00Z'),
      );
      expect(
        at('2027-01-09T00:00:00Z').fx,
        session(false, '2027-01-11T00:00:00Z'),
      );
      expect(
        at('2027-01-10T12:00:00Z').fx,
        session(false, '2027-01-11T00:00:00Z'),
      );
      expect(
        at('2027-01-10T12:00:00Z').crypto,
        const MarketSession(open: true),
      );
    });

    test('datas fechadas da configuração não abrem', () {
      final sessions = MarketSessions.local(
        DateTime.utc(2027, 1, 25, 15),
        b3: const MarketHours(
          open: Duration(hours: 10),
          close: Duration(hours: 18),
          closedDates: ['2027-01-25'],
        ),
      );
      expect(sessions.b3, session(false, '2027-01-26T13:00:00Z'));
      expect(sessions.us.open, isTrue);
    });
  });

  test('a próxima mudança é a mais próxima entre os mercados', () {
    final sessions = MarketSessions.local(DateTime.utc(2027, 1, 8, 13));
    expect(sessions.nextChangeAt, DateTime.utc(2027, 1, 8, 14, 30));
    expect(sessions.forSymbol('PETR4'), sessions.b3);
    expect(sessions.forSymbol('BTC-USD'), sessions.crypto);
  });

  test('estado vencido da API cede à regra local, mercado a mercado', () {
    final now = DateTime.utc(2027, 1, 8, 15);
    final holiday = MarketSession(
      open: false,
      nextChangeAt: DateTime.utc(2027, 1, 11, 13),
    );
    final known = MarketSessions(
      b3: holiday,
      us: MarketSession(open: false, nextChangeAt: now),
      fx: const MarketSession(open: true),
      crypto: const MarketSession(open: true),
    );
    final renewed = known.renewed(now);
    expect(renewed.b3, holiday);
    expect(renewed.us, MarketSessions.local(now).us);
    expect(renewed.fx, known.fx);
  });
}

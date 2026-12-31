import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_refresh.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';
import 'package:flutter_test/flutter_test.dart';

const _always = MarketSession(open: true);
const _minute = Duration(minutes: 1);

void main() {
  final start = DateTime.utc(2027, 1, 6, 12); // quarta, 9h de Brasília
  late MarketRefreshClock clock;
  setUp(() => clock = MarketRefreshClock());

  MarketSessions b3({required bool open, DateTime? until}) => MarketSessions(
    b3: MarketSession(open: open, nextChangeAt: until),
    us: _always,
    fx: _always,
    crypto: _always,
  );

  Set<MarketKind> due(
    DateTime now,
    MarketSessions sessions, {
    Map<MarketKind, Duration> intervals = const {MarketKind.b3: _minute},
    Duration closed = Duration.zero,
  }) => clock
      .plan(intervals: intervals, closed: closed, sessions: sessions, now: now)
      .due;

  DateTime? next(
    DateTime now,
    MarketSessions sessions, {
    Duration closed = Duration.zero,
  }) => clock
      .plan(
        intervals: const {MarketKind.b3: _minute},
        closed: closed,
        sessions: sessions,
        now: now,
      )
      .next;

  test('aberto: cinco leituras em cinco minutos', () {
    final open = b3(open: true);
    var reads = 0;
    for (var s = 0; s <= 300; s++) {
      reads += due(start.add(Duration(seconds: s)), open).length;
    }
    expect(reads, 5);
  });

  test('fechado com intervalo zero: espera a abertura, sem temporizador '
      'quando ela é desconhecida', () {
    final opens = start.add(const Duration(hours: 1));
    expect(next(start, b3(open: false, until: opens)), opens);
    expect(
      due(
        start.add(const Duration(minutes: 30)),
        b3(open: false, until: opens),
      ),
      isEmpty,
    );
    clock.clear();
    expect(next(start, b3(open: false)), isNull);
  });

  test('fechado com intervalo: usa o do mercado fechado', () {
    const closed = Duration(minutes: 5);
    final sessions = b3(open: false);
    expect(next(start, sessions, closed: closed), start.add(closed));
    expect(due(start.add(_minute), sessions, closed: closed), isEmpty);
    expect(due(start.add(closed), sessions, closed: closed), {MarketKind.b3});
  });

  test('abertura: uma leitura na hora e o intervalo retomado', () {
    final opens = start.add(const Duration(hours: 1));
    due(start, b3(open: false, until: opens));
    final open = b3(open: true);
    expect(due(opens, open), {MarketKind.b3});
    expect(due(opens.add(const Duration(seconds: 59)), open), isEmpty);
    expect(due(opens.add(_minute), open), {MarketKind.b3});
  });

  test('feriado informado depois da primeira leitura não lê na abertura', () {
    final opens = start.add(const Duration(hours: 1));
    final tomorrow = start.add(const Duration(days: 1));
    due(start, b3(open: false, until: opens)); // regra local
    final holiday = b3(open: false, until: tomorrow);
    expect(due(start.add(_minute), holiday), isEmpty);
    expect(due(opens, holiday), isEmpty);
    expect(next(opens, holiday), tomorrow);
  });

  test('fechamento: uma última leitura, também para quem voltou depois', () {
    final closes = start.add(const Duration(hours: 1));
    final tomorrow = start.add(const Duration(days: 1));
    due(start, b3(open: true, until: closes));
    final closed = b3(open: false, until: tomorrow);
    final back = closes.add(const Duration(hours: 3));
    expect(due(back, closed), {MarketKind.b3});
    expect(due(back.add(const Duration(hours: 2)), closed), isEmpty);
  });

  test('mercados mistos: só os abertos, cada um no seu intervalo', () {
    const intervals = {
      MarketKind.b3: Duration(minutes: 2),
      MarketKind.crypto: _minute,
    };
    final open = b3(open: true), closed = b3(open: false);
    due(start, open, intervals: intervals);
    expect(due(start.add(_minute), open, intervals: intervals), {
      MarketKind.crypto,
    });
    expect(due(start.add(_minute * 2), open, intervals: intervals), {
      MarketKind.b3,
      MarketKind.crypto,
    });
    expect(due(start.add(_minute * 4), closed, intervals: intervals), {
      MarketKind.crypto,
    });
  });

  test('a abertura junta os mercados abertos na mesma batida', () {
    const intervals = {MarketKind.b3: _minute, MarketKind.crypto: _minute};
    final opens = start.add(const Duration(seconds: 90));
    due(start, b3(open: false, until: opens), intervals: intervals);
    due(
      start.add(_minute),
      b3(open: false, until: opens),
      intervals: intervals,
    );
    final open = b3(open: true);
    expect(due(opens, open, intervals: intervals), intervals.keys.toSet());
    expect(
      due(opens.add(_minute), open, intervals: intervals),
      intervals.keys.toSet(),
    );
  });

  test('intervalo novo conta da leitura anterior', () {
    final open = b3(open: true);
    due(start, open);
    const slower = {MarketKind.b3: Duration(minutes: 2)};
    final later = start.add(const Duration(seconds: 90));
    expect(due(later, open, intervals: slower), isEmpty);
    expect(due(start.add(_minute * 2), open, intervals: slower), {
      MarketKind.b3,
    });
  });
}

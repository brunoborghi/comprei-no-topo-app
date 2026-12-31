import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:equatable/equatable.dart';

/// Horário de pregão, na hora local da bolsa.
final class MarketHours extends Equatable {
  const MarketHours({
    required this.open,
    required this.close,
    this.grace = Duration.zero,
    this.closedDates = const [],
  });

  static const b3 = MarketHours(
    open: Duration(hours: 10),
    close: Duration(hours: 18),
    grace: Duration(minutes: 20),
  );
  static const us = MarketHours(
    open: Duration(hours: 9, minutes: 30),
    close: Duration(hours: 16),
  );

  /// Contados da meia-noite.
  final Duration open, close;

  /// Tempo depois do fechamento em que o preço ainda muda.
  final Duration grace;

  /// Dias de semana sem pregão, em `yyyy-MM-dd`.
  final List<String> closedDates;

  @override
  List<Object?> get props => [open, close, grace, closedDates];
}

final class MarketSession extends Equatable {
  const MarketSession({required this.open, this.nextChangeAt});

  final bool open;

  /// Em UTC. Nulo para o mercado que não fecha.
  final DateTime? nextChangeAt;

  @override
  List<Object?> get props => [open, nextChangeAt];
}

/// O estado de cada mercado, informado pela API ou pela regra de reserva.
final class MarketSessions extends Equatable {
  const MarketSessions({
    required this.b3,
    required this.us,
    required this.fx,
    required this.crypto,
  });

  /// A regra de reserva, sem a API: dias de semana no horário de cada bolsa.
  /// Não conhece feriado além dos listados em [MarketHours.closedDates].
  factory MarketSessions.local(
    DateTime now, {
    MarketHours b3 = MarketHours.b3,
    MarketHours us = MarketHours.us,
  }) {
    final utc = now.toUtc();
    return MarketSessions(
      b3: _exchange(utc, b3, (_) => const Duration(hours: -3)),
      us: _exchange(utc, us, _newYork),
      fx: _currency(utc),
      crypto: const MarketSession(open: true),
    );
  }

  final MarketSession b3, us, fx, crypto;

  MarketSession of(MarketKind kind) => switch (kind) {
    MarketKind.b3 => b3,
    MarketKind.us => us,
    MarketKind.fx => fx,
    MarketKind.crypto => crypto,
  };

  MarketSession forSymbol(String symbol) => of(MarketKind.of(symbol));

  /// A próxima abertura ou o próximo fechamento, entre todos os mercados.
  DateTime? get nextChangeAt {
    DateTime? next;
    for (final session in [b3, us, fx, crypto]) {
      final at = session.nextChangeAt;
      if (at != null && (next == null || at.isBefore(next))) next = at;
    }
    return next;
  }

  /// Troca pela regra de reserva só o mercado cujo estado já venceu em [now].
  MarketSessions renewed(
    DateTime now, {
    MarketHours b3 = MarketHours.b3,
    MarketHours us = MarketHours.us,
  }) {
    final local = MarketSessions.local(now, b3: b3, us: us);
    MarketSession pick(MarketSession known, MarketSession reserve) {
      final at = known.nextChangeAt;
      return at == null || at.isAfter(now) ? known : reserve;
    }

    return MarketSessions(
      b3: pick(this.b3, local.b3),
      us: pick(this.us, local.us),
      fx: pick(fx, local.fx),
      crypto: pick(crypto, local.crypto),
    );
  }

  static MarketSession _exchange(
    DateTime utc,
    MarketHours hours,
    Duration Function(DateTime day) offset,
  ) {
    // O fuso muda de madrugada, num domingo: o do dia vale o dia inteiro.
    final wall = utc.add(offset(utc));
    final today = DateTime.utc(wall.year, wall.month, wall.day);
    // Até 40 datas sem pregão, mais os fins de semana entre elas.
    for (var i = 0; i < 70; i++) {
      final day = DateTime.utc(today.year, today.month, today.day + i);
      if (day.weekday >= DateTime.saturday ||
          hours.closedDates.contains(day.toIso8601String().substring(0, 10))) {
        continue;
      }
      final opens = day.add(hours.open).subtract(offset(day));
      if (utc.isBefore(opens)) {
        return MarketSession(open: false, nextChangeAt: opens);
      }
      final closes = day.add(hours.close + hours.grace).subtract(offset(day));
      if (utc.isBefore(closes)) {
        return MarketSession(open: true, nextChangeAt: closes);
      }
    }
    return const MarketSession(open: false);
  }

  /// Horário de verão do segundo domingo de março ao primeiro de novembro.
  static Duration _newYork(DateTime day) {
    DateTime sunday(int month, int nth) {
      final first = DateTime.utc(day.year, month);
      return DateTime.utc(
        day.year,
        month,
        1 + (DateTime.sunday - first.weekday) + 7 * (nth - 1),
      );
    }

    final summer =
        !day.isBefore(sunday(DateTime.march, 2)) &&
        day.isBefore(sunday(DateTime.november, 1));
    return Duration(hours: summer ? -4 : -5);
  }

  /// De segunda a sexta, em UTC.
  static MarketSession _currency(DateTime utc) {
    final open = utc.weekday < DateTime.saturday;
    final days = open
        ? DateTime.saturday - utc.weekday
        : DateTime.sunday + 1 - utc.weekday;
    return MarketSession(
      open: open,
      nextChangeAt: DateTime.utc(utc.year, utc.month, utc.day + days),
    );
  }

  @override
  List<Object?> get props => [b3, us, fx, crypto];
}

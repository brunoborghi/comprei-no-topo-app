import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';

extension MarketIntervals on RemoteSettings {
  /// O intervalo de recarga com o mercado aberto.
  Duration refreshOf(MarketKind market) => switch (market) {
    MarketKind.b3 => b3Refresh,
    MarketKind.us => usRefresh,
    MarketKind.fx || MarketKind.crypto => continuousRefresh,
  };
}

/// Quando cada mercado à vista pede nova leitura. Aberto, no intervalo dele.
/// Fechado, só na virada do pregão ou no intervalo de mercado fechado.
final class MarketRefreshClock {
  /// A última leitura e a virada de pregão que se esperava depois dela.
  final _reads = <MarketKind, ({DateTime at, DateTime? changesAt})>{};

  void clear() => _reads.clear();

  /// Os mercados que pedem leitura em [now] e a hora da próxima conferência,
  /// nula quando nada a prevê. Um mercado novo conta a partir de [now].
  /// [sessions] já vem conferido para [now].
  ({Set<MarketKind> due, DateTime? next}) plan({
    required Map<MarketKind, Duration> intervals,
    required Duration closed,
    required MarketSessions sessions,
    required DateTime now,
  }) {
    _reads.removeWhere((market, _) => !intervals.containsKey(market));
    Duration? pace(MarketKind market) => sessions.of(market).open
        ? intervals[market]
        : closed > Duration.zero
        ? closed
        : null;

    final due = <MarketKind>{};
    var changed = false;
    for (final market in intervals.keys) {
      final read = _reads[market];
      if (read == null) {
        _mark(market, sessions, now);
        continue;
      }
      final change = read.changesAt;
      if (change != null && !now.isBefore(change)) {
        // O preço de antes da virada não serve mais, mesmo se a tela só voltou
        // depois do fechamento.
        changed = true;
        due.add(market);
        continue;
      }
      // A API pode corrigir a virada prevista: um feriado, por exemplo.
      _reads[market] = (
        at: read.at,
        changesAt: sessions.of(market).nextChangeAt,
      );
      final every = pace(market);
      if (every != null && !now.isBefore(read.at.add(every))) due.add(market);
    }
    // Na virada, os abertos entram juntos e seguem na mesma batida.
    if (changed) {
      due.addAll(intervals.keys.where((market) => sessions.of(market).open));
    }
    for (final market in due) {
      _mark(market, sessions, now);
    }

    DateTime? next;
    void consider(DateTime? at) {
      if (at != null && (next == null || at.isBefore(next!))) next = at;
    }

    for (final MapEntry(key: market, value: read) in _reads.entries) {
      final every = pace(market);
      if (every != null) consider(read.at.add(every));
      consider(read.changesAt);
    }
    return (due: due, next: next);
  }

  void _mark(MarketKind market, MarketSessions sessions, DateTime now) =>
      _reads[market] = (at: now, changesAt: sessions.of(market).nextChangeAt);
}

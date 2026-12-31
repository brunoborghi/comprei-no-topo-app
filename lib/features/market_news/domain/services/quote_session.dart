import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';

/// Session label for a listed quote. The percentage itself stays the API change.
enum QuoteSession { open, closed }

final class QuoteSessionClock {
  const QuoteSessionClock._();

  /// [sessions] é o estado informado pela API. Sem ele, ou depois da virada
  /// prevista, vale a regra local de cada bolsa.
  static QuoteSession forTicker(
    String ticker,
    DateTime nowUtc, {
    MarketSessions? sessions,
  }) => forMarket(MarketKind.of(ticker), nowUtc, sessions: sessions);

  static QuoteSession forMarket(
    MarketKind market,
    DateTime nowUtc, {
    MarketSessions? sessions,
  }) {
    final known = sessions?.renewed(nowUtc) ?? MarketSessions.local(nowUtc);
    return known.of(market).open ? QuoteSession.open : QuoteSession.closed;
  }

  static String label(QuoteSession session) =>
      session == QuoteSession.open ? 'dia' : 'fech.';
}

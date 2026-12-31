import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_settings.dart';

void main() {
  // Quarta-feira, 11h de Brasília: a B3 já abriu, Nova York ainda não.
  final morning = DateTime.utc(2027, 1, 6, 14);

  test('^BVSP segue a B3, e não Nova York', () {
    expect(QuoteSessionClock.forTicker('^BVSP', morning), QuoteSession.open);
    expect(QuoteSessionClock.forTicker('^GSPC', morning), QuoteSession.closed);
    expect(QuoteSessionClock.label(QuoteSession.open), 'dia');
  });

  test('o feriado informado pela API vale sobre a regra local', () {
    final sessions = marketSessions(
      b3: MarketSession(
        open: false,
        nextChangeAt: morning.add(const Duration(days: 1)),
      ),
    );
    expect(
      QuoteSessionClock.forTicker('PETR4', morning, sessions: sessions),
      QuoteSession.closed,
    );
    expect(
      QuoteSessionClock.forMarket(
        MarketKind.crypto,
        morning,
        sessions: sessions,
      ),
      QuoteSession.open,
    );
  });
}

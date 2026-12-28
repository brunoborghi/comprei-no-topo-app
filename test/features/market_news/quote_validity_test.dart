import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_validity.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/quote_freshness.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final trade = DateTime.utc(2026, 12, 22, 13);
  final data = {
    'tradedAt': trade.toIso8601String(),
    'collectedAt': trade.toIso8601String(),
    'session': 'REGULAR',
    'operational': true,
  };
  test('janela de 24 h do negócio, fechamento e relógio incompleto', () {
    final quote = QuoteValidity.fromClock(data);
    expect(
      quote.at(trade.add(const Duration(hours: 24))),
      QuoteCondition.current,
    );
    expect(
      quote.at(trade.add(const Duration(hours: 24, milliseconds: 1))),
      QuoteCondition.expired,
    );
    expect(
      QuoteValidity.fromClock({
        ...data,
        'session': 'CLOSED',
        'operational': false,
      }).at(trade),
      QuoteCondition.closed,
    );
    expect(
      QuoteValidity.fromClock({...data, 'tradedAt': '?'}).at(trade),
      QuoteCondition.unconfirmed,
    );
    expect(
      QuoteValidity.fromClock({...data, 'operational': false}).at(trade),
      QuoteCondition.unconfirmed,
    );
    expect(QuoteValidity.fromClock(null).at(trade), QuoteCondition.unconfirmed);
    expect(
      QuoteValidity.fromClock({
        ...data,
        'tradedAt': trade.add(const Duration(seconds: 2)).toIso8601String(),
      }).at(trade),
      QuoteCondition.unconfirmed,
    );
  });
  testWidgets(
    'a cotação visível vence sem rede e o descarte cancela o próximo prazo',
    (tester) async {
      final now = clock.now().toUtc();
      Widget quote(DateTime trade) => MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: QuoteFreshness(
            QuoteValidity.fromClock({
              ...data,
              'tradedAt': trade.toIso8601String(),
              'collectedAt': now.toIso8601String(),
            }),
          ),
        ),
      );
      await tester.pumpWidget(
        quote(
          now.subtract(const Duration(hours: 23, minutes: 59, seconds: 59)),
        ),
      );
      expect(find.textContaining('Desatualizado desde'), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('Desatualizado desde'), findsOneWidget);
      await tester.pumpWidget(quote(now));
      expect(find.textContaining('Desatualizado desde'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

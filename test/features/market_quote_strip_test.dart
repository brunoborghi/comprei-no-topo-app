import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_portfolio_chips.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Carteira quebra linhas no desktop e desliza no celular', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    String? selected;
    const symbols = [
      'AMR',
      'ANT',
      'AURE3',
      'B3SA3',
      'BBAS3',
      'BBSE3',
      'BRK-B',
      'BTC-USD',
      'WEGE3',
      'VALE3',
    ];
    for (final width in [1131.0, 768.0, 767.0, 390.0]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(8),
              child: MarketQuoteStrip(
                quotes: [
                  for (final symbol in symbols)
                    (ticker: symbol, change: symbol == 'AMR' ? null : -15.2),
                ],
                selectedSymbol: 'AMR',
                nowUtc: DateTime.utc(2026, 12, 18, 23),
                onSelectSymbol: (value) => selected = value,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('—'), findsOneWidget);
      expect(find.textContaining('0,00%'), findsNothing);
      final first = find.text(symbols.first);
      final last = find.text(symbols.last);
      if (width >= 768) {
        expect(
          tester.getTopLeft(last).dy,
          greaterThan(tester.getTopLeft(first).dy),
        );
        for (final symbol in symbols) {
          expect(find.text(symbol).hitTestable(), findsOneWidget);
        }
      } else {
        expect(tester.getTopLeft(last).dy, tester.getTopLeft(first).dy);
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(-2200, 0),
        );
        await tester.pumpAndSettle();
      }
      selected = null;
      await tester.tap(last);
      await tester.pumpAndSettle();
      expect(selected, symbols.last);
      expect(tester.takeException(), isNull);
    }
  });
}

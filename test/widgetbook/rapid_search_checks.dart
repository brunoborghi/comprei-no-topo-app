import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> checkRapidClear(
  WidgetTester tester,
  Finder results,
  Finder empty,
) async {
  final field = find.byType(TextField).last;
  final clear = find.byTooltip('Limpar busca');
  for (final ms in [80, 285]) {
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    await tester.enterText(field, 'XYZ404');
    await tester.pump();
    await tester.pump(Duration(milliseconds: ms));
    final target = tester.getCenter(clear);
    if (ms == 285) {
      await tester.pump(const Duration(milliseconds: 30));
      await tester.pump();
      expect(empty, findsOneWidget);
      expect((tester.getCenter(clear) - target).distance, lessThan(1));
    }
    await tester.tapAt(target);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(clear, findsNothing);
    expect(results, findsOneWidget);
  }
}

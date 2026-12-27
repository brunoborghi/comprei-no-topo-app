import 'package:flutter_test/flutter_test.dart';

/// Tabs stay in one line, so the wanted one may start off screen.
Future<void> tapTab(WidgetTester tester, Finder tab) async {
  await tester.ensureVisible(tab);
  await tester.pump();
  await tester.tap(tab);
}

import 'package:flutter_test/flutter_test.dart';

/// Loading cues run until the data arrives, so `pumpAndSettle` never returns
/// while one is on screen. This lets route and sheet transitions finish and
/// then stops, whether or not a cue is still moving.
Future<void> pumpLoading(
  WidgetTester tester, {
  Duration limit = const Duration(seconds: 1),
}) async {
  const step = Duration(milliseconds: 50);
  await tester.pump();
  for (
    var elapsed = Duration.zero;
    elapsed < limit && tester.binding.hasScheduledFrame;
    elapsed += step
  ) {
    await tester.pump(step);
  }
}

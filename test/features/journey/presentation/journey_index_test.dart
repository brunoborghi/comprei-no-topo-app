import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_index.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/cnt_app.dart';

void main() {
  /// Quantos cards há em cada linha.
  Future<List<int>> rows(
    WidgetTester tester,
    int count, {
    required double window,
    required double width,
  }) async {
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    tester.view
      ..physicalSize = Size(window, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      cntApp(
        JourneyIndex(
          slides: [
            for (var i = 0; i < count; i++)
              CntStorySlide(
                label: 'Tela $i',
                value: '$i',
                note: '',
                spoken: '',
              ),
          ],
          index: 0,
          onChanged: (_) {},
        ),
        privacy: privacy,
        width: width,
        screen: Size(window, 1600),
      ),
    );
    final found = <double, int>{};
    for (final card in find.byType(CntCardSurface).evaluate()) {
      final top = tester.getTopLeft(find.byWidget(card.widget)).dy;
      found[top] = (found[top] ?? 0) + 1;
    }
    return found.values.toList();
  }

  testWidgets('com nove telas, as linhas dividem os cards', (tester) async {
    // Sem a barra lateral, com ela recolhida e com ela aberta.
    expect(await rows(tester, 9, window: 1440, width: 1376), [5, 4]);
    expect(await rows(tester, 9, window: 1440, width: 1300), [5, 4]);
    expect(await rows(tester, 9, window: 1440, width: 1124), [5, 4]);
    expect(await rows(tester, 9, window: 768, width: 644), [3, 3, 3]);
  });

  testWidgets('com sete, a grade aprovada não muda', (tester) async {
    expect(await rows(tester, 7, window: 1440, width: 1124), [7]);
    expect(await rows(tester, 7, window: 1200, width: 900), [5, 2]);
    expect(await rows(tester, 7, window: 768, width: 644), [4, 3]);
    expect(await rows(tester, 7, window: 390, width: 358), [2, 2, 2, 1]);
  });
}

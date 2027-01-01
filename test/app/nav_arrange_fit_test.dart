import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/nav_app.dart';

void main() {
  setUpAll(registerNavFallbacks);

  for (final size in [
    const Size(360, 740),
    navPhone,
    const Size(768, 1000),
    const Size(1200, 800),
    navDesktop,
    const Size(2560, 1300),
  ]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('cabe em ${size.width.toInt()} px a $scale, nos dois temas', (
        tester,
      ) async {
        for (final dark in [true, false]) {
          await openNav(tester, size: size, scale: scale, dark: dark);
          if (size.width < 768) {
            await openMore(tester);
            await tapOn(tester, find.text('Organizar menu'));
          } else if (size.width < 1200) {
            await tapOn(tester, navRailEntry);
          } else {
            await openNavFromSidebar(tester);
          }
          final handles = find.bySemanticsLabel(RegExp('^Mover '));
          expect(handles, findsNWidgets(16));
          for (final handle in handles.evaluate()) {
            final box = handle.size!;
            expect(box.shortestSide, greaterThanOrEqualTo(CntSize.touch));
          }
          await tester.scrollUntilVisible(
            find.text('Fixo'),
            200,
            scrollable: find
                .ancestor(of: navPanel, matching: find.byType(Scrollable))
                .first,
          );
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  }
}

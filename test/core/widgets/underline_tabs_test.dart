import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final wrap in [true, false]) {
    for (final width in [320.0, 620.0, 1400.0]) {
      testWidgets('Tabs use all available width at $width and wrap=$wrap', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var selected = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: wrap ? CntTheme.light() : CntTheme.dark(),
            home: Scaffold(
              body: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 800),
                  textScaler: TextScaler.linear(width == 320 ? 2 : 1),
                ),
                child: StatefulBuilder(
                  builder: (_, update) => CntUnderlineTabs<int>(
                    items: const [
                      (id: 0, label: 'Valuation, Checklist & IA', count: null),
                      (id: 1, label: 'Raio-X FII', count: null),
                      (id: 2, label: 'Proventos & Extrato', count: 19),
                    ],
                    selected: selected,
                    onChanged: (v) => update(() => selected = v),
                    wrap: wrap,
                  ),
                ),
              ),
            ),
          ),
        );
        final buttons = find.byType(CntPressable);
        expect(buttons, findsNWidgets(3));
        for (var i = 0; i < 3; i++) {
          expect(
            tester.getSize(buttons.at(i)).height,
            greaterThanOrEqualTo(44),
          );
        }
        if (wrap || width == 1400) {
          expect(tester.getTopLeft(buttons.first).dx, closeTo(0, 0.001));
          expect(tester.getTopRight(buttons.last).dx, closeTo(width, 0.001));
        }
        if (width == 1400) {
          for (var i = 0; i < 3; i++) {
            expect(
              tester.getSize(buttons.at(i)).width,
              closeTo(width / 3, 0.001),
            );
          }
        }
        await tester.ensureVisible(find.text('19'));
        await tester.tap(find.text('19'));
        await tester.pumpAndSettle();
        expect(selected, 2);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

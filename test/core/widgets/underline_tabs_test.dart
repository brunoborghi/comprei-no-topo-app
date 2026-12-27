import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'A aba com contador mantém a largura e o alinhamento ao mudar a seleção',
    (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, update) => CntUnderlineTabs<int>(
                items: const [
                  (id: 0, label: 'Buscar', count: null),
                  (id: 1, label: 'Alertas', count: 12),
                ],
                selected: selected,
                onChanged: (id) => update(() => selected = id),
              ),
            ),
          ),
        ),
      );
      final buttons = find.byType(CntTabButton);
      final initial = tester.getRect(buttons.last);
      final counter = tester.getRect(find.text('12'));
      Color? ink(String label) =>
          tester.widget<Text>(find.text(label)).style?.color;
      final c = tester.element(buttons.first).cnt;
      expect(ink('Buscar'), c.primary);
      expect(ink('Alertas'), c.textSecondary);
      await tester.tap(find.text('12'));
      await tester.pumpAndSettle();
      expect(ink('Buscar'), c.textSecondary);
      expect(ink('Alertas'), c.primary);
      expect(ink('12'), c.primary);
      expect(tester.getRect(buttons.last), initial);
      expect(tester.getRect(find.text('12')), counter);
      expect(tester.getRect(buttons.first).bottomRight, initial.bottomLeft);
    },
  );

  testWidgets('Quatro abas em duas linhas ficam distribuídas em pares', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: SizedBox(
            width: 150,
            child: CntUnderlineTabs<int>.labels(
              expand: true,
              items: const [
                (id: 0, label: 'A'),
                (id: 1, label: 'B'),
                (id: 2, label: 'C'),
                (id: 3, label: 'D'),
              ],
              selected: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    final tabs = find.byType(CntTabButton);
    Rect tab(int i) => tester.getRect(tabs.at(i));
    expect(tab(0).bottomLeft, tab(2).topLeft);
    expect(tab(1).bottomRight, tab(3).topRight);
    expect(tab(3).width, 75);
  });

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
                      (
                        id: 0,
                        label: 'Análise do ativo e critérios',
                        count: null,
                      ),
                      (id: 1, label: 'Indicadores', count: null),
                      (id: 2, label: 'Proventos e extrato', count: 19),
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

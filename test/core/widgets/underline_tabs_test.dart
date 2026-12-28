import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/services.dart';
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
      final count = ink('12');
      expect(ink('Buscar'), c.textPrimary);
      expect(ink('Alertas'), c.textSecondary);
      await tester.tap(find.text('12'));
      await tester.pumpAndSettle();
      expect(ink('Buscar'), c.textSecondary);
      expect(ink('Alertas'), c.textPrimary);
      expect(ink('12'), count, reason: 'A contagem é neutra');
      expect(tester.getRect(buttons.last), initial);
      expect(tester.getRect(find.text('12')), counter);
      expect(tester.getRect(buttons.first).bottomRight, initial.bottomLeft);
    },
  );

  const labels = [
    (id: 0, label: 'Renda', count: null),
    (id: 1, label: 'Bens', count: null),
    (id: 2, label: 'Rendas', count: 19),
    (id: 3, label: 'Eventos', count: null),
  ];

  Future<void> pump(
    WidgetTester tester, {
    required double width,
    double scale = 1,
    int count = 4,
    int initial = 0,
    bool expand = true,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    var selected = initial;
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, update) => CntUnderlineTabs<int>(
              items: labels.take(count).toList(),
              selected: selected,
              onChanged: (id) => update(() => selected = id),
              expand: expand,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final tabs = find.byType(CntTabButton);
  Set<double> tops(WidgetTester tester) => {
    for (final tab in tabs.evaluate())
      tester.getTopLeft(find.byWidget(tab.widget)).dy,
  };

  for (final width in [320.0, 390.0, 768.0, 1440.0]) {
    for (final expand in [true, false]) {
      testWidgets('Abas em uma linha a 100% · $width · expand=$expand', (
        tester,
      ) async {
        await pump(tester, width: width, expand: expand);
        expect(tops(tester), hasLength(1));
        expect(tester.getTopLeft(tabs.first).dx, 0);
        for (final tab in tabs.evaluate()) {
          expect(tab.size!.height, greaterThanOrEqualTo(44));
        }
        if (width >= 768) {
          expect(tester.getTopRight(tabs.last).dx, lessThan(width));
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Abas que cabem no celular ocupam a largura toda', (
    tester,
  ) async {
    await pump(tester, width: 390, count: 2);
    expect(tester.getTopLeft(tabs.first).dx, 0);
    expect(tester.getTopRight(tabs.last).dx, closeTo(390, .01));
  });

  testWidgets('A aba escolhida fica visível, na abertura e na troca', (
    tester,
  ) async {
    await pump(tester, width: 320, initial: 3);
    expect(tester.getTopRight(tabs.last).dx, closeTo(320, .01));
    await tester.tap(find.text('Rendas'));
    await tester.pumpAndSettle();
    final chosen = tester.getRect(tabs.at(2));
    expect(chosen.left, greaterThanOrEqualTo(0));
    expect(chosen.right, lessThanOrEqualTo(320));
  });

  testWidgets('O teclado leva a aba fora da tela para a área visível', (
    tester,
  ) async {
    await pump(tester, width: 320);
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tester.widget<CntTabButton>(tabs.last).selected, isTrue);
    expect(tester.getRect(tabs.last).right, lessThanOrEqualTo(320.01));
  });

  testWidgets('Rolar as abas não move a página', (tester) async {
    tester.view.physicalSize = const Size(320, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final page = ScrollController();
    addTearDown(page.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            controller: page,
            child: Column(
              children: [
                const SizedBox(height: 600),
                CntUnderlineTabs<int>(
                  items: labels,
                  selected: 3,
                  onChanged: (_) {},
                ),
                const SizedBox(height: 600),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(page.offset, 0);
  });

  testWidgets('Texto ampliado quebra em linhas e mostra todas as abas', (
    tester,
  ) async {
    await pump(tester, width: 320, scale: 2);
    expect(tops(tester).length, greaterThan(1));
    for (final tab in tabs.evaluate()) {
      final rect = tester.getRect(find.byWidget(tab.widget));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(320.01));
    }
    expect(tester.takeException(), isNull);
  });
}

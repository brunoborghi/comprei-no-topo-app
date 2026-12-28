import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const _entries = <CntMenuEntry<String>>[
  CntMenuGroup('Posição'),
  CntMenuItem(value: 'edit', label: 'Editar', shortcut: 'E'),
  CntMenuItem(value: 'pin', label: 'Fixar', checked: true),
  CntMenuItem(value: 'move', label: 'Mover', enabled: false),
  CntMenuDivider(),
  CntMenuItem(
    value: 'delete',
    label: 'Excluir',
    icon: LucideIcons.trash2,
    destructive: true,
  ),
];

void main() {
  Future<void> show(
    WidgetTester tester,
    ValueChanged<String> onSelected, {
    Alignment at = Alignment.topLeft,
    Size size = const Size(400, 600),
    double scale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: Align(
              alignment: at,
              child: CntActionMenu<String>(
                label: 'Mais ações',
                entries: _entries,
                onSelected: onSelected,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? focused() {
    final context = FocusManager.instance.primaryFocus?.context;
    String? text;
    void visit(Element element) {
      if (text == null && element.widget is Text) {
        text = (element.widget as Text).data;
      }
      element.visitChildren(visit);
    }

    context?.visitChildElements(visit);
    return text;
  }

  testWidgets('Setas, Home, End, letra, Enter e Esc', (tester) async {
    final chosen = <String>[];
    await show(tester, chosen.add);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    final trigger = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(focused(), 'Fixar', reason: 'Abre na linha marcada');
    for (final (key, label) in [
      (LogicalKeyboardKey.arrowDown, 'Excluir'),
      (LogicalKeyboardKey.arrowDown, 'Editar'),
      (LogicalKeyboardKey.arrowUp, 'Excluir'),
      (LogicalKeyboardKey.home, 'Editar'),
      (LogicalKeyboardKey.end, 'Excluir'),
      (LogicalKeyboardKey.keyF, 'Fixar'),
      (LogicalKeyboardKey.keyE, 'Excluir'),
      (LogicalKeyboardKey.keyE, 'Editar'),
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(focused(), label, reason: '$key');
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Editar'), findsNothing);
    expect(chosen, isEmpty);
    expect(FocusManager.instance.primaryFocus, trigger);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, ['delete']);
    expect(FocusManager.instance.primaryFocus, trigger);
  });

  testWidgets('Linha desabilitada não fecha e as marcas chegam ao leitor', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final chosen = <String>[];
    await show(tester, chosen.add);
    await tester.tap(find.byTooltip('Mais ações'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mover'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Mover'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Fixar')),
      isSemantics(label: 'Fixar', hasCheckedState: true, isChecked: true),
    );
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(chosen, ['edit']);
    handle.dispose();
  });

  for (final (at, size, scale) in [
    (Alignment.bottomRight, const Size(400, 600), 1.0),
    (Alignment.centerRight, const Size(320, 360), 2.0),
  ]) {
    testWidgets('Cabe na janela a partir de $at, texto $scale', (tester) async {
      await show(tester, (_) {}, at: at, size: size, scale: scale);
      await tester.tap(find.byTooltip('Mais ações'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final panel = tester.getRect(
        find
            .ancestor(
              of: find.text('Editar'),
              matching: find.byType(ScaleTransition),
            )
            // O primeiro é a pressão da própria linha.
            .at(1),
      );
      expect(panel.left, greaterThanOrEqualTo(8));
      expect(panel.right, lessThanOrEqualTo(size.width - 8));
      expect(panel.top, greaterThanOrEqualTo(8));
      expect(panel.bottom, lessThanOrEqualTo(size.height - 8));
      expect(panel.width, inInclusiveRange(200, 320));
    });
  }
}

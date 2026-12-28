import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_data_grid.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final rows = [for (var i = 0; i < 250; i++) i];
  var built = 0;
  List<CntGridColumn<int>> columns(int count) => [
    for (var i = 0; i < count; i++)
      CntGridColumn(
        id: 'c$i',
        label: 'Coluna $i',
        width: 120,
        cell: (_, row) {
          built++;
          return Text('$row');
        },
        spoken: (row) => '$row',
      ),
  ];

  Future<ValueNotifier<String?>> pump(
    WidgetTester tester, {
    double width = 700,
    int count = 7,
    ValueChanged<int>? onOpen,
    ValueChanged<String?>? onSort,
  }) async {
    tester.view
      ..physicalSize = Size(width, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final active = ValueNotifier<String?>(null);
    addTearDown(active.dispose);
    final shown = columns(count);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: CntDataGrid<int>(
            label: 'Linhas',
            rows: rows,
            rowId: (row) => '$row',
            leadingLabel: 'Ativo',
            leading: (_, row) => Text('Ativo $row'),
            leadingSpoken: (row) => 'Ativo $row',
            columns: shown,
            active: active,
            autofocus: true,
            onSort: onSort ?? (_) {},
            onOpen: onOpen ?? (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    return active;
  }

  testWidgets('mostra o que cabe, com a última sempre, e diz o que falta', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Coluna 0'), findsOneWidget);
    expect(find.text('Coluna 6'), findsOneWidget);
    expect(find.text('Coluna 5'), findsNothing);
    expect(find.text('Mais 3 colunas'), findsOneWidget);
    await pump(tester, width: 1400);
    expect(find.textContaining('Mais '), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ponteiro e setas não reconstroem células', (tester) async {
    final active = await pump(tester);
    built = 0;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(300, 200));
    await tester.pump();
    await mouse.moveTo(const Offset(340, 260));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(active.value, '1');
    expect(built, 0);
  });

  testWidgets('só monta o que se vê, e as setas trazem a linha', (
    tester,
  ) async {
    final active = await pump(tester);
    expect(find.text('Ativo 60'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(active.value, '249');
    expect(find.text('Ativo 249').hitTestable(), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(find.text('Ativo 0').hitTestable(), findsOneWidget);
  });

  testWidgets('o clique acerta a linha com a lista rolada', (tester) async {
    int? opened;
    await pump(tester, onOpen: (row) => opened = row);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pump();
    final target = find.text('Ativo 20');
    await tester.tap(target);
    expect(opened, 20);
  });

  testWidgets('ordenar avisa a coluna, e nula é a do ativo', (tester) async {
    final asked = <String?>[];
    await pump(tester, onSort: asked.add);
    await tester.tap(find.text('Coluna 1'));
    await tester.tap(find.text('Ativo'));
    expect(asked, ['c1', null]);
  });
}

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Block extends StatefulWidget {
  const _Block(this.name);
  final String name;

  @override
  State<_Block> createState() => _BlockState();
}

class _BlockState extends State<_Block> {
  static int mounts = 0;

  @override
  void initState() {
    super.initState();
    mounts++;
  }

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 80, child: TextField(key: ValueKey(widget.name)));
}

void main() {
  Future<void> show(
    WidgetTester tester, {
    required double width,
    int count = 5,
    double scale = 1,
    int? maxColumns,
    bool fillLastRow = false,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQueryData(
            size: Size(width, 900),
            textScaler: TextScaler.linear(scale),
          ),
          child: child!,
        ),
        home: Material(
          child: SingleChildScrollView(
            child: CntFlowGrid(
              minItemWidth: 300,
              maxColumns: maxColumns,
              fillLastRow: fillLastRow,
              children: [for (var i = 0; i < count; i++) _Block('b$i')],
            ),
          ),
        ),
      ),
    );
  }

  Rect at(WidgetTester tester, int i) =>
      tester.getRect(find.byKey(ValueKey('b$i')));

  testWidgets('As colunas seguem a área, o limite e o tamanho do texto', (
    tester,
  ) async {
    for (final (width, scale, limit, columns) in [
      (623.0, 1.0, null, 1),
      (624.0, 1.0, null, 2),
      (948.0, 1.0, null, 3),
      (948.0, 1.0, 2, 2),
      (948.0, 2.0, null, 1),
      (1224.0, 2.0, null, 2),
    ]) {
      await show(tester, width: width, scale: scale, maxColumns: limit);
      final top = at(tester, 0).top;
      expect(
        [for (var i = 0; i < 5; i++) at(tester, i).top].where((y) => y == top),
        hasLength(columns),
        reason: '$width, texto $scale, limite $limit',
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('A sobra guarda a coluna ou divide a linha', (tester) async {
    await show(tester, width: 948);
    expect(at(tester, 3).width, at(tester, 0).width);
    expect(at(tester, 4).left, at(tester, 1).left);
    await show(tester, width: 948, fillLastRow: true);
    expect(at(tester, 4).right, 948);
    expect(at(tester, 3).width, greaterThan(at(tester, 0).width));
  });

  testWidgets('Mudar de coluna não remonta nem apaga o que foi escrito', (
    tester,
  ) async {
    _BlockState.mounts = 0;
    await show(tester, width: 948);
    await tester.enterText(find.byKey(const ValueKey('b2')), 'PETR4');
    for (final width in [640.0, 390.0, 1600.0, 948.0]) {
      await show(tester, width: width);
      expect(find.text('PETR4'), findsOneWidget);
    }
    expect(_BlockState.mounts, 5);
    await show(tester, width: 948, count: 0);
    expect(find.byType(_Block), findsNothing);
  });
}

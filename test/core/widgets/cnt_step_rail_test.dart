import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_rail.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const steps = [
    CntRailStep('Proventos', CntStepState.done),
    CntRailStep('Aporte', CntStepState.done),
    CntRailStep('Alocação', CntStepState.current),
    CntRailStep('Imposto', CntStepState.pending),
  ];

  Future<void> show(
    WidgetTester tester, {
    double width = 390,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 900),
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: const Scaffold(body: CntStepRail(steps: steps)),
        ),
      ),
    );
  }

  testWidgets('Cada passo diz posição, rótulo e situação', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester);
    for (final label in [
      'Passo 1 de 4: Proventos, concluído',
      'Passo 2 de 4: Aporte, concluído',
      'Passo 3 de 4: Alocação, atual',
      'Passo 4 de 4: Imposto, pendente',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    handle.dispose();
  });

  testWidgets('Rótulos não se sobrepõem nem estouram', (tester) async {
    for (final (width, scale) in [
      (320.0, 1.0),
      (390.0, 1.0),
      (390.0, 2.0),
      (1200.0, 1.0),
    ]) {
      await show(tester, width: width, scale: scale);
      expect(tester.takeException(), isNull);
      final boxes = [
        for (final step in steps) tester.getRect(find.text(step.label)),
      ];
      for (var i = 1; i < boxes.length; i++) {
        expect(boxes[i].overlaps(boxes[i - 1]), isFalse);
      }
      // Na horizontal; com texto a 200% no celular, na vertical.
      expect(boxes.last.left > boxes.first.left, scale == 1);
    }
  });

  testWidgets('Concluído é cheio no acento; os outros são vazados', (
    tester,
  ) async {
    await show(tester);
    Color? fill(String number) {
      final box = tester.widget<Container>(
        find.ancestor(of: find.text(number), matching: find.byType(Container)),
      );
      return (box.decoration! as BoxDecoration).color;
    }

    final c = tester.element(find.byType(CntStepRail)).cnt;
    expect(fill('1'), c.primary);
    expect(fill('3'), isNull);
    expect(fill('4'), isNull);
  });
}

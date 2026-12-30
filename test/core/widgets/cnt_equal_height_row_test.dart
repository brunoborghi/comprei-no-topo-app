import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Um bloco de altura própria dentro de uma coluna, como o conteúdo de um card.
Widget _block(String name, ValueNotifier<double> height) => Column(
  key: ValueKey(name),
  children: [
    ValueListenableBuilder(
      valueListenable: height,
      builder: (_, value, _) => SizedBox(height: value, width: 10),
    ),
  ],
);

void main() {
  Future<(ValueNotifier<double>, ValueNotifier<double>)> show(
    WidgetTester tester,
  ) async {
    final short = ValueNotifier(100.0), tall = ValueNotifier(300.0);
    addTearDown(short.dispose);
    addTearDown(tall.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          child: CntEqualHeightRow(
            children: [_block('baixo', short), _block('alto', tall)],
          ),
        ),
      ),
    );
    return (short, tall);
  }

  void expectHeight(WidgetTester tester, double height) {
    expect(tester.takeException(), isNull);
    final same = closeTo(height, .001);
    for (final name in ['baixo', 'alto']) {
      expect(tester.getSize(find.byKey(ValueKey(name))).height, same);
    }
    expect(tester.getSize(find.byType(CntEqualHeightRow)).height, same);
  }

  testWidgets('o filho esticado que cresce leva a linha com ele', (
    tester,
  ) async {
    final (short, _) = await show(tester);
    expectHeight(tester, 300);
    short.value = 500;
    await tester.pump();
    expectHeight(tester, 500);
    // E volta quando ele encolhe.
    short.value = 100;
    await tester.pump();
    expectHeight(tester, 300);
  });

  testWidgets(
    'o filho esticado que muda sem passar do maior não muda a linha',
    (tester) async {
      final (short, _) = await show(tester);
      short.value = 200;
      await tester.pump();
      expectHeight(tester, 300);
    },
  );

  testWidgets('o maior que encolhe devolve a altura', (tester) async {
    final (_, tall) = await show(tester);
    tall.value = 150;
    await tester.pump();
    expectHeight(tester, 150);
    tall.value = 40;
    await tester.pump();
    expectHeight(tester, 100);
  });

  // Uma linha de tabela: a pilha descarta a altura mínima, e só a máxima diz ao
  // conteúdo onde é o meio.
  testWidgets('o filho esticado centraliza o conteúdo na altura da linha', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          child: CntEqualHeightRow(
            children: [
              Stack(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      key: ValueKey('meio'),
                      width: 10,
                      height: 20,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 66),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.getCenter(find.byKey(const ValueKey('meio'))).dy,
      closeTo(33, .001),
    );
  });
}

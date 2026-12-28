import 'dart:ui' show Tristate;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

const _items = [
  (id: 0, label: 'Resumo'),
  (id: 1, label: 'Proventos'),
  (id: 2, label: 'Eventos'),
];

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  /// Abas ou controle segmentado, com a opção 1 desabilitada.
  Widget tabs(bool underline, List<int> changes, {bool still = false}) {
    var selected = 0;
    return cntApp(
      StatefulBuilder(
        builder: (context, update) {
          void change(int id) {
            changes.add(id);
            update(() => selected = id);
          }

          return Align(
            alignment: Alignment.topLeft,
            child: underline
                ? CntUnderlineTabs<int>.labels(
                    items: _items,
                    selected: selected,
                    onChanged: change,
                    disabled: const {1},
                  )
                : CntSegmentedTabs<int>(
                    items: _items,
                    selected: selected,
                    onChanged: change,
                    disabled: const {1},
                  ),
          );
        },
      ),
      privacy: privacy,
      still: still,
    );
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  bool focused(String label) {
    final target = find.text(label).evaluate().single;
    var found = false;
    target.visitAncestorElements((e) {
      found = FocusManager.instance.primaryFocus?.context == e;
      return !found;
    });
    return found;
  }

  for (final underline in [true, false]) {
    final name = underline ? 'Abas' : 'Segmentado';

    testWidgets('$name: setas pulam a desabilitada e Enter escolhe', (
      tester,
    ) async {
      final changes = <int>[];
      await tester.pumpWidget(tabs(underline, changes));
      await tester.tap(find.text('Proventos'));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      await key(tester, LogicalKeyboardKey.tab);
      expect(focused('Resumo'), isTrue);
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(focused('Eventos'), isTrue);
      expect(changes, isEmpty, reason: 'A seta só move o foco');
      await key(tester, LogicalKeyboardKey.enter);
      expect(changes, [2]);
      await key(tester, LogicalKeyboardKey.home);
      expect(focused('Resumo'), isTrue);
      await key(tester, LogicalKeyboardKey.end);
      expect(focused('Eventos'), isTrue);
    });

    testWidgets('$name: o leitor de tela sabe a escolhida e a desabilitada', (
      tester,
    ) async {
      await tester.pumpWidget(tabs(underline, []));
      final chosen = tester.getSemantics(find.text('Resumo')).flagsCollection;
      expect((chosen.isButton, chosen.isSelected), (true, Tristate.isTrue));
      final off = tester.getSemantics(find.text('Proventos')).flagsCollection;
      expect(off.isEnabled, Tristate.isFalse);
    });

    testWidgets('$name: a marca desliza, e não com movimento reduzido', (
      tester,
    ) async {
      for (final still in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(tabs(underline, [], still: still));
        await tester.tap(find.text('Eventos'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        expect(tester.hasRunningAnimations, !still);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('A troca de lista não perde o foco nem quebra as chaves', (
    tester,
  ) async {
    for (final count in [3, 1, 2]) {
      await tester.pumpWidget(
        cntApp(
          CntUnderlineTabs<int>.labels(
            items: _items.take(count).toList(),
            selected: 0,
            onChanged: (_) {},
          ),
          privacy: privacy,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(CntTabButton), findsNWidgets(count));
    }
  });

  testWidgets('A trilha recolhe o meio e o menu volta ao nível certo', (
    tester,
  ) async {
    final visited = <int>[];
    Widget trail(double width, {double scale = 1}) => cntApp(
      Align(
        alignment: Alignment.topLeft,
        child: CntBreadcrumbs(
          path: const [
            'Carteira',
            'Meus ativos',
            'Fundos imobiliários',
            'Fundo Horizonte Logística',
          ],
          onNavigate: visited.add,
        ),
      ),
      privacy: privacy,
      width: width,
      scale: scale,
    );
    await tester.pumpWidget(trail(900));
    expect(find.byTooltip('Níveis intermediários'), findsNothing);
    expect(
      tester
          .getSemantics(find.text('Fundo Horizonte Logística'))
          .flagsCollection
          .isHeader,
      isTrue,
    );
    await tester.tap(find.text('Meus ativos'));
    for (final (width, scale) in [(390.0, 1.0), (320.0, 2.0)]) {
      await tester.pumpWidget(trail(width, scale: scale));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Meus ativos'), findsNothing);
    }
    await tester.tap(find.byTooltip('Níveis intermediários'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fundos imobiliários'));
    await tester.pumpAndSettle();
    expect(visited, [1, 2]);
  });

  testWidgets('O passo diz número, estado e título, e cabe ampliado', (
    tester,
  ) async {
    await tester.pumpWidget(
      cntApp(
        const SingleChildScrollView(
          child: Column(
            children: [
              CntStepHeading(
                number: 1,
                title: 'Confira as operações',
                state: CntStepState.done,
                summary: '12 vendas',
              ),
              CntStepHeading(
                number: 10,
                title: 'Gere o DARF',
                state: CntStepState.current,
                last: true,
                child: Text('Código 6015'),
              ),
            ],
          ),
        ),
        privacy: privacy,
        width: 320,
        scale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      find.bySemanticsLabel('Passo 1, feito. Confira as operações'),
      findsOneWidget,
    );
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Passo 10, atual. Gere o DARF'))
          .flagsCollection
          .isHeader,
      isTrue,
    );
    expect(find.text('Código 6015'), findsOneWidget);
  });
}

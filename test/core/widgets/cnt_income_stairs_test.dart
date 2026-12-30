import 'dart:io';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_income_stairs.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// [covered] degraus cobertos, o próximo e os distantes.
List<CntIncomeStair> _steps(int count, int covered, {String? label}) => [
  for (var i = 0; i < count; i++)
    CntIncomeStair(
      label: label ?? 'Degrau ${i + 1}',
      value: 'R\$ ${i + 1}00,00',
      status: i < covered ? 'Coberto · mar 2024' : '${91 - i}%',
      state: i < covered
          ? CntIncomeStairState.covered
          : i == covered
          ? CntIncomeStairState.next
          : CntIncomeStairState.distant,
      height: count == 1 ? 0 : i / (count - 1),
    ),
];

Future<void> _pump(
  WidgetTester tester,
  List<CntIncomeStair> steps, {
  required int lastCovered,
  double climb = .5,
  double width = 1200,
  double scale = 1,
  bool masked = false,
  bool still = true,
  bool entrance = true,
}) {
  tester.view.physicalSize = Size(width, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      theme: CntTheme.dark(),
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 1600),
          textScaler: TextScaler.linear(scale),
          disableAnimations: still,
        ),
        child: Material(
          child: Align(
            alignment: Alignment.topLeft,
            child: CntIncomeStairs(
              steps: steps,
              lastCovered: lastCovered,
              climb: climb,
              here: masked
                  ? r'Você está aqui · R$ •••••'
                  : r'Você está aqui · R$ 227,50',
              masked: masked,
              entrance: entrance,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Rótulos do leitor de tela, na ordem de leitura.
List<String> _spoken(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    if (node.label.isNotEmpty) node.label,
];

final _scroll = find.byType(SingleChildScrollView);
final _here = find.textContaining('Você está aqui', findRichText: true);

void main() {
  test('Só as curvas do sistema', () {
    final source = File('lib/core/widgets/charts/cnt_income_stairs.dart')
        .readAsStringSync();
    expect(source, isNot(contains('Curves.')));
  });

  testWidgets('Resumo e degraus em ordem, com situação e valor', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _steps(4, 2), lastCovered: 1);
    expect(
      find.bySemanticsLabel(
        'Escada da renda: 4 degraus. 2 cobertos. próximo: Degrau 3, 89%. '
        r'Você está aqui · R$ 227,50',
      ),
      findsOneWidget,
    );
    expect(_spoken(tester).where((label) => label.startsWith('Degrau')), [
      r'Degrau 1, Coberto · mar 2024, R$ 100,00 por mês',
      r'Degrau 2, Coberto · mar 2024, R$ 200,00 por mês',
      r'Degrau 3, 89%, R$ 300,00 por mês',
      r'Degrau 4, 88%, R$ 400,00 por mês',
    ]);
    handle.dispose();
  });

  testWidgets('Valores ocultos: nem a tela nem o leitor dizem reais', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _steps(4, 2), lastCovered: 1, masked: true);
    final spoken = _spoken(tester).join('\n');
    expect(spoken, isNot(contains(r'R$')));
    expect(spoken, isNot(contains('•')));
    expect(spoken, contains('Degrau 3, 89%, $maskedValueLabel'));
    expect(spoken, contains('Você está aqui · $maskedValueLabel'));
    expect(find.textContaining('00,00', findRichText: true), findsNothing);
    expect(find.text('89%'), findsOneWidget);
    handle.dispose();
  });

  for (final (width, scale) in [(390.0, 1.0), (390.0, 2.0), (1200.0, 2.0)]) {
    for (final (name, count, covered) in [
      ('nenhum coberto', 5, 0),
      ('entre dois', 7, 2),
      ('todos cobertos', 5, 5),
      ('um degrau', 1, 0),
      ('doze degraus', 12, 6),
    ]) {
      testWidgets('$name cabe em $width, texto $scale', (tester) async {
        await _pump(
          tester,
          _steps(
            count,
            covered,
            label: 'Mensalidade da escola de música da Clara',
          ),
          lastCovered: covered - 1,
          width: width,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        final box = tester.getRect(
          find
              .descendant(
                of: find.byType(CntIncomeStairs),
                matching: find.byType(Stack),
              )
              .first,
        );
        final labels = [
          for (final element in find.textContaining('Mensalidade').evaluate())
            tester.getRect(find.byWidget(element.widget)),
        ];
        expect(labels, hasLength(count));
        for (final (i, rect) in labels.indexed) {
          expect(box.contains(rect.topLeft), isTrue);
          if (i > 0) expect(rect.left, greaterThan(labels[i - 1].right));
        }
        for (final text
            in find
                .descendant(
                  of: find.byType(CntIncomeStairs),
                  matching: find.byType(RichText),
                )
                .evaluate()) {
          final rect = tester.getRect(find.byWidget(text.widget));
          expect(rect.top, greaterThanOrEqualTo(box.top));
          expect(rect.bottom, lessThanOrEqualTo(box.bottom));
        }
        // O texto do ponto não encosta em nenhum rótulo.
        final here = tester.getRect(_here);
        expect(here.right, lessThanOrEqualTo(box.right));
        expect(labels.any((rect) => rect.overlaps(here)), isFalse);
      });
    }
  }

  for (final (width, scale) in [(1200.0, 1.0), (800.0, 1.0), (1200.0, 1.5)]) {
    testWidgets('Situação em uma linha em $width, texto $scale', (
      tester,
    ) async {
      await _pump(
        tester,
        _steps(7, 2),
        lastCovered: 1,
        width: width,
        scale: scale,
      );
      final covered = find.textContaining('Coberto');
      expect(covered, findsNWidgets(2));
      final line = tester.getSize(find.text('89%')).height;
      for (final status in covered.evaluate()) {
        expect(status.size!.height, line);
      }
    });
  }

  testWidgets('Rola só quando precisa e começa no ponto atual', (tester) async {
    await _pump(tester, _steps(8, 5), lastCovered: 4, width: 1400);
    expect(_scroll, findsNothing);
    // As situações não cabem em uma linha: rola em vez de quebrar.
    await _pump(tester, _steps(8, 5), lastCovered: 4, width: 1000);
    expect(_scroll, findsOneWidget);
    await _pump(tester, _steps(9, 5), lastCovered: 4, width: 1400);
    expect(_scroll, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, _steps(8, 5), lastCovered: 4, width: 390);
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    expect(position.pixels, greaterThan(0));
    final here = tester.getRect(_here);
    expect(here.left, greaterThan(0));
    expect(here.right, lessThan(390));
  });

  testWidgets('Com movimento reduzido nada anima', (tester) async {
    await _pump(tester, _steps(7, 2), lastCovered: 1);
    expect(tester.hasRunningAnimations, isFalse);
    for (final fade in tester.widgetList<FadeTransition>(
      find.descendant(
        of: find.byType(CntIncomeStairs),
        matching: find.byType(FadeTransition),
      ),
    )) {
      expect(fade.opacity.value, 1);
    }
  });

  testWidgets('A entrada acontece uma vez e só o ponto continua', (
    tester,
  ) async {
    double shown() => tester
        .widget<FadeTransition>(
          find.ancestor(of: _here, matching: find.byType(FadeTransition)).first,
        )
        .opacity
        .value;
    await _pump(tester, _steps(7, 2), lastCovered: 1, still: false);
    expect(shown(), 0);
    await tester.pump();
    await tester.pump(CntMotion.regular.deliberate);
    expect(shown(), 1);
    // Dado novo não repete a entrada, e o pulso segue.
    await _pump(tester, _steps(7, 3), lastCovered: 2, still: false);
    await tester.pump();
    expect(shown(), 1);
    expect(tester.hasRunningAnimations, isTrue);
    // Sem a entrada, a escada já nasce pronta.
    await tester.pumpWidget(const SizedBox());
    await _pump(
      tester,
      _steps(7, 2),
      lastCovered: 1,
      still: false,
      entrance: false,
    );
    expect(shown(), 1);
  });
}

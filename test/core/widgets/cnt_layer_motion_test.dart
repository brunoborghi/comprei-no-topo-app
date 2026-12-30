import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_calendar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_combobox.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_route.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Movimento de rotas e camadas, conforme `padroes.md` 5.2. A preferência de
/// movimento reduzido entra só pelo `MediaQuery`, como a do app.
void main() {
  const base = Duration(milliseconds: 220), fast = Duration(milliseconds: 140);
  const tick = Duration(milliseconds: 1);

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    bool reduced = false,
    Size size = const Size(1200, 800),
  }) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        builder: (context, page) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: page!,
        ),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  Widget opener(void Function(BuildContext context) open) => Builder(
    builder: (context) =>
        CntButton(label: 'Abrir', onPressed: () => open(context)),
  );

  /// Opacidade e escala da camada mais próxima em volta de [child].
  (double, double) grown(WidgetTester tester, Finder child) => (
    tester
        .widget<FadeTransition>(
          find.ancestor(of: child, matching: find.byType(FadeTransition)).first,
        )
        .opacity
        .value,
    tester
        .widget<ScaleTransition>(
          find
              .ancestor(of: child, matching: find.byType(ScaleTransition))
              .first,
        )
        .scale
        .value,
  );

  /// No meio da entrada de [child].
  void expectGrowing(WidgetTester tester, Finder child) {
    final (opacity, scale) = grown(tester, child);
    final part = CntMotion.enter.transform(.5);
    expect(opacity, moreOrLessEquals(part, epsilon: .02));
    expect(scale, moreOrLessEquals(.96 + .04 * part, epsilon: .001));
  }

  group('Página empilhada', () {
    Future<Animation<double>> push(
      WidgetTester tester, {
      required bool reduced,
    }) async {
      final page = CntPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Raio-X')),
      );
      await show(
        tester,
        opener((context) => Navigator.of(context).push(page)),
        reduced: reduced,
      );
      await tester.tap(find.text('Abrir'));
      await tester.pump();
      return page.animation!;
    }

    testWidgets('Usa a transição da plataforma', (tester) async {
      final motion = await push(tester, reduced: false);
      expect(motion.value, lessThan(1));
      await tester.pump(const Duration(milliseconds: 50));
      expect(motion.value, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(motion.value, 1);
    });

    testWidgets('Entra e sai na hora com movimento reduzido', (tester) async {
      final motion = await push(tester, reduced: true);
      expect(motion.value, 1);
      expect(find.text('Raio-X'), findsOneWidget);
      Navigator.of(tester.element(find.text('Raio-X'))).pop();
      await tester.pump();
      await tester.pump(tick);
      expect(find.text('Raio-X'), findsNothing);
      expect(find.text('Abrir'), findsOneWidget);
    });
  });

  group('Tooltip', () {
    const text = 'Com as taxas';
    Future<TestGesture> hover(
      WidgetTester tester, {
      bool reduced = false,
    }) async {
      await show(
        tester,
        const CntTooltip(message: text, child: SizedBox.square(dimension: 40)),
        reduced: reduced,
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(CntTooltip)));
      await tester.pump(CntMotion.tooltipWait - tick);
      expect(find.text(text), findsNothing);
      await tester.pump(tick);
      return mouse;
    }

    testWidgets('Cresce a partir do gatilho em base e sai em fast', (
      tester,
    ) async {
      final mouse = await hover(tester);
      final label = find.text(text);
      await tester.pump();
      expect(grown(tester, label).$1, 0);
      await tester.pump(base ~/ 2);
      expectGrowing(tester, label);
      // Aberto acima do gatilho, cresce a partir da borda de baixo.
      expect(
        tester.getCenter(label).dy,
        lessThan(tester.getCenter(find.byType(CntTooltip)).dy),
      );
      expect(
        tester
            .widget<ScaleTransition>(
              find.ancestor(of: label, matching: find.byType(ScaleTransition)),
            )
            .alignment,
        Alignment.bottomCenter,
      );
      await tester.pump(base ~/ 2);
      expect(grown(tester, label), (1, 1));

      await mouse.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(fast - tick);
      expect(label, findsOneWidget);
      await tester.pump(tick * 2);
      await tester.pump();
      expect(label, findsNothing);
    });

    testWidgets('Aparece e some na hora com movimento reduzido', (
      tester,
    ) async {
      final mouse = await hover(tester, reduced: true);
      await tester.pump();
      expect(grown(tester, find.text(text)), (1, 1));
      await mouse.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(find.text(text), findsNothing);
    });
  });

  group('Lista do combobox', () {
    Future<List<bool>> open(WidgetTester tester, {bool reduced = false}) async {
      final changes = <bool>[];
      var found = const [
        CntSuggestion(value: 'ALFA3', title: 'ALFA3'),
        CntSuggestion(value: 'BETA4', title: 'BETA4'),
      ];
      await show(
        tester,
        SizedBox(
          width: 300,
          child: StatefulBuilder(
            builder: (context, update) => CntCombobox<String>(
              label: 'Ativo',
              hint: 'Código',
              suggestions: found,
              onSearch: (_) {},
              // Quem usa costuma esvaziar as sugestões na escolha.
              onSelected: (_) => update(() => found = const []),
              onOpenChanged: changes.add,
            ),
          ),
        ),
        reduced: reduced,
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      await tester.pump();
      return changes;
    }

    testWidgets('Cresce em base e sai em fast, sem trocar o conteúdo', (
      tester,
    ) async {
      final changes = await open(tester);
      final row = find.text('BETA4');
      expect(changes, [true]);
      await tester.pump(base ~/ 2);
      expectGrowing(tester, row);
      await tester.pump(base ~/ 2);
      expect(grown(tester, row), (1, 1));

      await tester.tap(find.text('ALFA3').last);
      await tester.pump();
      // O gráfico embaixo recebe o ponteiro de volta sem esperar a saída.
      expect(changes, [true, false]);
      await tester.pump(fast - tick);
      expect(row, findsOneWidget);
      expect(find.textContaining('Nada encontrado'), findsNothing);
      await tester.pump(tick * 2);
      await tester.pump();
      expect(row, findsNothing);
    });

    testWidgets('Reabrir no meio da saída mantém a lista', (tester) async {
      final changes = await open(tester);
      await tester.pump(base);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(fast ~/ 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(changes, [true, false, true]);
      expect(grown(tester, find.text('BETA4')), (1, 1));
    });

    testWidgets('Abre e fecha na hora com movimento reduzido', (tester) async {
      await open(tester, reduced: true);
      expect(grown(tester, find.text('BETA4')), (1, 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(find.text('BETA4'), findsNothing);
    });
  });

  group('Calendário', () {
    final dialog = find.byType(DatePickerDialog);
    Future<void> open(WidgetTester tester, {bool reduced = false}) async {
      await show(
        tester,
        opener(
          (context) => showCntCalendar(
            context: context,
            initialDate: DateTime(2025, 6, 13),
            firstDate: DateTime(2025),
            lastDate: DateTime(2025, 12, 31),
            helpText: 'Data da operação',
          ),
        ),
        reduced: reduced,
      );
      await tester.tap(find.text('Abrir'));
      await tester.pump();
    }

    /// Mês à vista, com a fração do caminho até o seguinte.
    double month(WidgetTester tester) {
      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.descendant(
                    of: dialog,
                    matching: find.byType(PageView),
                  ),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      return position.pixels / position.viewportDimension + 1;
    }

    Duration buttons(WidgetTester tester) => tester
        .widget<TextButton>(find.widgetWithText(TextButton, 'Selecionar'))
        .style!
        .animationDuration!;

    testWidgets('Abre como o diálogo do sistema', (tester) async {
      await open(tester);
      await tester.pump(base ~/ 2);
      expectGrowing(tester, dialog);
      await tester.pump(base ~/ 2);
      expect(grown(tester, dialog), (1, 1));
      expect(buttons(tester), CntMotion.regular.instant);

      await tester.tap(find.byTooltip('Próximo mês'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(month(tester), inExclusiveRange(6, 7));
      await tester.pumpAndSettle();
      expect(month(tester), 7);

      await tester.tap(find.text('Cancelar'));
      await tester.pump();
      await tester.pump(fast + tick);
      await tester.pump();
      expect(dialog, findsNothing);
    });

    testWidgets('Abre, passa de mês e fecha na hora com movimento reduzido', (
      tester,
    ) async {
      await open(tester, reduced: true);
      expect(grown(tester, dialog), (1, 1));
      expect(buttons(tester), Duration.zero);

      await tester.tap(find.byTooltip('Próximo mês'));
      await tester.pump();
      expect(month(tester), 7);
      expect(find.text('julho de 2025'), findsOneWidget);
      await tester.tap(find.byTooltip('Mês anterior'));
      await tester.pump();
      expect(month(tester), 6);

      await tester.tap(find.text('Cancelar'));
      await tester.pump();
      await tester.pump(tick);
      expect(dialog, findsNothing);
    });

    testWidgets('Com movimento reduzido, o mês solto no meio não desliza', (
      tester,
    ) async {
      await open(tester, reduced: true);
      final pages = find.descendant(
        of: dialog,
        matching: find.byType(PageView),
      );
      final drag = await tester.startGesture(tester.getCenter(pages));
      await drag.moveBy(const Offset(-40, 0));
      await drag.moveBy(const Offset(-200, 0));
      await tester.pump(const Duration(seconds: 1));
      expect(month(tester), inExclusiveRange(6, 7));
      await drag.up(timeStamp: const Duration(seconds: 1));
      await tester.pump();
      await tester.pump(tick);
      expect(month(tester), 7);
    });
  });

  group('Folha e véu', () {
    const phone = Size(390, 800);
    const body = Text('Conteúdo da folha');
    Future<void> sheet(
      WidgetTester tester, {
      bool reduced = false,
      ValueNotifier<bool>? unsaved,
    }) async {
      await show(
        tester,
        opener(
          (context) => showCntSheet<void>(
            context: context,
            title: 'Mais',
            body: const SizedBox(height: 400, child: body),
            unsaved: unsaved,
          ),
        ),
        reduced: reduced,
        size: phone,
      );
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
    }

    double top(WidgetTester tester) =>
        tester.getTopLeft(find.text('Conteúdo da folha')).dy;

    /// Puxa e solta devagar, antes da metade.
    Future<double> release(WidgetTester tester, double by) async {
      final drag = await tester.startGesture(
        tester.getCenter(find.text('Mais')),
      );
      await drag.moveBy(const Offset(0, 30));
      await drag.moveBy(Offset(0, by));
      await tester.pump(const Duration(seconds: 1));
      final at = top(tester);
      await drag.up(timeStamp: const Duration(seconds: 1));
      await tester.pump();
      return at;
    }

    testWidgets('Solta no meio, a folha volta com a curva de quem sobe', (
      tester,
    ) async {
      await sheet(tester);
      final rest = top(tester);
      final dropped = await release(tester, 100);
      expect(dropped, greaterThan(rest + 60));
      expect(top(tester), moreOrLessEquals(dropped, epsilon: .5));
      final height = tester.getSize(find.byType(BottomSheet)).height;
      final whole = CntMotion.regular.slow * ((dropped - rest) / height);
      await tester.pump(whole ~/ 2);
      expect(
        (dropped - top(tester)) / (dropped - rest),
        moreOrLessEquals(CntMotion.enter.transform(.5), epsilon: .03),
      );
      await tester.pump(whole ~/ 2 + tick);
      expect(top(tester), moreOrLessEquals(rest, epsilon: .01));
    });

    testWidgets('Volta na hora com movimento reduzido', (tester) async {
      await sheet(tester, reduced: true);
      final rest = top(tester);
      expect(await release(tester, 100), greaterThan(rest + 60));
      expect(top(tester), rest);
    });

    testWidgets('Com movimento reduzido, puxar até o fim fecha ou pergunta', (
      tester,
    ) async {
      final unsaved = ValueNotifier(true);
      addTearDown(unsaved.dispose);
      await sheet(tester, reduced: true, unsaved: unsaved);
      final rest = top(tester);
      await release(tester, 400);
      await tester.pump();
      expect(find.text('Descartar alterações?'), findsOneWidget);
      expect(top(tester), rest);
      await tester.tap(find.text('Continuar editando'));
      await tester.pump();
      await tester.pump(tick);
      expect(top(tester), rest);
      unsaved.value = false;
      await tester.pump();
      await release(tester, 400);
      await tester.pump(tick);
      expect(find.text('Conteúdo da folha'), findsNothing);
    });

    testWidgets('O véu do painel esmaece com a curva enter', (tester) async {
      await show(
        tester,
        opener(
          (context) => showCntRightDrawer<void>(
            context: context,
            title: 'Detalhe',
            body: body,
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await tester.pump();
      await tester.pump(CntMotion.regular.slow ~/ 2);
      final veil = tester
          .widget<AnimatedModalBarrier>(find.byType(AnimatedModalBarrier))
          .color
          .value!;
      final scrim = tester.element(find.text('Detalhe')).cnt.scrim;
      expect(
        veil.a / scrim.a,
        moreOrLessEquals(CntMotion.enter.transform(.5), epsilon: .02),
      );
    });
  });
}

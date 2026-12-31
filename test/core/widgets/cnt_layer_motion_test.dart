import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_calendar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_combobox.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_route.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/foundation.dart';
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
        // O tema em cache guarda a plataforma do primeiro teste.
        theme: CntTheme.dark().copyWith(platform: defaultTargetPlatform),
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

  /// Na metade da saída de [child], que segue `exit`.
  void expectShrinking(WidgetTester tester, Finder child) {
    final (opacity, scale) = grown(tester, child);
    final part = 1 - CntMotion.exit.transform(.5);
    expect(opacity, moreOrLessEquals(part, epsilon: .02));
    expect(scale, moreOrLessEquals(.96 + .04 * part, epsilon: .001));
  }

  /// Deixa passar [close], menos um instante, e confere que [child] só some
  /// depois. Quem chama já desenhou o primeiro quadro da saída.
  Future<void> expectGoneAfter(
    WidgetTester tester,
    Duration close,
    Finder child, {
    VoidCallback? halfway,
  }) async {
    await tester.pump(close ~/ 2);
    halfway?.call();
    await tester.pump(close - close ~/ 2 - tick);
    expect(child, findsOneWidget);
    await tester.pump(tick * 2);
    await tester.pump();
    expect(child, findsNothing);
  }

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

    /// Arrasta a página pela borda e solta devagar. Devolve o ponto em que ela
    /// foi solta.
    Future<double> swipe(
      WidgetTester tester,
      Animation<double> motion,
      double by,
    ) async {
      final drag = await tester.startGesture(const Offset(5, 400));
      await drag.moveBy(const Offset(20, 0));
      await drag.moveBy(Offset(by, 0));
      await tester.pump(const Duration(seconds: 1));
      final at = motion.value;
      await drag.up(timeStamp: const Duration(seconds: 1));
      await tester.pump();
      await tester.pump(tick);
      return at;
    }

    final iPhone = TargetPlatformVariant.only(TargetPlatform.iOS);

    testWidgets('No iPhone, solta no meio, desliza até o lugar', (
      tester,
    ) async {
      final motion = await push(tester, reduced: false);
      await tester.pumpAndSettle();
      expect(await swipe(tester, motion, 200), inExclusiveRange(.5, 1));
      expect(motion.value, inExclusiveRange(.5, 1));
      await tester.pumpAndSettle();
      expect(find.text('Raio-X'), findsOneWidget);
    }, variant: iPhone);

    testWidgets(
      'No iPhone, com movimento reduzido, solta no meio não desliza',
      (tester) async {
        final motion = await push(tester, reduced: true);
        await tester.pump();
        final navigator = Navigator.of(tester.element(find.text('Raio-X')));
        // O gesto continua: a página acompanha o dedo.
        expect(await swipe(tester, motion, 200), inExclusiveRange(.5, 1));
        expect(motion.value, 1);
        expect(navigator.userGestureInProgress, isFalse);
        expect(await swipe(tester, motion, 900), lessThan(.5));
        expect(navigator.userGestureInProgress, isFalse);
        expect(find.text('Raio-X'), findsNothing);
        expect(find.text('Abrir'), findsOneWidget);
      },
      variant: iPhone,
    );
  });

  group('Menu', () {
    final item = find.text('Editar');
    Future<void> open(WidgetTester tester, {bool reduced = false}) async {
      await show(
        tester,
        CntActionMenu<String>(
          label: 'Mais ações',
          buttonLabel: 'Abrir',
          entries: const [CntMenuItem(value: 'edit', label: 'Editar')],
          onSelected: (_) {},
        ),
        reduced: reduced,
      );
      await tester.tap(find.text('Abrir'));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('Cresce em base e sai em fast', (tester) async {
      await open(tester);
      await tester.pump(base ~/ 2);
      expectGrowing(tester, item);
      await tester.pump(base ~/ 2 + tick);
      expect(grown(tester, item), (1, 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await expectGoneAfter(
        tester,
        fast,
        item,
        halfway: () => expectShrinking(tester, item),
      );
    });

    testWidgets('Abre e fecha na hora com movimento reduzido', (tester) async {
      await open(tester, reduced: true);
      expect(grown(tester, item), (1, 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(tick);
      expect(item, findsNothing);
    });
  });

  group('Popover', () {
    final text = find.text('Conteúdo do balão');
    Future<void> open(WidgetTester tester, {bool reduced = false}) async {
      await show(
        tester,
        CntPopover(
          builder: (_, node, toggle, _) =>
              CntButton(label: 'Abrir', focusNode: node, onPressed: toggle),
          content: (_) => const Text('Conteúdo do balão'),
        ),
        reduced: reduced,
      );
      await tester.tap(find.text('Abrir'));
      await tester.pump();
    }

    testWidgets('Cresce em base e sai em fast', (tester) async {
      await open(tester);
      await tester.pump(base ~/ 2);
      expectGrowing(tester, text);
      await tester.pump(base ~/ 2 + tick);
      expect(grown(tester, text), (1, 1));
      await tester.tap(find.text('Abrir'));
      await tester.pump();
      await expectGoneAfter(
        tester,
        fast,
        text,
        halfway: () => expectShrinking(tester, text),
      );
    });

    testWidgets('Abre e fecha na hora com movimento reduzido', (tester) async {
      await open(tester, reduced: true);
      expect(grown(tester, text), (1, 1));
      await tester.tap(find.text('Abrir'));
      await tester.pump();
      await tester.pump(tick);
      expect(text, findsNothing);
    });
  });

  group('Diálogo', () {
    final question = find.text('Excluir a posição?');
    Future<void> open(WidgetTester tester, {bool reduced = false}) async {
      await show(
        tester,
        opener(
          (context) => showCntDialog<void>(
            context: context,
            builder: (_) => const CntDialog(child: Text('Excluir a posição?')),
          ),
        ),
        reduced: reduced,
      );
      await tester.tap(find.text('Abrir'));
      await tester.pump();
    }

    testWidgets('Cresce em base e sai em fast', (tester) async {
      await open(tester);
      await tester.pump(base ~/ 2);
      expectGrowing(tester, question);
      await tester.pump(base ~/ 2 + tick);
      expect(grown(tester, question), (1, 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await expectGoneAfter(
        tester,
        fast,
        question,
        halfway: () => expectShrinking(tester, question),
      );
    });

    testWidgets('Abre e fecha na hora com movimento reduzido', (tester) async {
      await open(tester, reduced: true);
      expect(grown(tester, question), (1, 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(tick);
      expect(question, findsNothing);
    });
  });

  group('Painel lateral e folha', () {
    const slow = Duration(milliseconds: 320);
    final content = find.text('Detalhe da posição');
    for (final (name, size) in [
      ('Painel', const Size(1200, 800)),
      ('Folha', const Size(390, 800)),
    ]) {
      final panel = name == 'Painel';
      final box = panel
          ? find.byKey(const ValueKey('cnt-detail-drawer'))
          : find.byType(BottomSheet);
      Future<void> open(WidgetTester tester, {bool reduced = false}) async {
        await show(
          tester,
          opener(
            (context) => showCntRightDrawer<void>(
              context: context,
              title: 'PETR4',
              body: const Text('Detalhe da posição'),
            ),
          ),
          reduced: reduced,
          size: size,
        );
        await tester.tap(find.text('Abrir'));
        await tester.pump();
      }

      /// Parte da camada que já está na tela, de 0 a 1.
      double part(WidgetTester tester) {
        final rect = tester.getRect(box);
        return panel
            ? 1 - (rect.right - size.width) / size.width
            : 1 - (rect.bottom - size.height) / size.height;
      }

      testWidgets('$name desliza em slow e sai em base', (tester) async {
        await open(tester);
        expect(part(tester), moreOrLessEquals(0, epsilon: .01));
        await tester.pump(slow ~/ 2);
        expect(
          part(tester),
          moreOrLessEquals(CntMotion.enter.transform(.5), epsilon: .02),
        );
        await tester.pump(slow ~/ 2 + tick);
        expect(part(tester), moreOrLessEquals(1, epsilon: .001));
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await expectGoneAfter(
          tester,
          base,
          content,
          halfway: () => expect(
            part(tester),
            moreOrLessEquals(1 - CntMotion.exit.transform(.5), epsilon: .02),
          ),
        );
      });

      testWidgets('$name abre e fecha na hora com movimento reduzido', (
        tester,
      ) async {
        await open(tester, reduced: true);
        expect(part(tester), moreOrLessEquals(1, epsilon: .001));
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump(tick);
        expect(content, findsNothing);
      });
    }

    testWidgets('O divisor do cabeçalho segue enter e exit', (tester) async {
      await show(
        tester,
        opener(
          (context) => showCntRightDrawer<void>(
            context: context,
            title: 'PETR4',
            body: const SizedBox(height: 4000),
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      final fade = find.ancestor(
        of: find.byType(CntDivider),
        matching: find.byType(FadeTransition),
      );
      double opacity() =>
          tester.widget<FadeTransition>(fade.first).opacity.value;
      final scroll = tester
          .state<ScrollableState>(
            find
                .ancestor(
                  of: find.byWidgetPredicate(
                    (w) => w is SizedBox && w.height == 4000,
                  ),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      final instant = CntMotion.regular.instant;
      for (final (to, curve, from) in [
        (200.0, CntMotion.enter, 0.0),
        (0.0, CntMotion.exit, 1.0),
      ]) {
        expect(opacity(), from);
        scroll.jumpTo(to);
        await tester.pump();
        await tester.pump();
        await tester.pump(instant ~/ 2);
        expect(
          (opacity() - from).abs(),
          moreOrLessEquals(curve.transform(.5), epsilon: .01),
        );
        await tester.pumpAndSettle();
      }
    });
  });

  group('Aviso flutuante', () {
    final text = find.text('Salvo.');
    Future<void> open(WidgetTester tester, {bool reduced = false}) async {
      await show(
        tester,
        opener(
          (context) =>
              ScaffoldMessenger.of(context).showSnackBar(cntSnackBar('Salvo.')),
        ),
        reduced: reduced,
      );
      await tester.tap(find.text('Abrir'));
      await tester.pump();
    }

    void hide(WidgetTester tester) =>
        ScaffoldMessenger.of(tester.element(text)).hideCurrentSnackBar();

    double opacity(WidgetTester tester) => tester
        .widget<Opacity>(
          find.ancestor(of: text, matching: find.byType(Opacity)).first,
        )
        .opacity;

    testWidgets('Sobe 8 px em base e sai em fast', (tester) async {
      await open(tester);
      await tester.pump(base ~/ 2);
      final part = CntMotion.enter.transform(.5);
      expect(opacity(tester), moreOrLessEquals(part, epsilon: .02));
      final halfway = tester.getTopLeft(text).dy;
      await tester.pump(base ~/ 2 + tick);
      expect(opacity(tester), 1);
      expect(
        halfway - tester.getTopLeft(text).dy,
        moreOrLessEquals(8 * (1 - part), epsilon: .2),
      );
      hide(tester);
      await tester.pump();
      await expectGoneAfter(
        tester,
        fast,
        text,
        halfway: () => expect(
          opacity(tester),
          moreOrLessEquals(1 - CntMotion.exit.transform(.5), epsilon: .02),
        ),
      );
    });

    testWidgets('Com movimento reduzido, nasce no lugar e inteiro', (
      tester,
    ) async {
      await open(tester, reduced: true);
      final at = tester.getTopLeft(text);
      expect(
        find.ancestor(of: text, matching: find.byType(Opacity)),
        findsNothing,
      );
      await tester.pump(base);
      expect(tester.getTopLeft(text), at);
      hide(tester);
      await tester.pump();
      await tester.pump(tick);
      expect(tester.getTopLeft(text), at);
      await tester.pumpAndSettle();
      expect(text, findsNothing);
    });
  });

  group('Tooltip', () {
    const text = 'Com as taxas';
    Future<TestGesture> hover(
      WidgetTester tester, {
      bool reduced = false,
      Widget target = const CntTooltip(
        message: text,
        child: SizedBox.square(dimension: 40),
      ),
    }) async {
      await show(tester, target, reduced: reduced);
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

    Widget icon() =>
        CntIconButton(icon: Icons.info, tooltip: text, onPressed: () {});

    testWidgets('O do botão de ícone tem o mesmo movimento e a mesma espera', (
      tester,
    ) async {
      final mouse = await hover(tester, target: icon());
      await tester.pump();
      await tester.pump(base ~/ 2);
      expectGrowing(tester, find.text(text));
      await tester.pump(base ~/ 2);
      expect(grown(tester, find.text(text)), (1, 1));
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(find.text(text), findsNothing);
    });

    testWidgets('O do botão de ícone é imediato com movimento reduzido', (
      tester,
    ) async {
      await hover(tester, target: icon(), reduced: true);
      await tester.pump();
      expect(grown(tester, find.text(text)), (1, 1));
    });

    testWidgets(
      'O botão de ícone mostra o texto ao receber o foco pelo teclado',
      (tester) async {
        await show(tester, icon());
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(find.text(text), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      },
    );

    testWidgets('O foco devolvido depois de um clique não abre o texto', (
      tester,
    ) async {
      await show(
        tester,
        CntActionMenu<String>(
          label: text,
          entries: const [CntMenuItem(value: 'edit', label: 'Editar')],
          onSelected: (_) {},
        ),
      );
      await tester.tap(
        find.byType(CntIconButton),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editar'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(find.text('Editar'), findsNothing);
      expect(find.text(text), findsNothing);
    });

    testWidgets('O leitor de tela encontra um botão só, com nome e ação', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(
        tester,
        Row(
          children: [
            icon(),
            CntIconButton(icon: Icons.add, tooltip: 'Outro', onPressed: () {}),
            const CntIconButton(
              icon: Icons.close,
              tooltip: 'Parado',
              onPressed: null,
            ),
          ],
        ),
      );
      for (final (name, enabled) in [
        (text, true),
        ('Outro', true),
        ('Parado', false),
      ]) {
        final node = tester.getSemantics(find.byTooltip(name));
        expect(
          node,
          isSemantics(
            tooltip: name,
            isButton: true,
            hasEnabledState: true,
            isEnabled: enabled,
            hasTapAction: enabled,
          ),
        );
        expect(node.mergeAllDescendantsIntoThisNode, isTrue);
      }
      handle.dispose();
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

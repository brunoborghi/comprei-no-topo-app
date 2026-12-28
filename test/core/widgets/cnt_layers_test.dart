import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    double width,
    void Function(BuildContext context) open, {
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) =>
                CntButton(label: 'Abrir', onPressed: () => open(context)),
          ),
        ),
      ),
    );
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  bool focusIn(Finder finder) {
    var inside = false;
    FocusManager.instance.primaryFocus?.context?.visitAncestorElements((e) {
      inside = finder.evaluate().contains(e);
      return !inside;
    });
    return inside;
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  final drawer = find.byKey(const ValueKey('cnt-detail-drawer'));
  Finder scrims(WidgetTester tester) =>
      find.byWidgetPredicate((w) => w is ModalBarrier && (w.color?.a ?? 0) > 0);

  testWidgets(
    'Esc fecha o diálogo depois que o foco é solto na troca de passo',
    (tester) async {
      await pump(
        tester,
        1200,
        (context) => showCntDialog<void>(
          context: context,
          builder: (_) {
            var step = 1;
            return CntDialog(
              child: StatefulBuilder(
                builder: (context, update) => step == 1
                    ? CntButton(
                        label: 'Continuar',
                        autofocus: true,
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          update(() => step = 2);
                        },
                      )
                    : const Text('Segundo passo'),
              ),
            );
          },
        ),
      );
      await open(tester);
      await key(tester, LogicalKeyboardKey.enter);
      expect(find.text('Segundo passo'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.text('Segundo passo'), findsNothing);
    },
  );

  testWidgets('Cada tamanho é a largura mínima do painel', (tester) async {
    for (final (window, size, width) in [
      (1200.0, CntPanelSize.sm, 600.0),
      (1200.0, CntPanelSize.md, 640.0),
      (1200.0, CntPanelSize.lg, 720.0),
      (1600.0, CntPanelSize.lg, 800.0),
    ]) {
      await pump(
        tester,
        window,
        (context) => showCntRightDrawer<void>(
          context: context,
          title: 'Posição',
          size: size,
          body: const Text('Conteúdo'),
        ),
      );
      await open(tester);
      expect(tester.getSize(drawer).width, width);
      await key(tester, LogicalKeyboardKey.escape);
      expect(drawer, findsNothing);
    }
  });

  for (final width in [390.0, 1200.0]) {
    testWidgets('Fechar com alteração pergunta antes · $width', (tester) async {
      final unsaved = ValueNotifier(false);
      addTearDown(unsaved.dispose);
      await pump(
        tester,
        width,
        (context) => showCntRightDrawer<void>(
          context: context,
          title: 'Edição',
          unsaved: unsaved,
          body: TextField(onChanged: (_) => unsaved.value = true),
          footer: Builder(
            builder: (context) => CntButton(
              label: 'Salvar',
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      );
      await open(tester);
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.text('Edição'), findsNothing, reason: 'Nada a perder');

      await open(tester);
      await tester.enterText(find.byType(TextField), 'Rascunho');
      await tester.pump();
      for (final close in [
        () => key(tester, LogicalKeyboardKey.escape),
        () => tester.tapAt(const Offset(20, 20)),
        () => tester.tap(find.byTooltip('Fechar painel')),
      ]) {
        await close();
        await tester.pumpAndSettle();
        expect(find.text('Descartar alterações?'), findsOneWidget);
        await tester.tap(find.text('Continuar editando'));
        await tester.pumpAndSettle();
        expect(find.text('Rascunho'), findsOneWidget);
      }
      await tester.tap(find.byTooltip('Fechar painel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Descartar'));
      await tester.pumpAndSettle();
      expect(find.text('Edição'), findsNothing);

      await open(tester);
      unsaved.value = true;
      await tester.pump();
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();
      expect(find.text('Edição'), findsNothing, reason: 'Salvar não pergunta');
    });
  }

  testWidgets('O foco fica no painel e volta para quem abriu', (tester) async {
    await pump(
      tester,
      1200,
      (context) => showCntRightDrawer<void>(
        context: context,
        title: 'Posição',
        body: const TextField(),
        footer: const CntButton(label: 'Salvar', onPressed: _noop),
      ),
    );
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.enter);
    // Termina fora do botão de fechar: nele, o primeiro Esc fecha o tooltip.
    for (var i = 0; i < 6; i++) {
      await key(tester, LogicalKeyboardKey.tab);
      expect(focusIn(drawer), isTrue, reason: 'Tab $i');
    }
    await key(tester, LogicalKeyboardKey.escape);
    expect(drawer, findsNothing);
    expect(focusIn(find.byType(CntButton)), isTrue);
  });

  testWidgets('O segundo painel cobre o primeiro e tem Voltar', (tester) async {
    await pump(
      tester,
      1200,
      (context) => showCntRightDrawer<void>(
        context: context,
        title: 'Primeiro',
        size: CntPanelSize.lg,
        body: Builder(
          builder: (context) => CntButton(
            label: 'Detalhar',
            onPressed: () => showCntRightDrawer<void>(
              context: context,
              title: 'Segundo',
              body: const Text('Detalhe'),
            ),
          ),
        ),
      ),
    );
    await open(tester);
    await tester.tap(find.text('Detalhar'));
    await tester.pumpAndSettle();
    expect(tester.getRect(drawer.last), tester.getRect(drawer.first));
    expect(scrims(tester), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Segundo'), findsNothing);
    expect(find.text('Primeiro'), findsOneWidget);
  });

  testWidgets('A folha tem a altura do conteúdo, até 90% da tela', (
    tester,
  ) async {
    for (final (height, sheet) in [
      (120.0, false),
      (120.0, true),
      (2000.0, true),
    ]) {
      await pump(tester, 390, (context) {
        final body = SizedBox(height: height, child: const Text('Conteúdo'));
        sheet
            ? showCntSheet<void>(context: context, title: 'Mais', body: body)
            : showCntRightDrawer<void>(
                context: context,
                title: 'Mais',
                body: body,
              );
      });
      await open(tester);
      final rect = tester.getRect(find.byType(BottomSheet));
      expect(rect.bottom, 800);
      height > 800
          ? expect(rect.height, 720)
          : expect(rect.height, inInclusiveRange(160, 320));
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.byType(BottomSheet), findsNothing);
    }
  });

  testWidgets('Arrastar a folha para baixo fecha', (tester) async {
    await pump(
      tester,
      390,
      (context) => showCntSheet<void>(
        context: context,
        title: 'Mais',
        body: const SizedBox(height: 300),
      ),
    );
    await open(tester);
    await tester.fling(find.text('Mais'), const Offset(0, 300), 1200);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('O divisor do cabeçalho só aparece ao rolar', (tester) async {
    await pump(
      tester,
      1200,
      (context) => showCntRightDrawer<void>(
        context: context,
        title: 'Extrato',
        body: const SizedBox(height: 2000),
      ),
    );
    await open(tester);
    double line() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.byType(CntDivider),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(line(), 0);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(line(), 1);
  });

  testWidgets('Diálogo devolve a resposta, e a palavra libera a ação', (
    tester,
  ) async {
    final answers = <bool?>[];
    await pump(tester, 320, scale: 2, (context) async {
      answers.add(
        await showCntDialog<bool>(
          context: context,
          builder: (_) => const CntActionDialog(
            title: 'Apagar a carteira?',
            content: Text('As posições e as movimentações saem da conta.'),
            action: 'Apagar',
            destructive: true,
            confirmWord: 'ZERAR',
          ),
        ),
      );
    });
    CntButton action() => tester.widget<CntButton>(
      find.ancestor(of: find.text('Apagar'), matching: find.byType(CntButton)),
    );
    await open(tester);
    expect(tester.takeException(), isNull);
    expect(action().kind, CntButtonKind.danger);
    expect(action().onPressed, isNull);
    await tester.enterText(find.byType(EditableText), 'zerar');
    await tester.pump();
    await tester.ensureVisible(find.text('Apagar'));
    await tester.tap(find.text('Apagar'));
    await tester.pumpAndSettle();
    await open(tester);
    await tester.ensureVisible(find.text('Cancelar'));
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    await open(tester);
    await key(tester, LogicalKeyboardKey.escape);
    expect(answers, [true, false, null]);
  });

  testWidgets('O balão recebe o foco, fecha ao sair dele e avisa a página', (
    tester,
  ) async {
    final changes = <bool>[];
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: Column(
            children: [
              CntPopover(
                arrow: true,
                onOpenChanged: changes.add,
                builder: (_, node, toggle, _) => CntButton(
                  label: 'Colunas',
                  focusNode: node,
                  onPressed: toggle,
                ),
                content: (_) =>
                    const CntButton(label: 'Aplicar', onPressed: _noop),
              ),
              const CntButton(label: 'Depois', onPressed: _noop),
            ],
          ),
        ),
      ),
    );
    Finder button(String label) =>
        find.ancestor(of: find.text(label), matching: find.byType(CntButton));
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.tab);
    expect(focusIn(button('Aplicar')), isTrue);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Aplicar'), findsNothing);
    expect(focusIn(button('Colunas')), isTrue);

    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.tab);
    expect(focusIn(button('Depois')), isTrue);
    expect(find.text('Aplicar'), findsNothing);

    await tester.tap(find.text('Colunas'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 700));
    await tester.pumpAndSettle();
    expect(find.text('Aplicar'), findsNothing);
    expect(changes, [true, false, true, false, true, false]);
  });

  testWidgets('O tooltip aparece com o foco do teclado e some com Esc', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: const Scaffold(
          body: Center(
            child: CntTooltip(
              message: 'Preço médio com taxas',
              child: CntButton(label: 'Preço', onPressed: _noop),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Preço médio com taxas'), findsNothing);
    await key(tester, LogicalKeyboardKey.tab);
    expect(find.text('Preço médio com taxas'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Preço médio com taxas'), findsNothing);
  });
}

void _noop() {}

import 'dart:ui' show Tristate;

import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_board.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_handle.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_hidden.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _all = {CntSpan.third, CntSpan.half, CntSpan.twoThirds, CntSpan.full};
const _specs = [
  BlockSpec(id: 'a', title: 'Alfa', spans: _all),
  BlockSpec(id: 'b', title: 'Beta', spans: _all),
  BlockSpec(id: 'c', title: 'Gama', spans: _all),
  BlockSpec(id: 'd', title: 'Delta', spans: _all),
];

/// Conta montagens e guarda um número que só existe no estado.
class _Probe extends StatefulWidget {
  const _Probe(this.id, this.height);
  final String id;
  final double height;
  static final mounts = <String, int>{};

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  int taps = 0;

  @override
  void initState() {
    super.initState();
    _Probe.mounts.update(widget.id, (n) => n + 1, ifAbsent: () => 1);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => taps++),
    child: ColoredBox(
      color: const Color(0xFF336699),
      child: SizedBox(height: widget.height, child: Text('${widget.id} $taps')),
    ),
  );
}

class _Host extends StatefulWidget {
  const _Host({
    this.specs = _specs,
    this.arranging = true,
    this.beside,
    this.start,
  });
  final List<BlockSpec> specs;
  final bool arranging;
  final int? beside;
  final ScreenLayout? start;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late ScreenLayout layout = resolveLayout(widget.specs, [
    for (final spec in widget.specs) spec.id,
  ], widget.start);
  late bool arranging = widget.arranging;
  int changes = 0;

  void arrange(bool value) => setState(() => arranging = value);
  void change(ScreenLayout next) => setState(() => layout = next);

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: CntArrangeBoard(
      specs: widget.specs,
      layout: layout,
      beside: widget.beside,
      arranging: arranging,
      onHold: () => arrange(true),
      onChanged: (next) => setState(() {
        layout = next;
        changes++;
      }),
      blocks: {
        for (final (i, spec) in widget.specs.indexed)
          spec.id: _Probe(spec.id, 100.0 + i * 150),
      },
    ),
  );
}

Future<_HostState> _pump(
  WidgetTester tester, {
  double width = 1440,
  double height = 900,
  List<BlockSpec> specs = _specs,
  bool arranging = true,
  bool reduced = false,
  bool announces = true,
  int? beside,
  ScreenLayout? start,
}) async {
  tester.view
    ..physicalSize = Size(width, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _Probe.mounts.clear();
  await tester.pumpWidget(
    MaterialApp(
      theme: CntTheme.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: reduced, supportsAnnounce: announces),
        child: child!,
      ),
      home: Scaffold(
        body: _Host(
          specs: specs,
          arranging: arranging,
          beside: beside,
          start: start,
        ),
      ),
    ),
  );
  return tester.state<_HostState>(find.byType(_Host));
}

Finder _handle(String title) => find.byWidgetPredicate(
  (widget) => widget is CntArrangeHandle && widget.label == title,
);
Finder _probe(String id) =>
    find.byWidgetPredicate((widget) => widget is _Probe && widget.id == id);

void main() {
  testWidgets('arrasta com o mouse, e só grava ao soltar', (tester) async {
    final host = await _pump(tester, height: 1600);
    final mouse = await tester.startGesture(
      tester.getCenter(_handle('Alfa')),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    final target = tester.getRect(_probe('c'));
    // Perto da base do trecho à vista: o conteúdo continua além do recorte.
    await mouse.moveTo(target.topCenter + const Offset(0, 190));
    await tester.pump();
    expect(host.layout.order, ['a', 'b', 'c', 'd']);
    await tester.pumpAndSettle();
    await mouse.up();
    await tester.pumpAndSettle();
    expect(host.layout.order, ['b', 'c', 'a', 'd']);
    expect(host.changes, 1);
    expect(
      tester.getTopLeft(_probe('a')).dy,
      greaterThan(tester.getTopLeft(_probe('c')).dy),
    );
    await mouse.removePointer();
  });

  testWidgets('o dedo na alça leva o bloco; fora dela, rola a tela', (
    tester,
  ) async {
    final host = await _pump(tester, width: 390, height: 500);
    await tester.drag(_probe('b'), const Offset(0, -120));
    await tester.pumpAndSettle();
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scroll.position.pixels, greaterThan(50));
    expect(host.layout.order, ['a', 'b', 'c', 'd']);

    scroll.position.jumpTo(0);
    await tester.pump();
    final finger = await tester.startGesture(tester.getCenter(_handle('Alfa')));
    await finger.moveTo(tester.getCenter(_probe('b')) + const Offset(0, 50));
    await tester.pumpAndSettle();
    await finger.up();
    await tester.pumpAndSettle();
    expect(host.layout.order, ['b', 'a', 'c', 'd']);
    expect(scroll.position.pixels, 0);
  });

  testWidgets('mover não monta de novo nem perde o estado', (tester) async {
    final host = await _pump(tester, arranging: false);
    await tester.tap(_probe('a'));
    await tester.pump();
    expect(find.text('a 1'), findsOneWidget);
    host.arrange(true);
    await tester.pumpAndSettle();
    // No modo, o conteúdo não responde.
    await tester.tap(_probe('a'), warnIfMissed: false);
    await tester.pump();
    expect(find.text('a 1'), findsOneWidget);
    await tester.drag(_handle('Alfa'), const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(host.layout.order.first, isNot('a'));
    host.arrange(false);
    await tester.pumpAndSettle();
    expect(find.text('a 1'), findsOneWidget);
    expect(_Probe.mounts, {'a': 1, 'b': 1, 'c': 1, 'd': 1});
  });

  testWidgets('teclado: ergue, move, solta e devolve', (tester) async {
    final host = await _pump(tester);
    Focus.of(
      tester.element(
        find.descendant(of: _handle('Alfa'), matching: find.byType(CntGrab)),
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(host.changes, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(host.layout.order, ['b', 'a', 'c', 'd']);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(host.layout.order, ['b', 'a', 'c', 'd']);
    expect(host.changes, 1);
  });

  testWidgets('o leitor ouve nome, posição, total e largura', (tester) async {
    await _pump(tester);
    Focus.of(
      tester.element(
        find.descendant(of: _handle('Alfa'), matching: find.byType(Icon)),
      ),
    ).requestFocus();
    await tester.pump();
    for (final key in [
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.space,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }
    expect(tester.takeAnnouncements().map((said) => said.message), [
      'Alfa, erguido. Use as setas para mover.',
      'Alfa, posição 2 de 4, largura inteira',
      'Alfa, posição 2 de 4, largura inteira',
    ]);
  });

  testWidgets('a alça em foco tem nome para o leitor', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    for (final (finder, label) in [
      (_handle('Alfa'), 'Mover Alfa'),
      (find.bySemanticsLabel(RegExp('^Largura de Alfa')), 'Largura de Alfa'),
    ]) {
      final node = tester.getSemantics(finder);
      expect(node.label, startsWith(label));
      expect(node.flagsCollection.isFocused, isNot(Tristate.none));
    }
    semantics.dispose();
  });

  testWidgets('foco perdido para ninguém não solta o bloco erguido', (
    tester,
  ) async {
    final host = await _pump(tester);
    final node = Focus.of(
      tester.element(
        find.descendant(of: _handle('Alfa'), matching: find.byType(Icon)),
      ),
    )..requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    for (var i = 0; i < 2; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      // O que o navegador faz ao mudar o elemento de lugar.
      node.unfocus();
      await tester.pumpAndSettle();
      expect(node.hasPrimaryFocus, isTrue);
    }
    expect(host.changes, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(host.layout.order, ['b', 'c', 'a', 'd']);
  });

  testWidgets('sem anúncio do sistema, o bloco movido é região viva', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, announces: false);
    final moved = find.bySemanticsLabel(RegExp('^Alfa, posição'));
    bool live(Finder what) =>
        tester.getSemantics(what).flagsCollection.isLiveRegion;
    expect(live(moved), isFalse);
    await tester.tap(find.byTooltip('Opções de Alfa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mover para baixo'));
    await tester.pumpAndSettle();
    expect(tester.takeAnnouncements(), isEmpty);
    expect(live(moved), isTrue);
    expect(live(find.bySemanticsLabel(RegExp('^Beta, posição'))), isFalse);
    semantics.dispose();
  });

  testWidgets('o leitor move e oculta por ação do bloco', (tester) async {
    final semantics = tester.ensureSemantics();
    final host = await _pump(tester);
    void act(String title, String label) {
      final node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('^$title, posição')),
      );
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          CustomSemanticsAction(label: label),
        ),
      );
    }

    act('Beta', 'Mover para cima');
    await tester.pumpAndSettle();
    expect(host.layout.order, ['b', 'a', 'c', 'd']);
    act('Beta', 'Ocultar');
    await tester.pumpAndSettle();
    expect(host.layout.hidden, {'b'});
    semantics.dispose();
  });

  testWidgets('a alça de largura prende nas larguras permitidas', (
    tester,
  ) async {
    final host = await _pump(tester);
    final grip = find.bySemanticsLabel('Largura de Alfa');
    final mouse = await tester.startGesture(
      tester.getRect(grip).centerRight - const Offset(3, 0),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(Offset(730, tester.getCenter(grip).dy));
    await tester.pump();
    await mouse.up();
    await tester.pumpAndSettle();
    expect(host.layout.spans, {'a': CntSpan.half});
    // Sozinho na linha, ele ocupa o que a pessoa escolheu.
    expect(tester.getSize(_probe('a')).width, 704);
    await mouse.removePointer();
  });

  testWidgets('a largura escolhida vale na hora, e o vizinho entra na sobra', (
    tester,
  ) async {
    final host = await _pump(tester);
    final grip = find.bySemanticsLabel('Largura de Alfa');
    final mouse = await tester.startGesture(
      tester.getRect(grip).centerRight - const Offset(3, 0),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(Offset(950, tester.getCenter(grip).dy));
    await tester.pump();
    // Ainda arrastando: nada gravado, e o bloco já tem a largura nova.
    expect(host.layout.spans, isEmpty);
    final alone = tester.getSize(_probe('a')).width;
    expect(alone, closeTo((1440 - 32) * 2 / 3, .01));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(host.layout.spans, {'a': CntSpan.twoThirds});
    expect(find.text('Dois terços'), findsOneWidget);
    host.change(host.layout.withSpan(_specs[1], CntSpan.third));
    await tester.pumpAndSettle();
    expect(tester.getSize(_probe('a')).width, closeTo(alone, .01));
    expect(
      tester.getTopLeft(_probe('b')).dy,
      tester.getTopLeft(_probe('a')).dy,
    );
    await mouse.removePointer();
  });

  testWidgets('a meia padrão cresce sozinha; escolhida, não; restaurada, sim', (
    tester,
  ) async {
    const half = [
      BlockSpec(id: 'a', title: 'Alfa', span: CntSpan.half, spans: _all),
      BlockSpec(id: 'b', title: 'Beta'),
    ];
    final host = await _pump(tester, specs: half);
    final standard = host.layout;
    double width() => tester.getSize(_probe('a')).width;
    expect(width(), 1440);
    await tester.tap(find.byTooltip('Opções de Alfa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meia').last);
    await tester.pumpAndSettle();
    expect(host.layout.spans, {'a': CntSpan.half});
    expect(width(), 704);
    host.change(standard);
    await tester.pumpAndSettle();
    expect(width(), 1440);

    // Pela alça, arrastar até a metade também é uma escolha.
    final grip = find.bySemanticsLabel('Largura de Alfa');
    final mouse = await tester.startGesture(
      tester.getRect(grip).centerRight - const Offset(3, 0),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(Offset(730, tester.getCenter(grip).dy));
    await tester.pump();
    await mouse.up();
    await tester.pumpAndSettle();
    expect(host.layout.spans, {'a': CntSpan.half});
    expect(width(), 704);
    await mouse.removePointer();
  });

  testWidgets('no tablet o rótulo e a leitura dizem a largura convertida', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      width: 1000,
      start: ScreenLayout(
        order: const ['a', 'b', 'c', 'd'],
        spans: const {'a': CntSpan.third, 'b': CntSpan.twoThirds},
      ),
    );
    expect(tester.getSize(_probe('a')).width, closeTo((1000 - 32) / 2, .01));
    expect(tester.getSize(_probe('b')).width, 1000);
    expect(find.text('Meia'), findsOneWidget);
    expect(find.text('Terço'), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp('Alfa, posição 1 de 4, largura meia')),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Opções de Alfa'));
    await tester.pumpAndSettle();
    expect(find.text('Terço'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('menu: largura, ordem e ocultar sem arrastar', (tester) async {
    final host = await _pump(tester);
    Future<void> choose(String title, String action) async {
      await tester.tap(find.byTooltip('Opções de $title'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(action).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(action).last);
      await tester.pumpAndSettle();
    }

    await choose('Alfa', 'Meia');
    await choose('Beta', 'Meia');
    final a = tester.getRect(_probe('a')), b = tester.getRect(_probe('b'));
    expect(a.width, closeTo(b.width, .01));
    expect(a.top, b.top);

    await choose('Beta', 'Mover para o início');
    expect(host.layout.order.take(2), ['b', 'a']);
    await choose('Beta', 'Mover para baixo');
    expect(host.layout.order.take(2), ['a', 'b']);

    await choose('Alfa', 'Ocultar');
    expect(_probe('a'), findsNothing);
    final hidden = find.descendant(
      of: find.byType(CntArrangeHidden),
      matching: find.text('Alfa'),
    );
    await tester.ensureVisible(hidden);
    expect(hidden, findsOneWidget);
    await tester.tap(find.text('Mostrar'));
    await tester.pumpAndSettle();
    expect(host.layout.hidden, isEmpty);
    expect(_probe('a'), findsOneWidget);
  });

  testWidgets('soltar na lista de ocultos oculta', (tester) async {
    final host = await _pump(tester, height: 1600);
    final mouse = await tester.startGesture(
      tester.getCenter(_handle('Beta')),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(tester.getCenter(find.byType(CntArrangeHidden)));
    await tester.pump();
    await mouse.up();
    await tester.pumpAndSettle();
    expect(host.layout.hidden, {'b'});
    expect(host.layout.order, ['a', 'b', 'c', 'd']);
    await mouse.removePointer();
  });

  testWidgets('a tela rola sozinha com o bloco perto da borda', (tester) async {
    await _pump(tester, width: 390, height: 500);
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    final finger = await tester.startGesture(tester.getCenter(_handle('Alfa')));
    await finger.moveTo(const Offset(100, 490));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(scroll.position.pixels, greaterThan(100));
    final at = scroll.position.pixels;
    await finger.moveTo(const Offset(100, 250));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(scroll.position.pixels, at);
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('toque longo no título entra no modo com o bloco erguido', (
    tester,
  ) async {
    final host = await _pump(tester, width: 390, height: 700, arranging: false);
    final finger = await tester.startGesture(
      tester.getTopLeft(_probe('a')) + const Offset(40, 20),
    );
    await tester.pump(const Duration(milliseconds: 420));
    await tester.pump();
    expect(host.arranging, isTrue);
    await finger.moveTo(tester.getCenter(_probe('b')) + const Offset(0, 50));
    await tester.pumpAndSettle();
    await finger.up();
    await tester.pumpAndSettle();
    expect(host.layout.order, ['b', 'a', 'c', 'd']);
  });

  testWidgets('sem toque longo, o dedo só rola', (tester) async {
    final host = await _pump(tester, width: 390, height: 400, arranging: false);
    await tester.drag(_probe('b'), const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(host.arranging, isFalse);
    expect(host.layout.order, ['a', 'b', 'c', 'd']);
  });

  testWidgets('movimento reduzido troca de lugar sem animar', (tester) async {
    await _pump(tester, reduced: true);
    await tester.tap(find.byTooltip('Opções de Alfa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mover para baixo'));
    await tester.pumpAndSettle();
    final mouse = await tester.startGesture(
      tester.getCenter(_handle('Alfa')),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(tester.getCenter(_probe('b')) - const Offset(0, 30));
    await tester.pump();
    final at = tester.getTopLeft(_probe('b'));
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getTopLeft(_probe('b')), at);
    await mouse.up();
    await tester.pumpAndSettle();
    await mouse.removePointer();
  });

  group('coluna lateral', () {
    const specs = [
      BlockSpec(id: 'a', title: 'Alfa'),
      BlockSpec(
        id: 's',
        title: 'Sigma',
        region: BlockRegion.side,
        sideable: true,
      ),
      BlockSpec(id: 'b', title: 'Beta'),
      BlockSpec(id: 'c', title: 'Gama'),
    ];

    testWidgets('fica ao lado dos primeiros, e o resto na largura toda', (
      tester,
    ) async {
      await _pump(tester, specs: specs, beside: 2, arranging: false);
      final side = tester.getRect(_probe('s'));
      expect(side.top, 0);
      expect(side.right, 1440);
      expect(side.width, 392);
      expect(tester.getRect(_probe('b')).width, 1440 - 392 - 32);
      expect(tester.getRect(_probe('c')).width, 1440);
    });

    testWidgets('abaixo de 1200 px entra no fluxo', (tester) async {
      await _pump(tester, specs: specs, beside: 2, width: 1024);
      expect(tester.getRect(_probe('s')).width, 1024);
    });

    testWidgets('vazia, a área principal ocupa a largura toda', (tester) async {
      final host = await _pump(tester, specs: specs, beside: 2);
      await tester.tap(find.byTooltip('Opções de Sigma'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mover para a área principal'));
      await tester.pumpAndSettle();
      expect(host.layout.side, isEmpty);
      expect(tester.getRect(_probe('a')).width, 1440);

      // Erguido, o bloco encontra a coluna aberta.
      final mouse = await tester.startGesture(
        tester.getCenter(_handle('Sigma')),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await mouse.moveTo(const Offset(1300, 120));
      await tester.pumpAndSettle();
      await mouse.up();
      await tester.pumpAndSettle();
      expect(host.layout.side, {'s'});
      await mouse.removePointer();
    });

    const aside = [
      BlockSpec(id: 'a', title: 'Alfa'),
      BlockSpec(
        id: 's',
        title: 'Sigma',
        region: BlockRegion.side,
        sideable: true,
      ),
      BlockSpec(
        id: 't',
        title: 'Tau',
        span: CntSpan.third,
        region: BlockRegion.side,
        sideable: true,
      ),
    ];

    for (final arranging in [false, true]) {
      testWidgets('sem bloco na área principal, a lateral ocupa a largura toda'
          '${arranging ? ', também no modo' : ''}', (tester) async {
        final host = await _pump(tester, specs: aside, arranging: arranging);
        expect(tester.getRect(_probe('s')).width, 392);

        host.change(host.layout.hide('a'));
        await tester.pumpAndSettle();
        final first = tester.getRect(_probe('s'));
        final second = tester.getRect(_probe('t'));
        expect((first.left, first.width), (0, 1440));
        expect((second.left, second.width), (0, 1440));
        expect(second.top, greaterThan(first.bottom));
        expect(host.layout.side, {'s', 't'});

        // O bloco principal volta, e a lateral gravada também.
        host.change(host.layout.show('a'));
        await tester.pumpAndSettle();
        expect(tester.getRect(_probe('s')).width, 392);
        expect(tester.getRect(_probe('a')).width, 1440 - 392 - 32);
      });
    }

    testWidgets('sozinha, a lateral ainda manda um bloco à área principal', (
      tester,
    ) async {
      final host = await _pump(tester, specs: aside);
      host.change(host.layout.hide('a'));
      await tester.pumpAndSettle();

      // Erguido, o bloco encontra as duas áreas.
      final mouse = await tester.startGesture(
        tester.getCenter(_handle('Sigma')),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(_probe('t')).width, 392);
      await mouse.moveTo(const Offset(300, 120));
      await tester.pumpAndSettle();
      await mouse.up();
      await tester.pumpAndSettle();
      await mouse.removePointer();
      expect(host.layout.side, {'t'});

      // E o menu oferece o mesmo.
      host.change(host.layout.hide('s'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Opções de Tau'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mover para a área principal'));
      await tester.pumpAndSettle();
      expect(host.layout.side, isEmpty);
    });
  });
}

import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_board.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _ids = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
final _specs = [for (final id in _ids) BlockSpec(id: id, title: 'Bloco $id')];

class _Block extends StatefulWidget {
  const _Block(this.id, this.height);
  final String id;
  final double height;
  static final mounts = <String, int>{};

  @override
  State<_Block> createState() => _BlockState();
}

class _BlockState extends State<_Block> {
  int taps = 0;

  @override
  void initState() {
    super.initState();
    _Block.mounts.update(widget.id, (n) => n + 1, ifAbsent: () => 1);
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

class _Page extends StatefulWidget {
  const _Page({
    this.start = 0,
    this.height = 400,
    this.lazy = true,
    this.lead = 200,
    this.margin = 0,
  });
  final double lead;

  /// O que a página põe antes: respiro e avisos.
  final double margin;
  final bool lazy;
  final double start, height;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late final scroll = ScrollController(initialScrollOffset: widget.start);
  late ScreenLayout layout = resolveLayout(_specs, [
    for (final spec in _specs) spec.id,
  ], null);
  bool arranging = false;
  double? grown;
  late double lead = widget.lead;

  void change(VoidCallback act) => setState(act);

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomScrollView(
    controller: scroll,
    slivers: [
      SliverPadding(
        padding: EdgeInsets.only(top: widget.margin),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: lead),
              CntArrangeBoard(
                specs: _specs,
                layout: layout,
                arranging: arranging,
                lazy: widget.lazy,
                onHold: () => change(() => arranging = true),
                onChanged: (next) => change(() => layout = next),
                blocks: {
                  for (final spec in _specs)
                    spec.id: _Block(spec.id, grown ?? widget.height),
                },
              ),
            ],
          ),
        ),
      ),
      const SliverToBoxAdapter(child: Text('cauda')),
    ],
  );
}

Future<_PageState> _pump(
  WidgetTester tester, {
  Size window = const Size(390, 800),
  _Page page = const _Page(),
}) async {
  tester.view
    ..physicalSize = window
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _Block.mounts.clear();
  await tester.pumpWidget(
    MaterialApp(
      theme: CntTheme.dark(),
      home: Scaffold(body: page),
    ),
  );
  return tester.state<_PageState>(find.byType(_Page));
}

void main() {
  testWidgets('fora do modo, só monta o que está perto da tela', (
    tester,
  ) async {
    final page = await _pump(tester);
    expect(_Block.mounts.keys, containsAll(['a', 'b']));
    expect(_Block.mounts.keys, isNot(contains('d')));
    expect(find.text('h 0', skipOffstage: false), findsNothing);
    // A página já tem tamanho para rolar até o fim.
    expect(page.scroll.position.maxScrollExtent, greaterThan(2000));
  });

  testWidgets('sem pedir, monta todos ao abrir', (tester) async {
    await _pump(tester, page: const _Page(lazy: false));
    expect(_Block.mounts.keys, containsAll(_ids));
  });

  testWidgets('o que está acima do quadro conta: só monta o que se vê', (
    tester,
  ) async {
    final page = await _pump(tester, page: const _Page(lead: 600));
    expect(_Block.mounts.keys, ['a']);

    // O topo encolhe, e os blocos que aparecem são montados sem rolar.
    page.change(() => page.lead = 100);
    await tester.pump();
    await tester.pump();
    expect(find.text('b 0').hitTestable(), findsOneWidget);
  });

  testWidgets('o respiro da página também conta', (tester) async {
    await _pump(tester, page: const _Page(margin: 200));
    expect(_Block.mounts.keys, ['a']);
  });

  testWidgets('ao rolar, o bloco aparece no mesmo quadro', (tester) async {
    final page = await _pump(tester);
    for (var at = 0.0; at < 2900; at += 300) {
      page.scroll.jumpTo(at);
      await tester.pump();
      final view = Offset.zero & const Size(390, 800);
      var covered = 0.0;
      for (final box in tester.widgetList<_Block>(find.byType(_Block))) {
        final rect = tester.getRect(find.byWidget(box)).intersect(view);
        if (rect.height > 0) covered += rect.height;
      }
      // Só o topo da página e as calhas ficam sem bloco.
      expect(covered, greaterThan(800 - 200 + at.clamp(0, 200) - 3 * 33 - 1));
    }
  });

  testWidgets('de uma ponta à outra num salto, sem buraco nem erro', (
    tester,
  ) async {
    final page = await _pump(tester);
    page.scroll.jumpTo(page.scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('h 0').hitTestable(), findsOneWidget);
    expect(_Block.mounts.keys, containsAll(_ids));
    page.scroll.jumpTo(0);
    await tester.pumpAndSettle();
    expect(_Block.mounts.values, everyElement(1));
  });

  testWidgets('a página que volta já rolada abre com os blocos à vista', (
    tester,
  ) async {
    await _pump(tester, page: const _Page(start: 1500));
    final blocks = find.byType(_Block).hitTestable();
    expect(blocks, findsAtLeastNWidgets(2));
  });

  testWidgets('o bloco montado guarda o estado fora da vista', (tester) async {
    final page = await _pump(tester);
    await tester.tap(find.text('a 0'));
    await tester.pump();
    page.scroll.jumpTo(2400);
    await tester.pump();
    page.scroll.jumpTo(0);
    await tester.pump();
    expect(find.text('a 1'), findsOneWidget);
    expect(_Block.mounts['a'], 1);
  });

  testWidgets('o modo monta todos, e sair dele não desmonta', (tester) async {
    final page = await _pump(tester);
    page.change(() => page.arranging = true);
    await tester.pumpAndSettle();
    expect(_Block.mounts.keys, containsAll(_ids));
    page.change(() => page.arranging = false);
    await tester.pumpAndSettle();
    expect(find.byType(_Block, skipOffstage: false), findsNWidgets(8));
    expect(_Block.mounts.values, everyElement(1));
  });

  testWidgets('o bloco por montar recebe o conteúdo mais novo', (tester) async {
    final page = await _pump(tester);
    page.change(() => page.grown = 300);
    await tester.pump();
    page.scroll.jumpTo(page.scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.text('h 0')).height, 300);
  });

  testWidgets('os de cima encolhem, e os de baixo aparecem sem rolar', (
    tester,
  ) async {
    final page = await _pump(tester);
    page.change(() => page.grown = 90);
    await tester.pump();
    expect(find.text('e 0').hitTestable(), findsOneWidget);
  });

  testWidgets('a janela cresce, e os blocos acompanham', (tester) async {
    await _pump(tester);
    tester.view.physicalSize = const Size(390, 2000);
    await tester.pump();
    expect(find.text('d 0').hitTestable(), findsOneWidget);
  });

  testWidgets('o leitor de tela não recebe o bloco por montar', (tester) async {
    final handle = tester.ensureSemantics();
    final page = await _pump(tester);
    expect(find.bySemanticsLabel('h 0'), findsNothing);
    page.scroll.jumpTo(page.scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('h 0'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('sem rolagem em volta, monta tudo', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    _Block.mounts.clear();
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: CntArrangeBoard(
            specs: _specs,
            layout: resolveLayout(_specs, _ids, null),
            lazy: true,
            onChanged: (_) {},
            blocks: {for (final id in _ids) id: _Block(id, 40)},
          ),
        ),
      ),
    );
    expect(_Block.mounts.keys, containsAll(_ids));
  });

  testWidgets('"Mostrar bloco" alcança o que ainda não foi montado', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    _Block.mounts.clear();
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: CntPageScaffold(
            arrange: CntArrangeSurface(
              id: 'teste',
              title: 'Teste',
              specs: _specs,
              defaults: (_, _) => _ids,
              lazy: true,
            ),
            lead: const [SizedBox(height: 300)],
            blocks: {for (final id in _ids) id: _Block(id, 400)},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_Block.mounts.keys, isNot(contains('h')));
    tester
        .element(find.byType(CntArrangeBoard))
        .read<ArrangeCubit>()
        .reveal('h');
    await tester.pumpAndSettle();
    expect(find.text('h 0').hitTestable(), findsOneWidget);
  });

  group('toque longo sem mover', () {
    // No modo, os de cima encolhem e a rolagem já está no topo: o bloco sobe, e
    // o dedo fica parado sobre outro.
    Future<(_PageState, TestGesture)> hold(WidgetTester tester) async {
      final page = await _pump(
        tester,
        page: const _Page(height: 500),
        window: const Size(390, 844),
      );
      final at = tester.getTopLeft(find.text('b 0')) + const Offset(60, 10);
      final finger = await tester.startGesture(at);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(page.arranging, isTrue);
      return (page, finger);
    }

    testWidgets('soltar não troca a ordem', (tester) async {
      final (page, finger) = await hold(tester);
      final before = page.layout;
      await finger.moveBy(const Offset(2, 3));
      await tester.pump(const Duration(milliseconds: 500));
      await finger.up();
      await tester.pumpAndSettle();
      expect(page.layout, same(before));
    });

    testWidgets('com movimento, o bloco muda de lugar', (tester) async {
      final (page, finger) = await hold(tester);
      for (var i = 0; i < 6; i++) {
        await finger.moveBy(const Offset(0, -90));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await finger.up();
      await tester.pumpAndSettle();
      expect(page.layout.order.first, 'b');
    });
  });
}

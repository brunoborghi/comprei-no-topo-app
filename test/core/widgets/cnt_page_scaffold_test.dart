import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:flutter/rendering.dart'
    show RenderParagraph, debugOnProfilePaint;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Dois blocos ao lado da coluna e um depois, na largura toda.
final surface = CntArrangeSurface(
  id: 'pagina',
  title: 'Página',
  specs: const [
    BlockSpec(id: 'corpo', title: 'Corpo'),
    BlockSpec(id: 'campo', title: 'Campo'),
    BlockSpec(id: 'lado', title: 'Lado', region: BlockRegion.side),
    BlockSpec(id: 'depois', title: 'Depois'),
  ],
  defaults: (_, _) => const ['corpo', 'campo', 'lado', 'depois'],
  beside: 2,
);

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget page, {
    double width = 1300,
    double height = 700,
    bool compact = false,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.withDensity(CntTheme.dark(), compact: compact),
        home: Material(child: page),
      ),
    );
  }

  Widget box(String name, {double height = 100}) =>
      SizedBox(key: ValueKey(name), height: height, child: Text(name));
  // A célula da grade usa a mesma chave, por fora.
  Rect rect(WidgetTester tester, String name) =>
      tester.getRect(find.byKey(ValueKey(name)).last);

  testWidgets('Margem, largura total e ritmo seguem a janela', (tester) async {
    for (final (width, margin, content) in [
      (390.0, 16.0, 358.0),
      (679.0, 16.0, 647.0),
      (680.0, 24.0, 632.0),
      (1439.0, 24.0, 1391.0),
      (1440.0, 32.0, 1376.0),
      (2200.0, 32.0, 2136.0),
    ]) {
      for (final compact in [false, true]) {
        await show(
          tester,
          CntPageScaffold(lead: [box('a')], body: [box('b'), box('c')]),
          width: width,
          compact: compact,
        );
        await tester.pumpAndSettle();
        final gap = CntDensity(compact: compact).sectionGap;
        expect(rect(tester, 'a').left, margin, reason: '$width');
        expect(rect(tester, 'a').width, content, reason: '$width');
        expect(rect(tester, 'b').top - rect(tester, 'a').bottom, gap);
        expect(rect(tester, 'c').top - rect(tester, 'b').bottom, gap);
      }
    }
  });

  testWidgets('A coluna lateral desce abaixo de 1200 e guarda o estado', (
    tester,
  ) async {
    final field = TextEditingController(text: 'busca');
    addTearDown(field.dispose);
    Widget page() => CntPageScaffold(
      lead: [box('valor')],
      arrange: surface,
      blocks: {
        'corpo': box('corpo'),
        'campo': const TextField(key: ValueKey('campo')),
        'lado': box('lado'),
      },
    );
    await show(tester, page());
    await tester.enterText(find.byType(TextField), 'PETR4');
    expect(rect(tester, 'lado').top, rect(tester, 'corpo').top);
    expect(rect(tester, 'lado').width, inInclusiveRange(320, 392));
    expect(rect(tester, 'lado').right, 1300 - 24);
    await show(tester, page(), width: 1199);
    expect(rect(tester, 'lado').top, greaterThan(rect(tester, 'campo').bottom));
    expect(rect(tester, 'lado').width, 1199 - 48);
    expect(find.text('PETR4'), findsOneWidget);
  });

  testWidgets('As abas ficam presas e o divisor aparece ao rolar', (
    tester,
  ) async {
    await show(
      tester,
      CntPageScaffold(
        tabs: box('abas', height: 48),
        controls: const SizedBox(key: ValueKey('ano'), width: 90, height: 40),
        body: [for (var i = 0; i < 12; i++) box('s$i', height: 200)],
      ),
    );
    double divider() => tester
        .widget<Opacity>(
          find.ancestor(
            of: find.byType(CntDivider),
            matching: find.byType(Opacity),
          ),
        )
        .opacity;
    expect(divider(), 0);
    expect(rect(tester, 'ano').left, greaterThan(rect(tester, 'abas').right));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(rect(tester, 'abas').top, 0);
    expect(divider(), 1);

    await show(
      tester,
      CntPageScaffold(
        tabs: box('abas', height: 48),
        controls: box('ano', height: 40),
        body: [box('s0')],
      ),
      width: 390,
    );
    await tester.pumpAndSettle();
    expect(rect(tester, 'ano').top, greaterThan(rect(tester, 'abas').bottom));
  });

  testWidgets('Todo estado ocupa a mesma área, sem rolagem', (tester) async {
    Rect? area;
    for (final status in CntPageStatus.values.skip(1)) {
      Widget at(String name) => Text(name, key: ValueKey(name));
      await show(
        tester,
        CntPageScaffold(
          status: status,
          tabs: box('abas', height: 48),
          body: [box('dado')],
          loading: at('loading'),
          empty: at('empty'),
          error: at('error'),
          masked: at('masked'),
        ),
      );
      expect(find.byKey(const ValueKey('dado')), findsNothing);
      final now = tester.getRect(
        find
            .ancestor(
              of: find.byKey(ValueKey(status.name)),
              matching: find.byType(ConstrainedBox),
            )
            .first,
      );
      area ??= now;
      expect(now, area);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(position.maxScrollExtent, 0);
    }
    // Sem widget próprio, as seções continuam e cuidam da máscara.
    await show(
      tester,
      CntPageScaffold(status: CntPageStatus.masked, body: [box('dado')]),
    );
    expect(find.byKey(const ValueKey('dado')), findsOneWidget);
  });

  testWidgets('O conteúdo e a coluna lateral vão de margem a margem', (
    tester,
  ) async {
    for (final (width, content) in [
      (390.0, 358.0),
      (1440.0, 1376.0),
      (2200.0, 2136.0),
      (2560.0, 2496.0),
    ]) {
      await show(
        tester,
        CntPageScaffold(
          lead: [box('a')],
          arrange: surface,
          blocks: {
            'corpo': box('corpo'),
            'campo': box('campo'),
            'lado': box('lado'),
            'depois': box('depois'),
          },
        ),
        width: width,
      );
      expect(rect(tester, 'a').width, content, reason: '$width');
      expect(rect(tester, 'depois').width, content, reason: '$width');
      expect(rect(tester, 'lado').right, rect(tester, 'a').right);
      if (width >= 1200) expect(rect(tester, 'lado').width, 392);
      expect(
        rect(tester, 'depois').top,
        greaterThanOrEqualTo(rect(tester, 'lado').bottom),
      );
    }
  });

  testWidgets('O rodapé fica preso, com a margem da página, e some na carga', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget page({Widget? footer, CntPageStatus status = CntPageStatus.ready}) =>
        CntPageScaffold(
          controller: scroll,
          status: status,
          loading: box('carga'),
          footer: footer,
          body: [for (var i = 0; i < 12; i++) box('s$i', height: 200)],
        );
    await show(tester, page());
    scroll.jumpTo(300);
    await tester.pump();
    await show(tester, page(footer: box('soma', height: 40)));
    // Entrar não mexe na rolagem nem no que está à vista.
    expect(scroll.offset, 300);
    final at = rect(tester, 'soma');
    expect((at.left, at.right), (24, 1300 - 24));
    expect(at.bottom, 700 - CntSpace.x3);
    scroll.jumpTo(900);
    await tester.pump();
    expect(rect(tester, 'soma'), at);
    expect(
      tester.getRect(find.byType(CustomScrollView)).bottom,
      lessThan(at.top),
    );
    await show(
      tester,
      page(footer: box('soma', height: 40), status: CntPageStatus.loading),
    );
    expect(find.text('soma'), findsNothing);
  });

  testWidgets('Rodapé alto rola no próprio espaço', (tester) async {
    await show(
      tester,
      CntPageScaffold(body: [box('corpo')], footer: box('soma', height: 900)),
      height: 400,
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(CustomScrollView)).height,
      greaterThanOrEqualTo(240),
    );
  });

  testWidgets('Com texto grande, a coluna lateral desce', (tester) async {
    for (final (scale, beside) in [(1.3, true), (1.5, false)]) {
      await show(
        tester,
        MediaQuery(
          data: MediaQueryData(
            size: const Size(1440, 700),
            textScaler: TextScaler.linear(scale),
          ),
          child: CntPageScaffold(
            arrange: surface,
            blocks: {'corpo': box('corpo'), 'lado': box('lado')},
          ),
        ),
        width: 1440,
      );
      expect(
        rect(tester, 'lado').top == rect(tester, 'corpo').top,
        beside,
        reason: '$scale',
      );
    }
  });

  testWidgets(
    'com coluna lateral, rolar não repinta e cada seção é uma camada',
    (tester) async {
      final tint = ValueNotifier(false);
      addTearDown(tint.dispose);
      await show(
        tester,
        CntPageScaffold(
          lead: [box('valor')],
          arrange: surface,
          blocks: {
            'corpo': ValueListenableBuilder(
              valueListenable: tint,
              builder: (_, on, child) => ColoredBox(
                color: on ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
                child: child,
              ),
              child: box('corpo', height: 900),
            ),
            'campo': box('outra'),
            'lado': box('lado'),
            'depois': box('largo', height: 900),
          },
        ),
      );
      final painted = <String>{};
      // Zerado aqui dentro: o teste confere as variáveis de depuração no fim.
      Future<void> watch(VoidCallback act) async {
        painted.clear();
        debugOnProfilePaint = (object) {
          if (object is RenderParagraph) painted.add(object.text.toPlainText());
        };
        try {
          act();
          await tester.pump();
        } finally {
          debugOnProfilePaint = null;
        }
      }

      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      await watch(() => position.jumpTo(40));
      // A primeira rolagem mostra o divisor das abas. As seções só se movem.
      expect(painted, isEmpty);
      await watch(() => tint.value = true);
      expect(painted, {'corpo'});
    },
  );

  testWidgets('com coluna lateral, a seção guarda o estado se outra entra', (
    tester,
  ) async {
    Widget page({required bool extra}) => CntPageScaffold(
      arrange: surface,
      blocks: {
        if (extra) 'corpo': box('aviso'),
        'campo': const TextField(),
        'depois': box('fim'),
        'lado': box('lado'),
      },
    );
    await show(tester, page(extra: false));
    await tester.enterText(find.byType(TextField), 'rascunho');
    final state = tester.state(find.byType(TextField));
    await show(tester, page(extra: true));
    expect(tester.state(find.byType(TextField)), same(state));
    expect(find.byKey(const ValueKey('aviso')), findsOneWidget);
  });
}

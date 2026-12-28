import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const term = CntTerm.retornoReal;

  Future<void> pump(WidgetTester tester, double width, Widget body) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(body: Center(child: body)),
      ),
    );
  }

  bool focused(WidgetTester tester, Finder finder) {
    final focus = FocusManager.instance.primaryFocus?.context;
    if (focus == null) return false;
    var inside = false;
    focus.visitAncestorElements((element) {
      inside = inside || element == tester.element(finder);
      return !inside;
    });
    return inside;
  }

  for (final width in [390.0, 1200.0]) {
    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets(
        'Ajuda abre com ${key.keyLabel} e devolve o foco ao fechar · $width',
        (tester) async {
          await pump(
            tester,
            width,
            CntTermHelp(
              term: term,
              child: CntTermLabel(
                term.label,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(focused(tester, find.byType(CntTermHelp)), isTrue);
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
          expect(find.text(term.help), findsOneWidget);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(find.text(term.help), findsNothing);
          expect(focused(tester, find.byType(CntTermHelp)), isTrue);
        },
      );
    }
  }

  testWidgets('O balão fica junto do termo, cabe na janela e fecha fora', (
    tester,
  ) async {
    for (final (at, scale) in [
      (Alignment.topLeft, 1.0),
      (Alignment.bottomRight, 1.0),
      (Alignment.bottomRight, 2.0),
    ]) {
      await pump(
        tester,
        1200,
        MediaQuery(
          data: MediaQueryData(
            size: const Size(1200, 800),
            textScaler: TextScaler.linear(scale),
          ),
          child: Align(
            alignment: at,
            child: CntTermHelp(
              term: term,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CntTermLabel(term.label, style: const TextStyle()),
                  const SizedBox(height: 80, child: Text('5,8%')),
                ],
              ),
            ),
          ),
        ),
      );
      final label = tester.getRect(find.byType(CntTermLabel));
      await tester.tap(find.text('5,8%'));
      await tester.pumpAndSettle();
      final balloon = tester.getRect(
        find
            .ancestor(
              of: find.text(term.help),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        const Rect.fromLTWH(0, 0, 1200, 800).contains(balloon.topLeft),
        isTrue,
      );
      expect(balloon.right, lessThanOrEqualTo(1200));
      expect(balloon.bottom, lessThanOrEqualTo(800));
      expect(balloon.width, lessThanOrEqualTo(320));
      expect(
        at == Alignment.topLeft
            ? balloon.top - label.bottom
            : label.top - balloon.bottom,
        closeTo(4, .1),
      );
      await tester.tapAt(const Offset(600, 20));
      await tester.pumpAndSettle();
      expect(find.text(term.help), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Leitor de tela recebe um só botão, com nome e dica', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      390,
      CntTermHelp(
        term: term,
        child: CntTermLabel(term.label, style: const TextStyle(fontSize: 14)),
      ),
    );
    expect(
      tester.getSemantics(find.byType(CntTermLabel)),
      isSemantics(
        label: term.label,
        hint: 'Abre a explicação',
        isButton: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('No cabeçalho, ordenar e pedir ajuda são botões separados', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var sorted = 0;
    await pump(
      tester,
      1200,
      SizedBox(
        width: 200,
        child: CntSortHeading(
          label: 'P/L',
          active: false,
          ascending: false,
          term: CntTerm.precoLucro,
          onPressed: () => sorted++,
        ),
      ),
    );
    final help = find.byTooltip('Entenda ${CntTerm.precoLucro.label}');
    expect(
      tester.getSemantics(
        find.descendant(of: help, matching: find.byType(Icon)),
      ),
      isSemantics(
        tooltip: 'Entenda ${CntTerm.precoLucro.label}',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.text('P/L'));
    expect(sorted, 1);
    await tester.tap(help);
    await tester.pumpAndSettle();
    expect(sorted, 1);
    expect(find.text(CntTerm.precoLucro.help), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('A aba selecionada é anunciada', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      390,
      CntUnderlineTabs<int>.labels(
        items: const [(id: 0, label: 'Análise'), (id: 1, label: 'Resultados')],
        selected: 1,
        onChanged: (_) {},
      ),
    );
    expect(
      tester.getSemantics(find.text('Resultados')),
      isSemantics(label: 'Resultados', isButton: true, isSelected: true),
    );
    semantics.dispose();
  });
}

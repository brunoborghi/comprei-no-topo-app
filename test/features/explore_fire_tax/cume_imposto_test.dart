import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_waterfall.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/imposto.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';

const _modes = [
  'Operações comuns',
  'Day trade',
  'Fundos imobiliários',
  'Imposto retido e DARF 6015',
];

void main() {
  // Altura de sobra: todas as etapas são montadas e medidas.
  testCume('Imposto de Renda', height: 9000, build: (_) => const TaxStory());

  Future<void> open(
    WidgetTester tester,
    double width, {
    TaxStoryState state = TaxStoryState.ready,
    bool masked = false,
    double height = 6000,
  }) async {
    await showCume(tester, TaxStory(state: state), (
      width: width,
      scale: 1,
      dark: true,
      masked: masked,
    ), height: height);
    await tester.pumpAndSettle();
  }

  Finder disclosure(String title) =>
      find.byWidgetPredicate((w) => w is CntDisclosure && w.title == title);
  final records = find.byKey(const ValueKey('registros'));
  Finder record(String text) =>
      find.descendant(of: records, matching: find.text(text));

  for (final (width, columns) in [
    (768.0, 1),
    (1440.0, 1),
    (1920.0, 2),
    (2560.0, 2),
  ]) {
    testWidgets('em ${width.toInt()} os registros têm $columns por linha', (
      tester,
    ) async {
      await open(tester, width);
      final first = tester.getTopLeft(record('VALE3').first);
      final second = tester.getTopLeft(record('ITUB4').first);
      if (columns == 2) {
        expect(second.dy, first.dy);
        expect(second.dx, greaterThan(first.dx));
      } else {
        expect(second.dx, first.dx);
        expect(second.dy, greaterThan(first.dy));
      }
      final amount = find.descendant(
        of: records,
        matching: find.textContaining('18.450,00'),
      );
      final gap =
          tester.getTopLeft(amount).dx -
          tester.getTopRight(record('VALE3').first).dx;
      expect(gap, lessThan(1000));
      // O sétimo, sozinho na linha, fica na coluna dele.
      expect(tester.getTopLeft(record('ITUB4').last).dx, first.dx);
    });
  }

  testWidgets('um só registro também fica em meia largura', (tester) async {
    await open(tester, 2560);
    await tester.tap(find.text('Rendimentos'));
    await tester.pumpAndSettle();
    final row = tester.getSize(
      find.descendant(of: records, matching: find.byType(CntDisclosure)),
    );
    expect(row.width, lessThan(1100));
  });

  testWidgets('abrir um registro aumenta a linha e o vizinho fica no alto', (
    tester,
  ) async {
    await open(tester, 2560);
    final top = tester.getTopLeft(record('ITUB4').first).dy;
    final next = tester.getTopLeft(record('HGLG11')).dy;
    await tester.tap(record('VALE3').first);
    await tester.pumpAndSettle();
    expect(record('Copiar referência'), findsOneWidget);
    expect(tester.getTopLeft(record('ITUB4').first).dy, top);
    expect(tester.getTopLeft(record('HGLG11')).dy, greaterThan(next));
    // Mudar a janela não fecha o que está aberto.
    await open(tester, 1440);
    expect(record('Copiar referência'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('abrir os dois registros de uma linha não estoura', (
    tester,
  ) async {
    await open(tester, 2560);
    await tester.tap(record('VALE3').first);
    await tester.pumpAndSettle();
    await tester.tap(record('ITUB4').first);
    await tester.pumpAndSettle();
    expect(record('Copiar referência'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('em 2560 a conta do gráfico já vem aberta, em uma coluna', (
    tester,
  ) async {
    await open(tester, 2560);
    final chart = tester.getRect(find.byType(CntWaterfall));
    final tops = [
      for (final mode in _modes) tester.getTopLeft(disclosure(mode)),
    ];
    expect({for (final at in tops) at.dx}, hasLength(1));
    expect(tops.first.dx, greaterThan(chart.right));
    for (var i = 1; i < tops.length; i++) {
      expect(tops[i].dy, greaterThan(tops[i - 1].dy));
    }
    // A conta acompanha a altura do gráfico.
    expect(find.text('Prejuízo que sobra'), findsOneWidget);
    expect(
      tester.getBottomLeft(disclosure(_modes.last)).dy,
      greaterThan(chart.bottom),
    );
  });

  testWidgets('em 1440 os itens da composição seguem fechados e em pares', (
    tester,
  ) async {
    await open(tester, 1440);
    expect(find.text('Prejuízo que sobra'), findsNothing);
    expect(
      tester.getTopLeft(disclosure(_modes[1])).dy,
      tester.getTopLeft(disclosure(_modes[0])).dy,
    );
  });

  testWidgets('o que a pessoa fechou ou abriu fica ao mudar a janela', (
    tester,
  ) async {
    await open(tester, 2560);
    await tester.tap(find.text(_modes.first));
    await tester.pumpAndSettle();
    expect(find.text('Prejuízo que sobra'), findsNothing);
    await open(tester, 1440);
    await open(tester, 2560);
    expect(find.text('Prejuízo que sobra'), findsNothing);
    await tester.tap(find.text(_modes.first));
    await tester.pumpAndSettle();
    await open(tester, 1440);
    expect(find.text('Prejuízo que sobra'), findsOneWidget);
  });

  testWidgets('a conta e o fechamento abertos juntos aumentam a linha', (
    tester,
  ) async {
    await open(tester, 2560);
    final note = find.textContaining('Os prejuízos passam');
    // Fechada a conta, o gráfico volta a ser o mais alto da linha. O que abre
    // depois passa da altura dele e precisa empurrar o resto.
    for (final mode in [_modes.first, _modes.last, _modes.first]) {
      await tester.tap(find.text(mode));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getBottomLeft(disclosure(_modes.last)).dy,
        lessThan(tester.getTopLeft(note).dy),
      );
    }
    expect(find.text('Conferir retenções'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a conta aberta não mostra valor com valores ocultos', (
    tester,
  ) async {
    await open(tester, 2560, masked: true);
    expect(find.text('Prejuízo que sobra'), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'R\$\s?\d'), findRichText: true),
      findsNothing,
    );
    expect(find.bySemanticsLabel(RegExp(r'R\$\s?\d')), findsNothing);
  });

  testWidgets('em 2560 os valores da conta terminam na borda do cabeçalho', (
    tester,
  ) async {
    await open(tester, 2560);
    final mode = disclosure(_modes.first);
    final rows = find.descendant(of: mode, matching: find.byType(CntKeyValue));
    expect(rows, findsWidgets);
    for (final row in rows.evaluate()) {
      expect(
        tester.getRect(find.byElementPredicate((e) => e == row)).right,
        tester.getRect(mode).right,
      );
    }
  });

  testWidgets('avisos e notas não ficam presos na largura de leitura', (
    tester,
  ) async {
    await open(tester, 2560);
    for (final start in ['O imposto estimado ainda', 'Os prejuízos passam']) {
      final line = tester.renderObject<RenderParagraph>(
        find.textContaining(start),
      );
      expect(line.size.height, line.getMaxIntrinsicHeight(double.infinity));
    }
  });

  testWidgets('o aviso do fim cabe em uma linha, na borda dos cards', (
    tester,
  ) async {
    for (final width in [390.0, 1440.0, 2560.0]) {
      await open(tester, width, height: 12000);
      final text = find.textContaining('Sem emissão de DARF');
      final notice = tester.getRect(
        find.ancestor(of: text, matching: find.byType(CntNotice)),
      );
      final card = tester.getRect(
        find
            .ancestor(
              of: find.textContaining('O PDF reúne'),
              matching: find.byType(CntCardSurface),
            )
            .first,
      );
      expect(notice.left, closeTo(card.left, .5), reason: '$width');
      expect(notice.right, closeTo(card.right, .5), reason: '$width');
      if (width < 2560) continue;
      final line = tester.renderObject<RenderParagraph>(text);
      expect(line.size.height, line.getMaxIntrinsicHeight(double.infinity));
    }
  });

  testWidgets('o resumo tem duas colunas em tela larga e uma no celular', (
    tester,
  ) async {
    final intro = find.textContaining('O PDF reúne');
    final facts = find.text('Meses calculados');
    final note = find.textContaining('Antes de declarar');
    final pdf = find.text('Gerar PDF');
    await open(tester, 2560);
    expect(
      tester.getTopLeft(facts).dx,
      greaterThan(tester.getRect(intro).right),
    );
    expect(tester.getTopLeft(note).dx, tester.getTopLeft(intro).dx);
    expect(
      tester.getBottomLeft(pdf).dy - tester.getTopLeft(intro).dy,
      lessThan(320),
    );
    await open(tester, 390, height: 12000);
    expect(
      tester.getTopLeft(facts).dy,
      greaterThan(tester.getBottomLeft(intro).dy),
    );
    expect(
      tester.getBottomLeft(facts).dy,
      lessThan(tester.getTopLeft(note).dy),
    );
  });

  testWidgets('a marca de conferido fica na altura da seta do registro', (
    tester,
  ) async {
    await open(tester, 1440);
    final row = find
        .ancestor(
          of: record('VALE3').first,
          matching: find.byType(CntDisclosure),
        )
        .first;
    Offset center(Type type) =>
        tester.getCenter(find.descendant(of: row, matching: find.byType(type)));
    expect(center(CntCheckbox).dy, closeTo(center(CntDisclosureArrow).dy, 1));
  });

  testWidgets('a falha ao trocar de ano segue no alto, com o seletor', (
    tester,
  ) async {
    await open(tester, 2560, state: TaxStoryState.yearFailed, height: 1440);
    expect(find.text('2025'), findsOneWidget);
    expect(tester.getBottomLeft(find.byType(CntLoadFailure)).dy, lessThan(720));
  });
}

import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/imposto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';

/// Dezembro da história "Fundos Listados": um FI-Infra com ganho, uma venda sem
/// regra e um fundo gravado em FIIs.
void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<void> show(
    WidgetTester tester, {
    double width = 1280,
    bool masked = false,
    TaxStoryState state = TaxStoryState.listedFunds,
    ValueChanged<CntPathTarget>? onOpen,
  }) async {
    final page = TaxStory(state: state);
    await showCume(
      tester,
      onOpen == null ? page : CntPathOpener(onOpen: onOpen, child: page),
      (width: width, scale: 1, dark: true, masked: masked),
      height: 6000,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Finder within(Finder of, String text) =>
      find.descendant(of: of, matching: find.textContaining(text));
  final rows = find.widgetWithText(CntDisclosure, 'Fundos Listados');

  /// O valor ao lado de [label] dentro de [row].
  Finder value(Finder row, String label, String text) => find.descendant(
    of: find.descendant(
      of: row,
      matching: find.widgetWithText(CntKeyValue, label),
    ),
    matching: find.textContaining(text, findRichText: true),
  );

  for (final width in [320.0, 390.0, 800.0, 1280.0]) {
    testWidgets('linhas isenta e a conferir · $width', (tester) async {
      await show(tester, width: width);
      expect(rows, findsNWidgets(2));
      final exempt = rows.at(0), review = rows.at(1);
      expect(within(exempt, 'ganho isento'), findsOneWidget);
      expect(within(exempt, '799,00'), findsOneWidget);
      expect(within(review, 'A conferir'), findsOneWidget);
      expect(within(review, r'R$'), findsNothing);
      expect(
        find.textContaining(
          RegExp(r'Fundos Listados: .*799,00 de ganho isento neste mês'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Fundos Listados').at(0));
      await tester.tap(find.text('Fundos Listados').at(1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(value(exempt, 'Ganho isento', '799,00'), findsOneWidget);
      expect(value(exempt, 'Imposto', 'Sem imposto'), findsOneWidget);
      expect(value(review, 'Vendas', '3.000,00'), findsOneWidget);
      for (final label in ['Custo com despesas', 'Resultado', 'Imposto']) {
        expect(value(review, label, 'A conferir'), findsOneWidget);
      }
      expect(value(review, 'Ganho isento', ''), findsNothing);
    });
  }

  testWidgets('mês sem total: total, selo e guia ficam a conferir', (
    tester,
  ) async {
    await show(tester);
    for (final label in ['Resultado', 'Imposto estimado']) {
      final metric = find.ancestor(
        of: find.text(label),
        matching: find.byType(CntMetric),
      );
      expect(
        find.descendant(of: metric, matching: find.text('A conferir')),
        findsOneWidget,
        reason: label,
      );
    }
    final guide = find.widgetWithText(
      CntDisclosure,
      'Imposto retido e DARF 6015',
    );
    expect(within(guide, 'A conferir'), findsOneWidget);
    expect(within(guide, 'Sem DARF'), findsNothing);
    await tester.tap(find.text('Imposto retido e DARF 6015'));
    await tester.pumpAndSettle();
    for (final label in ['Guia estimada', 'Diferença']) {
      expect(value(guide, label, 'A conferir'), findsOneWidget);
    }
    expect(
      within(guide, 'venda de Fundos Listados a conferir'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^Dezembro, .*A conferir$')),
      findsOneWidget,
    );
  });

  testWidgets('valores ocultos cobrem o dinheiro das linhas', (tester) async {
    await show(tester, masked: true, onOpen: (_) {});
    await tester.tap(find.text('Fundos Listados').at(0));
    await tester.tap(find.text('Fundos Listados').at(1));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(RegExp(r'R\$[  ]?\d'), findRichText: true),
      findsNothing,
    );
    expect(find.textContaining('799'), findsNothing);
    expect(within(rows.at(1), 'A conferir'), findsWidgets);
    expect(find.text('Abrir Raio-X'), findsOneWidget);
  });

  testWidgets('aviso de classe traz o texto da API e leva ao Raio-X', (
    tester,
  ) async {
    final opened = <CntPathTarget>[];
    await show(tester, onOpen: opened.add);
    expect(find.textContaining('FNDO11 está em FIIs'), findsOneWidget);
    await tester.tap(find.text('Abrir Raio-X'));
    expect(opened, [const CntAssetTarget('FNDO11')]);
  });

  testWidgets('sem os campos novos, a tela fica como antes', (tester) async {
    await show(tester, state: TaxStoryState.ready, onOpen: (_) {});
    expect(find.text('Fundos Listados'), findsNothing);
    expect(find.text('Abrir Raio-X'), findsNothing);
  });
}

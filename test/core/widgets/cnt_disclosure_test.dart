import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  Future<void> show(WidgetTester tester, Widget child, {bool still = false}) =>
      tester.pumpWidget(cntApp(child, privacy: privacy, still: still));

  testWidgets('Fechada, o resumo fica à vista e o conteúdo não existe', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const CntDisclosure(
        title: 'Vendas',
        summary: Text('Isento'),
        child: Text('Detalhe'),
      ),
    );
    expect(find.text('Isento'), findsOneWidget);
    expect(find.text('Detalhe'), findsNothing);
    final header = find.text('Vendas');
    expect(
      tester.getSemantics(header),
      isSemantics(
        label: 'Vendas\nIsento',
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
        hasTapAction: true,
      ),
    );
    final closed = tester.getSize(find.byType(CntDisclosure)).height;

    await tester.tap(header);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    final middle = tester.getSize(find.byType(CntDisclosure)).height;
    await tester.pumpAndSettle();
    final open = tester.getSize(find.byType(CntDisclosure)).height;
    expect(middle, inExclusiveRange(closed, open));
    expect(
      tester.getSemantics(header),
      isSemantics(hasExpandedState: true, isExpanded: true),
    );

    // Ao fechar, o conteúdo sai da leitura antes de terminar o movimento.
    await tester.tap(header);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('Detalhe'), findsOneWidget);
    expect(find.semantics.byLabel('Detalhe'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Detalhe'), findsNothing);
    semantics.dispose();
  });

  testWidgets('Resumo em duas linhas não encosta na divisória', (tester) async {
    Future<void> at(double width) => tester.pumpWidget(
      cntApp(
        const CntDisclosure(
          title: 'Fundos imobiliários',
          summary: Text('Resultado a compensar R\$ 1.234,56'),
          child: Text('Detalhe'),
        ),
        privacy: privacy,
        width: width,
      ),
    );
    final summary = find.textContaining('compensar');
    double bottom() =>
        tester.getBottomLeft(find.byType(CntDisclosure)).dy -
        tester.getBottomLeft(summary).dy;

    await at(600);
    expect(tester.getSize(find.byType(CntDisclosure)).height, CntSize.touch);
    await at(300);
    expect(
      tester.getTopLeft(summary).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.text('Fundos imobiliários')).dy,
      ),
    );
    expect(bottom(), greaterThanOrEqualTo(CntSpace.x2));
  });

  testWidgets('Abre pelo teclado, e na hora com o movimento reduzido', (
    tester,
  ) async {
    await show(
      tester,
      const CntDisclosure(title: 'Vendas', child: Text('Detalhe')),
      still: true,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump();
    expect(find.text('Detalhe'), findsOneWidget);
    final height = tester.getSize(find.byType(CntDisclosure)).height;
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(CntDisclosure)).height, height);
  });

  testWidgets('Num grupo de uma só, abrir fecha a outra', (tester) async {
    for (final single in [true, false]) {
      await show(
        tester,
        CntDisclosureGroup(
          key: ValueKey(single),
          single: single,
          children: const [
            CntDisclosure(
              title: 'A',
              initiallyExpanded: true,
              child: Text('Dentro de A'),
            ),
            CntDisclosure(title: 'B', child: Text('Dentro de B')),
          ],
        ),
      );
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      expect(find.text('Dentro de B'), findsOneWidget);
      expect(find.text('Dentro de A'), single ? findsNothing : findsOneWidget);
    }
  });

  testWidgets('Controlada, só pede; com nome, lembra na página', (
    tester,
  ) async {
    final asked = <bool>[];
    await show(
      tester,
      CntDisclosure(
        title: 'A',
        expanded: false,
        onChanged: asked.add,
        child: const Text('Detalhe'),
      ),
    );
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(asked, [true]);
    expect(find.text('Detalhe'), findsNothing);

    final bucket = PageStorageBucket();
    Widget page(bool on) => PageStorage(
      bucket: bucket,
      child: on
          ? const CntSectionCard(
              title: 'Risco',
              collapsible: true,
              rememberAs: 'risco',
              child: Text('Dentro'),
            )
          : const SizedBox(),
    );
    await show(tester, page(true));
    expect(find.text('Dentro'), findsOneWidget);
    await tester.tap(find.text('Risco'));
    await tester.pumpAndSettle();
    await show(tester, page(false));
    await show(tester, page(true));
    expect(find.text('Dentro'), findsNothing);
  });
}

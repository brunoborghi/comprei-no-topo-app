import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_provenance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    double width = 1280,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 800),
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: 200, child: child),
            ),
          ),
        ),
      ),
    );
  }

  Widget metric(CntOrigin origin) => CntMetric.withProvenance(
    label: 'Margem',
    value: const Text('0,0%'),
    origin: origin,
  );

  Color? dot(WidgetTester tester) =>
      ((tester
                  .widgetList<Container>(find.byType(Container))
                  .firstWhere((w) => w.constraints?.maxWidth == 6)
                  .decoration!)
              as BoxDecoration)
          .color;

  for (final (status, ink) in [
    (CntOriginStatus.current, CntColors.dark.positive),
    (CntOriginStatus.stale, CntColors.dark.warning),
    (CntOriginStatus.estimated, CntColors.dark.textTertiary),
  ]) {
    testWidgets('${status.label}: ponto e origem', (tester) async {
      final semantics = tester.ensureSemantics();
      var opened = 0;
      await pump(
        tester,
        metric(
          CntOrigin(
            status: status,
            source: 'CVM',
            period: 'Até 30/09/2026',
            published: DateTime(2026, 11, 12),
            formula: 'Lucro ÷ receita',
            reason: 'Um motivo.',
            onOpenDocument: () => opened++,
          ),
        ),
      );
      expect(dot(tester), ink);
      expect(find.text('0,0%'), findsOneWidget);
      final node = tester.getSemantics(find.byType(MergeSemantics));
      expect(node.label, 'Margem\n${status.label}\n0,0%');
      expect(node, isSemantics(isButton: true, hint: 'Abre a origem do dado'));
      await tester.tap(find.text('0,0%'));
      await tester.pumpAndSettle();
      for (final text in [
        status.label,
        'CVM',
        'Até 30/09/2026',
        '12/11/2026',
        'Lucro ÷ receita',
        'Um motivo.',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      // O que falta não vira linha vazia.
      expect(find.text('Coleta'), findsNothing);
      await tester.tap(find.text('Abrir documento da CVM'));
      expect(opened, 1);
      semantics.dispose();
    });
  }

  testWidgets('Indisponível mostra travessão e motivo, nunca zero', (
    tester,
  ) async {
    await pump(
      tester,
      metric(
        const CntOrigin(
          status: CntOriginStatus.unavailable,
          reason: 'Balanço ainda não publicado.',
        ),
      ),
    );
    expect(find.text('0,0%'), findsNothing);
    expect(find.text('—'), findsOneWidget);
    expect(dot(tester), isNull);
    await tester.tap(find.text('—'));
    await tester.pumpAndSettle();
    expect(find.text('Indisponível'), findsOneWidget);
    expect(find.text('Balanço ainda não publicado.'), findsOneWidget);
    expect(find.text('Abrir documento da CVM'), findsNothing);
  });

  testWidgets('Sem motivo, indisponível não compila a origem', (tester) async {
    CntOriginStatus status() => CntOriginStatus.unavailable;
    expect(() => CntOrigin(status: status()), throwsAssertionError);
  });

  testWidgets('No celular abre folha, com o termo antes da origem', (
    tester,
  ) async {
    await pump(
      tester,
      const CntMetric.withProvenance(
        term: CntTerm.retornoPatrimonio,
        value: Text('18,4%'),
        origin: CntOrigin(status: CntOriginStatus.current, source: 'CVM'),
      ),
      width: 360,
      scale: 2,
    );
    await tester.tap(find.text('18,4%'));
    await tester.pumpAndSettle();
    expect(find.text(CntTerm.retornoPatrimonio.help), findsOneWidget);
    expect(find.text('CVM'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Fechar origem'));
    await tester.pumpAndSettle();
    expect(find.text('CVM'), findsNothing);
  });

  testWidgets('Só o ponto tem 44 px no toque e diz de quem é', (tester) async {
    final semantics = tester.ensureSemantics();
    const origin = CntOrigin(status: CntOriginStatus.stale, source: 'CVM');
    await pump(
      tester,
      const Align(
        alignment: Alignment.topLeft,
        child: CntProvenance(origin, label: 'P/L'),
      ),
      width: 360,
    );
    expect(tester.getSize(find.byType(CntProvenance)), const Size(44, 44));
    expect(
      find.bySemanticsLabel(RegExp('Origem de P/L\nDado defasado')),
      findsOneWidget,
    );
    semantics.dispose();
  });
}

import 'dart:ui' show SemanticsRole;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  double fill(WidgetTester tester) => tester
      .widget<FractionallySizedBox>(find.byType(FractionallySizedBox))
      .widthFactor!;

  testWidgets('Cresce do zero, anda na atualização e para em 100%', (
    tester,
  ) async {
    Widget bar(double value) =>
        cntApp(CntProgress(value, label: 'Meta'), privacy: privacy);
    await tester.pumpWidget(bar(.5));
    expect(fill(tester), 0);
    await tester.pump(const Duration(milliseconds: 300));
    expect(fill(tester), inExclusiveRange(0, .5));
    await tester.pumpAndSettle();
    expect(fill(tester), .5);
    await tester.pumpWidget(bar(1.4));
    await tester.pump(const Duration(milliseconds: 221));
    await tester.pump();
    expect(fill(tester), 1);
    await tester.pumpWidget(bar(-1));
    await tester.pumpAndSettle();
    expect(fill(tester), 0);
  });

  testWidgets('O contorno do trilho tem 3:1 sobre o fundo', (tester) async {
    for (final theme in [CntTheme.light(), CntTheme.dark()]) {
      await tester.pumpWidget(
        cntApp(
          const CntProgress(.2, label: 'Meta'),
          privacy: privacy,
          still: true,
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
      final c = tester.element(find.byType(CntProgress)).cnt;
      final track = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(CntProgress),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .firstWhere((box) => box.border != null);
      for (final ground in [c.canvas, c.card]) {
        final edge = Color.alphaBlend(track.border!.top.color, ground);
        final light = [edge, ground].map((v) => v.computeLuminance()).toList()
          ..sort();
        expect(
          (light.last + .05) / (light.first + .05),
          greaterThanOrEqualTo(3),
        );
      }
    }
  });

  testWidgets('Papel de progresso com valor, mínimo e máximo', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      cntApp(
        const CntProgress(1.24, label: 'Limite', detail: Text('124%')),
        privacy: privacy,
        still: true,
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel('Limite'));
    final data = node.getSemanticsData();
    expect(data.role, SemanticsRole.progressBar);
    expect((data.value, data.minValue, data.maxValue), ('100%', '0', '100'));
    expect(find.text('124%'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets(
    'Sem valor conhecido a barra anda, e com movimento reduzido não',
    (tester) async {
      for (final still in [false, true]) {
        await tester.pumpWidget(
          cntApp(
            const CntProgress(null, label: 'Lendo'),
            privacy: privacy,
            still: still,
          ),
        );
        await tester.pump();
        expect(tester.binding.hasScheduledFrame, !still);
        await tester.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets('Com valores ocultos o peso e o andamento ficam', (tester) async {
    final semantics = tester.ensureSemantics();
    const weight = CntProgress.weight(10, max: 40, text: '12,4% da carteira');
    await tester.pumpWidget(cntApp(weight, privacy: privacy));
    await tester.pumpAndSettle();
    expect(fill(tester), .25);
    expect(find.bySemanticsLabel('12,4% da carteira'), findsOneWidget);
    await privacy.setMasked(true);
    await tester.pumpAndSettle();
    expect(fill(tester), .25);
    expect(find.bySemanticsLabel('12,4% da carteira'), findsOneWidget);
    await tester.pumpWidget(
      cntApp(const CntProgress(.5, label: 'Meta'), privacy: privacy),
    );
    await tester.pumpAndSettle();
    expect(fill(tester), .5);
    semantics.dispose();
  });

  testWidgets('Parte pequena continua visível e a legenda diz o valor real', (
    tester,
  ) async {
    final bar = CntSplitBar(
      parts: const [
        CntSplitPart(label: 'Altas', value: 999, color: Colors.green),
        CntSplitPart(label: 'Quedas', value: 1, color: Colors.red),
        CntSplitPart(label: 'Estáveis', value: 0, color: Colors.grey),
      ],
    );
    await tester.pumpWidget(cntApp(bar, privacy: privacy));
    Finder part(Color color) => find.byWidgetPredicate(
      (widget) => widget is ColoredBox && widget.color == color,
    );
    expect(tester.getSize(part(Colors.red)).width, greaterThan(600 * .019));
    expect(part(Colors.grey), findsNothing);
    expect(find.text('0,1%'), findsOneWidget);
    expect(find.text('0,0%'), findsOneWidget);
    await privacy.setMasked(true);
    await tester.pump();
    expect(part(Colors.red), findsNothing);
    expect(find.text('0,1%'), findsNothing);
    expect(find.text('•••••'), findsNWidgets(3));
  });

  testWidgets('A legenda isola, restaura e avisa o hover', (tester) async {
    int? isolated, hovered;
    await tester.pumpWidget(
      cntApp(
        StatefulBuilder(
          builder: (context, update) => CntLegend(
            items: const [
              CntLegendItem(label: 'Ações', color: Colors.blue),
              CntLegendItem(label: 'FIIs', color: Colors.teal),
            ],
            isolated: isolated,
            onIsolate: (next) => update(() => isolated = next),
            onHover: (next) => hovered = next,
          ),
        ),
        privacy: privacy,
      ),
    );
    await tester.tap(find.text('Ações'));
    await tester.pump();
    expect(isolated, 0);
    double shown() => tester
        .widgetList<Opacity>(
          find.ancestor(of: find.text('FIIs'), matching: find.byType(Opacity)),
        )
        .fold(1, (value, layer) => value * layer.opacity);
    expect(shown(), CntOpacity.disabled);
    await tester.tap(find.text('Ações'));
    await tester.pump();
    expect(isolated, isNull);
    expect(shown(), 1);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(1000, 700));
    await mouse.moveTo(tester.getCenter(find.text('FIIs')));
    expect(hovered, 1);
    await mouse.moveTo(const Offset(1000, 700));
    expect(hovered, isNull);
  });

  testWidgets('Celular estreito com texto a 200%', (tester) async {
    for (final layout in CntLegendLayout.values) {
      await tester.pumpWidget(
        cntApp(
          CntLegend(
            layout: layout,
            items: const [
              CntLegendItem(
                label: 'Renda fixa e Tesouro Direto',
                color: Colors.blue,
                value: 'R\$ 18.240,00',
                percent: '62,1%',
              ),
            ],
          ),
          privacy: privacy,
          width: 320,
          scale: 2,
          theme: CntTheme.light(highContrast: true),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });
}

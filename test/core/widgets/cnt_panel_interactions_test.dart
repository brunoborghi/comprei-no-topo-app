import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('O painel mantém o rascunho ao alternar entre folha e lateral', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(highContrast: true),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showCntRightDrawer<void>(
                context: context,
                title: 'Conferência da posição',
                subtitle: 'Dados em edição',
                body: const TextField(),
              ),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    final close = find.byTooltip('Fechar painel');
    // O desenho tem 40; o alvo, com a margem invisível, tem 44.
    final target = find.ancestor(of: close, matching: find.byType(IconButton));
    expect(tester.getSize(target).shortestSide, greaterThanOrEqualTo(44));
    await tester.enterText(find.byType(TextField), 'Rascunho');
    tester.view.physicalSize = const Size(1200, 844);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cnt-detail-drawer')), findsOneWidget);
    expect(find.text('Rascunho'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(close, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arrastar, fechar e Escape respeitam o bloqueio da edição', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var blocked = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showCntRightDrawer<void>(
                context: context,
                title: 'Edição',
                body: PopScope<void>(
                  canPop: false,
                  onPopInvokedWithResult: (didPop, _) {
                    if (!didPop) blocked++;
                  },
                  child: const Text('Alterações em curso'),
                ),
              ),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    final title = find.text('Edição');
    final before = tester.getTopLeft(title);
    await tester.dragFrom(
      tester.getRect(find.byType(BottomSheet)).topCenter + const Offset(0, 8),
      const Offset(0, 550),
    );
    await tester.pumpAndSettle();
    expect(blocked, 1);
    expect(tester.getTopLeft(title), before);
    await tester.tap(find.byTooltip('Fechar painel'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(blocked, 3);
    expect(find.text('Alterações em curso'), findsOneWidget);
  });

  testWidgets('Rodapé e cabeçalho cabem com teclado e fonte ampliada', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(highContrast: true),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(2),
            viewInsets: const EdgeInsets.only(bottom: 240),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showCntRightDrawer<void>(
                context: context,
                title: 'Uma posição com título e descrição extensos',
                subtitle: 'Informações complementares para revisão',
                body: const TextField(),
                footer: FilledButton(
                  onPressed: () {},
                  child: const Text('Salvar alterações da carteira'),
                ),
              ),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byType(BottomSheet)).dy,
      lessThanOrEqualTo(240),
    );
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Fechar painel'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('Foco e ponteiro permanecem visíveis sobre conteúdo opaco', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(highContrast: true),
        home: Scaffold(
          body: CntPressable(
            focusNode: focus,
            onTap: () => taps++,
            child: const ColoredBox(
              color: Colors.white,
              child: SizedBox.square(dimension: 48),
            ),
          ),
        ),
      ),
    );
    ShapeDecoration decoration() =>
        tester
                .widgetList<DecoratedBox>(
                  find.descendant(
                    of: find.byType(CntPressable),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .singleWhere(
                  (box) => box.position == DecorationPosition.foreground,
                )
                .decoration
            as ShapeDecoration;
    final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await pointer.addPointer(location: const Offset(200, 200));
    addTearDown(pointer.removePointer);
    await pointer.moveTo(tester.getCenter(find.byType(CntPressable)));
    await tester.pumpAndSettle();
    expect(decoration().color, isNotNull);
    CntFocusRingPainter? ring() => tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(CntFocusRing),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((paint) => paint.foregroundPainter)
        .whereType<CntFocusRingPainter>()
        .firstOrNull;
    expect(ring(), isNull);
    focus.requestFocus();
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(ring()!.color, CntColors.lightHighContrast.focus);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('Desabilitado esmaece e sai do foco; só conteúdo não esmaece', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: Column(
            children: [
              CntPressable(
                enabled: false,
                onTap: () {},
                child: const Text('Desabilitado'),
              ),
              const CntPressable(onTap: null, child: Text('Conteúdo')),
            ],
          ),
        ),
      ),
    );
    double opacity(String text) => tester
        .widget<Opacity>(
          find.ancestor(of: find.text(text), matching: find.byType(Opacity)),
        )
        .opacity;
    expect(opacity('Desabilitado'), CntOpacity.disabled);
    expect(opacity('Conteúdo'), 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
  });

  testWidgets('O indicador acompanha o slider e as setas ajustam o valor', (
    tester,
  ) async {
    var value = 5.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(highContrast: true),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, update) => CntSlider(
              value: value,
              min: 0,
              max: 10,
              divisions: 10,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              semanticFormatterCallback: (v) => '${v.round()} pontos',
              onChanged: (next) => update(() => value = next),
            ),
          ),
        ),
      ),
    );
    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.padding, const EdgeInsets.symmetric(horizontal: 18));
    expect(find.semantics.byValue('5 pontos'), findsOne);
    final focus = CntColors.darkHighContrast.focus;
    final box = find.byType(CntSlider);
    expect(box, isNot(paints..circle(color: focus)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(box, paints..circle(color: focus));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(value, 6);
    expect(find.semantics.byValue('6 pontos'), findsOne);
  });

  testWidgets('Avatar sem foto legível no fundo grafite e com escala maior', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: const Scaffold(
          body: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Row(
              children: [
                CntUserAvatar(initials: ' ABC ', size: 28),
                CntUserAvatar(initials: '', photoUrl: 'https://'),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('ABC'), findsOneWidget);
    expect(find.byIcon(LucideIcons.userRound), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    final circle =
        tester
                .widget<Container>(
                  find.descendant(
                    of: find.byType(CntUserAvatar).first,
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration;
    expect(circle.color!.a, 1);
    expect(tester.takeException(), isNull);
  });
}

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('faixas de largura', () {
    expect(
      [
        for (final width in [320, 599, 600, 767, 768, 1199, 1200, 1440, 1441])
          CntBreakpoint.forWidth(width.toDouble()).name,
      ],
      [
        'compact', 'compact', 'medium', 'medium', 'tablet', 'tablet', //
        'desktop', 'desktop', 'wide',
      ],
    );
  });

  testWidgets('movimento reduzido zera as durações', (tester) async {
    for (final reduced in [false, true]) {
      late CntMotion motion;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Builder(
            builder: (context) {
              motion = CntMotion.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(
        [motion.instant, motion.fast, motion.base, motion.slow],
        reduced
            ? List.filled(4, Duration.zero)
            : [90, 140, 220, 320].map((ms) => Duration(milliseconds: ms)),
      );
    }
  });

  test('só o que flutua tem sombra e superfície própria', () {
    for (final c in [CntColors.dark, CntColors.light]) {
      expect(CntElevation.flat.shadows(c), isEmpty);
      expect(CntElevation.flat.surface(c), c.card);
      expect(CntElevation.flat.side(c).color, c.borderSubtle);
      for (final level in [CntElevation.raised, CntElevation.floating]) {
        expect(level.shadows(c), hasLength(c.isDarkPalette ? 1 : 2));
        final box = level.decoration(c, CntRadius.panels);
        expect(box.color, c.overlay);
        // A forma desenha a sombra: dita de novo na caixa, ela sairia dobrada.
        expect(box.shadows, isNull);
        expect(box.shape, level.shape(c, CntRadius.panels));
        final shape = level.shape(c, CntRadius.panels);
        expect(shape.copyWith().shadows, level.shadows(c));
        expect(shape, level.shape(c, CntRadius.panels));
      }
    }
  });

  test('canto superelíptico de controle a camada, e circular no resto', () {
    for (final radius in [
      CntRadius.controls,
      CntRadius.panels,
      CntRadius.cards,
      CntRadius.dialogs,
      CntRadius.sheets,
      const BorderRadius.horizontal(left: Radius.circular(CntRadius.overlay)),
    ]) {
      expect(CntShape.border(radius), isA<RoundedSuperellipseBorder>());
    }
    for (final radius in [CntRadius.tags, CntRadius.pills, BorderRadius.zero]) {
      expect(CntShape.border(radius), isA<RoundedRectangleBorder>());
    }
    final box = CntShape.box(
      radius: CntRadius.cards,
      side: const BorderSide(width: CntStroke.focus),
    );
    // A borda continua a reservar o próprio espaço, como numa BoxDecoration.
    expect(box.padding, const EdgeInsets.all(CntStroke.focus));
  });

  test('realce de topo só na camada flutuante do tema escuro', () {
    bool light(CntColors c, CntElevation level) =>
        level.shape(c, CntRadius.panels).topLight;
    for (final level in [CntElevation.raised, CntElevation.floating]) {
      expect(light(CntColors.dark, level), isTrue);
      expect(light(CntColors.light, level), isFalse);
    }
    expect(light(CntColors.dark, CntElevation.flat), isFalse);
    // De um canto ao outro, sem invadir a curva, e no primeiro pixel.
    final shape = CntElevation.floating.shape(
      CntColors.dark,
      CntRadius.dialogs,
    );
    expect(
      (Canvas canvas) =>
          shape.paint(canvas, const Rect.fromLTWH(0, 0, 200, 90)),
      paints
        ..rsuperellipse()
        ..rsuperellipse()
        ..line(p1: const Offset(24, .5), p2: const Offset(176, .5)),
    );
  });

  testWidgets('a sombra da forma fica só do lado de fora', (tester) async {
    final shape = CntElevation.raised.shape(CntColors.light, CntRadius.panels);
    expect(
      (Canvas canvas) => shape.paint(canvas, const Rect.fromLTWH(0, 0, 90, 40)),
      paints
        ..save()
        ..clipPath(
          pathMatcher: isPathThat(
            includes: const [Offset(45, 46)],
            excludes: const [Offset(45, 20)],
          ),
        )
        ..rsuperellipse()
        ..rsuperellipse()
        ..restore(),
    );
  });

  Future<FocusNode> pump(WidgetTester tester, {BorderRadius? radius}) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Center(
          child: CntPressable(
            focusNode: node,
            borderRadius: radius ?? CntRadius.controls,
            onTap: () {},
            child: const SizedBox.square(dimension: 48),
          ),
        ),
      ),
    );
    return node;
  }

  CntFocusRingPainter? ring(WidgetTester tester) => tester
      .widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(CntFocusRing),
          matching: find.byType(CustomPaint),
        ),
      )
      .map((paint) => paint.foregroundPainter)
      .whereType<CntFocusRingPainter>()
      .firstOrNull;

  testWidgets('anel de 2 px, afastado 2 px, só com teclado', (tester) async {
    final node = await pump(tester);
    node.requestFocus();
    await tester.pumpAndSettle();
    expect(ring(tester), isNull, reason: 'Foco por toque');
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    final painter = ring(tester)!;
    expect(
      (Canvas canvas) => painter.paint(canvas, const Size.square(48)),
      paints..rsuperellipse(
        rsuperellipse: RSuperellipse.fromRectAndRadius(
          const Rect.fromLTWH(-3, -3, 54, 54),
          const Radius.circular(CntRadius.control + 3),
        ),
        strokeWidth: 2,
        color: CntColors.dark.focus,
      ),
    );
    expect(tester.getSize(find.byType(CntPressable)), const Size(48, 48));
  });

  testWidgets('alvo de cantos retos recebe o anel por dentro', (tester) async {
    final node = await pump(tester, radius: BorderRadius.zero);
    node.requestFocus();
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    final painter = ring(tester)!;
    expect(
      (Canvas canvas) => painter.paint(canvas, const Size.square(48)),
      paints..rrect(
        rrect: RRect.fromRectAndRadius(
          const Rect.fromLTWH(1, 1, 46, 46),
          Radius.zero,
        ),
      ),
    );
  });
}

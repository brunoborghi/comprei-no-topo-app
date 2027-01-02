import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek_scene.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _size = Size(1200, 800);

void main() {
  late ValueNotifier<double> progress, pointer;
  setUp(() {
    progress = ValueNotifier(0);
    pointer = ValueNotifier(0);
  });
  tearDown(() {
    progress.dispose();
    pointer.dispose();
  });

  Future<void> open(
    WidgetTester tester, {
    ThemeData? theme,
    bool still = false,
  }) async {
    tester.view
      ..physicalSize = _size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? CntTheme.dark(),
        home: MediaQuery(
          data: MediaQueryData(size: _size, disableAnimations: still),
          child: CntTrekScene(progress: progress, pointer: pointer),
        ),
      ),
    );
  }

  Finder inScene(Type type) => find.descendant(
    of: find.byType(CntTrekScene),
    matching: find.byType(type),
  );

  Future<Uint8List> image(WidgetTester tester) async => (await tester.runAsync(
    () async {
      final image = await tester
          .renderObject<RenderRepaintBoundary>(inScene(RepaintBoundary))
          .toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return bytes!.buffer.asUint8List();
    },
  ))!;

  /// A altura do cume das três cadeias, da do fundo à da frente, a cada px.
  List<List<double>> ridges(WidgetTester tester) {
    final canvas = TestRecordingCanvas();
    tester
        .widget<CustomPaint>(inScene(CustomPaint))
        .painter!
        .paint(canvas, _size);
    final fills = [
      for (final call in canvas.invocations)
        if (call.invocation.memberName == #drawPath)
          if (call.invocation.positionalArguments
              case [final Path path, final Paint paint]
              when paint.style == PaintingStyle.fill)
            path,
    ].take(3);
    return [
      for (final path in fills)
        [
          for (var x = 0.0; x < _size.width; x++)
            () {
              var low = 0.0, high = _size.height - 1;
              while (high - low > .05) {
                final y = (low + high) / 2;
                path.contains(Offset(x, y)) ? high = y : low = y;
              }
              return high;
            }(),
        ],
    ];
  }

  /// Quantos px para a esquerda [after] andou em relação a [before].
  int shift(List<double> before, List<double> after) {
    var best = 0, least = double.infinity;
    for (var s = 0; s <= 60; s++) {
      var error = 0.0;
      for (var x = 0; x < before.length - 60; x += 4) {
        error += (after[x] - before[x + s]).abs();
      }
      if (error < least) (best, least) = (s, error);
    }
    return best;
  }

  testWidgets('o mesmo progresso e o mesmo ponteiro pintam a mesma imagem', (
    tester,
  ) async {
    await open(tester);
    for (final t in [0.0, 1.4, 2.0, 3.0, 4.5, 6.0]) {
      progress.value = t;
      pointer.value = .4;
      await tester.pump();
      final first = await image(tester);
      progress.value = (t + 2) % 6;
      pointer.value = -1;
      await tester.pump(const Duration(seconds: 3));
      expect(await image(tester), isNot(equals(first)), reason: '$t');
      progress.value = t;
      pointer.value = .4;
      await tester.pump(const Duration(seconds: 7));
      expect(await image(tester), equals(first), reason: '$t');
    }
  });

  testWidgets('a cadeia da frente anda mais que a do fundo', (tester) async {
    await open(tester);
    progress.value = 1.5;
    await tester.pump();
    final before = ridges(tester);
    expect(before, hasLength(3));

    pointer.value = 1;
    final pointed = ridges(tester);
    expect(
      [for (var i = 0; i < 3; i++) shift(before[i], pointed[i])],
      [4, 9, 17],
    );

    pointer.value = 0;
    progress.value = 1.56;
    final scrolled = ridges(tester);
    final moved = [for (var i = 0; i < 3; i++) shift(before[i], scrolled[i])];
    final view = CntTrekView(
      width: _size.width,
      height: _size.height,
      phone: false,
    );
    final camera =
        view.camera(CntTrek.position(1.56)) -
        view.camera(CntTrek.position(1.5));
    expect(moved[0], closeTo(camera * .10, 1));
    expect(moved[1], closeTo(camera * .22, 1));
    expect(moved[2], closeTo(camera * .42, 1));
    expect(moved[0], lessThan(moved[1]));
    expect(moved[1], lessThan(moved[2]));
  });

  testWidgets('a cena é a mesma nos dois temas', (tester) async {
    progress.value = 2;
    await open(tester);
    final dark = await image(tester);
    await tester.pumpWidget(const SizedBox());
    await open(tester, theme: CntTheme.light());
    expect(await image(tester), equals(dark));
  });

  testWidgets(
    'parada, não repinta; com movimento reduzido, ignora o ponteiro',
    (tester) async {
      progress.value = 1;
      await open(tester, still: true);
    await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      final before = await image(tester);
      pointer.value = 1;
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pump();
      expect(await image(tester), equals(before));
      // A cena continua seguindo a rolagem.
      progress.value = 1.5;
      expect(tester.binding.hasScheduledFrame, isTrue);
    },
  );

  testWidgets('pinta em qualquer tamanho e com texto grande', (tester) async {
    for (final size in [
      Size.zero,
      const Size(320, 480),
      const Size(3000, 1400),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(highContrast: true),
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Center(
              child: SizedBox.fromSize(
                size: size,
                child: CntTrekScene(progress: progress),
              ),
            ),
          ),
        ),
      );
      for (var t = 0.0; t <= 6; t += .25) {
        progress.value = t;
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
    }
  });
}

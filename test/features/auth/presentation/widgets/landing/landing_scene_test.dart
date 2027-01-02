import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek_scene.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_page.dart';
import 'package:comprei_no_topo_app/widgetbook/palette_math.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  Future<void> open(
    WidgetTester tester,
    Size size, {
    bool still = false,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: app!,
        ),
        home: BlocProvider<AuthBloc>.value(
          value: _MockAuthBloc(),
          child: const LandingPage(isBusy: false, installed: false),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> goTo(WidgetTester tester, double t) async {
    tester
        .widget<CustomScrollView>(find.byType(CustomScrollView))
        .controller!
        .jumpTo(CntTrek.segment(tester.view.physicalSize.height) * t);
    await tester.pump();
  }

  /// Só a cena, sem os painéis, em RGBA.
  Future<Uint8List> paint(WidgetTester tester) async {
    final scene = tester.renderObject<RenderRepaintBoundary>(
      find
          .descendant(
            of: find.byType(CntTrekScene),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );
    return (await tester.runAsync(() async {
      final image = await scene.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return bytes!.buffer.asUint8List();
    }))!;
  }

  for (final size in [
    const Size(1440, 900),
    const Size(1366, 650),
    const Size(1024, 768),
    const Size(768, 1024),
    const Size(390, 844),
    const Size(360, 640),
  ]) {
    testWidgets('o texto dos painéis tem contraste AA sobre o céu em $size', (
      tester,
    ) async {
      await open(tester, size);
      final low = <String>[];
      for (final stop in LandingStop.values) {
        await goTo(tester, stop.index.toDouble());
        final copy = stop.copy;
        final sky = await paint(tester);
        for (final text in [
          copy.overline,
          copy.title,
          ?copy.lead,
          copy.body,
          ?copy.hint,
        ]) {
          // No celular, a Chegada troca o texto pelo cartão.
          final found = find.text(text);
          if (found.evaluate().isEmpty) continue;
          final line = tester.renderObject<RenderParagraph>(
            find.descendant(of: found, matching: find.byType(RichText)),
          );
          final style = line.text.style!;
          final minimum = style.fontSize! >= 24 ? markContrast : textContrast;
          final ink = style.color!.toARGB32();
          final area = (line.localToGlobal(Offset.zero) & line.size).intersect(
            Offset.zero & size,
          );
          // A média de cada quadrado de 8 px: uma estrela tem até 3 px e não é
          // o fundo de uma letra.
          const cell = 8;
          var worst = double.infinity;
          for (var y = area.top.ceil(); y + cell <= area.bottom; y += cell) {
            for (var x = area.left.ceil(); x + cell <= area.right; x += cell) {
              var r = 0, g = 0, b = 0;
              for (var i = 0; i < cell * cell; i++) {
                final at =
                    ((y + i ~/ cell) * size.width.toInt() + x + i % cell) * 4;
                r += sky[at];
                g += sky[at + 1];
                b += sky[at + 2];
              }
              const n = cell * cell;
              final ground = 0xFF000000 | r ~/ n << 16 | g ~/ n << 8 | b ~/ n;
              worst = math.min(worst, contrast(ink, ground));
            }
          }
          if (worst < minimum) {
            low.add('${stop.name}: "$text" ${worst.toStringAsFixed(2)}');
          }
        }
      }
      expect(low, isEmpty);
    });
  }

  testWidgets('o ponteiro desloca o fundo, e com movimento reduzido não', (
    tester,
  ) async {
    for (final still in [false, true]) {
      await open(tester, const Size(1200, 800), still: still);
      await goTo(tester, 1);
      final before = await paint(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(600, 500));
      await mouse.moveTo(const Offset(1150, 500));
      await tester.pump();
      expect(
        await paint(tester),
        still ? equals(before) : isNot(equals(before)),
      );
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('sem rolar nem mover o ponteiro, nenhum quadro é pedido', (
    tester,
  ) async {
    await open(tester, const Size(1200, 800));
    for (final stop in LandingStop.values) {
      await goTo(tester, stop.index.toDouble());
      // O fim da rolagem ainda pede um quadro.
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse, reason: stop.name);
    }
  });
}

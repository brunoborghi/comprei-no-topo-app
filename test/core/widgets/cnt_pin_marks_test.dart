import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  test('Cada recorte conta o seu trecho da história', () {
    double value(double x) => CntPinStory.valueAt(x);
    final top = CntPinStory.peak.dy;
    expect(value(CntPinScene.inicio.to), greaterThan(value(0)));
    expect(CntPinScene.queda.from, lessThan(CntPinStory.peakX));
    expect(value(CntPinScene.queda.to), lessThan(top));
    expect(value(CntPinScene.paciencia.to), lessThan(top));
    expect(value(CntPinScene.novoTopo.from), lessThan(top));
    expect(value(CntPinScene.novoTopo.to), greaterThan(top));
  });

  testWidgets('A arte fica fora da leitura e respeita o alto contraste', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final size in CntPinArtSize.values) {
      await tester.pumpWidget(
        cntApp(
          Center(child: CntPinArt(CntPinScene.queda, size: size)),
          privacy: await testPrivacy(),
        ),
      );
      expect(
        tester.getSize(find.byType(CntPinArt)),
        Size(size.width, size.height),
      );
    }
    expect(find.semantics.byFlag(ui.SemanticsFlag.isImage), findsNothing);

    // O alfinete da queda e a linha em textPrimary no alto contraste.
    await tester.pumpWidget(
      cntApp(
        privacy: await testPrivacy(),
        const Center(child: CntPinArt(CntPinScene.queda)),
        theme: CntTheme.dark(highContrast: true),
      ),
    );
    await tester.pumpAndSettle();
    final c = CntColors.darkHighContrast;
    RenderObject paint() => tester.renderObject(
      find.descendant(
        of: find.byType(CntPinArt),
        matching: find.byType(CustomPaint),
      ),
    );
    expect(
      paint(),
      paints
        ..path()
        ..path(color: c.textPrimary, style: PaintingStyle.stroke)
        ..circle(radius: CntSize.pinHalo / 2)
        ..circle(radius: CntSize.pin / 2, color: c.pin),
    );
    handle.dispose();
  });

  testWidgets('O alfinete esmaece em enter e cai com a curva dele', (
    tester,
  ) async {
    final privacy = await testPrivacy();
    RenderObject pin() => tester.renderObject(
      find.descendant(
        of: find.byType(CntPin),
        matching: find.byType(CustomPaint),
      ),
    );
    void halfway(double t) => expect(
      pin(),
      paints
        ..circle()
        ..circle(
          y:
              CntSize.pinHalo / 2 -
              CntPinMarks.drop * (1 - Curves.easeOutBack.transform(t)),
          color: fadedInk(CntColors.dark.pin, CntMotion.enter.transform(t)),
        ),
    );
    await tester.pumpWidget(
      cntApp(const Center(child: CntPin()), privacy: privacy),
    );
    await tester.pump(CntMotion.regular.base ~/ 2);
    halfway(.5);
    await tester.pump(CntMotion.regular.base ~/ 2);
    halfway(1);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      cntApp(const Center(child: CntPin()), privacy: privacy, still: true),
    );
    await tester.pump();
    halfway(1);
  });

  testWidgets('O alfinete da Travessia esmaece em enter enquanto cai', (
    tester,
  ) async {
    const half = AlwaysStoppedAnimation(.5);
    await tester.pumpWidget(
      cntApp(
        Center(child: dropIn(half, const SizedBox(key: Key('pin'), width: 9))),
        privacy: await testPrivacy(),
      ),
    );
    final fade = find.ancestor(
      of: find.byKey(const Key('pin')),
      matching: find.byType(FadeTransition),
    );
    expect(
      tester.widget<FadeTransition>(fade.first).opacity.value,
      CntMotion.enter.transform(.5),
    );
  });

  testWidgets('A onda acontece uma vez e some com o movimento reduzido', (
    tester,
  ) async {
    final privacy = await testPrivacy();
    Future<void> show(int revision, {bool still = false}) => tester.pumpWidget(
      cntApp(
        privacy: privacy,
        Center(child: CntEndDot(revision: revision)),
        still: still,
      ),
    );
    await show(1);
    expect(tester.hasRunningAnimations, isFalse);
    await show(2);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    await show(2);
    expect(tester.hasRunningAnimations, isFalse);
    await show(2, still: true);
    await show(3, still: true);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('A onda se apaga com a curva exit', (tester) async {
    final privacy = await testPrivacy();
    Widget dot(int revision) => cntApp(
      privacy: privacy,
      Center(child: CntEndDot(revision: revision)),
    );
    await tester.pumpWidget(dot(1));
    await tester.pumpWidget(dot(2));
    await tester.pump();
    await tester.pump(CntMotion.regular.ripple ~/ 2);
    expect(
      tester.renderObject(
        find.descendant(
          of: find.byType(CntEndDot),
          matching: find.byType(CustomPaint),
        ),
      ),
      paints..circle(
        style: PaintingStyle.stroke,
        color: fadedInk(
          CntColors.dark.primary,
          .6 * (1 - CntMotion.exit.transform(.5)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('O ícone segue o texto em volta, o tom e o tamanho', (
    tester,
  ) async {
    await tester.pumpWidget(
      cntApp(
        privacy: await testPrivacy(),
        const DefaultTextStyle(
          style: TextStyle(color: Colors.teal),
          child: Column(
            children: [
              CntIcon(CntIcons.edit),
              CntIcon(
                CntIcons.delete,
                size: CntIconSize.xs,
                tone: CntTone.negative,
              ),
            ],
          ),
        ),
      ),
    );
    final [plain, toned] = tester.widgetList<Icon>(find.byType(Icon)).toList();
    expect((plain.color, plain.size), (Colors.teal, CntSize.iconMd));
    expect((toned.color, toned.size), (CntColors.dark.negative, 14));
    expect(CntIcons.all.values.toSet(), hasLength(CntIcons.all.length));
  });
}

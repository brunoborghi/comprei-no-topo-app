// Capturas da etapa 0 de `travessia-2-topos`, com os números fictícios do
// protótipo. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/travessia_2_etapa_0_capture.dart
import 'dart:ui';

import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_journey_chart.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_topos.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cnt_app.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue: '../../openspec/changes/archive/2026-12-29-travessia-2-topos/evidencias/etapa-0',
);
const _capture = Key('capture');

void main() {
  Future<void> show(
    WidgetTester tester,
    CatalogJourneyPart part, {
    required Size size,
    bool dark = true,
    bool masked = false,
    bool playful = false,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    await tester.pumpWidget(
      RepaintBoundary(
        key: _capture,
        child: BlocProvider.value(
          value: privacy,
          child: CntVoice(
            playful: playful,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              // O estado final. O ponto de hoje pulsa sem parar.
              builder: (context, app) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: app!,
              ),
              home: CatalogJourneyTops(part),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> shoot(String name) => expectLater(
    find.byKey(_capture),
    matchesGoldenFile('$_folder/$name.png'),
  );

  for (final (part, label, heights) in [
    (CatalogJourneyPart.line, 'linha', [1800.0, 1600.0, 1560.0]),
    (CatalogJourneyPart.tops, 'topos', [2960.0, 1770.0, 1240.0]),
    (CatalogJourneyPart.recall, 'lembranca', [170.0, 130.0, 130.0]),
  ]) {
    for (final (i, width) in [390.0, 768.0, 1440.0].indexed) {
      for (final dark in [true, false]) {
        for (final masked in [false, true]) {
          for (final playful in [false, true]) {
            final name = [
              '$label-${width.toInt()}',
              dark ? 'escuro' : 'claro',
              masked ? 'oculto' : 'visivel',
              playful ? 'descontraido' : 'seco',
            ].join('-');
            testWidgets(name, (tester) async {
              await show(
                tester,
                part,
                size: Size(width, heights[i]),
                dark: dark,
                masked: masked,
                playful: playful,
              );
              await shoot(name);
            });
          }
        }
      }
    }
  }

  // Março de 2025 é o mês 24 de 45 da série.
  for (final (width, masked) in [
    (1440.0, false),
    (1440.0, true),
    (390.0, false),
  ]) {
    final name = 'linha-${width.toInt()}-ponteiro${masked ? '-oculto' : ''}';
    testWidgets(name, (tester) async {
      await show(
        tester,
        CatalogJourneyPart.line,
        size: Size(width, 1000),
        masked: masked,
      );
      final chart = tester.getRect(find.byType(CntJourneyChart));
      final side = width < 768 ? CntSpace.x4 : CntSpace.x6;
      final at = Offset(
        chart.left + side + (chart.width - side * 2) * 24 / 45,
        chart.center.dy,
      );
      if (width < 768) {
        // O dedo arrastado.
        final finger = await tester.startGesture(at.translate(-60, 0));
        await finger.moveBy(const Offset(30, 0));
        await finger.moveTo(at);
      } else {
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(at);
      }
      await tester.pump();
      expect(find.text('Março de 2025'), findsOneWidget);
      await shoot(name);
    });
  }
}

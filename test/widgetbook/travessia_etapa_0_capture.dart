// Capturas da etapa 0 de `travessia-1-motor-e-retrospectiva`, com os números
// fictícios do protótipo. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/travessia_etapa_0_capture.dart
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_share_card.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_prototype.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_prototype_fixture.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cnt_app.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue: '../../openspec/changes/archive/2026-12-29-travessia-1-motor-e-retrospectiva/evidencias/etapa-0',
);
const _capture = Key('capture');

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    required Size size,
    double ratio = 1,
    bool dark = true,
    bool masked = false,
    bool playful = false,
  }) async {
    tester.view
      ..physicalSize = size * ratio
      ..devicePixelRatio = ratio;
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
              home: Scaffold(body: child),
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

  for (final (width, height) in [
    (390.0, 1580.0),
    (768.0, 1380.0),
    (1440.0, 1240.0),
  ]) {
    for (final dark in [true, false]) {
      for (final masked in [false, true]) {
        for (final playful in [false, true]) {
          final name = [
            'pagina-${width.toInt()}',
            dark ? 'escuro' : 'claro',
            masked ? 'oculto' : 'visivel',
            playful ? 'descontraido' : 'seco',
          ].join('-');
          testWidgets(name, (tester) async {
            await show(
              tester,
              CatalogJourneyPage(
                tab: JourneyTab.retrospective,
                onShare: (_) {},
              ),
              size: Size(width, height),
              dark: dark,
              masked: masked,
              playful: playful,
            );
            // A máscara cobre a tela do dinheiro; a frase muda na primeira.
            if (masked) {
              await tester.tap(find.byTooltip('Próximo'));
              await tester.pumpAndSettle();
            }
            await shoot(name);
          });
        }
      }
    }
  }

  // As outras telas do palco e os outros anos, no computador e no celular.
  for (final (width, height) in [(1440.0, 1240.0), (390.0, 1580.0)]) {
    testWidgets('telas ${width.toInt()}', (tester) async {
      await show(
        tester,
        CatalogJourneyPage(tab: JourneyTab.retrospective, onShare: (_) {}),
        size: Size(width, height),
      );
      for (final (i, name) in [
        'proventos', 'crescimento', 'topos', //
        'maior-pagador', 'mais-comprado', 'distancia',
      ].indexed) {
        await tester.tap(find.byTooltip('Próximo'));
        await tester.pumpAndSettle();
        await shoot('palco-${width.toInt()}-${i + 2}-$name');
      }
      for (final year in ['2025', '2024']) {
        await tester.tap(find.text(year).hitTestable().first);
        await tester.pumpAndSettle();
        await shoot('ano-$year-${width.toInt()}');
      }
    });
  }

  testWidgets('cartão de compartilhar', (tester) async {
    await show(
      tester,
      JourneyShareCard(journeyPrototype.years.last),
      size: JourneyShareCard.size,
      ratio: JourneyShareCard.pixelRatio,
      dark: false,
    );
    // O comparador de imagens captura em 1x. O cartão sai no tamanho final.
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_capture),
    );
    final image = (await tester.runAsync(
      () => boundary.toImage(pixelRatio: JourneyShareCard.pixelRatio),
    ))!;
    addTearDown(image.dispose);
    expect((image.width, image.height), (1080, 1350));
    await expectLater(
      image,
      matchesGoldenFile('$_folder/compartilhar-2026.png'),
    );
  });
}

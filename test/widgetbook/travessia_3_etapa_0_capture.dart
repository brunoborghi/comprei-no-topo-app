// Capturas da etapa 0 de `travessia-3-trilha-da-renda`, com os números
// fictícios do protótipo. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/travessia_3_etapa_0_capture.dart
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_renda.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cnt_app.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue: '../../openspec/changes/archive/2026-12-29-travessia-3-trilha-da-renda/evidencias/etapa-0',
);
const _capture = Key('capture');

void main() {
  for (final (width, height) in [
    (390.0, 1340.0),
    (768.0, 1180.0),
    // O conteúdo de uma janela de 1440 px com a barra lateral aberta.
    (1188.0, 1000.0),
    (1440.0, 1000.0),
  ]) {
    for (final dark in [true, false]) {
      for (final masked in [false, true]) {
        for (final playful in [false, true]) {
          for (final (part, child, tall) in [
            ('renda', CatalogJourneyIncome(playful: playful), height),
            ('cartao', CatalogJourneyNextStep(playful: playful), 260.0),
          ]) {
            final name = [
              '$part-${width.toInt()}',
              dark ? 'escuro' : 'claro',
              masked ? 'oculto' : 'visivel',
              playful ? 'descontraido' : 'seco',
            ].join('-');
            testWidgets(name, (tester) async {
              tester.view
                ..physicalSize = Size(width, tall)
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
                    child: MaterialApp(
                      debugShowCheckedModeBanner: false,
                      theme: dark ? CntTheme.dark() : CntTheme.light(),
                      builder: (context, app) => MediaQuery(
                        // O ponto atual pulsa sem parar.
                        data: MediaQuery.of(context)
                            .copyWith(disableAnimations: true),
                        child: app!,
                      ),
                      home: Scaffold(body: child),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              await expectLater(
                find.byKey(_capture),
                matchesGoldenFile('$_folder/$name.png'),
              );
            });
          }
        }
      }
    }
  }
}

// Capturas da onda 0 de `ds-cume`. Fora do conjunto padrão, como
// `phase2_capture.dart`:
// flutter test --update-goldens test/widgetbook/direcao_cume_capture.dart
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/direcao_cume.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    Future<void> load(String family, List<String> files) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(rootBundle.load(file));
      }
      return loader.load();
    }

    await load('IBM Plex Sans', [
      for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold'])
        'assets/fonts/IBMPlexSans-$weight.ttf',
    ]);
    await load('BricolageGrotesque', [
      'assets/fonts/BricolageGrotesque-Variable.ttf',
    ]);
    const lucide = 'packages/lucide_icons_flutter';
    await load('$lucide/Lucide', ['$lucide/assets/lucide.ttf']);
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final width in [1440.0, 390.0]) {
    for (final (name, dark, graphite, current) in [
      ('escuro', true, false, false),
      ('claro', false, false, false),
      ('claro-chrome-grafite', false, true, false),
      ('escuro-classes-atuais', true, false, true),
      ('claro-classes-atuais', false, false, true),
    ]) {
      testWidgets('$name $width', (tester) async {
        // No celular a captura é alta para mostrar a barra de classes.
        tester.view.physicalSize = Size(width, width == 390 ? 1500 : 960);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const capture = Key('capture');
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: RepaintBoundary(
              key: capture,
              child: CatalogScope(
                child: DirecaoCume(
                  graphiteChrome: graphite,
                  currentClasses: current,
                  showControls: false,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(capture),
          matchesGoldenFile(
            '../../openspec/changes/ds-cume/evidencias/'
            'direcao-${width.toInt()}-$name.png',
          ),
        );
      });
    }
  }
}

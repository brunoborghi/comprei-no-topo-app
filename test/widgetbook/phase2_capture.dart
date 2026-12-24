import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/design_system_preview.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final sans = FontLoader('IBM Plex Sans');
    for (final weight in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) {
      sans.addFont(rootBundle.load('assets/fonts/IBMPlexSans-$weight.ttf'));
    }
    await sans.load();
    await (FontLoader(
      'IBM Plex Mono',
    )..addFont(rootBundle.load('assets/fonts/IBMPlexMono-Regular.ttf'))).load();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final dark in [false, true]) {
    for (final width in [390.0, 1200.0]) {
      testWidgets('capture $width $dark', (tester) async {
        final name = dark ? 'grafite' : 'papel';
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const capture = Key('capture');
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: const RepaintBoundary(
              key: capture,
              child: CatalogScope(
                compact: true,
                child: CatalogControlsPreview(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(capture),
          matchesGoldenFile(
            '../../openspec/changes/ux-phase-2-design-system/evidence/widgetbook-controls-${width.toInt()}-$name.png',
          ),
        );
      });
    }
  }
}

// Capturas da onda 4 de `brapi-fundamentos`. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/onda4_exposicao_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cume_widths.dart';

const _folder = String.fromEnvironment('CAPTURE_DIR', defaultValue: 'onda4');

void main() {
  for (final width in [375.0, 1024.0, 1440.0, 1920.0]) {
    for (final dark in [true, false]) {
      for (final exposure in [CatalogExposure.funds, CatalogExposure.direct]) {
        testWidgets('${exposure.name} · $width · $dark', (tester) async {
          await showCume(tester, CatalogRiskPage(exposure: exposure), (
            width: width,
            scale: 1,
            dark: dark,
            masked: false,
          ), height: width < 768 ? 5200 : 2900);
          await tester.pump(const Duration(seconds: 1));
          await tester.pump(const Duration(seconds: 1));
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              '$_folder/${exposure.name}-${width.toInt()}-'
              '${dark ? 'escuro' : 'claro'}.png',
            ),
          );
        });
      }
    }
  }
}

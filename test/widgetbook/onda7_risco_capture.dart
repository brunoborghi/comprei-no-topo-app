// Capturas da onda 7 de `cume-todas-as-telas`. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/onda7_risco_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cume_widths.dart';
import '../support/tap_tab.dart';

const _folder = String.fromEnvironment('CAPTURE_DIR', defaultValue: 'onda7');

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));
  for (final width in [390.0, 1440.0, 1920.0, 2560.0]) {
    for (final dark in [true, false]) {
      for (final (i, tab) in [
        'Risco',
        'Metas',
        'Notas por ativo',
        'Simulações',
      ].indexed) {
        testWidgets('$tab · $width · $dark', (tester) async {
          await showCume(tester, const CatalogRiskPage(), (
            width: width,
            scale: 1,
            dark: dark,
            masked: false,
          ), height: width < 768 ? 2600 : 1600);
          await tester.pump(const Duration(seconds: 1));
          if (i > 0) await tapTab(tester, find.text(tab));
          await tester.pump(const Duration(seconds: 1));
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              '$_folder/${width.toInt()}-${i + 1}-${dark ? 'escuro' : 'claro'}.png',
            ),
          );
        });
      }
    }
  }
}

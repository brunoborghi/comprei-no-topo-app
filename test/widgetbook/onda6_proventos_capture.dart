// Capturas da onda 6 de `cume-todas-as-telas`. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/onda6_proventos_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'package:comprei_no_topo_app/widgetbook/stories/screens/proventos_extrato.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cume_widths.dart';

const _folder = String.fromEnvironment('CAPTURE_DIR');

void main() {
  for (final view in DividendsSampleView.values) {
    for (final (width, dark, masked) in [
      for (final width in [390.0, 1440.0, 1920.0, 2560.0])
        for (final dark in [true, false]) (width, dark, false),
      (2560.0, true, true),
    ]) {
      final name =
          '${view.name}-${width.toInt()}-${dark ? 'escuro' : 'claro'}'
          '${masked ? '-ocultos' : ''}';
      testWidgets(name, skip: _folder.isEmpty, (tester) async {
        await showCume(tester, DividendsSample(view), (
          width: width,
          scale: 1,
          dark: dark,
          masked: masked,
        ), height: 1700);
        await tester.pump(const Duration(seconds: 2));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$_folder/$name.png'),
        );
      });
    }
  }
}

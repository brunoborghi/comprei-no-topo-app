// Capturas do extrato da previdência. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/previdencia_extrato_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'package:comprei_no_topo_app/widgetbook/stories/screens/moldura.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cume_widths.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue: '../../build/previdencia-extrato',
);

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));
  final states = <ScreenState>[
    for (final story in molduraScreens)
      if (story.name == 'Extrato da previdência') ...story.states,
    for (final story in raioXScreens)
      ...story.states.where((state) => state.name == 'Previdência em cotas'),
  ];
  for (final (index, state) in states.indexed) {
    for (final (width, dark) in [(390.0, true), (1200.0, false)]) {
      testWidgets('${state.name} · $width', (tester) async {
        await showCume(tester, Builder(builder: state.builder), (
          width: width,
          scale: 1,
          dark: dark,
          masked: state.masked,
        ), height: 1300);
        await tester.pump(const Duration(seconds: 2));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$_folder/$index-${width.toInt()}.png'),
        );
      });
    }
  }
}

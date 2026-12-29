import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/primeira_dobra.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final (width, scale, masked) in [
    (390.0, 2.0, false),
    (1440.0, 1.0, true),
    (2560.0, 1.0, false),
  ]) {
    testWidgets('Primeira dobra em $width, texto $scale, ocultos $masked', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: CatalogScope(
            masked: masked,
            textScale: scale,
            child: const PrimeiraDobra(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Patrimônio'), findsWidgets);
      expect(
        find.textContaining('428.750'),
        masked ? findsNothing : findsWidgets,
      );
      final chart = find.byType(CntSectionCard, skipOffstage: false).first;
      expect(tester.getRect(chart).right, width - (width < 680 ? 16 : 32));
    });
  }
}

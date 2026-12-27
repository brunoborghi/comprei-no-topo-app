import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_fixtures.dart';
import 'package:comprei_no_topo_app/widgetbook/main.dart' as catalog;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('without a logo scope the catalog stays offline', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: const CntAssetLogo(ticker: 'WEGE3'),
      ),
    );
    expect(find.byKey(const ValueKey('monogram')), findsOneWidget);
    expect(find.byType(AssetLogoScope), findsNothing);
  });

  testWidgets('catalog boots without login, Firebase or Cloud Run', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const catalog.CatalogApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(catalog.CatalogApp), findsOneWidget);
    expect(find.text('01 Fundamentos'), findsWidgets);
    expect(find.text('Primitives'), findsNothing);
    if (find.text('Cores e superfícies').evaluate().isEmpty) {
      await tester.tap(find.text('01 Fundamentos').first);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Cores e superfícies').first);
    await tester.pumpAndSettle();
    expect(find.text('Camadas e elevação'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'populated overview story renders fixture KPIs and monogram logos',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: const CatalogSectionCanvas(
            section: CatalogSection.visaoGeral,
            state: CatalogSectionState.populated,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.text('Visão Geral'), findsWidgets);
      expect(find.text('Patrimônio total'), findsOneWidget);
      expect(find.byType(CntAssetLogo), findsWidgets);
      expect(find.text('WEGE3'), findsWidgets);
    },
  );
}

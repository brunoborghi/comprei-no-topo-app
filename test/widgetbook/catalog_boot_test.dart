import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_fixtures.dart';
import 'package:comprei_no_topo_app/widgetbook/foundations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../widgetbook/main.dart' as catalog;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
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
    expect(find.text('Fundamentos'), findsWidgets);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rampas').first);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Doze passos por matiz, no tema atual. Widgets não leem daqui.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('global controls reach the open story', (tester) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const catalog.CatalogApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Addons'));
    await tester.pumpAndSettle();

    final story = find.byType(Foundations);
    bool compact() => tester.element(story).cntDensity.compact;
    double scale() =>
        MediaQuery.textScalerOf(tester.element(story)).scale(10) / 10;
    bool masked() => tester.element(story).read<PrivacyCubit>().state;
    bool reduced() => MediaQuery.disableAnimationsOf(tester.element(story));
    expect((compact(), scale(), masked(), reduced()), (false, 1, false, false));

    await tester.tap(find.text('Compacta'));
    await tester.tap(find.text('130'));
    await tester.tap(find.text('Sim').first);
    await tester.tap(find.text('Sim').last);
    await tester.pumpAndSettle();
    expect((compact(), scale(), masked(), reduced()), (true, 1.3, true, true));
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

      expect(find.text('Visão geral'), findsWidgets);
      expect(find.text('Patrimônio total'), findsOneWidget);
      expect(find.byType(CntAssetLogo), findsWidgets);
      expect(find.text('WEGE3'), findsWidgets);
    },
  );
}

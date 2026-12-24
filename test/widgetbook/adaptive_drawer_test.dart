import 'dart:convert';
import 'dart:io';

import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/analysis_preview.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('Larguras publicadas respeitam o espaço da janela', () {
    final shell = jsonDecode(
      File('openspec/contracts/design-tokens.json').readAsStringSync(),
    )['layout']['shell'];
    expect(shell['detailDrawerWidthFraction'], AppLayoutTokens.drawerFraction);
    expect(shell['detailDrawerMinWidthPx'], AppLayoutTokens.drawerMinWidth);
    expect(shell['detailDrawerMaxWidthPx'], AppLayoutTokens.drawerMaxWidth);
    expect(AppLayoutTokens.drawerWidth(768, minimum: 700), 692);
    expect(AppLayoutTokens.drawerWidth(1366), 683);
    expect(AppLayoutTokens.drawerWidth(2560), 960);
  });

  for (final start in [390.0, 1440.0]) {
    testWidgets('Painel muda de formato sem perder o período em $start', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(start, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: start == 390 ? CntTheme.dark() : CntTheme.light(),
          home: const CatalogAdaptiveDrawer(),
        ),
      );
      await tester.tap(find.text('Abrir filtros'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '10112026');
      await tester.pumpAndSettle();
      for (final width in [start, 767.0, 768.0, 1200.0, 1920.0, 390.0]) {
        tester.view.physicalSize = Size(width, 844);
        await tester.pumpAndSettle();
        expect(
          find.byType(BottomSheet),
          width < 768 ? findsOneWidget : findsNothing,
        );
        expect(find.text('10/11/2026'), findsOneWidget);
        if (width >= 768) {
          final rect = tester.getRect(
            find.byKey(const ValueKey('cnt-detail-drawer')),
          );
          expect(rect.width, AppLayoutTokens.drawerWidth(width));
          expect(rect.right, width);
        }
        expect(tester.takeException(), isNull);
      }
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomRight(find.byType(BottomSheet)).dy,
        lessThanOrEqualTo(544),
      );
      tester.view.viewInsets = const FakeViewPadding();
      tester.view.physicalSize = const Size(1440, 900);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Filtrar extrato'), findsNothing);
      expect(find.text('Abrir filtros'), findsOneWidget);
    });
  }
}

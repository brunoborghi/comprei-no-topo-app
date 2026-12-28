import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';

import 'dart:ui' show Tristate;

import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/widgetbook/portfolio_journey_preview.dart';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/design_system_preview.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder _amount(double value) => find.byWidgetPredicate(
  (widget) => widget is CntAmount && widget.value == value,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    required bool dark,
    required bool highContrast,
    required double width,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: dark
            ? CntTheme.dark(highContrast: highContrast)
            : CntTheme.light(highContrast: highContrast),
        home: CatalogScope(
          compact: true,
          textScale: scale,
          child: Material(child: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  for (final width in [320.0, 1200.0]) {
    testWidgets('Pendências abrem a posição e mantêm a lista $width', (
      tester,
    ) async {
      await show(
        tester,
        const CatalogPricingPreview(),
        dark: false,
        highContrast: false,
        width: width,
      );
      await tester.tap(find.text('Ver pendências'));
      await tester.pumpAndSettle();
      expect(find.text('3 posições afetadas'), findsOneWidget);
      await tester.tap(find.text('TEST3'));
      await tester.pumpAndSettle();
      expect(find.text('Raio-X · TEST3'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('TEST3'), findsOneWidget);
    });

    testWidgets('Proventos preservam status e protegem totais $width', (
      tester,
    ) async {
      await show(
        tester,
        const CatalogIncomePreview(),
        dark: width == 320,
        highContrast: true,
        width: width,
        scale: width == 320 ? 2 : 1,
      );
      expect(_amount(1254.78), findsOneWidget);
      expect(find.textContaining('1.254'), findsOneWidget);
      await tester.tap(find.text('Ocultar valores'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1.254'), findsNothing);
      expect(find.text(AppFormatters.brl(0)), findsNothing);
      expect(find.textContaining('27,50'), findsNothing);
      expect(find.text('Saldo negativo'), findsNothing);
      expect(find.text('Previsto'), findsOneWidget);
      expect(find.text('Recebido'), findsWidgets);
      expect(find.text('Sem registros neste mês'), findsOneWidget);
      expect(find.textContaining('•••••'), findsNWidgets(4));
      await tester.tap(find.text('Mostrar valores'));
      await tester.pumpAndSettle();
      expect(_amount(1254.78), findsOneWidget);
      expect(find.textContaining('1.254'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final dark in [false, true]) {
    for (final hc in [false, true]) {
      for (final width in [
        320.0,
        360.0,
        390.0,
        432.0,
        679.0,
        680.0,
        768.0,
        1039.0,
        1040.0,
        1200.0,
        1440.0,
      ]) {
        testWidgets('Seleção compacta $width dark=$dark hc=$hc', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          await show(
            tester,
            const CatalogControlsPreview(),
            dark: dark,
            highContrast: hc,
            width: width,
            scale: width == 390 || width == 1200 ? 1 : 2,
          );
          final first = find.text('Últimos 30 dias');
          final second = find.text('Últimos 12 meses');
          Finder pressable(Finder label) =>
              find.ancestor(of: label, matching: find.byType(CntTapTarget));
          expect(
            tester.getSize(pressable(first)).width,
            greaterThanOrEqualTo(44),
          );
          expect(
            tester.getSize(pressable(first)).height,
            greaterThanOrEqualTo(44),
          );
          expect(
            tester.getSemantics(first).flagsCollection.isSelected ==
                Tristate.isTrue,
            isTrue,
          );
          await tester.ensureVisible(second);
          final rect = tester.getRect(pressable(second));
          // The corner is inside the actual target, not just the label.
          await tester.tapAt(rect.topLeft + const Offset(8, 8));
          await tester.pumpAndSettle();
          expect(
            tester.getSemantics(second).flagsCollection.isSelected ==
                Tristate.isTrue,
            isTrue,
          );
          expect(
            tester.getSemantics(first).flagsCollection.isSelected ==
                Tristate.isTrue,
            isFalse,
          );
          final chip = find.text('Somente minha carteira');
          await tester.ensureVisible(chip);
          expect(
            tester
                .getSize(
                  find.ancestor(of: chip, matching: find.byType(CntTapTarget)),
                )
                .height,
            greaterThanOrEqualTo(44),
          );
          await tester.tap(chip);
          await tester.pumpAndSettle();
          expect(
            tester.getSemantics(chip).flagsCollection.isSelected ==
                Tristate.isTrue,
            isTrue,
          );
          final tab = find.text('Proventos');
          await tester.ensureVisible(tab);
          await tester.pumpAndSettle();
          expect(tab.hitTestable(), findsOneWidget);
          expect(
            tester
                .getSize(find.widgetWithText(CntTabButton, 'Proventos'))
                .height,
            greaterThanOrEqualTo(44),
          );
          expect(
            tester
                .getSize(find.widgetWithText(CntTabButton, 'Proventos'))
                .width,
            greaterThanOrEqualTo(44),
          );
          await tester.tap(tab);
          await tester.pumpAndSettle();
          expect(
            tester.getSemantics(tab).flagsCollection.isSelected,
            Tristate.isTrue,
          );
          expect(tester.takeException(), isNull);
          semantics.dispose();
        });
      }

      for (final width in [390.0, 1200.0]) {
        testWidgets('Formulário e valores $width dark=$dark hc=$hc', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          await show(
            tester,
            const CatalogFormPreview(),
            dark: dark,
            highContrast: hc,
            width: width,
          );
          final button = find.widgetWithText(FilledButton, 'Validar exemplo');
          expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(find.text('Informe o preço unitário.'), findsOneWidget);
          await tester.enterText(find.byType(TextField), '12,50');
          await tester.pumpAndSettle();
          expect(find.text('Informe o preço unitário.'), findsNothing);
          await show(
            tester,
            const CatalogFinancialPreview(),
            dark: dark,
            highContrast: hc,
            width: width,
          );
          expect(find.text('R\$ 428.750,42'), findsOneWidget);
          await tester.tap(find.text('Ocultar valores'));
          await tester.pumpAndSettle();
          expect(find.text('R\$ 428.750,42'), findsNothing);
          expect(
            tester.getSemantics(find.byType(CntMaskedValue)).label,
            contains('valor oculto'),
          );
          expect(find.text('N/D'), findsOneWidget);
          expect(find.text('0,00%'), findsOneWidget);
          expect(tester.takeException(), isNull);
          semantics.dispose();
        });
      }
    }
  }

  testWidgets('Tab e Enter ativam uma alternativa com foco visível', (
    tester,
  ) async {
    await show(
      tester,
      const CatalogControlsPreview(),
      dark: true,
      highContrast: false,
      width: 1200,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Últimos 30 dias'));
    final focusColor = context.cnt.focus;
    expect(
      find.byWidgetPredicate((widget) {
        if (widget is! CustomPaint) return false;
        final ring = widget.foregroundPainter;
        return ring is CntFocusRingPainter && ring.color == focusColor;
      }),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    final handle = tester.ensureSemantics();
    await tester.pump();
    expect(
      tester
              .getSemantics(find.text('Últimos 12 meses'))
              .flagsCollection
              .isSelected ==
          Tristate.isTrue,
      isTrue,
    );
    handle.dispose();
  });
}

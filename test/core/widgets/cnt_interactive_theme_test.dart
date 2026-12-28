import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final hc in [false, true]) {
    for (final theme in [
      CntTheme.light(highContrast: hc),
      CntTheme.dark(highContrast: hc),
    ]) {
      test('Foco e validação • ${theme.brightness}, alto contraste $hc', () {
        final c = theme.extension<CntColors>()!;
        const active = {WidgetState.selected};
        const focus = {WidgetState.focused};
        const disabled = {WidgetState.disabled};
        const error = {WidgetState.error, WidgetState.selected};
        final checkbox = theme.checkboxTheme;
        final slider = theme.switchTheme;
        expect(checkbox.fillColor!.resolve(error), c.negative);
        expect(checkbox.fillColor!.resolve(active), c.primaryButtonBg);
        expect(checkbox.fillColor!.resolve(disabled), isNot(c.primaryButtonBg));
        expect(slider.trackOutlineColor!.resolve(focus), c.focus);
        expect(slider.trackOutlineWidth!.resolve(focus), 2);
        expect(slider.trackColor!.resolve(active), c.primaryButtonBg);
        expect(theme.radioTheme.overlayColor!.resolve(focus), isNotNull);
        expect(theme.radioTheme.overlayColor!.resolve(disabled), isNull);
        final picker = theme.datePickerTheme;
        expect(picker.dayBackgroundColor!.resolve(active), c.primaryButtonBg);
        expect(picker.dayForegroundColor!.resolve(active), c.primaryButtonFg);
        final day = picker.dayShape!.resolve(focus)! as CntFocusBorder;
        expect((day.ring, day.inset), (c.focus, true));
        expect(theme.tooltipTheme.showOnFocus, isTrue);
        expect(theme.snackBarTheme.elevation, 0);
        expect(theme.tooltipTheme.textStyle!.color, c.textPrimary);
        for (final (color, shape) in [
          (theme.popupMenuTheme.color, theme.popupMenuTheme.shape),
          (theme.dialogTheme.backgroundColor, theme.dialogTheme.shape),
          (
            theme.bottomSheetTheme.backgroundColor,
            theme.bottomSheetTheme.shape,
          ),
          (theme.snackBarTheme.backgroundColor, theme.snackBarTheme.shape),
          (picker.backgroundColor, picker.shape),
        ]) {
          expect(color, c.overlay);
          expect((shape! as CntLayerBorder).shadows, isNotEmpty);
          expect((shape as CntLayerBorder).side.color, c.borderStrong);
        }
        expect(
          theme.scrollbarTheme.thumbColor!.resolve({WidgetState.dragged}),
          c.primary,
        );
      });
    }
  }

  for (final width in [320.0, 820.0]) {
    testWidgets('Aviso e ação de desfazer permanecem acessíveis em $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1100);
      addTearDown(tester.view.reset);
      var undo = 0;
      final scale = width < 500 ? 2.0 : 1.0;
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.withDensity(
            CntTheme.dark(),
            compact: false,
            viewportWidth: width,
          ),
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => CntNotice(
                type: CntNoticeType.warning,
                message: 'Cotação indisponível.',
                action: TextButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    cntSnackBar(
                      'Ajuste salvo.',
                      type: CntNoticeType.success,
                      action: SnackBarAction(
                        label: 'Desfazer',
                        onPressed: () => undo++,
                      ),
                    ),
                  ),
                  child: const Text('Salvar'),
                ),
              ),
            ),
          ),
        ),
      );
      final trigger = find.text('Salvar');
      final body = tester.getRect(find.text('Cotação indisponível.'));
      if (width == 320) {
        expect(tester.getTopLeft(trigger).dy, greaterThan(body.bottom));
      } else {
        expect(tester.getTopLeft(trigger).dx, greaterThan(body.right));
      }
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(find.text('Ajuste salvo.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();
      expect(undo, 1);
      expect(find.text('Ajuste salvo.'), findsNothing);
    });
  }

  testWidgets(
    'Data fora do intervalo abre no limite e cancelar preserva o valor',
    (tester) async {
      DateTime? changed;
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: CntDateField(
              label: 'Data do aporte',
              value: DateTime(2023, 1, 1),
              firstDate: DateTime(2026, 4, 5),
              lastDate: DateTime(2026, 4, 24),
              onChanged: (value) => changed = value,
            ),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Abrir calendário de Data do aporte'));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      expect(
        tester
            .widget<DatePickerDialog>(find.byType(DatePickerDialog))
            .initialDate,
        DateTime(2026, 4, 5),
      );
      expect(find.textContaining('abril'), findsWidgets);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(changed, isNull);
      expect(find.text('01/01/2023'), findsOneWidget);
      await tester.tap(find.byTooltip('Abrir calendário de Data do aporte'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('12'));
      await tester.tap(find.text('Selecionar'));
      await tester.pumpAndSettle();
      expect(changed, DateTime(2026, 4, 12));
    },
  );

  testWidgets(
    'O menu tem foco visível, abre por teclado e Escape não seleciona',
    (tester) async {
      int? changed;
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: CntFilterMenu<int>(
              tooltip: 'Filtrar',
              options: const {1: 'Todos', 2: 'Fundos'},
              selected: 1,
              onSelected: (i) => changed = i,
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        find.ancestor(
          of: find.text('Todos'),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Material &&
                w.shape is CntFocusBorder &&
                (w.shape! as CntFocusBorder).ring == CntColors.dark.focus,
          ),
        ),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Fundos'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(changed, isNull);
      expect(find.text('Fundos'), findsNothing);
    },
  );
}

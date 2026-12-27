import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/ledger_date_range.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final scale in [1.0, 2.0]) {
    testWidgets('Atalhos do extrato refletem as duas datas com escala $scale', (
      tester,
    ) async {
      final now = DateTime.now();
      var draft = {'instrument': 'ABCD4'};
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SingleChildScrollView(
                child: SizedBox(
                  width: 328,
                  child: StatefulBuilder(
                    builder: (context, update) {
                      return LedgerDateRange(
                        draft: draft,
                        onChanged: (next) => update(() => draft = next),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      bool selected(String label) => tester
          .widget<CntPressable>(find.widgetWithText(CntPressable, label))
          .selected!;
      expect(selected('Este mês'), isFalse);
      expect(selected('Mês anterior'), isFalse);
      final start = tester.getTopLeft(find.text('De'));
      final end = tester.getTopLeft(find.text('Até'));
      expect(start.dy == end.dy, scale == 1);
      for (final (label, offset) in [('Este mês', 0), ('Mês anterior', -1)]) {
        final target = find.widgetWithText(CntPressable, label);
        expect(tester.getSize(target).height, greaterThanOrEqualTo(44));
        await tester.tap(target);
        await tester.pumpAndSettle();
        expect(draft, {
          'instrument': 'ABCD4',
          ...LedgerDateRange.month(DateTime(now.year, now.month + offset)),
        });
        expect(selected(label), isTrue);
      }
      await tester.enterText(
        find.byType(TextField).last,
        '15${draft['to']!.substring(2)}',
      );
      await tester.pumpAndSettle();
      expect(LedgerDateRange.errors(draft), isEmpty);
      expect(selected('Este mês'), isFalse);
      expect(selected('Mês anterior'), isFalse);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('O menu distingue fechar de escolher todas as classes', (
    tester,
  ) async {
    final changes = <int?>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: CntFilterMenu<int?>(
            tooltip: 'Filtrar por classe',
            options: const {null: 'Todas', 1: 'FIIs'},
            selected: 1,
            onSelected: changes.add,
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Filtrar por classe'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    await tester.tap(find.byTooltip('Filtrar por classe'));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.text('Todas')));
    await tester.pumpAndSettle();
    expect(changes, [null]);
  });
}

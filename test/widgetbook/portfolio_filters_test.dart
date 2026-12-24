import 'rapid_search_checks.dart';

import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_filters.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/portfolio_filter_preview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  for (final area in FilterArea.values) {
    for (final dark in [false, true]) {
      for (final width in [320.0, 390.0, 1200.0]) {
        testWidgets('${area.title} · $width · escuro=$dark', (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 844),
                  textScaler: TextScaler.linear(width == 320 ? 2 : 1),
                ),
                child: PortfolioFilterPreview(area: area),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text(area.hint), findsOneWidget);
          if (width == 320) return;
          Future<void> tap(Finder target) async {
            await tester.ensureVisible(target);
            await tester.pumpAndSettle();
            await tester.tap(target);
            await tester.pumpAndSettle();
          }

          final (choice, total, count) = switch (area) {
            FilterArea.assets => ('FIIs', 9, 1),
            FilterArea.news => ('Somente minha carteira', 4, 2),
            FilterArea.ledger => ('Renda', 3, 1),
            FilterArea.calendar => ('Somente minha carteira', 5, 4),
          };
          await tap(find.text(choice));
          expect(find.text('$total resultados'), findsOneWidget);
          await tap(find.text('Cancelar'));
          expect(find.text('$total resultados'), findsOneWidget);
          await tap(find.text('Filtros'));
          await tap(find.text(choice));
          await tap(find.text('Aplicar filtros'));
          final expected = count == 1 ? '1 resultado' : '$count resultados';
          expect(find.text(expected), findsOneWidget);
          if (area == FilterArea.calendar) {
            expect(find.text('Reunião do Copom'), findsOneWidget);
          }
          await checkRapidClear(
            tester,
            find.text(expected),
            find.text('0 resultados'),
          );
          await tester.enterText(find.byType(TextField), 'XYZ404');
          await tester.pump(const Duration(milliseconds: 310));
          await tester.pumpAndSettle();
          expect(find.text('0 resultados'), findsOneWidget);
          await tap(find.byTooltip('Limpar busca'));
          expect(find.text(expected), findsOneWidget);
          await tap(find.byTooltip('Remover $choice'));
          expect(find.text('$total resultados'), findsOneWidget);
          if (area == FilterArea.ledger) {
            await tap(find.text('Limpar filtros'));
            expect(find.text('5 resultados'), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}

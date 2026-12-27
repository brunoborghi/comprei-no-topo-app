import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final (width, scale) in [(720.0, 1.0), (320.0, 2.0)]) {
    testWidgets('Valor alinhado à direita sem cobrir a descrição em $width', (
      tester,
    ) async {
      const amount = r'R$ 12.345,67';
      const detail = 'Recebimento de proventos com observação longa';
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SingleChildScrollView(
                child: SizedBox(
                  width: width,
                  child: CntDataRow(
                    inset: 10,
                    onTap: () => taps++,
                    child: const CntRecord(
                      leading: SizedBox.square(dimension: 32),
                      title: Text('ALFA3'),
                      subtitle: Text(detail),
                      trailing: Text(amount),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final value = tester.getRect(find.text(amount));
      final subtitle = tester.getRect(find.text(detail));
      final row = tester.getRect(find.byType(CntDataRow));
      expect(value.right, closeTo(row.right - 10, 0.1));
      expect(value.overlaps(subtitle), isFalse);
      if (scale > 1) {
        expect(value.top, greaterThan(subtitle.bottom));
      } else {
        expect(value.left, greaterThan(subtitle.right));
      }
      await tester.tap(find.text(amount));
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Cabeçalho e valores mantêm a borda direita ao inverter a ordem',
    (tester) async {
      var ascending = true;
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: Column(
              children: [
                StatefulBuilder(
                  builder: (context, update) => CntTableHeader(
                    inset: 12,
                    child: CntSortHeading(
                      label: 'Valor',
                      active: true,
                      ascending: ascending,
                      onPressed: () => update(() => ascending = !ascending),
                    ),
                  ),
                ),
                const CntDataRow(
                  inset: 12,
                  child: CntRecord(
                    title: Text('ALFA3'),
                    trailing: Text('10,00'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final header = find.text('Valor');
      final before = tester.getRect(header);
      final hit = tester.getRect(find.byType(CntSortHeading));
      expect(hit.height, greaterThanOrEqualTo(48));
      expect(
        before.right,
        closeTo(tester.getRect(find.text('10,00')).right, .1),
      );
      await tester.tapAt(Offset(hit.left + 4, hit.center.dy));
      await tester.pumpAndSettle();
      expect(ascending, isFalse);
      expect(tester.getRect(header), before);
    },
  );

  testWidgets(
    'A grade mantém colunas equilibradas sem deslocar dados ausentes',
    (tester) async {
      for (final width in [320.0, 220.0]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body: SizedBox(
                width: width,
                child: const CntMetricGrid(
                  minWidth: 67,
                  children: [
                    Text('2,1x'),
                    Text('N/D'),
                    Text('0,0%'),
                    Text('8,0%'),
                  ],
                ),
              ),
            ),
          ),
        );
        final first = tester.getTopLeft(find.text('2,1x'));
        final third = tester.getTopLeft(find.text('0,0%'));
        if (width == 320) {
          expect(third.dy, first.dy);
        } else {
          expect(third.dx, first.dx);
          expect(third.dy, greaterThan(first.dy));
        }
        expect(tester.takeException(), isNull);
      }
    },
  );
}

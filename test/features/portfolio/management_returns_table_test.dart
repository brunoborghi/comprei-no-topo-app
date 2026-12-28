import 'package:comprei_no_topo_app/features/portfolio/data/models/management_report_model.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/management_returns_table.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  ManagementWindow window({bool gap = false, bool withSource = true}) =>
      decodeManagementReport({
        'revision': 'r1',
        'through': '2026-03-15',
        'dailyTwr': {
          'method': 'daily_twr',
          'scope': 'portfolio_including_rdb',
          'managementOnly': true,
          'rdbSource': withSource ? 'investidor10' : 'ledger',
          'lastQuoteDate': '2026-03-10',
          'lastCdiDate': '2026-03-09',
          'lastPtaxDate': '2026-03-08',
          'referencePaymentsThrough': '2026-03-07',
          'months': [
            {
              'month': '2026-01',
              if (withSource)
                'paymentComparison': {
                  'matched': 3,
                  'referenceOnly': 0,
                  'bookOnly': 1,
                  'differentAmount': 2,
                },
              'returnPct': 10,
              'linkedPct': 10,
              'dietzPct': 5,
              'quality': 'estimated',
              'estimates': {
                'ledger_cost': 2,
                'carried_cdi': 4,
                'estimated_cdi': 1,
                'bank_statement': 3,
              },
              'missingCdiDates': [
                '2026-01-07',
                '2026-01-07',
                '2026-01-35',
                'oops',
                '2026-02-10',
              ],
            },
            if (!gap)
              {
                'month': '2026-02',
                'returnPct': -10,
                'linkedPct': -1,
                'dietzPct': -5,
                'quality': 'estimated',
              },
            {
              'month': '2026-03',
              if (withSource)
                'paymentComparison': {
                  'matched': 4,
                  'referenceOnly': 1,
                  'bookOnly': 1,
                  'differentAmount': 1,
                },
              'returnPct': 2,
              'linkedPct': gap ? null : 0.98,
              'dietzPct': 1,
              'quality': 'estimated',
              'provisional': true,
            },
          ],
        },
      }).daily!;

  for (final width in [320.0, 1200.0]) {
    testWidgets(
      'Tabela compõe TWR e Dietz no mesmo escopo e identifica ano parcial em $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        Future<void> show(ManagementWindow w, {bool masked = false}) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: width < 600 ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: ManagementReturnsTable(window: w, masked: masked),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        Future<void> toggle(String title) async {
          final target = find.text(title);
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        await show(window());
        expect(window().months.first.missingCdiDates, ['2026-01-07']);
        expect(find.textContaining('Dias sem CDI'), findsNothing);
        expect(find.text('Detalhes do cálculo'), findsNothing);
        expect(find.text('Datas de referência'), findsNothing);
        await toggle('jan/2026');
        expect(
          find.textContaining('CDI diário estimado pela taxa anual'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Saldo bruto do extrato bancário'),
          findsOneWidget,
        );
        await toggle('Como ler os resultados');
        expect(find.textContaining('07/01/2026'), findsOneWidget);
        expect(find.textContaining('último CDI disponível'), findsOneWidget);
        expect(
          find.textContaining('Última cotação usada 10/03/2026'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Último CDI disponível 09/03/2026'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Último dólar oficial usado 08/03/2026'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Pagamentos de referência até 07/03/2026'),
          findsOneWidget,
        );
        expect(find.text('−10,00%'), findsOneWidget);
        expect(find.textContaining('resgates dos RDBs'), findsOneWidget);
        expect(
          find.textContaining(
            '3 iguais, 0 só no arquivo importado, 1 só na carteira e 2 com valor diferente',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Custo remanescente'), findsOneWidget);
        // The reason and its count share a line.
        for (final (reason, count) in [
          ('Custo remanescente', '2'),
          ('Saldo bruto do extrato bancário', '3'),
        ]) {
          expect(
            tester
                .widget<CntKeyValue>(
                  find.ancestor(
                    of: find.text(reason),
                    matching: find.byType(CntKeyValue),
                  ),
                )
                .value,
            isA<Text>().having((text) => text.data, 'data', count),
          );
        }
        await toggle('Como ler os resultados');
        await toggle('Anual');
        expect(find.text('Detalhes do cálculo'), findsNothing);
        await toggle('2026');
        expect(find.text('+0,98%'), findsNWidgets(2));
        expect(find.text('+0,75%'), findsOneWidget);
        expect(
          find.textContaining(
            '7 iguais, 1 só no arquivo importado, 2 só na carteira e 3 com valor diferente',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('jan/2026 a mar/2026'), findsOneWidget);
        expect(find.textContaining('Mês em andamento'), findsOneWidget);
        await show(window(gap: true, withSource: false));
        // Keeping the same year and revision updates the open row in place.
        expect(find.text('Detalhes do cálculo'), findsOneWidget);
        expect(find.textContaining('arquivo importado'), findsNothing);
        expect(find.textContaining('Competência ausente'), findsOneWidget);
        expect(find.text('—'), findsNWidgets(3));
        await show(window(), masked: true);
        expect(find.textContaining('%'), findsNothing);
        expect(find.textContaining('instituição'), findsNothing);
        expect(find.textContaining('Proventos por ativo'), findsNothing);
        expect(
          find.bySemanticsLabel(RegExp('Proventos por ativo')),
          findsNothing,
        );
        expect(find.textContaining('Última cotação'), findsNothing);
      },
    );
  }
}

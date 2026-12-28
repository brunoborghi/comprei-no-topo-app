import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/core/copy/return_reasons.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/returns_audit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Estimativa distingue dia da operação e PTAX anterior', () {
    expect(returnQualityLabel('estimated'), 'Estimada');
    expect(returnQualityLabel('unavailable'), 'Indisponível');
    expect(
      returnReasonLabel('split_adjusted'),
      'Quantidade ajustada pelo desdobramento',
    );
    expect(
      fxDescription('2026-05-01|2026-04-30|4.9886'),
      'Operação em 01/05/2026 · dólar oficial de 30/04/2026 · R\$ 4,9886',
    );
  });
  for (final width in [360, 390, 1200, 1440]) {
    for (final dark in [true, false]) {
      testWidgets('Memória de cálculo $width tema escuro $dark', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(
          width.toDouble(),
          width < 600 ? 844 : 900,
        );
        addTearDown(tester.view.reset);
        final report = <String, dynamic>{
          'revision': '1234567890123',
          'through': '2025-02-28',
          'portfolio': {
            'points': [
              {
                'input': {
                  'month': '2025-02',
                  'balance': 9876,
                  'cdiPct': null,
                  'estimate': 'split_adjusted',
                },
                'returnPct': 0,
                'quality': 'verified',
              },
              {
                'input': {'month': '2025-03', 'cdiPct': 0},
                'quality': 'unavailable',
                'gap': 'missing_close',
              },
            ],
          },
        };
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: ReturnsAudit(
                  report: decodeReturnReport(report)!,
                  masked: true,
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Memória da rentabilidade'));
        await tester.pumpAndSettle();
        expect(find.textContaining('CDI 0,00%'), findsOneWidget);
        expect(find.textContaining('0,00% · CDI —'), findsOneWidget);
        expect(find.textContaining('Sem saldo de fechamento'), findsOneWidget);
        expect(
          find.textContaining('Quantidade ajustada pelo desdobramento'),
          findsOneWidget,
        );
        expect(find.textContaining('Comprovada'), findsOneWidget);
        expect(
          find.textContaining('não entram no Imposto de Renda'),
          findsOneWidget,
        );
        expect(find.textContaining('9.876'), findsNothing);
        expect(find.textContaining('••••'), findsOneWidget);
      });
    }
  }
}

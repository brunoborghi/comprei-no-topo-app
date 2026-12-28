import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_contribution.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_magic_number.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_period_returns.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    bool readings = false,
  }) async {
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await tester.pumpWidget(
      cntApp(child, privacy: privacy, still: true, readings: readings),
    );
    await tester.pumpAndSettle();
  }

  Finder text(String value) => find.textContaining(value, findRichText: true);

  final pieces = <String, (Widget, String, String)>{
    'patrimônio': (
      CntSummitChart(
        isMasked: false,
        data: [
          for (final (i, v) in [100000.0, 200000.0, 150000.0, 190000.0].indexed)
            WealthPoint(label: 'Mês ${i + 1}', wealth: v),
        ],
      ),
      '5,0% abaixo do topo de',
      '5,0% abaixo do topo de',
    ),
    'atribuição': (
      const CntContribution(
        parts: [
          CntContributionPart('ITSA4', 80),
          CntContributionPart('KO', 20),
        ],
      ),
      'ITSA4 respondeu por',
      'ITSA4 respondeu por',
    ),
    'rentabilidade por período': (
      const CntPeriodReturns(
        name: 'ITSA4',
        rows: [CntPeriodReturn(12, pct: 18.1, cdiPct: 12.3, ibovPct: 9)],
      ),
      '5,8 p.p. acima do CDI',
      'pontos percentuais acima do CDI',
    ),
  };

  for (final MapEntry(key: name, value: (piece, reading, spoken))
      in pieces.entries) {
    testWidgets('$name: a leitura fica no leitor de tela e não ocupa espaço', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, piece);
      expect(text(reading), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp(RegExp.escape(spoken))),
        findsWidgets,
      );
      final hidden = tester.getSize(find.byWidget(piece)).height;
      await show(tester, piece, readings: true);
      expect(text(reading), findsOneWidget);
      expect(tester.getSize(find.byWidget(piece)).height, greaterThan(hidden));
      handle.dispose();
    });
  }

  testWidgets('dado que falta aparece sempre', (tester) async {
    for (final readings in [false, true]) {
      await show(
        tester,
        const CntMagicNumber(
          price: 160,
          dividendYield12m: 12,
          held: 10,
          monthsMissing: 4,
        ),
        readings: readings,
      );
      expect(text('Faltam 4 meses de proventos'), findsOneWidget);
    }
  });

  testWidgets('Magic Number mostra as cotas e quantas faltam sem a frase', (
    tester,
  ) async {
    await show(
      tester,
      const CntMagicNumber(price: 160, dividendYield12m: 12, held: 67),
    );
    expect(find.text('Cotas necessárias'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);
    expect(find.text('Faltam'), findsOneWidget);
    expect(find.text('33'), findsOneWidget);
  });
}

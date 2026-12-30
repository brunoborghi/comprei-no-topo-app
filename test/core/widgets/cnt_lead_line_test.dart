import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  const lead = CntReadout('Ações BR está 9 p.p. acima da meta.');

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    bool readings = false,
    double width = 600,
    double scale = 1,
  }) async {
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await tester.pumpWidget(
      cntApp(
        child,
        privacy: privacy,
        readings: readings,
        width: width,
        scale: scale,
      ),
    );
  }

  testWidgets('é um cabeçalho, com rótulo e frase numa leitura só', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester, const CntLeadLine(lead, label: 'Gerado por IA'));
    expect(
      tester.getSemantics(find.text(lead.text)),
      isSemantics(
        label:
            'Gerado por IA\nAções BR está 9 pontos percentuais acima da meta.',
        isHeader: true,
      ),
    );
    semantics.dispose();
  });

  for (final readings in [false, true]) {
    testWidgets('aparece com a leitura dos gráficos em $readings', (
      tester,
    ) async {
      await show(tester, const CntLeadLine(lead), readings: readings);
      final context = tester.element(find.text(lead.text));
      expect(
        tester.widget<Text>(find.text(lead.text)).style,
        context.cntText.lead,
      );
    });
  }

  testWidgets('sem frase, não ocupa espaço', (tester) async {
    await show(tester, const CntLeadLine(CntReadout.none, label: 'Rótulo'));
    expect(tester.getSize(find.byType(CntLeadLine)), Size.zero);
    expect(find.byType(Text), findsNothing);
    expect(CntLeadLine.optional(CntReadout.none), isNull);
    expect(CntLeadLine.optional(lead)?.readout, lead);
  });

  testWidgets('quebra em 280 px com texto a 200%', (tester) async {
    await show(tester, const CntLeadLine(lead), width: 280, scale: 2);
    expect(tester.takeException(), isNull);
  });
}

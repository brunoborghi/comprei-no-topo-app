import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';
import '../../support/lead_finder.dart';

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
      tester.getSemantics(findLead(lead.text)),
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
      final context = tester.element(findLead(lead.text));
      expect(
        tester.widget<Text>(findLead(lead.text)).style,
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

  /// Como a frase sai na tela, com `_` no lugar do espaço que não quebra.
  String shown(WidgetTester tester) => tester
      .widget<Text>(
        find.descendant(
          of: find.byType(CntLeadLine),
          matching: find.byType(Text),
        ),
      )
      .data!
      .replaceAll('\u00A0', '_');

  testWidgets('valor, unidade e data não quebram, nem sobra uma palavra', (
    tester,
  ) async {
    for (final (text, expected) in [
      (
        r'2,7% abaixo do topo de R$ 440,6 mil, há 61 dias.',
        r'2,7% abaixo do topo de R$_440,6_mil, há_61_dias.',
      ),
      (
        'Ações BR está 9 p.p. acima da meta.',
        'Ações BR está 9_p.p. acima da_meta.',
      ),
      (
        'VALE3 está 4,2% abaixo da máxima de 52 semanas, e é 12,8% da sua carteira.',
        'VALE3 está 4,2% abaixo da máxima de 52_semanas, e_é_12,8% da sua_carteira.',
      ),
      (
        'Sua posição está no topo desde 30 de novembro.',
        'Sua posição está no topo desde 30_de_novembro.',
      ),
      (
        'No topo desde 3 de março de 2025.',
        'No topo desde 3_de_março de_2025.',
      ),
      ('Renda em 9 de 12 meses de 2026.', 'Renda em 9_de_12_meses de_2026.'),
      ('Nada a conferir.', 'Nada a_conferir.'),
      (
        'Sua posição está 7,9% abaixo do topo, há 92 dias. Em travessia há 3 meses.',
        'Sua posição está 7,9% abaixo do topo, há_92_dias. Em_travessia há 3_meses.',
      ),
      (
        '102 movimentações: 8 compras, 91 proventos, 1 aporte e 2 a receber.',
        '102_movimentações: 8_compras, 91_proventos, 1_aporte e 2_a_receber.',
      ),
      (
        '1.234 movimentações: 8 compras e 3 outras.',
        '1.234_movimentações: 8_compras e 3_outras.',
      ),
      (
        '2 itens a conferir e 1 em atualização automática.',
        '2_itens a conferir e 1_em_atualização automática.',
      ),
      (
        '3 de 40 fundos, ordenados por DY.',
        '3_de_40_fundos, ordenados por_DY.',
      ),
      ('5 alertas, 1 disparado.', '5_alertas, 1_disparado.'),
      (
        'Em 2025, 1 mês com DARF a pagar e 1 a conferir.',
        'Em 2025, 1_mês com DARF a pagar e 1_a_conferir.',
      ),
      // O número de um código não conta nada.
      (
        'PETR4 tem o maior DY entre os 4 comparados.',
        'PETR4 tem o maior DY entre os 4_comparados.',
      ),
      // Um par longo demais não caberia no celular.
      ('Juros favorecem investimentos.', 'Juros favorecem investimentos.'),
    ]) {
      await show(tester, CntLeadLine(CntReadout(text)));
      expect(shown(tester), expected);
    }
  });

  testWidgets('em qualquer largura, a última linha tem mais de uma palavra', (
    tester,
  ) async {
    const text = 'Concentração moderada: três posições somam 67% da carteira.';
    for (var width = 300.0; width <= 680; width += 20) {
      await show(tester, const CntLeadLine(CntReadout(text)), width: width);
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: findLead(text), matching: find.byType(RichText)),
      );
      final plain = paragraph.text.toPlainText();
      final end = paragraph.getPositionForOffset(
        Offset(0, paragraph.size.height - 1),
      );
      final last = plain.substring(end.offset);
      expect(
        last.trim().split(RegExp('[ \u00A0]')).length,
        greaterThan(1),
        reason: '$width: "$last"',
      );
    }
  });

  testWidgets('o lugar da espera tem a altura de uma linha da frase', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      const short = CntReadout('Nada a conferir.');
      await show(tester, const CntLeadLine(short), scale: scale);
      final height = tester.getSize(find.byType(CntLeadLine)).height;
      await show(
        tester,
        KeyedSubtree(key: const Key('espera'), child: CntLeadLine.waiting()),
        scale: scale,
      );
      expect(tester.getSize(find.byKey(const Key('espera'))).height, height);
      expect(find.byType(CntLeadLine), findsNothing);
    }
  });

  testWidgets('quebra em 280 px com texto a 200%', (tester) async {
    await show(tester, const CntLeadLine(lead), width: 280, scale: 2);
    expect(tester.takeException(), isNull);
  });
}

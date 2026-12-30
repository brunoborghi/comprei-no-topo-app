import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_waterfall.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_draft.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_inputs.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/imposto.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    TaxStoryState state = TaxStoryState.ready,
    double width = 1200,
    bool masked = false,
    double height = 900,
  }) async {
    await showCume(tester, TaxStory(state: state), (
      width: width,
      scale: 1,
      dark: true,
      masked: masked,
    ), height: height);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) =>
      find.byWidgetPredicate((w) => w is CntTextField && w.label == label);
  Finder input(String label) =>
      find.descendant(of: field(label), matching: find.byType(TextField));
  String? errorOf(WidgetTester tester, String label) =>
      tester.widget<CntTextField>(field(label)).error;
  bool focused(WidgetTester tester, String label) => tester
      .widget<EditableText>(
        find.descendant(of: field(label), matching: find.byType(EditableText)),
      )
      .focusNode
      .hasFocus;

  testWidgets('A falha ao trocar de ano mantém a escolha do ano', (
    tester,
  ) async {
    await open(tester, state: TaxStoryState.yearFailed);
    expect(find.byType(CntLoadFailure), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);
    expect(find.text('Imposto de 2024'), findsOneWidget);
    expect(find.text('2025'), findsOneWidget);
    await tap(tester, find.text('2025'));
    expect(find.text('Imposto de 2025'), findsOneWidget);
  });

  testWidgets('A consulta do mesmo ano mantém o relatório e avisa', (
    tester,
  ) async {
    await open(tester, state: TaxStoryState.refreshing, height: 6000);
    expect(find.text('Imposto de 2025'), findsOneWidget);
    expect(find.text('Apuração mensal'), findsOneWidget);
    expect(find.byType(CntRefreshMark), findsOneWidget);
    for (final label in ['Ajustes fiscais', 'Gerar PDF', 'Copiar textos']) {
      expect(
        tester
            .widget<CntButton>(find.widgetWithText(CntButton, label))
            .onPressed,
        isNull,
        reason: label,
      );
    }
  });

  testWidgets('Ajustes: ações no rodapé, erro no campo e foco', (tester) async {
    await open(tester);
    await tap(tester, find.text('Ajustes fiscais'));
    // À vista sem rolar.
    expect(find.text('Salvar e recalcular').hitTestable(), findsOneWidget);
    expect(find.text('Cancelar').hitTestable(), findsOneWidget);
    expect(
      tester.getCenter(find.text('Salvar e recalcular')).dx,
      greaterThan(tester.getCenter(find.text('Cancelar')).dx),
    );

    const label = 'Day trade (R\$)';
    await tester.enterText(input(label), '5.02');
    // O erro está numa aba e o envio, em outra.
    await tap(tester, find.text('Despesas'));
    await tap(tester, find.text('Salvar e recalcular'));
    expect(errorOf(tester, label), TaxDraft.amountFix);
    expect(find.text(TaxDraft.amountFix), findsOneWidget);
    expect(focused(tester, label), isTrue);

    await tester.enterText(input(label), '5,02');
    await tester.pumpAndSettle();
    expect(errorOf(tester, label), isNull);
    await tap(tester, find.text('Salvar e recalcular'));
    expect(find.text('Ajustes salvos e cálculo atualizado.'), findsOneWidget);
  });

  testWidgets('Ajustes: sair do campo valida e a data usa o calendário', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Ajustes fiscais'));
    await tester.enterText(input('Day trade (R\$)'), '-3');
    await tester.tap(input('Fundos imobiliários (R\$)'));
    await tester.pumpAndSettle();
    expect(errorOf(tester, 'Day trade (R\$)'), TaxDraft.amountFix);
    await tester.enterText(input('Day trade (R\$)'), '');

    await tap(tester, find.text('Direitos'));
    await tap(tester, find.text('Adicionar'));
    await tester.enterText(input('Código do direito'), 'ABCD1');
    await tester.enterText(input('Referência única da execução'), 'nota 1');
    await tap(tester, find.text('Salvar e recalcular'));
    expect(find.textContaining('Informe a data da execução'), findsOneWidget);
    final date = find.descendant(
      of: find.byType(CntDateField),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(date).focusNode.hasFocus, isTrue);
    await tester.enterText(date, '11/03/2025');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Salvar e recalcular'));
    expect(
      errorOf(tester, 'Quantidade'),
      'Informe um número inteiro maior que zero.',
    );
    expect(focused(tester, 'Quantidade'), isTrue);
  });

  testWidgets('Ajustes: ocultar os valores no meio não perde o rascunho', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Ajustes fiscais'));
    await tester.enterText(input('Day trade (R\$)'), '12,34');
    await tester.pump();
    final privacy = tester.element(find.byType(TaxStory)).read<PrivacyCubit>();
    await privacy.setMasked(true);
    await tester.pumpAndSettle();
    expect(find.text('12,34'), findsNothing);
    expect(find.text('Salvar e recalcular'), findsNothing);
    await tap(tester, find.text('Mostrar valores').last);
    expect(find.text('12,34'), findsOneWidget);
  });

  testWidgets('Simulação marca cada campo e foca o primeiro', (tester) async {
    await open(tester);
    await tap(tester, find.text('Simular um mês'));
    await tester.enterText(input('Vendas brutas do mês'), '1000');
    await tap(tester, find.text('Calcular cenário'));
    expect(errorOf(tester, 'Vendas brutas do mês'), isNull);
    expect(
      errorOf(tester, 'Custo vendido, com despesas de compra'),
      'Informe um valor maior que zero.',
    );
    expect(errorOf(tester, 'Despesas de venda'), isNotNull);
    expect(focused(tester, 'Custo vendido, com despesas de compra'), isTrue);
    expect(find.text('Calcular cenário').hitTestable(), findsOneWidget);
  });

  testWidgets('Informes: a recusa aparece na chave e no campo', (tester) async {
    await open(tester);
    await tap(tester, find.text('Conferir informes'));
    await tap(tester, find.text('Preencher na tela'));
    await tap(tester, find.text('Conferir dados'));
    expect(find.textContaining('Confirme a residência'), findsOneWidget);
    await tap(tester, find.text('Residência fiscal no Brasil'));
    await tap(tester, find.text('Conferir dados'));
    expect(find.text('Inclua pelo menos um informe.'), findsOneWidget);
    await tap(tester, find.text('Incluir este informe'));
    await tap(tester, find.text('Notas'));
    await tap(tester, find.text('Conferir dados'));
    expect(errorOf(tester, 'Referência do informe atual'), isNotNull);
    expect(focused(tester, 'Referência do informe atual'), isTrue);
    await tap(tester, find.text('Voltar às opções'));
    expect(find.text('Continuar revisão'), findsOneWidget);
  });

  testWidgets('Valores ocultos mostram as etapas com máscaras', (tester) async {
    await open(tester, masked: true, height: 6000);
    for (final text in [
      'Apuração mensal',
      'Bens e rendimentos',
      'Resumo para a declaração',
      'Bens e Direitos',
      'Jan',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(
      find.textContaining(RegExp(r'R\$\s?\d'), findRichText: true),
      findsNothing,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'R\$\s?\d|•')),
      findsNothing,
      reason: 'O leitor de tela também não lê o valor',
    );
  });

  testWidgets('Em 2560 os doze meses e as duas contas dividem a linha', (
    tester,
  ) async {
    await open(tester, width: 2560, height: 6000);
    expect(
      tester.getTopLeft(find.text('Jan')).dy,
      tester.getTopLeft(find.text('Dez')).dy,
    );
    await tap(tester, find.text('Out'));
    final charts = find.byType(CntWaterfall);
    expect(charts, findsNWidgets(2));
    expect(
      tester.getTopLeft(charts.first).dy,
      tester.getTopLeft(charts.last).dy,
    );
  });

  test('A máscara de hora aceita segundos e descarta o resto', () {
    String type(String text) => const TaxTimeFormatter()
        .formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          ),
        )
        .text;
    expect(type('1430'), '14:30');
    expect(type('14:3'), '14:3');
    expect(type('143015'), '14:30:15');
    expect(type('14h30'), '14:30');
    expect(type('14301599'), '14:30:15');
  });
}

import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('todo termo tem forma curta e explicação sem depender da sigla', () {
    for (final term in CntTerm.values) {
      expect(term.shortLabel, isNotEmpty);
      expect(term.shortLabel.length, lessThanOrEqualTo(term.label.length));
      expect(term.help, endsWith('.'), reason: term.name);
      expect(term.help, isNot(contains(term.technical)), reason: term.name);
    }
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('termos cabem em 320 px e abrem a explicação · $scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final term in CntTerm.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 150,
                  child: CntMetric(term: term, value: const Text('12,00%')),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: term.name);
        await tester.tap(find.text('12,00%'));
        await tester.pumpAndSettle();
        expect(find.text(term.help), findsOneWidget);
        expect(
          find.text('Também chamado de: ${term.technical}'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull, reason: term.name);
        await tester.tap(find.byTooltip('Fechar explicação'));
        await tester.pumpAndSettle();
        expect(find.text(term.help), findsNothing);
      }
    });
  }

  test('mês aparece por extenso e outros rótulos ficam como estão', () {
    expect(CntFormat.monthKey('2025-11'), 'nov/2025');
    expect(CntFormat.monthKey('2025-13'), '2025-13');
    expect(CntFormat.monthKey('Atual'), 'Atual');
  });

  test('falhas nunca repassam o texto ou o código do servidor', () {
    const raw = 'backend_timeout: Firestore PERMISSION_DENIED';
    for (final status in [null, 400, 401, 403, 404, 409, 422, 429, 500, 503]) {
      final text = CntFailureCopy.response(status, serverText: raw);
      expect(text, isNot(contains('$status')), reason: '$status');
      expect(text, isNot(contains('PERMISSION')), reason: '$status');
      expect(text, endsWith('.'), reason: '$status');
    }
    expect(
      CntFailureCopy.response(
        409,
        serverText: 'Quantidade disponível insuficiente para a venda.',
      ),
      CntFailureCopy.notEnoughToSell,
    );
    expect(CntFailureCopy.response(409), CntFailureCopy.changed);
  });

  test('a busca encontra os destinos pelos nomes antigos e técnicos', () {
    String find(String term) => AppDestination.values
        .firstWhere((d) => d.searchTerms.contains(term))
        .label;
    expect(find('Mercado ao Vivo'), 'Mercado');
    expect(find('HHI'), 'Risco e metas');
    expect(find('YoC'), 'Proventos');
    expect(find('Independência financeira'), 'Simulador FIRE');
  });
}

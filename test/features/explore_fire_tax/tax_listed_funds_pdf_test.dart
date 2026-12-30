import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_document.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../support/pdf_text.dart';
import '../tax_response.dart';
import '../tax_workspace_test.dart' show sample;

const _exempt = <String, dynamic>{
  'mode': 'fi_infra',
  'sales': 5000,
  'cost': 4200,
  'fees': 1,
  'result': 799,
  'exempt': 799,
  'estimate': 0,
};

/// Uma venda sem regra. Os zeros não podem chegar ao papel.
const _review = <String, dynamic>{
  'mode': 'review',
  'sales': 3000,
  'cost': 0,
  'fees': 2,
  'result': 0,
  'exempt': 0,
  'estimate': 0,
};

/// O relatório de exemplo com [november] e [december] em Fundos Listados e
/// 800 de ganho isento em ações em dezembro.
Future<List<String>> _pages({
  List<TaxData>? november,
  List<TaxData>? december,
}) async {
  final report = sample();
  final periods = ((report['assessment'] as TaxData)['periods'] as List)
      .cast<TaxData>();
  for (final period in periods) {
    for (final row in (period['balances'] as List).cast<TaxData>()) {
      row['exempt'] = 0;
    }
  }
  ((periods.last['balances'] as List).cast<TaxData>().firstWhere(
    (row) => row['mode'] == 'common',
  )).addAll({'sales': 9000, 'result': 800, 'exempt': 800});
  if (november != null) periods[10]['listedFunds'] = november;
  if (december != null) periods[11]['listedFunds'] = december;
  return pdfPages(await taxPdf(report));
}

String _page(List<String> pages, String title) =>
    pages.singleWhere((page) => page.contains(title));

const _sheet = 'Fundos Listados por mês';
const _income = 'Rendimentos isentos e não tributáveis Verifique';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  test('a ficha lista cada linha no seu mês, com o que a API mandou', () async {
    final page = _page(
      await _pages(november: [_exempt], december: [_exempt, _review]),
      _sheet,
    );
    const values = 'FI-Infra 5.000,00 4.200,00 1,00 799,00 799,00 Sem imposto';
    expect(page, contains('Nov $values'));
    expect(page, contains('Dez $values'));
    // Os dois meses não são somados.
    expect(page, isNot(contains('1.598,00')));
  });

  for (final mode in ['review', 'modalidade_nova']) {
    test('linha $mode fica a conferir, sem zero', () async {
      final page = _page(
        await _pages(
          december: [
            {..._review, 'mode': mode},
          ],
        ),
        _sheet,
      );
      expect(
        page,
        contains(
          'Dez Sem regra 3.000,00 A conferir 2,00 '
          'A conferir A conferir A conferir',
        ),
      );
      expect(page, isNot(contains(' 0,00')));
      expect(page, isNot(contains('Sem imposto')));
    });
  }

  test('FI-Infra sem custo fica a conferir e continua sem imposto', () async {
    final pages = await _pages(
      december: [
        {..._exempt, 'cost': null, 'result': null, 'exempt': 0},
      ],
    );
    expect(
      _page(pages, _sheet),
      contains(
        'Dez FI-Infra 5.000,00 A conferir 1,00 '
        'A conferir A conferir Sem imposto',
      ),
    );
    expect(
      _page(pages, _income),
      contains('Dez 5.000,00 A conferir A conferir'),
    );
  });

  test('o ganho isento entra nos isentos, separado do de ações', () async {
    final page = _page(await _pages(december: [_exempt, _review]), _income);
    final stocks = page.indexOf('Ganhos isentos em bolsa');
    final funds = page.indexOf('Ganhos isentos em Fundos Listados');
    expect(stocks, greaterThan(0));
    expect(funds, greaterThan(stocks));
    expect(
      page.substring(stocks, funds),
      contains('Dez 9.000,00 800,00 800,00'),
    );
    expect(page.substring(funds), contains('Dez 5.000,00 799,00 799,00'));
    expect(page, contains(r'ações à vista / R$ 800,00'));
    expect(page, isNot(contains('1.599,00')));
    // A venda sem regra não é rendimento isento.
    expect(page, isNot(contains('3.000,00')));
  });

  test('prejuízo de FI-Infra não vira rendimento isento', () async {
    final pages = await _pages(
      december: [
        {..._exempt, 'result': -300, 'exempt': 0},
      ],
    );
    expect(_page(pages, _sheet), contains('-300,00 0,00 Sem imposto'));
    expect(
      _page(pages, _income),
      isNot(contains('Ganhos isentos em Fundos Listados')),
    );
  });

  test('despesa estimada é avisada na ficha', () async {
    const note = 'inclui despesas estimadas';
    expect(
      _page(
        await _pages(
          december: [
            {..._exempt, 'estimatedFees': true},
          ],
        ),
        _sheet,
      ),
      contains(note),
    );
    expect(
      _page(await _pages(december: [_exempt]), _sheet),
      isNot(contains(note)),
    );
  });

  for (final (name, rows) in [('ausente', null), ('vazia', <TaxData>[])]) {
    test('com a lista $name, o PDF fica como antes', () async {
      final pages = await _pages(december: rows);
      expect(pages, isNotEmpty);
      expect(pages.where((page) => page.contains(_sheet)), isEmpty);
      expect(
        _page(pages, _income),
        isNot(contains('Ganhos isentos em Fundos Listados')),
      );
    });
  }
}

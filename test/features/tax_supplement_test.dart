import 'dart:convert';

import 'package:comprei_no_topo_app/features/explore_fire_tax/data/models/tax_report_models.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/services/tax_pdf_generator_service_impl.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_draft_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pdfService = TaxPdfGeneratorServiceImpl();

  test('Importação atômica de direitos, execução única e despesa zero', () {
    final book = TaxBookDraft(
      TaxReportModel.fromJson({
        'year': 2026,
        'asOf': '2026-12-25',
        'assessment': {
          'choices': <Object?>[],
          'inputs': {
            'version': 1,
            'estimateFees': true,
            'rights': <Object?>[],
            'executions': <Object?>[],
            'openings': [
              {'year': 2025, 'mode': 'common', 'loss': 25},
            ],
          },
        },
      }),
    );
    final r = {
      'reference': 'A',
      'date': '2026-03-11',
      'ticker': 'ABCD1',
      'kind': 'grant',
      'quantity': 100,
      'gross': 0,
      'fees': 0,
    };
    final sale = {
      ...r,
      'kind': 'sell',
      'ticker': 'ABCD1F',
      'gross': 30.5,
      'reference': 'B',
    };
    expect(
      () => book.import(
        utf8.encode(
          jsonEncode([
            r,
            {...sale, 'quantity': -1},
          ]),
        ),
      ),
      throwsFormatException,
    );
    expect(book.rights, isEmpty);
    book.import(utf8.encode(jsonEncode([r, sale])));
    expect(
      () => book.import(utf8.encode(jsonEncode([r]))),
      throwsFormatException,
    );
    book.executions['1'] = TaxExecutionDraft(fees: '0');
    final encoded = book.encode();
    expect(encoded.rights[1].gross, 30.5);
    expect(encoded.executions.single.fees, 0);
    expect(encoded.openings.single.loss, 25);
  });

  test('Gera PDF parcial sem referência nem valores documentados', () async {
    final bytes = await pdfService.generatePdf(
      TaxReportModel.fromJson({
        'year': 2026,
        'exercise': 2027,
        'asOf': '2026-12-25',
        'sections': <Map<String, dynamic>>[],
      }),
    );
    expect(ascii.decode(bytes.take(4).toList()), '%PDF');
  });

  test(
    'PDF anual usa somente dados da carteira e preserva campos pendentes',
    () async {
      final bytes = await pdfService.generatePdf(
        TaxReportModel.fromJson({
          'year': 2025,
          'exercise': 2026,
          'asOf': '2025-12-31',
          'assessment': {
            'rules': 'RV-BR-2025-2026.v1',
            'inputs': {
              'receipts': [
                {'year': 2025, 'month': 1, 'common': 3},
              ],
            },
            'periods': [
              for (var i = 1; i <= 12; i++)
                {
                  'month': i,
                  'warnings': i == 2 ? ['Nota pendente'] : <String>[],
                  'balances': [
                    for (final mode in ['common', 'fii', 'day_trade'])
                      {
                        'mode': mode,
                        'result': 0,
                        'exempt': 0,
                        'assumedOpening': true,
                      },
                  ],
                  'settlement': {'principal': null},
                },
            ],
            'holdings': [
              for (var i = 0; i < 40; i++)
                {
                  'product': 'Ações BR',
                  'ticker': 'ABCD$i',
                  'opening': 100,
                  'closing': 0,
                  'units': 0,
                },
            ],
          },
          'sections': <Map<String, dynamic>>[],
        }),
      );
      expect(ascii.decode(bytes.take(4).toList()), '%PDF');
    },
  );
}

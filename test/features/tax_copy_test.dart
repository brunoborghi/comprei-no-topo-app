import 'package:comprei_no_topo_app/features/explore_fire_tax/data/models/tax_report_models.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_copy_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Catálogo usa fontes oficiais e inclui as classes da carteira', () {
    expect(
      TaxCopyTemplate.catalog.keys,
      containsAll([
        'Ações BR',
        'FIIs',
        'ETFs',
        'BDRs',
        'Renda Fixa',
        'Tesouro',
        'Cripto',
        'Previdência / Outros',
        'PGBL',
        'VGBL',
        'Stocks EUA',
        'REITs',
        'ETFs Internacionais',
      ]),
    );
    for (final entry in TaxCopyEntry.models()) {
      expect(Uri.parse(entry.template.source).host, 'www.gov.br');
      expect(
        TaxCopyTemplate.sources.containsKey(entry.template.source),
        isTrue,
      );
      expect(entry.needsInput, isTrue);
    }
  });

  test('Quantidade, tipo e centavos vêm do histórico, não da cotação', () {
    final positions = TaxCopyEntry.portfolio(
      TaxReportModel.fromJson({
        'year': 2025,
        'assessment': {
          'holdings': [
            for (final (cls, code, qty) in [
              ('Ações BR', 'TEST6', 1),
              ('FIIs', 'TEST11', 0),
              ('Ações BR', 'ABCD11', 7),
              ('BDRs', 'XYZB34', 1),
            ])
              {
                'ticker': code,
                'product': cls,
                'units': qty,
                'opening': 2111.42,
                'closing': qty == 0 ? 0 : 10.10,
                'currentPrice': 9999,
              },
          ],
        },
      }),
    );
    final pn = positions.singleWhere((e) => e.label == 'TEST6');
    expect(pn.text, contains('1 ação preferencial classe B'));
    expect(pn.fields['31/12/2025'], '10,10');
    expect(pn.fields['31/12/2024'], '2111,42');
    expect(
      positions.singleWhere((e) => e.label == 'TEST11').text,
      contains('Sem posição'),
    );
    expect(
      positions.singleWhere((e) => e.label == 'ABCD11').text,
      contains('7 units'),
    );
    expect(
      positions.singleWhere((e) => e.label == 'XYZB34').text,
      contains('1 certificado'),
    );
  });

  test('Preserva informes separados e ignora saldos não conciliados', () {
    final rows = TaxCopyEntry.portfolio(
      TaxReportModel.fromJson({
        'year': 2026,
        'asOf': '2026-12-25',
        'sections': [
          {
            'title': 'Saldos',
            'rows': [
              for (final matched in [true, false])
                {
                  'status': matched ? 'matched' : 'incomplete',
                  'origin': {
                    'product': 'Renda Fixa',
                    'ticker': 'RDB',
                    'institution': 'Banco',
                    'statement': matched ? 'A' : 'B',
                    'contract': 'CHAVE_INTERNA',
                  },
                  'property': {'closing': 1123.45, 'issuer': '12345678000123'},
                },
            ],
          },
        ],
      }),
    );
    expect(rows, hasLength(2));
    expect(rows.first.fields['25/12/2026'], '1123,45');
    expect(rows.first.fields['CNPJ do emissor'], '12345678000123');
    expect(rows.first.text, isNot(contains('CHAVE_INTERNA')));
    expect(rows.last.fields.containsKey('25/12/2026'), isFalse);
    expect(rows.last.fields.containsKey('CNPJ do emissor'), isFalse);
  });

  test(
    'PGBL não gera saldo patrimonial e cripto mantém quantidades pequenas',
    () {
      final rows = TaxCopyEntry.portfolio(
        TaxReportModel.fromJson({
          'year': 2025,
          'sections': [
            {
              'title': 'Saldos',
              'rows': [
                {
                  'status': 'matched',
                  'origin': {
                    'product': 'Previdência / Outros',
                    'ticker': 'PGBL',
                    'institution': 'Entidade',
                  },
                  'property': {'closing': 100},
                },
                {
                  'status': 'matched',
                  'origin': {'product': 'Cripto', 'ticker': 'BTC'},
                  'property': {'units': 0.00000001},
                },
              ],
            },
          ],
        }),
      );
      expect(rows.last.template.destination, contains('Pagamentos'));
      expect(rows.last.fields.containsKey('31/12/2025'), isFalse);
      expect(rows.first.text, contains('0,00000001'));
      expect(rows.first.needsInput, isTrue);
    },
  );
}

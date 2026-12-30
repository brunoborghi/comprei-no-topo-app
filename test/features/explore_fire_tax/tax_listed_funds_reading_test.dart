import 'package:comprei_no_topo_app/features/explore_fire_tax/data/models/tax_report_model.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_listed_funds.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_assessment.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tax_workspace_test.dart' show sample;

typedef _Fields = Map<String, dynamic>;

_Fields _with({Object? funds, Object? notices}) {
  final report = sample();
  final assessment = report['assessment'] as _Fields;
  if (funds != null) {
    ((assessment['periods'] as List).last as _Fields)['listedFunds'] = funds;
  }
  if (notices != null) assessment['classNotices'] = notices;
  return report;
}

List<TaxListedFund> _december(TaxReport report) => taxListedFundsOf(
  ((report.fields['assessment']! as TaxFields)['periods']! as List).last
      as TaxFields,
);

const _infra = <String, dynamic>{
  'mode': 'fi_infra',
  'sales': 5000,
  'cost': 4200,
  'fees': 1,
  'result': 799,
  'exempt': 799,
  'estimate': 0,
};
const _review = <String, dynamic>{
  'mode': 'review',
  'sales': 3000,
  'cost': null,
  'fees': 2,
  'result': null,
  'exempt': 0,
  'estimate': null,
};
const _notice = <String, dynamic>{
  'ticker': 'INFR11',
  'assetClass': 'FIIs',
  'kind': 'fi-infra',
  'message': 'Texto da API.',
};

void main() {
  test('campo ausente, como na API antiga, vale lista vazia', () {
    final report = decodeTaxReport(_with());
    expect(_december(report), isEmpty);
    expect(taxClassNoticesOf(report.fields), isEmpty);
    expect(taxClassNoticesOf(const {}), isEmpty);
    expect(taxListedFundsOf(null), isEmpty);
  });

  test('lê a linha isenta e a linha a conferir como a API mandou', () {
    final rows = _december(
      decodeTaxReport(_with(funds: <Object?>[_infra, _review])),
    );
    expect(rows.map((r) => r.rule), [
      TaxListedRule.exempt,
      TaxListedRule.toCheck,
    ]);
    expect(
      (rows[0].sales, rows[0].cost, rows[0].result, rows[0].exempt),
      (5000, 4200, 799, 799),
    );
    expect((rows[1].sales, rows[1].fees), (3000, 2));
    // O zero de `exempt` não tem significado sem resultado.
    expect((rows[1].cost, rows[1].result, rows[1].exempt), (null, null, null));
  });

  test('FI-Infra sem custo fica sem ganho isento conhecido', () {
    final row = _december(
      decodeTaxReport(
        _with(
          funds: <Object?>[
            {..._infra, 'cost': null, 'result': null, 'exempt': 0},
          ],
        ),
      ),
    ).single;
    expect(row.rule, TaxListedRule.exempt);
    expect(row.exempt, isNull);
  });

  test('modalidade desconhecida fica a conferir', () {
    final rows = _december(
      decodeTaxReport(
        _with(
          funds: <Object?>[
            {..._infra, 'mode': 'nova'},
            {..._infra, 'mode': null},
          ],
        ),
      ),
    );
    for (final row in rows) {
      expect(row.rule, TaxListedRule.toCheck);
      expect((row.cost, row.result, row.exempt), (null, null, null));
    }
  });

  test('lê os avisos de classe', () {
    final notice = taxClassNoticesOf(
      decodeTaxReport(_with(notices: <Object?>[_notice])).fields,
    ).single;
    expect(
      (notice.ticker, notice.assetClass, notice.kind, notice.message),
      ('INFR11', 'FIIs', 'fi-infra', 'Texto da API.'),
    );
  });

  test('formato incompatível recusa o relatório', () {
    for (final report in [
      _with(funds: 'x'),
      _with(funds: <Object?>['x']),
      _with(notices: 'x'),
      _with(
        notices: <Object?>[
          {..._notice, 'ticker': null},
        ],
      ),
    ]) {
      expect(() => decodeTaxReport(report), throwsFormatException);
    }
  });

  test('selo do mês com Fundos Listados', () {
    String label(_Fields row, {num? estimate, num? principal}) =>
        taxMonthStatus(
          {'sales': 1},
          {
            'estimate': estimate,
            'balances': <Object?>[],
            'listedFunds': <Object?>[row],
            'settlement': <String, dynamic>{'principal': principal},
          },
        ).label;
    expect(label(_infra, estimate: 0, principal: 0), 'Isento');
    expect(label(_review), 'A conferir');
  });
}

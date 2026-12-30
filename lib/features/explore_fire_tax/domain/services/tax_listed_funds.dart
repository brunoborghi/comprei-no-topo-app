import '../entities/tax_report.dart';

/// Lê as linhas de Fundos Listados de um mês da apuração. Sem o campo, como na
/// API antiga, não há linhas. Só o que a API mandou: nada é calculado aqui.
List<TaxListedFund> taxListedFundsOf(TaxFields? period) => [
  for (final row in _rows(period?['listedFunds'])) _fund(row),
];

/// Lê os avisos de classe do relatório. Sem o campo, não há avisos.
List<TaxClassNotice> taxClassNoticesOf(TaxFields report) {
  final assessment = report['assessment'];
  return [
    if (assessment is TaxFields)
      for (final row in _rows(assessment['classNotices']))
        TaxClassNotice(
          ticker: _text(row, 'ticker'),
          assetClass: _text(row, 'assetClass'),
          kind: _text(row, 'kind'),
          message: _text(row, 'message'),
        ),
  ];
}

const _invalid = FormatException('Relatório fiscal incompatível.');

Iterable<TaxFields> _rows(Object? value) => switch (value) {
  null => const [],
  final List<Object?> rows => rows.map(
    (row) => row is TaxFields ? row : throw _invalid,
  ),
  _ => throw _invalid,
};

String _text(TaxFields row, String key) {
  final value = row[key];
  return value is String && value.isNotEmpty ? value : throw _invalid;
}

TaxListedFund _fund(TaxFields row) {
  num? read(String key) => row[key] is num ? row[key]! as num : null;
  final exempt = row['mode'] == 'fi_infra';
  final result = exempt ? read('result') : null;
  return TaxListedFund(
    rule: exempt ? TaxListedRule.exempt : TaxListedRule.toCheck,
    sales: read('sales'),
    fees: read('fees'),
    cost: exempt ? read('cost') : null,
    result: result,
    // Sem resultado, a API manda zero, que não quer dizer ganho zero.
    exempt: result == null ? null : read('exempt'),
    estimatedFees: row['estimatedFees'] == true,
  );
}

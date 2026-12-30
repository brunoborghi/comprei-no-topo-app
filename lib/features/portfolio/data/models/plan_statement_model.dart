import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';

double? _number(Object? value) {
  final number = switch (value) {
    final num n => n.toDouble(),
    final String text => double.tryParse(text),
    _ => null,
  };
  return number != null && number.isFinite ? number : null;
}

double _required(Object? value) =>
    _number(value) ?? (throw const FormatException('Número ausente.'));

List<Map<String, dynamic>> _maps(Object? value) =>
    (value as List).cast<Map<String, dynamic>>();

PlanStatementRow _row(Map<String, dynamic> json, PlanRowStatus status) =>
    PlanStatementRow(
      date: json['date'] as String,
      type: json['type'] as String,
      ticker: json['ticker'] as String? ?? '',
      quantity: _number(json['quantity']),
      unitPrice: _number(json['unitPrice']),
      totalBrl: _required(json['totalBrl']),
      notes: json['notes'] as String? ?? '',
      status: status,
    );

/// Lê `StatementPreview`. Um código de aviso novo não derruba a leitura; um
/// estado de lançamento desconhecido conta como conflito, para não parecer novo.
PlanStatementPreview decodePlanStatement(Map<String, dynamic> json) {
  final months = [
    for (final month in _maps(json['months']))
      PlanStatementMonth(
        month: month['month'] as String,
        profile: month['profile'] as String,
        quote: _required(month['quote']),
        balanceBrl: _required(month['balanceBrl']),
        units: month['status'] == 'ok' ? _required(month['units']) : null,
        reconciled: month['status'] == 'ok',
      ),
  ];
  // Sem mês conciliado, a API devolve zero no lugar do valor que não tem.
  final reconciled = months.any((month) => month.reconciled);
  final swap = json['swap'] as Map<String, dynamic>?;
  return PlanStatementPreview(
    source: json['source'] as String,
    writable: json['writable'] == true,
    through: json['through'] as String?,
    ticker: json['ticker'] as String?,
    units: reconciled ? _required(json['units']) : null,
    balanceBrl: reconciled ? _required(json['balanceBrl']) : null,
    months: List.unmodifiable(months),
    rows: List.unmodifiable([
      for (final row in _maps(json['rows']))
        _row(
          row['transaction'] as Map<String, dynamic>,
          switch (row['status']) {
            'new' => PlanRowStatus.fresh,
            'existing' => PlanRowStatus.recorded,
            _ => PlanRowStatus.conflict,
          },
        ),
    ]),
    quoteCount: (json['quotes'] as List).length,
    issues: List.unmodifiable([
      for (final issue in _maps(json['issues']))
        PlanStatementIssue(
          period: issue['month'] as String? ?? '',
          code: issue['code'] as String,
          detail: issue['detail'] as String? ?? '',
        ),
    ]),
    swap: swap == null
        ? null
        : PlanStatementSwap(
            removedCount: (swap['removed'] as List).length,
            pending: List.unmodifiable([
              for (final row in _maps(swap['pending']))
                _row(row, PlanRowStatus.fresh),
            ]),
            removedBrl: _required(swap['removedBrl']),
            contributedBrl: _required(swap['contributedBrl']),
          ),
  );
}

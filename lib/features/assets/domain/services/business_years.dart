import 'package:comprei_no_topo_app/core/utils/cnt_business_years.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_dividend_years.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';

/// Os três demonstrativos unidos por ano, em reais. A fonte os manda em bilhões.
/// Do resultado, só exercícios fechados: um trimestre ao lado de um ano pareceria
/// uma queda. O que a fonte não informa fica nulo.
List<CntBusinessYear> businessYears(CvmFinancialsEntity data) {
  double? reais(double? billions) => billions == null ? null : billions * 1e9;
  final incomes = {
    for (final row in data.incomes)
      if (_closed(row)) row.year: row,
  };
  final balances = {for (final row in data.balances) row.year: row};
  final flows = {for (final row in data.cashFlows) row.year: row};
  final years = {...incomes.keys, ...balances.keys, ...flows.keys}.toList()
    ..sort();
  return [
    for (final year in years)
      if (year > 0)
        CntBusinessYear(
          year,
          revenue: reais(incomes[year]?.revenueBn),
          netIncome: reais(incomes[year]?.netIncomeBn),
          ebitda: reais(incomes[year]?.ebitdaBn),
          equity: reais(balances[year]?.equityBn),
          netDebt: reais(balances[year]?.netDebtBn),
          freeCashFlow: reais(flows[year]?.freeCashFlowBn),
        ),
  ];
}

/// "Anual", "Anual (CVM)" ou só o ano.
bool _closed(CvmIncomeRowEntity row) {
  final period = row.period.trim().toLowerCase();
  return period == '${row.year}' || period.startsWith('anual');
}

/// Receita e lucro de um período, em reais.
typedef ResultPoint = ({String label, double? revenue, double? netIncome});

/// O gráfico de receita e lucro, do período mais antigo ao mais novo. O que
/// falta no meio entra vazio, para a escala de tempo ser a mesma.
List<ResultPoint> resultPoints(
  CvmFinancialsEntity data,
  StatementPeriod period,
) {
  if (period == StatementPeriod.annual) {
    return [
      for (final year in businessWindow(businessYears(data)))
        (
          label: '${year.year}',
          revenue: year.revenue,
          netIncome: year.netIncome,
        ),
    ];
  }
  double? reais(double? billions) => billions == null ? null : billions * 1e9;
  final rows = {
    for (final row in data.incomes)
      if (row.endDate case final end?) _quarter(end): row,
  };
  if (rows.isEmpty) return const [];
  final order = rows.keys.toList()..sort();
  final last = order.last;
  final first = order.firstWhere((at) => at > last - _quarters);
  return [
    for (var at = first; at <= last; at++)
      (
        label: _quarterLabel(at),
        revenue: reais(rows[at]?.revenueBn),
        netIncome: reais(rows[at]?.netIncomeBn),
      ),
  ];
}

const _quarters = 12;
int _quarter(DateTime end) => end.year * 4 + (end.month - 1) ~/ 3;
String _quarterLabel(int at) =>
    '${at % 4 + 1}T${(at ~/ 4 % 100).toString().padLeft(2, '0')}';

/// O nome do período de uma linha: "2025" ou "3T25". No trimestral o ano se
/// repete, e quem identifica a linha é [end].
String statementLabel(int year, DateTime? end, StatementPeriod period) =>
    period == StatementPeriod.annual || end == null
    ? '$year'
    : _quarterLabel(_quarter(end));

/// As linhas do resultado na tabela. No anual, só exercícios fechados.
List<CvmIncomeRowEntity> statementIncomes(
  CvmFinancialsEntity data,
  StatementPeriod period,
) => [
  for (final row in data.incomes)
    if (period == StatementPeriod.quarterly || _closed(row)) row,
];

/// Provento e lucro por ação do mesmo exercício. [gap] diz por que os dois não
/// se comparam, e aí nenhum dos dois é informado.
typedef PayoutYear = ({
  int year,
  double? dividends,
  double? earnings,
  PayoutGap? gap,
});

enum PayoutGap {
  /// A API reteve o lucro por ação. O código está em `reasons['epsBrl']`.
  withheld,

  /// O exercício não segue o ano civil, e o provento é somado por ano civil.
  fiscalYear,
  noEarnings,
  noDividends,
}

/// Quanto do lucro do último exercício virou provento. Nulo quando a fonte não
/// traz lucro por ação: aí não há o que comparar nem motivo a dar.
PayoutYear? payoutYear(
  CvmFinancialsEntity data,
  List<CntDividendYear> dividends,
) {
  final withheld = data.ratios.reasons.containsKey('epsBrl');
  final rows = statementIncomes(data, StatementPeriod.annual);
  if (rows.isEmpty || !withheld && rows.every((row) => row.epsBrl == null)) {
    return null;
  }
  final last = rows.reduce((a, b) => b.year > a.year ? b : a);
  PayoutYear without(PayoutGap gap) =>
      (year: last.year, dividends: null, earnings: null, gap: gap);
  if (withheld) return without(PayoutGap.withheld);
  final earnings = last.epsBrl;
  if (earnings == null) return without(PayoutGap.noEarnings);
  if ((last.endDate?.month ?? 12) != 12) return without(PayoutGap.fiscalYear);
  final paid = dividends
      .where((year) => year.year == last.year && !year.open)
      .firstOrNull
      ?.paid;
  if (paid == null) return without(PayoutGap.noDividends);
  return (year: last.year, dividends: paid, earnings: earnings, gap: null);
}

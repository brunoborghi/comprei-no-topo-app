import 'package:comprei_no_topo_app/core/utils/cnt_business_years.dart';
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

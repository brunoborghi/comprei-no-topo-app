import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:equatable/equatable.dart';

/// Um exercício fechado da empresa, em reais. O que a fonte não informa fica
/// nulo: zero é um valor.
final class CntBusinessYear extends Equatable {
  const CntBusinessYear(
    this.year, {
    this.revenue,
    this.netIncome,
    this.ebitda,
    this.equity,
    this.netDebt,
    this.freeCashFlow,
  });

  final int year;
  final double? revenue, netIncome, ebitda, equity, netDebt, freeCashFlow;

  @override
  List<Object?> get props => [
    year,
    revenue,
    netIncome,
    ebitda,
    equity,
    netDebt,
    freeCashFlow,
  ];
}

/// As seis medidas, na ordem dos quadros.
enum CntBusinessMeasure {
  revenue('Receita'),
  netIncome('Lucro líquido'),
  ebitdaMargin('Margem EBITDA'),
  equity('Patrimônio líquido'),
  netDebt('Dívida líquida'),
  freeCashFlow('Caixa livre');

  const CntBusinessMeasure(this.label);
  final String label;

  /// Em porcento, e não em reais.
  bool get isRate => this == ebitdaMargin;

  double? of(CntBusinessYear year) {
    final value = switch (this) {
      revenue => year.revenue,
      netIncome => year.netIncome,
      ebitdaMargin => switch ((year.ebitda, year.revenue)) {
        (final ebitda?, final revenue?) when revenue > 0 =>
          ebitda / revenue * 100,
        _ => null,
      },
      equity => year.equity,
      netDebt => year.netDebt,
      freeCashFlow => year.freeCashFlow,
    };
    return value?.isFinite == true ? value : null;
  }
}

/// Os últimos [span] anos, seguidos, do mais antigo ao mais novo. O ano que a
/// fonte não tem entra vazio, para a escala de tempo ser a mesma nos quadros.
List<CntBusinessYear> businessWindow(
  Iterable<CntBusinessYear> years, {
  int span = 10,
}) {
  final known = {
    for (final year in years)
      if (CntBusinessMeasure.values.any((m) => m.of(year) != null))
        year.year: year,
  };
  if (known.isEmpty) return const [];
  final order = known.keys.toList()..sort();
  final last = order.last;
  final first = order.firstWhere((year) => year > last - span);
  return [
    for (var year = first; year <= last; year++)
      known[year] ?? CntBusinessYear(year),
  ];
}

/// Crescimento composto nos últimos [span] anos com dado em [values], um valor
/// por ano. Com menos história, vale a que existe, e `years` diz quanta. A taxa
/// é nula quando uma das pontas não é positiva.
({double? pct, int years}) recentGrowth(List<double?> values, {int span = 5}) {
  final (from, to) = _ends(values, span);
  if (to <= from) return (pct: null, years: 0);
  return (
    pct: annualGrowth(values[from], values[to], to - from),
    years: to - from,
  );
}

/// Quanto uma taxa mudou nos últimos [span] anos com dado, em pontos
/// percentuais. Crescimento composto de uma margem se confunde com pontos.
({double? points, int years}) recentChange(
  List<double?> values, {
  int span = 5,
}) {
  final (from, to) = _ends(values, span);
  if (to <= from) return (points: null, years: 0);
  return (points: values[to]! - values[from]!, years: to - from);
}

/// A frase da receita e do lucro. Nula quando a receita não tem duas pontas
/// comparáveis e os quadros respondem sozinhos.
CntReadout? businessReadout(List<CntBusinessYear> window, {int span = 5}) {
  if (window.isEmpty) {
    return resultsReadout(revenue: const [], profit: const []);
  }
  final revenue = [for (final y in window) CntBusinessMeasure.revenue.of(y)];
  if (recentGrowth(revenue, span: span).pct == null) return null;
  final (from, to) = _ends(revenue, span);
  return resultsReadout(
    revenue: revenue.sublist(from, to + 1),
    profit: [
      for (final y in window.sublist(from, to + 1))
        CntBusinessMeasure.netIncome.of(y),
    ],
  );
}

/// O primeiro e o último ano com dado, a até [span] anos um do outro.
(int, int) _ends(List<double?> values, int span) {
  final to = values.lastIndexWhere((v) => v != null);
  if (to < 0) return (0, -1);
  final from = values.indexWhere((v) => v != null, to > span ? to - span : 0);
  return (from, to);
}

import 'package:comprei_no_topo_app/core/utils/cnt_business_years.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_dividend_years.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('janela: dez anos seguidos, em ordem, com o ano que falta vazio', () {
    final window = businessWindow([
      for (final year in [2025, 2012, 2020, 2016, 2022])
        CntBusinessYear(year, revenue: 1),
      const CntBusinessYear(2026),
    ]);
    expect(
      [for (final y in window) y.year],
      [for (var y = 2016; y <= 2025; y++) y],
    );
    expect(window[1].revenue, isNull);
    expect(businessWindow(const []), isEmpty);
  });

  test('margem sai do EBITDA e da receita, e só com receita', () {
    const margin = CntBusinessMeasure.ebitdaMargin;
    expect(margin.of(const CntBusinessYear(1, revenue: 80, ebitda: 20)), 25);
    expect(margin.of(const CntBusinessYear(1, revenue: 80, ebitda: -8)), -10);
    expect(margin.of(const CntBusinessYear(1, revenue: 0, ebitda: 20)), isNull);
    expect(margin.of(const CntBusinessYear(1, revenue: 80)), isNull);
  });

  test('crescimento: cinco anos, menos história e pontas não positivas', () {
    final (:pct, :years) = recentGrowth([9, 9, 100, 1, 1, 1, 1, 161.051]);
    expect(pct, closeTo(10, 1e-6));
    expect(years, 5);
    expect(recentGrowth([null, 100, null, 121]).years, 2);
    expect(recentGrowth([null, 100, null, 121]).pct, closeTo(10, 1e-6));
    expect(recentGrowth([100, 110, null]).years, 1);
    for (final values in [
      <double?>[-1, 2],
      <double?>[1, 0],
      <double?>[1],
      <double?>[null],
      <double?>[],
    ]) {
      expect(recentGrowth(values).pct, isNull);
    }
  });

  test('uma taxa muda em pontos, com ponta negativa ou zero também', () {
    final (:points, :years) = recentChange([1, 20, null, 1, 1, 1, 24.5]);
    expect(points, closeTo(4.5, 1e-9));
    expect(years, 5);
    expect(recentChange([-2, 3]).points, 5);
    expect(recentChange([null, 3]).points, isNull);
    expect(recentChange(const []).years, 0);
  });

  test('frase: some quando há quadros mas a receita não se compara', () {
    expect(
      businessReadout(const [])!.text,
      'Demonstrativos indisponíveis para este ativo.',
    );
    expect(businessReadout(const [CntBusinessYear(2025, revenue: 1)]), isNull);
    expect(
      businessReadout(const [
        CntBusinessYear(2023, equity: 1),
        CntBusinessYear(2024, revenue: 100, netIncome: 10),
        CntBusinessYear(2025, revenue: 109, netIncome: 11.2),
        CntBusinessYear(2026, equity: 1),
      ])!.text,
      'Receita cresceu 9% ao ano e o lucro, 12%, em 1 ano.',
    );
  });

  test('proventos: cinco anos seguidos e o corrente fora do crescimento', () {
    const years = [
      CntDividendYear(2020, 1),
      CntDividendYear(2022, 1.1),
      CntDividendYear(2023, 1.2),
      CntDividendYear(2024, 1.3),
      CntDividendYear(2025, 1.4693),
      CntDividendYear(2026, .2, expected: .3, open: true),
    ];
    final shown = dividendYears(years);
    expect([for (final y in shown) y.year], [2022, 2023, 2024, 2025, 2026]);
    expect(shown.last.total, .5);
    expect(
      dividendYearsReadout(years).text,
      'Proventos por ação cresceram 8% ao ano em 5 anos.',
    );
    expect(
      dividendYearsReadout(years, unit: 'cota').text,
      contains('por cota'),
    );
    // O que a fonte não tem não vira "sem proventos".
    expect(
      dividendYearsReadout(const [
        CntDividendYear(2023, 1),
        CntDividendYear(2024, 2),
        CntDividendYear(2025, null),
      ]).text,
      'Proventos por ação cresceram 100% ao ano em 1 ano.',
    );
  });

  test('parte do lucro distribuída', () {
    expect(payoutPct(1, 4), 25);
    expect(payoutPct(5, 4), 125);
    expect(payoutPct(0, 4), 0);
    for (final (d, e) in [(1.0, 0.0), (1.0, -4.0), (null, 4.0), (1.0, null)]) {
      expect(payoutPct(d, e), isNull);
    }
  });
}

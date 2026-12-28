import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

CntMonthReturn _m(
  int year,
  int month,
  double? pct, {
  double? cdi,
  bool open = false,
}) =>
    CntMonthReturn(year: year, month: month, pct: pct, cdiPct: cdi, open: open);

void main() {
  test('compor retornos', () {
    expect(compoundPct([10, 10]), closeTo(21, 1e-9));
    expect(compoundPct([50, -50]), closeTo(-25, 1e-9));
    expect(compoundPct([]), isNull);
    expect(compoundPct([1, null]), isNull);
    expect(compoundPct([1, double.nan]), isNull);
  });

  test('anos: o mais recente antes, sem o mês em andamento no total', () {
    final years = returnYears([
      _m(2026, 2, 5, cdi: 1, open: true),
      _m(2025, 11, 10, cdi: 1),
      _m(2026, 1, 2, cdi: 1),
      _m(2025, 12, 10, cdi: 1),
    ]);
    expect(years.map((y) => y.year), [2026, 2025]);
    expect(years.first.pct, closeTo(2, 1e-9));
    expect(years.first.cdiPct, closeTo(1, 1e-9));
    expect(years.first.months[1]!.open, isTrue);
    expect(years.last.pct, closeTo(21, 1e-9));
    expect(years.last.months.take(10), everyElement(isNull));
  });

  test('anos: um buraco no meio deixa o ano sem total', () {
    final years = returnYears([
      _m(2025, 1, 1),
      _m(2025, 2, null),
      _m(2025, 3, 1),
    ]);
    expect(years.single.pct, isNull);
    expect(returnYears([_m(2025, 1, null)]), isEmpty);
  });

  test('histograma: nove faixas, a do meio no zero, ninguém de fora', () {
    final months = [
      for (final (i, pct) in [0.0, .5, -.5, 4.5, -4.5, 1.2].indexed)
        _m(2025, i + 1, pct),
    ];
    final bins = returnBins(months);
    expect(bins, hasLength(9));
    expect((bins[4].from, bins[4].to), (-.5, .5));
    expect(bins.expand((b) => b.months), hasLength(months.length));
    // O limite fica com a faixa mais distante do zero, dos dois lados.
    expect(bins[5].months.map((m) => m.pct), [.5, 1.2]);
    expect(bins[3].months.map((m) => m.pct), [-.5]);
    expect(bins.first.months.single.pct, -4.5);
    expect(bins.last.months.single.pct, 4.5);
    expect(returnBins([_m(2025, 1, 0)])[4].months, hasLength(1));
  });

  test('quantil interpola', () {
    expect(quantile([4, 1, 3, 2], .5), 2.5);
    expect(quantile([1, 2, 3], 0), 1);
    expect(quantile([7], .25), 7);
  });

  test('contribuição: as menores em módulo somam em "Outros"', () {
    final rows = contributionRows([
      (label: 'A', value: 60),
      (label: 'B', value: -30),
      (label: 'C', value: 38),
      (label: 'D', value: 2),
      (label: 'E', value: -1),
      (label: 'F', value: 0),
    ], limit: 4);
    expect(rows.map((r) => r.label), ['A', 'C', 'B', 'Outros']);
    expect(rows.last.value, 1);
    expect(rows.last.members, 2);
    // Sobre os ganhos: 60 + 38 + 2.
    expect(rows.map((r) => r.share), [60, 38, -30, 1]);
    final losses = contributionRows([
      (label: 'A', value: -75),
      (label: 'B', value: -25),
    ]);
    expect(losses.map((r) => (r.label, r.share)), [('B', 25), ('A', 75)]);
    expect(contributionRows([(label: 'A', value: 0)]), isEmpty);
  });

  test('marcas redondas incluem o zero e cobrem os extremos', () {
    expect(roundTicks(0, 38), [0, 10, 20, 30, 40]);
    expect(roundTicks(-6, 28), [-10, 0, 10, 20, 30]);
    expect(roundTicks(-20, -5).last, 0);
    expect(roundTicks(0, 0), [0, 1]);
  });

  test('a área da bolha cresce com o peso', () {
    expect(bubbleRadius(40, 40), 16);
    expect(bubbleRadius(10, 40), closeTo(10.5, 1e-9));
    expect(bubbleRadius(0, 40), 5);
  });

  test('nomes não se cobrem nem saem do desenho', () {
    const size = Size(40, 10);
    const bounds = Rect.fromLTWH(0, 0, 200, 100);
    final marks = [
      (at: const Offset(100, 50), radius: 5.0, size: size),
      (at: const Offset(102, 50), radius: 5.0, size: size),
      (at: const Offset(195, 80), radius: 5.0, size: size),
    ];
    final placed = placeLabels(marks, bounds);
    final boxes = placed.whereType<Rect>().toList();
    for (final (i, box) in boxes.indexed) {
      expect(bounds.expandToInclude(box), bounds);
      expect(boxes.skip(i + 1).any(box.overlaps), isFalse);
    }
    expect(placed.last!.right, lessThan(195));
    expect(placeLabels([marks.first], const Rect.fromLTWH(95, 45, 10, 10)), [
      null,
    ]);
  });

  test('frases', () {
    expect(
      periodReturnsReadout(const [
        (months: 1, pct: 1.0, cdiPct: 2.0),
        (months: 12, pct: 18.1, cdiPct: 12.3),
        (months: null, pct: 50.0, cdiPct: 20.0),
      ]).text,
      'Em 12 meses, 5,8 p.p. acima do CDI.',
    );
    expect(distributionReadout(List.filled(5, 1)).text, contains('Faltam 7'));
    expect(
      contributionReadout(const [
        (name: 'ITSA4', value: 80),
        (name: 'KO', value: 20),
        (name: 'BTC', value: -30),
      ]).text,
      'ITSA4 respondeu por 80% dos ganhos.',
    );
  });
}

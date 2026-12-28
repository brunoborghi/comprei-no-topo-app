import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/bench_positions.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/position_insights.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/bench_fixture.dart';

void main() {
  final state = benchState();
  final assets = state.snapshot.assets;
  final insights = PositionInsights(
    state.snapshot,
    assets,
    quotes: state.liveQuotes,
  );
  final report = BenchReport(state.snapshot.returnReport, assets);
  final rows = [for (final a in assets) BenchRow(a, insights, report)];
  BenchRow row(String ticker) =>
      rows.singleWhere((row) => row.asset.ticker == ticker);

  test('colunas gravadas: ordem da tabela, nomes velhos e volta ao padrão', () {
    expect(BenchColumn.chosen(CntLens.price, ['balance', 'antiga', 'quote']), [
      BenchColumn.quote,
      BenchColumn.balance,
    ]);
    expect(
      BenchColumn.chosen(CntLens.business, ['antiga']),
      BenchColumn.defaults(CntLens.business),
    );
    // Nenhuma coluna também é uma escolha.
    expect(BenchColumn.chosen(CntLens.price, []), isEmpty);
    for (final lens in CntLens.values) {
      final defaults = BenchColumn.defaults(lens);
      expect(BenchColumn.chosen(lens, null), defaults);
      expect(
        [...defaults]..sort((a, b) => a.index.compareTo(b.index)),
        defaults,
      );
    }
  });

  test('sem dado é nulo, e não zero', () {
    final gap = row('BBAS3'), fixed = row('CDB BANCO 2029');
    for (final column in [
      BenchColumn.quote,
      BenchColumn.session,
      BenchColumn.trend,
      BenchColumn.weight,
      BenchColumn.balance,
    ]) {
      expect(gap.value(column), isNull, reason: column.name);
    }
    expect(fixed.value(BenchColumn.average), isNull);
    expect(fixed.value(BenchColumn.volatility), isNull);
    expect(row('WEGE3').value(BenchColumn.yield), isNull);
  });

  test('do topo nunca é positivo e lê o relatório uma vez', () {
    for (final item in rows) {
      expect(item.value(BenchColumn.summit), lessThanOrEqualTo(0));
    }
    expect(report.covers(state.snapshot.returnReport, assets), isTrue);
    expect(report.covers(null, assets), isFalse);
  });

  test('ordem: sem dado no fim nos dois sentidos, e código no empate', () {
    for (final descending in [true, false]) {
      final ordered = orderBench(
        rows,
        BenchColumn.yield,
        descending: descending,
      );
      expect(
        [for (final r in ordered.skip(10)) r.asset.ticker],
        ['CDB BANCO 2029', 'WEGE3'],
      );
      final values = [
        for (final r in ordered.take(10)) r.value(BenchColumn.yield)!,
      ];
      expect(
        values,
        [...values]
          ..sort((a, b) => descending ? b.compareTo(a) : a.compareTo(b)),
      );
    }
    expect(
      orderBench(rows, null, descending: false).first.asset.ticker,
      'BBAS3',
    );
  });

  test('rodapé: soma do dinheiro, média pelo saldo e nada onde não cabe', () {
    final balance = benchTotal(rows, BenchColumn.balance)!;
    expect(balance.counted, 11);
    expect(
      balance.value,
      closeTo(
        rows.fold<double>(
          0,
          (sum, r) => sum + (r.value(BenchColumn.balance) ?? 0),
        ),
        1e-6,
      ),
    );
    double sum = 0, weight = 0;
    for (final r in rows) {
      final y = r.value(BenchColumn.yield), b = r.value(BenchColumn.balance);
      if (y == null || b == null) continue;
      sum += y * b;
      weight += b;
    }
    expect(
      benchTotal(rows, BenchColumn.yield)!.value,
      closeTo(sum / weight, 1e-9),
    );
    expect(benchTotal(rows, BenchColumn.volatility), isNull);
    expect(benchTotal(rows, BenchColumn.summit), isNull);
    expect(benchTotal([], BenchColumn.balance), isNull);
  });
}

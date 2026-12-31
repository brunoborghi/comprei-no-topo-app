import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/benchmark_api.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_return_comparison.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Dio extends Mock implements Dio {}

final snapshot = PortfolioSnapshot(
  returnReport: decodeReturnReport({
    'revision': 'r1',
    'through': '2026-03-18',
    'dailyTwr': {
      'method': 'daily_twr',
      'scope': 'portfolio_including_rdb',
      'managementOnly': true,
      'months': [
        for (final i in [1, 2, 3])
          {
            'month': '2026-0$i',
            'returnPct': i == 1 ? 10 : -5,
            'linkedPct': i == 1 ? 10 : 4.5,
            'ipcaPct': 1,
            'quality': 'estimated',
            'provisional': i == 3,
          },
      ],
    },
    'portfolio': {
      'points': [
        for (final i in [1, 2, 3])
          {
            'input': {'month': '2026-0$i', 'cdiPct': 2},
          },
      ],
    },
  }),
);

void main() {
  test('Only closed months common to all markets are compounded', () {
    final window = snapshot.managementReturns.daily!;
    final history =
        <String, ({String currency, Map<String, double> returnsPct})>{
          for (final b in BenchmarkSeriesKey.values)
            if (b.symbol != null)
              b.symbol!: (
                currency: b.currency!,
                returnsPct: {'2026-01': 10, '2026-02': -10, '2026-03': 5},
              ),
        };
    final all = BenchmarkSeriesKey.values.toSet();
    final chart = OverviewHistory.compare(
      window,
      snapshot.returnReport,
      all,
      history: history,
    );
    expect(chart.available, all);
    expect(chart.points.map((p) => p.label), ['jan/2026', 'fev/2026']);
    final last = chart.points.last;
    expect(last.personalPct, closeTo(4.5, 1e-8));
    expect(last.cdiPct, closeTo(4.04, 1e-8));
    expect(last.ipcaPct, closeTo(2.01, 1e-8));
    for (final key in all.where((b) => b.symbol != null)) {
      expect(key.extract(last), closeTo(-1, 1e-8));
    }
    history['^BVSP']!.returnsPct.remove('2026-01');
    history['^GSPC'] = (currency: 'BRL', returnsPct: {'2026-02': 5});
    final partial = OverviewHistory.compare(
      window,
      snapshot.returnReport,
      all,
      history: history,
    );
    expect(partial.available, isNot(contains(BenchmarkSeriesKey.sp500)));
    expect(partial.points.single.personalPct, closeTo(-5, 1e-8));
    history['^IXIC']!.returnsPct.remove('2026-02');
    expect(
      OverviewHistory.compare(
        window,
        snapshot.returnReport,
        all,
        history: history,
      ).points,
      isEmpty,
    );
  });

  test('IDIV e SMLL têm rótulo de CntTerm e o símbolo da API', () {
    for (final (key, term, symbol) in [
      (BenchmarkSeriesKey.idiv, CntTerm.idiv, 'IDIV'),
      (BenchmarkSeriesKey.smll, CntTerm.smll, 'SMLL'),
    ]) {
      expect(key.label, term.label);
      expect((key.symbol, key.currency), (symbol, 'BRL'));
      expect(key.displayLabel, '$symbol · BRL');
      expect(key.than, 'do $symbol');
    }
  });

  testWidgets('Índice com retornos vazios não é oferecido nem desenhado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: PortfolioReturnComparison(
              snapshot: snapshot,
              height: 260,
              limit: 2,
              load: () async => {
                'IDIV': (
                  currency: 'BRL',
                  returnsPct: {'2026-01': 1, '2026-02': 2},
                ),
                'SMLL': (currency: 'BRL', returnsPct: <String, double>{}),
              },
              // Os dois ligados: o vazio não esconde o que tem dado.
              indices: const {BenchmarkSeriesKey.smll, BenchmarkSeriesKey.idiv},
              toggle: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final chart = tester.widget<CntBenchmarkReturnChart>(
      find.byType(CntBenchmarkReturnChart),
    );
    expect(chart.activeBenchmarks, {BenchmarkSeriesKey.idiv});
    expect(
      BenchmarkSeriesKey.idiv.extract(chart.data.last),
      closeTo(3.02, 1e-8),
    );
    expect(BenchmarkSeriesKey.smll.extract(chart.data.last), isNaN);
    final offered = tester
        .widgetList<CntChartReference>(find.byType(CntChartReference))
        .map((r) => r.label);
    expect(offered, contains('IDIV · BRL'));
    expect(offered, isNot(contains('SMLL · BRL')));
    expect(find.textContaining('Sem dados no período'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('API drops invalid observations while retaining zero returns', () async {
    final dio = _Dio();
    const path = '/api/v1/portfolio/benchmarks';
    when(
      () => dio.get<Map<String, dynamic>>(path, options: any(named: 'options')),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: path),
        data: {
          'indices': [
            {
              'symbol': '^BVSP',
              'currency': 'BRL',
              'returnsPct': {'2026-01': 0, '2026-02': null, '2026-03': -101},
            },
          ],
        },
      ),
    );
    final result = await BenchmarkApi(dio).load('owner');
    expect(result['^BVSP']!.returnsPct, {'2026-01': 0});
  });

  testWidgets('Mobile retry, select and deselect without reloading', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final selected = <BenchmarkSeriesKey>{};
    var calls = 0;
    Future<BenchmarkHistory> load() async {
      if (++calls == 1) throw const FormatException();
      return {
        '^GSPC': (currency: 'USD', returnsPct: {'2026-01': 1, '2026-02': 2}),
      };
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => PortfolioReturnComparison(
                snapshot: snapshot,
                limit: 2,
                height: 240,
                indices: selected,
                toggle: (b) => setState(() {
                  if (!selected.add(b)) selected.remove(b);
                }),
                load: load,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('CDI'), findsOneWidget);
    await tester.tap(find.text('Recarregar índices'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('S&P 500 · USD'));
    await tester.pumpAndSettle();
    CntBenchmarkReturnChart chart() => tester.widget<CntBenchmarkReturnChart>(
      find.byType(CntBenchmarkReturnChart),
    );
    expect(chart().data.last.sp500Pct, closeTo(3.02, 1e-8));
    expect(chart().data.last.personalPct, closeTo(4.5, 1e-8));
    await tester.tap(find.text('S&P 500 · USD').last);
    await tester.pumpAndSettle();
    expect(chart().activeBenchmarks, isEmpty);
    expect(calls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('A ordem de escolha é a da comparação, com até três índices', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final picked = <BenchmarkSeriesKey>{};
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => PortfolioReturnComparison(
                snapshot: snapshot,
                height: 260,
                limit: null,
                load: () async => {
                  for (final b in BenchmarkSeriesKey.values)
                    if (b.symbol != null)
                      b.symbol!: (
                        currency: b.currency!,
                        returnsPct: {'2026-01': 1, '2026-02': 2},
                      ),
                },
                indices: picked,
                toggle: (b) => setState(() {
                  if (!picked.add(b)) picked.remove(b);
                }),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Set<BenchmarkSeriesKey> shown() => tester
        .widget<CntBenchmarkReturnChart>(find.byType(CntBenchmarkReturnChart))
        .activeBenchmarks;
    final chart = tester.element(find.byType(CntBenchmarkReturnChart));
    Future<void> tap(BenchmarkSeriesKey key) async {
      final label = find.descendant(
        of: find.byType(CntChartReference),
        matching: find.text(key.displayLabel),
      );
      await tester.ensureVisible(label);
      await tester.tap(label);
      await tester.pumpAndSettle();
    }

    await tap(BenchmarkSeriesKey.sp500);
    await tap(BenchmarkSeriesKey.cdi);
    await tap(BenchmarkSeriesKey.ibov);
    expect(shown().toList(), [
      BenchmarkSeriesKey.sp500,
      BenchmarkSeriesKey.cdi,
      BenchmarkSeriesKey.ibov,
    ]);
    await tap(BenchmarkSeriesKey.ipca);
    expect(shown().toList(), [
      BenchmarkSeriesKey.sp500,
      BenchmarkSeriesKey.cdi,
      BenchmarkSeriesKey.ipca,
    ]);
    // Same chart all along: the entrance does not run again.
    expect(tester.element(find.byType(CntBenchmarkReturnChart)), same(chart));
  });
}

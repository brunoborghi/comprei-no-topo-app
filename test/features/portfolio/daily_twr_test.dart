import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/management_report_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_history.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/management_returns.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/returns_audit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/tap_tab.dart';

class _Dio extends Mock implements Dio {}

Map<String, dynamic> _month(int i, num? rate, num? linked) => {
  'month': '2026-0$i',
  'returnPct': rate,
  'linkedPct': linked,
  'dietzPct': rate == null ? null : rate - 0.25,
  'provisional': i == 3,
  'quality': rate == null ? 'unavailable' : 'estimated',
  'estimates': {'known_payments_only': 2, if (i == 2) 'ledger_cost': 1},
  'blockers': {if (rate == null) 'missing_close': 1},
};

Map<String, dynamic> _report({
  bool daily = true,
  String revision = 'r1',
  List<Map<String, dynamic>>? months,
}) => {
  'revision': revision,
  'through': '2026-03-18',
  if (daily)
    'dailyTwr': {
      'method': 'daily_twr',
      'scope': 'portfolio_including_rdb',
      'managementOnly': true,
      'rdbSource': 'investidor10',
      'months':
          months ??
          [_month(1, 10, 10), _month(2, -5, 4.5), _month(3, 20, 25.4)],
    },
  'managementScope': {
    'scope': 'portfolio_ex_rdb',
    'managementOnly': true,
    'months': [_month(1, 1, 1), _month(2, 0, 1), _month(3, -2, -1.02)],
  },
};

void main() {
  test('Rebases the portfolio, CDI and IPCA only over shared months', () {
    final data = _report(
      months: [
        _month(1, 10, 10),
        _month(2, -5, 4.5)..['ipcaPct'] = 1,
        _month(3, 20, 25.4)..['ipcaPct'] = -0.5,
      ],
    );
    data['portfolio'] = {
      'points': [
        for (final i in [1, 2, 3])
          {
            'input': {'month': '2026-0$i', 'cdiPct': 2},
          },
      ],
    };
    final window = decodeManagementReport(data).daily!;
    final selected = {BenchmarkSeriesKey.cdi, BenchmarkSeriesKey.ipca};
    final values = OverviewHistory.compare(
      window,
      decodeReturnReport(data),
      selected,
    ).points;
    expect(values.map((v) => v.label), ['fev/2026', 'mar/2026']);
    expect(values.last.personalPct, closeTo(14, 1e-8));
    expect(values.last.ipcaPct, closeTo(0.495, 1e-8));
    expect(values.last.cdiPct, closeTo(4.04, 1e-8));
    expect(
      OverviewHistory.compare(
        window,
        decodeReturnReport(data),
        {},
      ).points.last.personalPct,
      closeTo(25.4, 1e-8),
    );
    data['portfolio']['points'][1]['input'].remove('cdiPct');
    expect(
      OverviewHistory.compare(
        window,
        decodeReturnReport(data),
        selected,
      ).points.single.label,
      'mar/2026',
    );
  });
  test('Uses the declared scope and compares exactly the same months', () {
    final selector = {
      'series': 'dailyTwr',
      'method': 'daily_twr',
      'scope': 'portfolio_including_rdb',
      'month': '2026-03',
    };
    final data = _report(
      months: [
        _month(1, 2, 2)..['dietzLinkedPct'] = 1.75,
        _month(2, 0.25, 2.255)..['dietzLinkedPct'] = 1.75,
        _month(3, 10.25, 12.7361375)..['dietzLinkedPct'] = 11.925,
      ],
    )..['primaryManagement'] = selector;
    final primary = decodeManagementReport(data).primary!;
    expect(primary.dietzAccumulated.last, 11.925);
    expect(primary.select(2).dietzAccumulated.last, closeTo(10, 1e-9));
    expect(primary.statusLabel, 'Estimado');
    selector['month'] = '2026-02';
    expect(decodeManagementReport(data).primary, isNull);
    expect(
      decodeManagementReport(_report(daily: false)).primary!.daily,
      isFalse,
    );
    final gap = decodeManagementReport(_report(months: [_month(3, null, null)]))
        .primary!;
    expect(gap.statusLabel, 'Indisponível');
    expect(gap.dietzAccumulated.last, isNull);
  });
  test(
    'API preserves independent scope, revision, wealth and observed returns',
    () async {
      final dio = _Dio();
      var report = _report();
      when(() => dio.get<Map<String, dynamic>>('/api/v1/portfolio')).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/api/v1/portfolio'),
          data: {
            'assets': <Object?>[],
            'transactions': <Object?>[],
            'ownerId': 'fixture',
            'managementComparison': {
              'months': [
                {'month': '2026-03', 'subsetReturnPct': 99},
              ],
            },
            'risk': {
              'revision': 'r1',
              'portfolio': {
                'sharpe': {'n': 12, 'value': 8},
              },
            },
            'consolidatedSummary': {
              'returns': report,
              'totalProfitabilityPct': 4.75,
              'monthlyProfitability': [
                {'month': '2026-01', 'portfolioTwrPct': 1.1, 'cdiTwrPct': 0.6},
              ],
            },
          },
        ),
      );
      final client = PortfolioApiDataSourceImpl(dio);
      final snapshot = await client.fetchPortfolio();
      expect(snapshot.managementReturns.daily!.revision, 'r1');
      expect(snapshot.managementReturns.daily!.through, '2026-03-18');
      expect(snapshot.managementReturns.daily!.months.last.provisional, isTrue);
      expect(snapshot.managementReturns.daily!.months.last.dietzPct, 19.75);
      expect(snapshot.managementReturns.dietz!.months.last.dietzPct, isNull);
      expect(
        snapshot.managementReturns.daily!.months[1].estimates['ledger_cost'],
        1,
      );
      expect(snapshot.totalProfitabilityPct, 4.75);
      expect(snapshot.monthlyProfitability.single.cdiTwrPct, 0.6);
      expect(snapshot.returnReport!.risk!.portfolio!.sharpe!.value, 8);
      report = _report(daily: false, revision: 'r2');
      final next = await client.fetchPortfolio();
      expect(next.managementReturns.daily, isNull);
      expect(next.managementReturns.dietz!.accumulated.last, -1.02);
      expect(next.returnReport!.risk, isNull);
      expect(snapshot.managementReturns.daily!.accumulated.last, 25.4);
    },
  );
  test('Linked from quota 1, compounded for a shorter date range', () {
    final window = decodeManagementReport(_report()).daily!;
    expect(window.accumulated, [10, 4.5, 25.4]);
    expect(window.select(2).accumulated.first, closeTo(-5, 1e-9));
    expect(window.select(2).accumulated.last, closeTo(14, 1e-9));
    expect(ManagementWindow.compound(window.months), closeTo(25.4, 1e-9));
    expect(decodeManagementReport(_report()).dietz!.months[1].returnPct, 0);
  });
  test('Missing month, missing quote and null linked never become zero or interpolated', () {
    for (final explicit in [true, false]) {
      final data = _report(
        months: [
          _month(3, 20, 40),
          _month(1, 10, 10),
          if (explicit) _month(2, null, null),
        ],
      );
      final window = decodeManagementReport(data).daily!;
      expect(
        window.months[1].blockers[explicit ? 'missing_close' : 'missing_month'],
        1,
      );
      expect(window.accumulated, [10, null, null]);
      expect(window.select(2).accumulated, [null, null]);
      expect(window.select(1).accumulated.last, closeTo(20, 1e-9));
      expect(ManagementWindow.compound(window.months), isNull);
      expect(
        ManagementWindow.compound([window.months.first, window.months.last]),
        isNull,
      );
    }
    expect(
      decodeManagementReport(_report(months: [_month(3, 1, null)]))
          .daily!
          .accumulated
          .single,
      isNull,
    );
  });
  test('Reject invalid methods, mismatched revisions and duplicates without mixing branches', () {
    for (final change in [
      {'scope': 'portfolio_ex_rdb'},
      {'method': 'other'},
      {'revision': 'old'},
      {'managementOnly': false},
      {
        'months': [_month(1, 10, 10), _month(1, 2, 2)],
      },
    ]) {
      final data = _report();
      (data['dailyTwr'] as Map).addAll(change);
      expect(decodeManagementReport(data).daily, isNull);
      expect(decodeManagementReport(data).dietz, isNotNull);
    }
    expect(decodeManagementReport(null).daily, isNull);
  });
  for (final width in [320.0, 390.0, 1200.0]) {
    for (final dark in [false, true]) {
      testWidgets('Daily chart and revision change, $width dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        Future<void> pump(
          Map<String, dynamic> report, {
          bool masked = false,
        }) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: ManagementReturns(
                    report: decodeManagementReport(report),
                    masked: masked,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        CntBenchmarkReturnChart chart() =>
            tester.widget<CntBenchmarkReturnChart>(
              find.byType(CntBenchmarkReturnChart),
            );
        await pump(_report());
        expect(chart().data.first.personalPct, 10);
        expect(chart().activeBenchmarks, isEmpty);
        expect(chart().data.last.cdiPct.isNaN, isTrue);
        expect(find.textContaining('mar/2026 · em andamento'), findsOneWidget);
        expect(find.textContaining('19,75%'), findsWidgets);
        expect(find.textContaining('instituição pendente'), findsNothing);
        expect(find.textContaining('Revisão r1'), findsNothing);
        expect(find.textContaining('Estimado · Até'), findsOneWidget);
        await tapTab(tester, find.text('Método mensal, sem RDB'));
        await tester.pumpAndSettle();
        expect(chart().data.last.personalPct, -1.02);
        expect(find.textContaining('instituição pendente'), findsNothing);
        await tapTab(tester, find.text('Cálculo diário'));
        await tester.pumpAndSettle();
        await pump(
          _report(
            revision: 'r1b',
            months: [_month(2, -2, -2), _month(3, 10, 7.8)],
          ),
        );
        expect(chart().data.map((point) => point.personalPct), [-2, 7.8]);
        expect(chart().activeBenchmarks, isEmpty);
        await tester.ensureVisible(find.text('Histórico mensal e anual'));
        await tester.tap(find.text('Histórico mensal e anual'));
        await tester.pumpAndSettle();
        expect(find.text('Anual'), findsOneWidget);
        expect(find.textContaining('instituição pendente'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await pump(
          _report(
            revision: 'r2',
            months: [
              _month(1, -2, -2),
              _month(2, null, null),
              _month(3, 2, null),
            ],
          ),
        );
        expect(find.textContaining('Revisão r2'), findsOneWidget);
        expect(chart().data.single.personalPct, -2);
        expect(find.textContaining('Acumulado interrompido'), findsOneWidget);
        await pump(_report(daily: false, revision: 'r3'));
        expect(find.byType(CntBenchmarkReturnChart), findsNothing);
        await tester.ensureVisible(find.text('Ver método mensal, sem RDB'));
        await tester.tap(find.text('Ver método mensal, sem RDB'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Cálculo diário indisponível'),
          findsOneWidget,
        );
        await pump(_report(), masked: true);
        expect(find.byType(CntBenchmarkReturnChart), findsNothing);
        expect(find.textContaining('Rentabilidade protegida'), findsOneWidget);
      });
    }
  }
  testWidgets(
    'Audit includes method and same-scope comparison even without a reference series',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: ReturnsAudit(
              report: decodeReturnReport(_report())!,
              masked: false,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Memória da rentabilidade'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Cálculo diário'), findsOneWidget);
      expect(find.textContaining('18/03/2026'), findsOneWidget);
      expect(find.textContaining('19,75%'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}

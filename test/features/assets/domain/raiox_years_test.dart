import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/business_years.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/dividend_history.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/position_returns.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime.utc(2026, 7, 10);

CorporateEventEntity _event(
  String ex,
  double? amount, {
  String? pay,
  CorporateEventKind kind = CorporateEventKind.dividend,
}) => CorporateEventEntity(
  id: ex,
  ticker: 'ITUB4',
  kind: kind,
  exDate: ex,
  paymentDate: pay,
  amountPerShare: amount,
  currency: 'BRL',
  label: '',
  source: '',
);

DynamicAssetProfileEntity _profile(
  List<double> annual,
  List<CorporateEventEntity> events,
) => DynamicAssetProfileEntity(
  ticker: 'ITUB4',
  name: '',
  assetClass: '',
  sector: '',
  exchange: '',
  currency: 'BRL',
  price: 10,
  sparkline: const [],
  annualDps5y: annual,
  fundamentals: const AssetFundamentalsEntity(),
  events: events,
  source: '',
  brapiEnhanced: false,
  fetchedAt: _today,
);

void main() {
  group('anos dos proventos', () {
    final events = [
      _event('2024-03-01', 1),
      _event('2025-03-01', .5),
      _event('2025-09-01', .25, kind: CorporateEventKind.jcp),
      _event('2026-02-01', .4, pay: '2026-03-01'),
      _event('2026-06-01', .3, pay: '2026-08-01'),
      _event('2025-05-01', 9, kind: CorporateEventKind.split),
    ];

    test('os eventos provam os anos e separam o que ainda será pago', () {
      final years = provenDividendYears(
        _profile([0, 0, 1, .75, .7], events),
        today: _today,
      );
      expect([for (final y in years) y.year], [2022, 2023, 2024, 2025, 2026]);
      expect([for (final y in years) y.received], [0, 0, 1, .75, .4]);
      expect(years.last.pending, closeTo(.3, 1e-9));
      expect(years.last.open, isTrue);
      expect(years[3].open, isFalse);
    });

    test('a lista pode acabar no ano passado', () {
      final years = provenDividendYears(
        _profile([1, .75], events.take(3).toList()),
        today: _today,
      );
      expect([for (final y in years) y.year], [2024, 2025]);
      expect(years.any((y) => y.open), isFalse);
    });

    test('sem prova, não supõe ano nenhum', () {
      for (final (annual, list) in [
        ([0.0, 0.0, 1.0, .75, .71], events),
        ([0.0, 0.0, 1.0, .75, .7], <CorporateEventEntity>[]),
        ([0.0, 0.0, 0.0], <CorporateEventEntity>[]),
        (<double>[], events),
      ]) {
        expect(
          provenDividendYears(_profile(annual, list), today: _today),
          isEmpty,
        );
      }
    });

    test('meses que faltam para um ano de proventos', () {
      int? missing(List<CorporateEventEntity> events) =>
          dividendMonthsMissing(_profile(const [], events), today: _today);
      expect(missing([_event('2026-03-15', 1)]), 7);
      expect(missing([_event('2025-08-15', 1)]), 0);
      expect(missing([_event('2025-09-15', 1)]), 1);
      expect(missing(const []), isNull);
      expect(missing([_event('2026-12-15', 1)]), isNull);
    });
  });

  test('demonstrativos: bilhões, só exercício fechado e ausente é nulo', () {
    CvmIncomeRowEntity income(int year, String period, double? revenue) =>
        CvmIncomeRowEntity(year: year, period: period, revenueBn: revenue);
    final years = businessYears(
      CvmFinancialsEntity(
        ticker: 'ITUB4',
        companyName: '',
        source: '',
        updatedAt: '',
        ratios: const CvmRatiosEntity(),
        incomes: [
          income(2025, 'Anual', 40),
          income(2024, '2024', 0),
          income(2023, 'Anual (CVM)', null),
          income(2026, '1T26', 9),
        ],
        balances: const [],
        cashFlows: const [CvmCashFlowRowEntity(year: 2025, freeCashFlowBn: 0)],
        documents: const [],
      ),
    );
    expect([for (final y in years) y.year], [2023, 2024, 2025]);
    expect([for (final y in years) y.revenue], [null, 0, 40e9]);
    expect([for (final y in years) y.freeCashFlow], [null, null, 0]);
  });

  group('retornos', () {
    CntMonthReturn month(int i, double? pct, {bool open = false}) =>
        CntMonthReturn(
          year: 2025 + (i - 1) ~/ 12,
          month: (i - 1) % 12 + 1,
          pct: pct,
          cdiPct: 1,
          open: open,
        );

    test('o mês em que o relatório para no meio é o em andamento', () {
      ReturnReport report(String through) => ReturnReport(
        through: through,
        management: const ManagementReport.empty(),
        legacy: false,
        instruments: [
          ReturnSeries(
            key: 'ITUB4',
            points: const [
              ReturnPoint(input: ReturnInput(month: '2026-06'), returnPct: 2),
              ReturnPoint(input: ReturnInput(month: '2026-07'), returnPct: 1),
            ],
          ),
        ],
      );
      List<bool> open(String through) => [
        for (final m in positionMonths(report(through), 'itub4')) m.open,
      ];
      expect(open('2026-07-10'), [false, true]);
      expect(open('2026-07-31'), [false, false]);
      expect(positionMonths(report('2026-07-10'), 'VALE3'), isEmpty);
      expect(positionMonths(null, 'ITUB4'), isEmpty);
    });

    test('o confirmado vale; sem ele, o estimado com o motivo; sem os dois, '
        'nada', () {
      ReturnPoint point(String month, double? pct) => ReturnPoint(
        returnPct: pct,
        gap: pct == null ? 'income_coverage' : null,
        input: ReturnInput(month: month, cdiPct: 1),
      );
      EstimatedMonth estimate(String month, double pct) => EstimatedMonth(
        month: month,
        returnPct: pct,
        reason: 'income_coverage',
      );
      final report = ReturnReport(
        through: '2026-07-10',
        management: const ManagementReport.empty(),
        legacy: false,
        instruments: [
          ReturnSeries(
            key: 'ITUB4',
            points: [
              point('2026-04', 2),
              point('2026-05', null),
              point('2026-06', null),
              point('2026-07', null),
            ],
          ),
        ],
        instrumentReturns: [
          InstrumentReturn(
            key: 'ITUB4',
            estimatedMonths: [
              // A série confirmada tem abril: a estimativa não o troca.
              estimate('2026-04', 9),
              estimate('2026-05', -3),
              estimate('2026-07', 1),
            ],
          ),
          InstrumentReturn(
            key: 'VALE3',
            estimatedMonths: [estimate('2026-06', 5)],
          ),
        ],
      );
      final months = positionMonths(report, 'itub4');
      expect([for (final m in months) m.pct], [2, -3, null, 1]);
      expect(
        [for (final m in months) m.estimate],
        [
          null,
          'Proventos pendentes de revisão',
          null,
          'Proventos pendentes de revisão',
        ],
      );
      expect([for (final m in months) m.cdiPct], everyElement(1));
      expect(months.last.open, isTrue);
      // O mês em andamento não entra na conta.
      expect(estimatedCount(months), 1);
      final other = positionMonths(report, 'VALE3').single;
      expect((other.month, other.pct, other.estimated), (6, 5, true));
    });

    test('janela e pior queda contam os estimados que usam', () {
      final months = [
        month(1, 10),
        const CntMonthReturn(
          year: 2025,
          month: 2,
          pct: -5,
          cdiPct: 1,
          estimate: 'x',
        ),
        month(3, 2),
      ];
      final windows = positionWindows(months);
      expect([for (final w in windows) w.estimated], [0, 1, 0, 0, 0]);
      expect(windows[1].pct, closeTo(6.59, 1e-9));
      expect(returnHighWater(months).estimated, 1);
    });

    test('janelas em meses fechados, com o CDI e a bolsa dos mesmos', () {
      final windows = positionWindows(
        [month(1, 10), month(2, 10), month(3, -5), month(4, 50, open: true)],
        firstPurchase: DateTime(2025, 2, 10),
        ibov: const {'2025-02': 1, '2025-03': 2},
      );
      expect([for (final w in windows) w.months], [1, 3, 6, 12, null]);
      expect(windows[0].pct, closeTo(-5, 1e-9));
      expect(windows[0].ibovPct, closeTo(2, 1e-9));
      expect(windows[1].pct, closeTo(14.95, 1e-9));
      expect(windows[1].cdiPct, closeTo(3.0301, 1e-9));
      // Falta janeiro na bolsa: a coluna fica sem dado, não com dois meses.
      expect(windows[1].ibovPct, isNull);
      expect(windows[2].pct, isNull);
      expect(windows[2].gap, (kind: WindowGapKind.short, months: 3));
      expect(windows[4].pct, closeTo(4.5, 1e-9));
    });

    test('buraco e começo desconhecido não viram número', () {
      final windows = positionWindows([
        month(1, 1),
        month(2, null),
        month(3, 1),
      ]);
      expect(windows[0].pct, closeTo(1, 1e-9));
      expect(windows[1].gap?.kind, WindowGapKind.hole);
      expect(windows.last.gap?.kind, WindowGapKind.unknownStart);
      expect(positionWindows([month(1, 1, open: true)]), isEmpty);
    });

    test('o mês que falta diz o motivo do servidor, com ou sem o índice', () {
      ReturnPoint point(String month, double? pct, [String? gap]) =>
          ReturnPoint(
            returnPct: pct,
            gap: gap,
            input: ReturnInput(month: month, cdiPct: 1),
          );
      final months = positionMonths(
        ReturnReport(
          through: '2026-12-31',
          management: const ManagementReport.empty(),
          legacy: false,
          instruments: [
            ReturnSeries(
              key: 'ITUB4',
              points: [
                point('2026-09', null),
                point('2026-10', null, 'missing_fx'),
                point('2026-11', 2),
                point('2026-12', null, 'missing_price'),
              ],
            ),
          ],
        ),
        'ITUB4',
      );
      const reason = 'Sem preço de fechamento';
      expect(
        [for (final m in months) m.gap],
        [null, 'Cotação de câmbio indisponível', null, reason],
      );
      for (final ibov in [
        const {'2026-11': 1.0, '2026-12': 1.0},
        const <String, double>{},
      ]) {
        // Falta o mês mais recente: nenhuma janela tem retorno nem índice.
        final windows = positionWindows(
          months,
          firstPurchase: DateTime(2026, 11, 3),
          ibov: ibov,
        );
        for (final window in [windows[0], windows[1], windows[4]]) {
          expect(window.gap?.kind, WindowGapKind.hole);
          expect((window.pct, window.ibovPct), (null, null));
          expect(window.missing, (month: DateTime(2026, 12), reason: reason));
        }
        expect(windows[2].missing, isNull);
      }
      // Sem motivo do servidor, só o mês.
      expect(positionWindows([month(1, 1), month(3, 1)])[1].missing, (
        month: DateTime(2025, 2),
        reason: null,
      ));
      // Falta o índice: a janela tem o retorno, sem motivo.
      final window = positionWindows([month(1, 1)]).first;
      expect(window.pct, closeTo(1, 1e-9));
      expect(window.ibovPct, isNull);
      expect((window.gap, window.missing), (null, null));
    });

    test('a pior queda é do retorno, na sequência sem lacuna', () {
      final (:water, :months, :estimated) = returnHighWater([
        month(1, -90),
        month(2, null),
        month(3, 10),
        month(4, -20),
        month(5, 5),
        month(6, -50, open: true),
      ]);
      expect(months, 3);
      expect(estimated, 0);
      expect(water!.worst, closeTo(20, 1e-9));
      expect(returnHighWater([month(1, 1)]).water, isNull);
    });
  });
}

import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_input.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/insight_engine.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/findings_fixture.dart';
import '../../support/journey_fixture.dart';
import '../../support/journey_income_fixture.dart';

ConsolidatedDividendEntryEntity _entry(
  String date,
  double total, {
  String status = 'Pago',
  String exDate = '',
}) => ConsolidatedDividendEntryEntity(
  id: date,
  date: date,
  exDate: exDate,
  ticker: 'aaaa11',
  assetClass: AssetClass.fiis,
  type: 'Rendimento',
  quantity: 1,
  unitAmountNative: total,
  currency: 'BRL',
  fxRate: 1,
  netTotalBrl: total,
  source: 'market',
  label: '',
  status: status,
);

ConsolidatedDividendsByTickerEntity _payer(
  String ticker,
  double year,
  double always,
) => ConsolidatedDividendsByTickerEntity(
  ticker: ticker,
  assetClass: AssetClass.fiis,
  totalAllTimeBrl: always,
  total12mBrl: year,
  sharePct: 99,
  eventsCount: 1,
);

String _month(int index) =>
    '${index ~/ 12}-${'${index % 12 + 1}'.padLeft(2, '0')}';

/// Quatorze meses até janeiro de 2027, que está em curso.
/// Os [cdiUntil] últimos meses fechados ainda estão sem o CDI.
ReturnReport _report({bool provisional = false, int cdiUntil = 0}) {
  final last = 2027 * 12;
  return ReturnReport(
    through: '2027-01-14',
    legacy: false,
    management: ManagementReport(
      null,
      ManagementWindow(
        revision: '7',
        through: '2027-01-14',
        daily: false,
        fromOrigin: true,
        rdbSource: null,
        lastQuoteDate: null,
        lastCdiDate: null,
        lastPtaxDate: null,
        referencePaymentsThrough: null,
        months: [
          for (var i = last - 13; i <= last; i++)
            ManagementMonth(
              month: _month(i),
              quality: 'verified',
              returnPct: (i - last).toDouble(),
              provisional: provisional && i == last - 1,
            ),
        ],
      ),
      false,
    ),
    portfolio: ReturnSeries(
      scope: 'portfolio',
      points: [
        for (var i = last - 13; i <= last; i++)
          ReturnPoint(
            input: ReturnInput(
              month: _month(i),
              cdiPct: cdiUntil > 0 && i >= last - cdiUntil ? null : 1,
            ),
          ),
      ],
    ),
    risk: RiskReport(
      pairs: const [
        RiskPair(
          scope: 'instrument',
          left: 'AAAA11',
          right: 'BBBB11',
          correlation: RiskMetric(n: 24, value: .9),
        ),
        RiskPair(
          scope: 'class',
          left: 'FIIs',
          right: 'Ações BR',
          correlation: RiskMetric(n: 24, value: .9),
        ),
        RiskPair(
          scope: 'instrument',
          left: 'AAAA11',
          right: 'CCCC11',
          correlation: RiskMetric(n: 6, value: .9),
        ),
      ],
    ),
  );
}

void main() {
  InsightInput read(PortfolioSnapshot snapshot, {DateTime? now}) =>
      insightReading(journeyPortfolio(snapshot), now: now ?? findingsNow)!;

  test('sem o resumo, não há o que ler; sem revisão, é parcial', () {
    expect(
      insightReading(const PortfolioState(ownerId: 'u', isAuthenticated: true)),
      isNull,
    );
    expect(read(const PortfolioSnapshot()).complete, isFalse);
    expect(read(const PortfolioSnapshot(revision: 1)).complete, isTrue);
  });

  test('o peso sai do saldo, e o dia é o de Brasília', () {
    final input = read(
      PortfolioSnapshot(
        revision: 1,
        assets: [
          incomeAsset('aaaa11', balance: 300),
          incomeAsset('BBBB11', balance: 100),
        ],
      ),
      now: DateTime.utc(2027, 1, 15, 1),
    );
    expect(input.now, DateTime.utc(2027, 1, 14));
    expect(
      [for (final item in input.assets) (item.ticker, item.weightPct)],
      [('AAAA11', 75), ('BBBB11', 25)],
    );
  });

  test('a parte da renda é a de 12 meses, e não a da história', () {
    final input = read(
      PortfolioSnapshot(
        revision: 1,
        dividendsSummary: DividendsConsolidatedSummaryEntity(
          totalAllTimeBrl: 0,
          total12mBrl: 0,
          monthlyAverage12mBrl: 0,
          yoyGrowthPct: 0,
          projectedAnnualBrl: 0,
          monthlySeries: const [],
          byTicker: [
            _payer('AAAA11', 30, 1),
            _payer('BBBB11', 70, 999),
            _payer('CCCC11', 0, 999),
          ],
          entries: [
            _entry('2027-02-10', 5, status: 'A Receber', exDate: '2027-01-20'),
            _entry('2026-12-10', 10),
            _entry('sem data', 10),
          ],
        ),
      ),
    );
    expect(input.incomeShare, [
      (name: 'AAAA11', sharePct: 30.0),
      (name: 'BBBB11', sharePct: 70.0),
    ]);
    expect(input.incomeEntriesSince, isNull);
    expect(
      [for (final item in input.incomeEntries) (item.received, item.exDate)],
      [(false, DateTime.utc(2027, 1, 20)), (true, null)],
    );
  });

  test(
    'doze meses fechados, sem o que está em curso, e os pares de ativos',
    () {
      final input = read(
        PortfolioSnapshot(revision: 1, returnReport: _report()),
      );
      expect(input.months, hasLength(12));
      expect(input.months.first.month, '2026-01');
      expect(input.months.last, (
        month: '2026-12',
        portfolioPct: -1.0,
        cdiPct: 1.0,
      ));
      expect(input.pairs, [
        (first: 'AAAA11', second: 'BBBB11', correlation: .9, months: 24),
      ]);
      // Um mês provisório não é fechado: a série fica com o buraco.
      final gap = read(
        PortfolioSnapshot(
          revision: 1,
          returnReport: _report(provisional: true),
        ),
      );
      expect(gap.months.last.month, '2026-11');
    },
  );

  test('sem o CDI do último mês, vale a janela que já fechou', () {
    final input = read(
      PortfolioSnapshot(revision: 1, returnReport: _report(cdiUntil: 1)),
    );
    expect(input.months, hasLength(12));
    expect(input.months.first.month, '2025-12');
    expect(input.months.last.month, '2026-11');
    expect(input.months.every((month) => month.cdiPct == 1), isTrue);
  });

  test('só a meta da pessoa vira achado', () {
    PortfolioSnapshot wallet(int targetRevision) => PortfolioSnapshot(
      revision: 1,
      targetRevision: targetRevision,
      assets: [incomeAsset('AAAA11', balance: 100)],
    );
    expect(read(wallet(0)).classes, isEmpty);
    expect(
      InsightEngine.findings(read(wallet(0)))
          .where((item) => item.kind == InsightKind.classDrift),
      isEmpty,
    );
    // Gravadas pela pessoa, as mesmas metas valem.
    expect(
      InsightEngine.findings(read(wallet(1)))
          .where((item) => item.kind == InsightKind.classDrift),
      isNotEmpty,
    );
  });

  test('a vacância publicada, por mês', () {
    expect(vacancyReading(null), isEmpty);
    expect(
      vacancyReading(
        FiiInsight(
          ticker: 'AAAA11',
          source: 'brapi',
          fetchedAt: findingsNow,
          vacancyHistory: [
            FiiVacancyPoint(DateTime.utc(2026, 3, 31), 6),
            FiiVacancyPoint(DateTime.utc(2026, 6, 30), null),
          ],
        ),
      ),
      [(month: '2026-03', vacancyPct: 6.0)],
    );
  });
}

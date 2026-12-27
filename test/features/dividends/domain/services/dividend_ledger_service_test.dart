import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

const service = DividendLedgerService(DividendsAnalyticsService());
final now = DateTime.utc(2026, 1, 15);
PortfolioTransactionEntity tx(
  String id,
  String date,
  double amount, {
  TransactionType type = TransactionType.compra,
  String status = 'Confirmado',
}) => PortfolioTransactionEntity(
  id: id,
  ownerId: 'A',
  date: date,
  group: type.isIncome ? TransactionGroup.renda : TransactionGroup.negociacao,
  type: type,
  ticker: 'ABC3',
  assetClass: AssetClass.acoesBr,
  quantity: amount,
  totalBrl: amount,
  feesBrl: 0,
  status: status,
  notes: '',
  createdAt: now,
  updatedAt: now,
);
CorporateEventEntity event(
  String id, {
  String date = '2026-01-11',
  double value = 0.125,
  String currency = 'BRL',
}) => CorporateEventEntity(
  id: id,
  ticker: 'ABC3',
  kind: CorporateEventKind.jcp,
  exDate: '2026-01-05',
  paymentDate: date,
  currency: currency,
  label: 'JCP',
  source: 'b3',
  amountPerShare: value,
);

PortfolioSnapshot snapshot({bool complete = true, int evidenceRevision = 7}) =>
    PortfolioSnapshot(
      revision: 7,
      transactions: [
        tx('buy', '2026-01-01', 10),
        tx('manual', '2026-01-04', 2, type: TransactionType.dividendo),
        tx(
          'cancel',
          '2026-01-04',
          99,
          type: TransactionType.dividendo,
          status: 'Cancelado',
        ),
      ],
      dividendsSummary: DividendsConsolidatedSummaryEntity(
        totalAllTimeBrl: 0,
        total12mBrl: 0,
        monthlyAverage12mBrl: 0,
        yoyGrowthPct: 0,
        projectedAnnualBrl: 0,
        monthlySeries: const [],
        byTicker: const [],
        incomeBook: IncomeBook(
          complete: complete,
          rights: const [
            IncomeRight(
              ticker: 'ABC3',
              eventId: 'a',
              installment: '1',
              paymentDate: '2026-01-05',
              recordDate: '2026-01-02',
              status: 'paid',
            ),
            IncomeRight(
              ticker: 'ABC3',
              transactionId: 'next',
              paymentDate: '2026-01-28',
              status: 'upcoming',
            ),
          ],
        ),
        entries: [
          for (final (id, date, value, status) in [
            ('a#1', '2026-01-05', 10.0, 'Pago'),
            ('refund', '2026-01-06', -3.0, 'Confirmado'),
            ('next', '2026-01-28', 4.0, 'A Receber'),
          ])
            ConsolidatedDividendEntryEntity(
              id: id,
              ticker: 'ABC3',
              assetClass: AssetClass.acoesBr,
              type: 'Dividendo',
              quantity: 10,
              unitAmountNative: value / 10,
              netTotalBrl: value,
              currency: 'BRL',
              fxRate: 1,
              label: '',
              source: 'b3',
              date: date,
              exDate: '2026-01-03',
              status: status,
            ),
        ],
      ),
      returnReport: ReturnReport(
        revision: 'independent',
        legacy: false,
        management: const ManagementReport(null, null, null),
        incomeEvidence: IncomeEvidence(
          managementOnly: true,
          revision: evidenceRevision,
          paymentHistory: PaymentHistory(
            from: '2026-01-01',
            through: '2026-01-15',
            symbols: const ['ABC3'],
            days: [
              PaymentDay(
                ticker: 'ABC3',
                date: '2026-01-05',
                count: 1,
                netBrl: 10,
                dated: true,
                blocked: false,
              ),
            ],
          ),
        ),
      ),
    );
void main() {
  test('o próximo pagamento pode cair no ano seguinte', () {
    String? next(int year) => service
        .calculate(
          snapshot: PortfolioSnapshot(
            transactions: [
              tx('a', '2027-02-10', 5, type: TransactionType.dividendo),
              tx('b', '2027-01-15', 5, type: TransactionType.dividendo),
              tx('c', '2026-01-02', 5, type: TransactionType.dividendo),
            ],
          ),
          ownerId: 'A',
          asOf: now,
          year: year,
        )
        .nextPaymentDay;
    expect(next(2026), '2027-01-15');
    expect(next(2025), isNull);
  });

  test(
    'data-com, pagamento, quantidade fracionária e conciliação sem duplicação',
    () {
      final input = PortfolioSnapshot(
        transactions: [
          tx('before', '2026-01-02', 12.5),
          tx('sold', '2026-01-05', 2, type: TransactionType.venda),
          tx('after', '2026-01-06', 30),
          tx('manual', '2026-01-12', 1.31, type: TransactionType.jcp),
        ],
      );
      final report = service.calculate(
        snapshot: input,
        ownerId: 'A',
        asOf: now,
        events: {
          'ABC3': [
            event('one'),
            event('one'),
            event('matched', date: '2026-01-12'),
            event('foreign', currency: 'USD'),
            event('bad', value: double.nan),
            event('invalid', date: '2026-02-30'),
          ],
        },
      );
      final income = report.ledger.where((t) => t.type.isIncome);
      expect(income, hasLength(2));
      final earned = income.singleWhere((t) => t.id == 'api_ev_one');
      expect(
        (
          earned.quantity,
          earned.unitPrice,
          earned.totalBrl,
          earned.date,
          earned.status,
        ),
        (10.5, .125, 1.3125, '2026-01-11', 'Pago'),
      );
      expect(earned.createdAt, now);
      expect(input.transactions, hasLength(4));
      expect(() => report.ledger.clear(), throwsUnsupportedError);
    },
  );
  test(
    'mesma revisão une direito, parcela, estorno e previsão sem fallback',
    () {
      final source = snapshot();
      expect(service.tickersFor(source), isEmpty);
      final r = service.calculate(
        snapshot: source,
        ownerId: 'A',
        asOf: now,
        events: {
          'ABC3': [event('extra')],
        },
      );
      expect((r.revision, r.through, r.ledger.length), (7, '2026-01-15', 4));
      final month = r.summary.incomeMonths[('ABC3', 1)]!;
      expect(month.received.map((t) => t.totalBrl), [10, -3]);
      expect(r.summary.monthlyComparison.first.currentYearBrl, 7);
      expect(month.expectedBrl, 4);
      expect(r.summary.receivedYearBrl, 7);
      expect(r.summary.annualByClass[2026]?.acoes, 7);
      expect(r.summary.averagePerDayBrl, 7 / 365);
      expect(r.summary.classShares.entries.single.percentage, 100);
      expect(r.summary.bestMonthIndex, 0);
      expect(() => month.received.clear(), throwsUnsupportedError);
      expect(r.rightFor(month.received.first)?.recordDate, '2026-01-02');
      expect(r.rightFor(month.expected.single)?.status, 'upcoming');
      expect(r.entryFor(month.received.first)?.exDate, '2026-01-03');
      expect(r.lines.firstWhere((p) => p.day == '2026-01-05').reference, 10);
      expect(
        r.coverage(unavailable: false, failedEvents: false),
        DividendCoverage.complete,
      );
      expect(
        r.coverage(unavailable: true, failedEvents: false),
        DividendCoverage.partial,
      );
    },
  );
  test('livro parcial mantém o manual, dispensa cancelado e rejeita evidência de outra revisão', () {
    final r = service.calculate(
      snapshot: snapshot(complete: false, evidenceRevision: 8),
      ownerId: 'A',
      asOf: now,
    );
    expect(r.evidence, isNull);
    expect(r.lines, isEmpty);
    expect(r.through, isEmpty);
    expect(r.summary.monthlyComparison.first.currentYearBrl, 9);
    expect(
      r.coverage(unavailable: false, failedEvents: false),
      DividendCoverage.partial,
    );
    expect(r.partialBook, isTrue);
  });
  test('cobertura não confirmada é distinta de parcial e de completa', () {
    final r = service.calculate(
      snapshot: const PortfolioSnapshot(),
      ownerId: 'A',
      asOf: now,
    );
    expect(
      r.coverage(unavailable: false, failedEvents: false),
      DividendCoverage.unconfirmed,
    );
    expect(
      r.coverage(unavailable: false, failedEvents: true),
      DividendCoverage.partial,
    );
    expect(r.partialBook, isFalse);
  });
}

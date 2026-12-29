import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';

/// Hoje, nas carteiras fictícias da Travessia.
final journeyNow = DateTime.utc(2026, 12, 28, 15);

PortfolioTransactionEntity journeyTx(
  String date, {
  String? ticker = 'ITSA4',
  TransactionType type = TransactionType.compra,
  double totalBrl = 1000,
  String status = 'Confirmado',
}) => PortfolioTransactionEntity(
  id: '$date-$ticker-${type.name}',
  ownerId: 'uid',
  date: date,
  group: type.isIncome ? TransactionGroup.renda : TransactionGroup.negociacao,
  type: type,
  ticker: ticker,
  assetClass: AssetClass.acoesBr,
  quantity: 100,
  unitPrice: totalBrl / 100,
  totalBrl: totalBrl,
  feesBrl: 0,
  status: status,
  notes: '',
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

/// Saldos mensais seguidos a partir de [from] (`AAAA-MM`).
List<MonthBalance> journeyBalances(
  String from,
  List<double?> wealth, {
  Map<String, double> contributions = const {},
}) {
  final first = ManagementReport.monthIndex(from)!;
  return [
    for (final (i, value) in wealth.indexed)
      () {
        final index = first + i;
        final month = '${index ~/ 12}-${'${index % 12 + 1}'.padLeft(2, '0')}';
        return (
          month: month,
          label: month,
          date: WealthHistory.closing(month, null),
          wealth: value,
          invested: value,
          contribution: contributions[month],
        );
      }(),
  ];
}

IncomeEntry journeyIncome(
  String date,
  double totalBrl, {
  String ticker = 'MXRF11',
  String status = 'Pago',
}) => (date: date, ticker: ticker, totalBrl: totalBrl, status: status);

/// A entrada do motor. Sem [incomeMonths], a série sai dos proventos recebidos.
JourneyInput journeyInput({
  List<PortfolioTransactionEntity> transactions = const [],
  List<MonthBalance> balances = const [],
  List<IncomeEntry> income = const [],
  List<IncomeMonthTotal>? incomeMonths,
  bool complete = true,
  DateTime? now,
  DateTime? incomeEntriesSince,
}) {
  final months = <String, double>{};
  for (final entry in income) {
    if (entry.status == 'A Receber') continue;
    final month = entry.date.substring(0, 7);
    months[month] = (months[month] ?? 0) + entry.totalBrl;
  }
  return JourneyInput(
    transactions: transactions,
    balances: balances,
    incomeMonths:
        incomeMonths ??
        [for (final e in months.entries) (month: e.key, total: e.value)],
    incomeEntries: income,
    complete: complete,
    now: now ?? journeyNow,
    incomeEntriesSince: incomeEntriesSince,
  );
}

/// Uma carteira fictícia de março de 2023 a 28/12/2026, na forma da API. Passa
/// pela leitura e pelo motor como a de verdade.
PortfolioSnapshot journeySnapshot({int? revision = 7}) {
  String key(int year, int month) => '$year-${'$month'.padLeft(2, '0')}';
  const wealth = {
    2023: [null, null, 8.0, 12, 15, 14, 17, 21, 24, 22, 29, 34],
    2024: [43, 47, 52, 50, 46, 44, 49, 55, 61, 66, 64, 70],
    2025: [76, 82, 88, 85, 91, 97, 103, 101, 108, 114, 119, 126],
    2026: [124, 129, 134, 131, 122, 118, 127, 136, 142, 150.4, 149, 148.3],
  };
  const contributed = {
    2023: '001101101101',
    2024: '111100111101',
    2025: '111111101111',
    2026: '111111111111',
  };
  const income = <int, List<double>>{
    2023: [0.0, 0, 0, 0, 0, 0, 0, 22, 30, 38, 52, 60],
    2024: [70.0, 78, 85, 90, 96, 100, 108, 112, 120, 128, 160, 154],
    2025: [120.0, 128, 140, 150, 155, 160, 168, 170, 182, 190, 200, 215],
    2026: [150.0, 170, 190, 210, 412.8, 205, 215, 230, 228, 240, 236, 243],
  };
  const bought = {
    2023: ['ITSA4', 'ITSA4', 'MXRF11', 'WEGE3', 'MXRF11', 'ITSA4'],
    2024: ['MXRF11', 'MXRF11', 'WEGE3', 'MXRF11', 'ITSA4', 'MXRF11'],
    2025: ['WEGE3', 'WEGE3', 'MXRF11', 'ITSA4', 'WEGE3', 'KNCR11'],
    2026: ['ITSA4', 'KNCR11', 'ITSA4', 'WEGE3', 'ITSA4', 'MXRF11'],
  };
  final entries = <ConsolidatedDividendEntryEntity>[];
  void pay(String date, String ticker, double value, [String status = 'Pago']) {
    entries.add(
      ConsolidatedDividendEntryEntity(
        id: '$ticker-$date',
        date: date,
        exDate: date,
        ticker: ticker,
        assetClass: AssetClass.fiis,
        type: 'Rendimento',
        quantity: 100,
        unitAmountNative: value / 100,
        currency: 'BRL',
        fxRate: 1,
        netTotalBrl: value,
        source: 'market',
        label: 'Rendimento',
        status: status,
      ),
    );
  }

  income.forEach((year, months) {
    for (final (i, value) in months.indexed) {
      if (value == 0) continue;
      pay('${key(year, i + 1)}-10', 'MXRF11', value * .44);
      pay('${key(year, i + 1)}-14', 'KNCR11', value * .36);
      pay('${key(year, i + 1)}-20', 'ITSA4', value * .2);
    }
  });
  pay('2027-01-15', 'MXRF11', 130, 'A Receber');
  entries.sort((a, b) => b.date.compareTo(a.date));
  return PortfolioSnapshot(
    revision: revision,
    transactions: [
      journeyTx('2023-03-15'),
      for (final MapEntry(key: year, value: tickers) in bought.entries)
        for (final (i, ticker) in tickers.indexed)
          journeyTx('${key(year, i * 2 + 4 - i ~/ 4)}-05', ticker: ticker),
    ],
    consolidatedHistory: [
      for (final MapEntry(key: year, value: months) in wealth.entries)
        for (final (i, value) in months.indexed)
          if (value != null)
            MonthlyWealthPointEntity(
              month: key(year, i + 1),
              label: key(year, i + 1),
              wealthBrl: value * 1000,
              investedBrl: value * 900,
            ),
    ],
    returnReport: ReturnReport(
      revision: '7',
      through: '2026-12-28',
      legacy: false,
      management: const ManagementReport.empty(),
      portfolio: ReturnSeries(
        scope: 'portfolio',
        points: [
          for (final MapEntry(key: year, value: row) in contributed.entries)
            for (var i = 0; i < 12; i++)
              if (wealth[year]![i] != null)
                ReturnPoint(
                  input: ReturnInput(
                    month: key(year, i + 1),
                    balance: wealth[year]![i]! * 1000,
                    capital: wealth[year]![i]! * 900,
                    flow: row[i] == '1' ? 1500 : 0,
                  ),
                ),
        ],
      ),
    ),
    dividendsSummary: DividendsConsolidatedSummaryEntity(
      totalAllTimeBrl: 0,
      total12mBrl: 0,
      monthlyAverage12mBrl: 0,
      yoyGrowthPct: 0,
      projectedAnnualBrl: 130,
      upcomingTotalBrl: 130,
      byTicker: const [],
      incomeBook: IncomeBook(complete: false),
      monthlySeries: [
        for (final MapEntry(key: year, value: months) in income.entries)
          for (final (i, value) in months.indexed)
            if (value > 0)
              ConsolidatedMonthlyDividendEntity(
                month: key(year, i + 1),
                totalBrl: value,
                byClass: const {},
              ),
      ],
      entries: entries,
    ),
  );
}

/// A carteira aberta com [snapshot].
PortfolioState journeyPortfolio(
  PortfolioSnapshot snapshot, {
  String ownerId = 'uid',
}) => PortfolioState(
  ownerId: ownerId,
  isAuthenticated: true,
  status: PortfolioLoadStatus.ready,
  snapshot: snapshot,
  summary: const PortfolioValuationService().computeSummary(snapshot),
);

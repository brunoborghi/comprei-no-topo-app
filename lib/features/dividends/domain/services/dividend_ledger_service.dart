import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';

import '../../../portfolio/domain/entities/portfolio_asset_entity.dart';
import '../../../portfolio/domain/entities/portfolio_enums.dart';
import '../../../portfolio/domain/entities/portfolio_reports.dart';
import '../../../portfolio/domain/entities/portfolio_snapshot.dart';
import '../../../portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'consolidated_transactions.dart';
import 'corporate_dividend_canonicalizer.dart';
import 'dividends_analytics_service.dart';
import 'payment_reconciliation.dart';
import 'stock_income.dart';

enum DividendCoverage {
  complete,
  partial,
  unconfirmed;

  bool get canConfirmAbsence => this == complete;
}

/// All fields use one accepted snapshot and one payment cut-off.
final class DividendLedgerReport {
  DividendLedgerReport._(
    this._snapshot,
    this.asOf,
    this.evidence,
    this.summary,
    PaymentReport report,
  ) : stock = StockIncomeSummary.calculate(
        report.ledger,
        evidence,
        summary.referenceYear,
        asOf,
      ),
      ledger = List.unmodifiable(report.ledger),
      lines = List.unmodifiable(
        report.lines.map(
          (line) => (
            ticker: line.ticker,
            day: line.day,
            wallet: line.wallet,
            reference: line.reference,
            result: line.result,
            dated: line.dated,
            count: line.count,
            parts: List<int>.unmodifiable(line.parts),
            linkedDay: line.linkedDay,
            appliedCents: line.appliedCents,
          ),
        ),
      ),
      through = report.through;
  final PortfolioSnapshot _snapshot;
  final DateTime asOf;
  final IncomeEvidence? evidence;
  final StockIncomeSummary? stock;
  final DividendsSummaryEntity summary;
  final List<PortfolioTransactionEntity> ledger;
  final List<PaymentLine> lines;
  final String through;
  int? get revision => _snapshot.revision;
  List<PortfolioAssetEntity> get assets => _snapshot.assets;
  bool get hasData =>
      _snapshot.assets.isNotEmpty ||
      ledger.isNotEmpty ||
      _snapshot.dividendsSummary != null;
  bool get partialBook =>
      _snapshot.dividendsSummary?.incomeBook?.complete == false;

  DividendCoverage coverage({
    required bool unavailable,
    required bool failedEvents,
  }) {
    if (unavailable || failedEvents || partialBook) {
      return DividendCoverage.partial;
    }
    return _snapshot.dividendsSummary?.incomeBook?.complete == true
        ? DividendCoverage.complete
        : DividendCoverage.unconfirmed;
  }

  IncomeRight? rightFor(PortfolioTransactionEntity tx) => _snapshot
      .dividendsSummary
      ?.incomeBook
      ?.rights
      .where(
        (r) =>
            r.ticker == tx.ticker &&
            (r.transactionId == tx.id ||
                (r.eventId != null &&
                    r.installment != null &&
                    '${r.eventId}#${r.installment}' == tx.id)),
      )
      .firstOrNull;
  ConsolidatedDividendEntryEntity? entryFor(PortfolioTransactionEntity tx) =>
      tx.type.isIncome
      ? _snapshot.dividendsSummary?.entries
            .where(
              (e) =>
                  e.id.isNotEmpty &&
                  e.id == tx.id &&
                  e.ticker == tx.ticker &&
                  e.date == tx.date,
            )
            .firstOrNull
      : null;
  PortfolioAssetEntity? assetFor(String? ticker) =>
      _snapshot.assets.where((a) => a.ticker == ticker).firstOrNull;

  /// Day of the next announced payment, even when it falls after the current
  /// year. A past year has none.
  String? get nextPaymentDay {
    if (summary.referenceYear < asOf.year) return null;
    final today = asOf.toIso8601String().substring(0, 10);
    String? next;
    for (final tx in ledger) {
      if (!StatementTotals.isForecast(tx, asOf) ||
          tx.date.compareTo('${summary.referenceYear}') < 0 ||
          tx.date.compareTo(today) < 0) {
        continue;
      }
      if (next == null || tx.date.compareTo(next) < 0) next = tx.date;
    }
    return next;
  }

  StatementTotals statement(Iterable<PortfolioTransactionEntity> items) =>
      StatementTotals.calculate(items, asOf);
}

final class DividendLedgerService {
  const DividendLedgerService(this._analyticsService);
  final DividendsAnalyticsService _analyticsService;
  static const _canonicalizer = CorporateDividendCanonicalizer();
  static bool _calendarDay(String? value) =>
      value != null &&
      value.length == 10 &&
      DateTime.tryParse(value)?.toIso8601String().substring(0, 10) == value;
  static bool _consolidated(DividendsConsolidatedSummaryEntity? summary) =>
      summary != null &&
      (summary.incomeBook != null || summary.entries.isNotEmpty);
  static const _nonExchangePrefixes = [
    'RDB-',
    'PREV-',
    'TESOURO-',
    'TD-',
    'CDB-',
    'LCI-',
    'LCA-',
    'VGBL',
    'PGBL',
  ];

  static bool isListedTicker(String ticker, {AssetClass? assetClass}) {
    if (assetClass == AssetClass.rendaFixa ||
        assetClass == AssetClass.tesouro ||
        assetClass == AssetClass.previdenciaOutros) {
      return false;
    }
    final upper = ticker.trim().toUpperCase();
    if (upper.isEmpty) return false;
    return !_nonExchangePrefixes.any(upper.startsWith);
  }

  List<String> tickersFor(PortfolioSnapshot snapshot) {
    if (_consolidated(snapshot.dividendsSummary)) return const [];
    final assets = snapshot.assets, transactions = snapshot.transactions;
    final listedTickers = <String>{
      for (final a in assets)
        if (isListedTicker(a.ticker, assetClass: a.assetClass))
          a.ticker.trim().toUpperCase(),
      for (final tx in transactions)
        if (tx.ticker != null &&
            isListedTicker(tx.ticker!, assetClass: tx.assetClass))
          tx.ticker!.trim().toUpperCase(),
    }.toList()..sort();

    final bounded = listedTickers.take(60).toList(growable: false);

    return List.unmodifiable(bounded);
  }

  List<PortfolioTransactionEntity> filter(
    DividendLedgerReport? report,
    TransactionGroup? group,
    String query,
  ) => List.unmodifiable(
    _analyticsService.filterLedger(
      transactions: report?.ledger ?? const [],
      group: group,
      query: query,
    ),
  );

  DividendLedgerReport calculate({
    required PortfolioSnapshot snapshot,
    required String ownerId,
    required DateTime asOf,
    Map<String, List<CorporateEventEntity>> events = const {},
    int? year,
    int? compareYear,
  }) {
    final report = snapshot.returnReport;
    final input = report?.incomeEvidence;
    final evidence =
        report?.incomeEvidenceUnavailable != true &&
            input?.managementOnly == true &&
            snapshot.revision != null &&
            input?.revision == snapshot.revision
        ? input
        : null;
    final dividends = snapshot.dividendsSummary;
    final entries = dividends?.entries ?? const [];
    final originalIds = snapshot.transactions.map((t) => t.id).toSet();
    final payments = reconcileIncome(
      _mergeEventsIntoTransactions(snapshot, ownerId, asOf, events),
      evidence,
      dividends?.incomeBook,
      asOf,
      automaticIds: {
        for (final e in entries)
          if (e.id.isNotEmpty &&
              e.source.toLowerCase() != 'manual' &&
              !originalIds.contains(e.id))
            e.id,
      },
      truncatedAt: entries.length >= 500 ? entries.last.date : null,
    );
    // The first page of a long statement does not date the portfolio.
    final firstMonth =
        [
          for (final p in snapshot.consolidatedHistory)
            ?DateTime.tryParse('${p.month}-01'),
        ].fold<DateTime?>(
          null,
          (first, m) => first == null || m.isBefore(first) ? m : first,
        );
    final summary = _analyticsService.computeSummary(
      recordsFrom: firstMonth,
      partialIncome:
          dividends?.incomeBook?.complete == false || entries.length >= 500,
      assets: snapshot.assets,
      transactions: payments.ledger,
      now: asOf,
      year: year,
      compareYear: compareYear,
    );
    return DividendLedgerReport._(snapshot, asOf, evidence, summary, payments);
  }

  /// Derives real dividend/JCP ledger entries from `/api/market/events` for held
  /// tickers without duplicating transactions already persisted by the user.
  List<PortfolioTransactionEntity> _mergeEventsIntoTransactions(
    PortfolioSnapshot snapshot,
    String ownerId,
    DateTime asOf,
    Map<String, List<CorporateEventEntity>> eventsMap,
  ) {
    final bffDivs = snapshot.dividendsSummary;
    final transactions = snapshot.transactions;
    if (_consolidated(bffDivs)) {
      return consolidatedTransactions(bffDivs!, transactions, ownerId, asOf);
    }
    if (eventsMap.isEmpty) return transactions;

    final assetByTicker = <String, PortfolioAssetEntity>{
      for (final a in snapshot.assets) a.ticker.trim().toUpperCase(): a,
    };
    final existingKeys = <String>{
      for (final tx in transactions)
        if (tx.type.isIncome && tx.ticker != null) tx.id,
    };

    final txTickers = <String>{
      for (final tx in transactions)
        if (tx.ticker != null && tx.ticker!.trim().isNotEmpty)
          tx.ticker!.trim().toUpperCase(),
    };
    final txAssetClassByTicker = <String, AssetClass>{
      for (final tx in transactions)
        if (tx.ticker != null && tx.ticker!.trim().isNotEmpty)
          tx.ticker!.trim().toUpperCase(): tx.assetClass,
    };

    final derived = <PortfolioTransactionEntity>[];

    for (final entry in eventsMap.entries) {
      final ticker = entry.key.trim().toUpperCase();
      final asset = assetByTicker[ticker];
      final hasTxHistory = txTickers.contains(ticker);
      if (asset == null && !hasTxHistory) continue;

      final assetClass =
          asset?.assetClass ??
          txAssetClassByTicker[ticker] ??
          AssetClass.acoesBr;
      final cashEvents = _canonicalizer.canonicalize(
        events: entry.value
            .where(
              (e) =>
                  e.ticker.trim().toUpperCase() == ticker &&
                  e.id.trim().isNotEmpty &&
                  (e.amountPerShare?.isFinite ?? false) &&
                  _calendarDay(e.exDate) &&
                  _calendarDay(e.paymentDate) &&
                  e.currency.toUpperCase() == 'BRL',
            )
            .toList(growable: false),
        assetClass: assetClass,
      );

      for (final ev in cashEvents) {
        if (ev.kind != CorporateEventKind.dividend &&
            ev.kind != CorporateEventKind.jcp) {
          continue;
        }
        final amountPerShare = ev.amountPerShare ?? 0.0;
        if (amountPerShare <= 0) continue;

        // Calculate exact eligible quantity held on the historical exDate (`data-com`).
        final qtyOnExDate = hasTxHistory
            ? _analyticsService.quantityHeldOnDate(
                transactions: transactions,
                ticker: ticker,
                exDate: ev.exDate,
              )
            : 0.0;
        if (qtyOnExDate <= 1e-6) continue;

        final date = ev.paymentDate!;
        final dedupKey = 'api_ev_${ev.id}';
        if (!existingKeys.add(dedupKey)) continue;

        final total = amountPerShare * qtyOnExDate;
        if (!total.isFinite) continue;
        final txType = ev.kind == CorporateEventKind.jcp
            ? TransactionType.jcp
            : (assetClass == AssetClass.fiis ||
                      assetClass == AssetClass.fundosListados
                  ? TransactionType.rendimento
                  : TransactionType.dividendo);

        if (transactions.any(
          (t) =>
              t.ticker?.trim().toUpperCase() == ticker &&
              t.type == txType &&
              t.date == date &&
              (t.totalBrl - total).abs() < 0.005,
        )) {
          continue;
        }
        derived.add(
          PortfolioTransactionEntity(
            id: 'api_ev_${ev.id}',
            ownerId: ownerId,
            date: date,
            group: TransactionGroup.renda,
            type: txType,
            ticker: ticker,
            assetClass: assetClass,
            quantity: qtyOnExDate,
            unitPrice: amountPerShare,
            totalBrl: total,
            feesBrl: 0.0,
            status: CorporateDividendCanonicalizer.paymentStatus(
              paymentDate: date,
              asOf: asOf,
            ),
            notes: ev.label.isNotEmpty ? ev.label : 'Provento',
            createdAt: asOf,
            updatedAt: asOf,
          ),
        );
      }
    }

    if (derived.isEmpty) return transactions;
    return [...transactions, ...derived];
  }
}

final class StatementTotals {
  const StatementTotals({
    this.totals = const {},
    this.counts = const {},
    this.received = 0,
    this.expected = 0,
    this.payments = 0,
    this.forecasts = 0,
    this.upcoming = const [],
    this.settled = const [],
  });

  /// Income still to be paid, soonest first, and everything else in the order
  /// received.
  final List<PortfolioTransactionEntity> upcoming, settled;

  static bool isForecast(PortfolioTransactionEntity tx, DateTime asOf) =>
      (tx.type.isIncome || tx.group == TransactionGroup.renda) &&
      DividendsAnalyticsService.isUpcoming(tx, asOf);

  final Map<TransactionType, double> totals;
  final Map<TransactionType, int> counts;
  final double received, expected;
  final int payments, forecasts;
  factory StatementTotals.calculate(
    Iterable<PortfolioTransactionEntity> items,
    DateTime asOf,
  ) {
    final totals = <TransactionType, double>{};
    final counts = <TransactionType, int>{};
    var received = 0.0, expected = 0.0;
    var payments = 0, forecasts = 0;
    final upcoming = <PortfolioTransactionEntity>[];
    final settled = <PortfolioTransactionEntity>[];
    for (final tx in items) {
      totals[tx.type] = (totals[tx.type] ?? 0) + tx.totalBrl;
      counts[tx.type] = (counts[tx.type] ?? 0) + 1;
      if (isForecast(tx, asOf)) {
        upcoming.add(tx);
        expected += tx.totalBrl;
        forecasts++;
        continue;
      }
      settled.add(tx);
      if (tx.type.isIncome || tx.group == TransactionGroup.renda) {
        received += tx.totalBrl;
        payments++;
      }
    }
    upcoming.sort((a, b) => a.date.compareTo(b.date));

    return StatementTotals(
      totals: Map.unmodifiable(totals),
      counts: Map.unmodifiable(counts),
      received: received,
      expected: expected,
      payments: payments,
      forecasts: forecasts,
      upcoming: List.unmodifiable(upcoming),
      settled: List.unmodifiable(settled),
    );
  }
}

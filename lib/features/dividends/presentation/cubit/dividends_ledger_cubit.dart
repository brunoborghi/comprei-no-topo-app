import 'dart:async';

import 'package:comprei_no_topo_app/features/dividends/domain/services/corporate_dividend_canonicalizer.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class DividendsLedgerState extends Equatable {
  const DividendsLedgerState({
    this.selectedGroup,
    this.searchQuery = '',
    this.filteredTransactions = const [],
    this.summary,
    this.corporateEventsByTicker = const {},
    this.isLoadingEvents = false,
    this.eventsErrorMessage,
    this.selectedYear,
    this.compareYear,
  });

  final TransactionGroup? selectedGroup;
  final String searchQuery;
  final List<PortfolioTransactionEntity> filteredTransactions;
  final DividendsSummaryEntity? summary;
  final Map<String, List<CorporateEventEntity>> corporateEventsByTicker;
  final bool isLoadingEvents;
  final String? eventsErrorMessage;
  final int? selectedYear;
  final int? compareYear;

  @override
  List<Object?> get props => [
    selectedGroup,
    searchQuery,
    filteredTransactions,
    summary,
    corporateEventsByTicker,
    isLoadingEvents,
    eventsErrorMessage,
    selectedYear,
    compareYear,
  ];
}

@injectable
class DividendsLedgerCubit extends Cubit<DividendsLedgerState> {
  DividendsLedgerCubit(this._analyticsService, [this._marketQuotesRepository])
    : super(const DividendsLedgerState());

  final DividendsAnalyticsService _analyticsService;
  final MarketQuotesRepository? _marketQuotesRepository;

  List<PortfolioAssetEntity> _assets = const [];
  List<PortfolioTransactionEntity> _transactions = const [];
  DividendsConsolidatedSummaryEntity? _bffDividendsSummary;
  String _lastFetchedTickersKey = '';
  int _generation = 0;
  List<PortfolioTransactionEntity> _ledger = const [];
  List<PortfolioTransactionEntity> get ledger => _ledger;
  void retryEvents() {
    if (_lastFetchedTickersKey.isNotEmpty) {
      unawaited(loadCorporateEvents(_lastFetchedTickersKey.split(',')));
    }
  }

  DateTime _asOf = DateTime.now().toUtc();
  int? _selectedYear;
  int? _compareYear;
  static const _canonicalizer = CorporateDividendCanonicalizer();

  static const int eventsChunkSize = 12;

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

  void syncPortfolioData({
    required List<PortfolioAssetEntity> assets,
    required List<PortfolioTransactionEntity> transactions,
    DividendsConsolidatedSummaryEntity? bffDividendsSummary,
    DateTime? now,
  }) {
    _assets = assets;
    _transactions = transactions;
    _bffDividendsSummary = bffDividendsSummary;
    _asOf = now ?? DateTime.now().toUtc();

    // When the BFF already provides the pre-computed consolidated dividends summary
    // (persisted in Firestore consolidated/summary), skip chunked /api/market/events calls.
    if (bffDividendsSummary != null &&
        (bffDividendsSummary.incomeBook != null ||
            bffDividendsSummary.entries.isNotEmpty)) {
      _generation++;
      _lastFetchedTickersKey = '';
      _recompute(
        now: now,
        corporateEventsByTicker: const {},
        isLoadingEvents: false,
        clearEventsError: true,
      );
      return;
    }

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
    final key = bounded.join(',');
    if (key != _lastFetchedTickersKey) {
      _generation++;
      _recompute(
        now: now,
        corporateEventsByTicker: const {},
        isLoadingEvents: false,
        clearEventsError: true,
      );
    } else {
      _recompute(now: now);
    }
    if (key.isEmpty) _lastFetchedTickersKey = '';
    if (_marketQuotesRepository != null &&
        bounded.isNotEmpty &&
        key != _lastFetchedTickersKey) {
      _lastFetchedTickersKey = key;
      unawaited(loadCorporateEvents(bounded, now: now));
    }
  }

  /// Fetches real dividends, JCP, splits, and bonuses from `GET /api/market/events`
  /// in resilient chunks of up to 12 listed tickers through the `.NET 10` API.
  Future<void> loadCorporateEvents(
    List<String> tickers, {
    String range = '5y',
    DateTime? now,
  }) async {
    final generation = ++_generation;
    final repo = _marketQuotesRepository;
    final cleanTickers = tickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => isListedTicker(t))
        .toSet()
        .toList(growable: false);
    if (repo == null || cleanTickers.isEmpty) return;

    emit(
      DividendsLedgerState(
        selectedGroup: state.selectedGroup,
        searchQuery: state.searchQuery,
        filteredTransactions: state.filteredTransactions,
        summary: state.summary,
        corporateEventsByTicker: state.corporateEventsByTicker,
        isLoadingEvents: true,
        selectedYear: state.selectedYear,
        compareYear: state.compareYear,
      ),
    );

    final merged = <String, List<CorporateEventEntity>>{
      ...state.corporateEventsByTicker,
    };
    String? lastError;
    var anySuccess = false;

    for (var i = 0; i < cleanTickers.length; i += eventsChunkSize) {
      if (isClosed || generation != _generation) return;
      final end = (i + eventsChunkSize).clamp(0, cleanTickers.length);
      final chunk = cleanTickers.sublist(i, end);
      final result = await repo.fetchCorporateEvents(chunk, range: range);
      if (isClosed || generation != _generation) return;

      result.fold(
        onSuccess: (batch) {
          anySuccess = true;
          merged.addAll(batch.eventsByTicker);
        },
        onFailure: (failure) {
          lastError = failure.message;
        },
      );
    }

    if (anySuccess) {
      _recompute(
        now: now,
        corporateEventsByTicker: merged,
        isLoadingEvents: false,
        clearEventsError: lastError == null,
        eventsError: lastError,
      );
    } else {
      emit(
        DividendsLedgerState(
          selectedGroup: state.selectedGroup,
          searchQuery: state.searchQuery,
          filteredTransactions: state.filteredTransactions,
          summary: state.summary,
          corporateEventsByTicker: state.corporateEventsByTicker,
          isLoadingEvents: false,
          eventsErrorMessage:
              lastError ?? 'Não foi possível carregar proventos agora.',
          selectedYear: state.selectedYear,
          compareYear: state.compareYear,
        ),
      );
    }
  }

  void setGroupFilter(TransactionGroup? group) {
    final effectiveTx = _ledger;
    emit(
      DividendsLedgerState(
        selectedGroup: group,
        searchQuery: state.searchQuery,
        filteredTransactions: _analyticsService.filterLedger(
          transactions: effectiveTx,
          group: group,
          query: state.searchQuery,
        ),
        summary: state.summary,
        corporateEventsByTicker: state.corporateEventsByTicker,
        isLoadingEvents: state.isLoadingEvents,
        eventsErrorMessage: state.eventsErrorMessage,
        selectedYear: state.selectedYear,
        compareYear: state.compareYear,
      ),
    );
  }

  void setSearchQuery(String query) {
    final effectiveTx = _ledger;
    emit(
      DividendsLedgerState(
        selectedGroup: state.selectedGroup,
        searchQuery: query,
        filteredTransactions: _analyticsService.filterLedger(
          transactions: effectiveTx,
          group: state.selectedGroup,
          query: query,
        ),
        summary: state.summary,
        corporateEventsByTicker: state.corporateEventsByTicker,
        isLoadingEvents: state.isLoadingEvents,
        eventsErrorMessage: state.eventsErrorMessage,
        selectedYear: state.selectedYear,
        compareYear: state.compareYear,
      ),
    );
  }

  void _recompute({
    DateTime? now,
    Map<String, List<CorporateEventEntity>>? corporateEventsByTicker,
    bool? isLoadingEvents,
    bool clearEventsError = false,
    String? eventsError,
  }) {
    final eventsMap = corporateEventsByTicker ?? state.corporateEventsByTicker;
    final effectiveTx = _ledger = _mergeEventsIntoTransactions(eventsMap);
    final analysisYear = _selectedYear ?? (now ?? _asOf).year;
    final summary = _analyticsService.computeSummary(
      assets: _assets,
      transactions: effectiveTx,
      now: now ?? _asOf,
      year: analysisYear,
      compareYear: _compareYear ?? (analysisYear - 1),
    );
    final filtered = _analyticsService.filterLedger(
      transactions: effectiveTx,
      group: state.selectedGroup,
      query: state.searchQuery,
    );
    emit(
      DividendsLedgerState(
        selectedGroup: state.selectedGroup,
        searchQuery: state.searchQuery,
        filteredTransactions: filtered,
        summary: summary,
        corporateEventsByTicker: eventsMap,
        isLoadingEvents: isLoadingEvents ?? state.isLoadingEvents,
        eventsErrorMessage: clearEventsError
            ? null
            : (eventsError ?? state.eventsErrorMessage),
        selectedYear: analysisYear,
        compareYear: summary.compareYear,
      ),
    );
  }

  void setAnalysisYears({required int year, int? compareYear}) {
    _selectedYear = year;
    _compareYear = compareYear ?? (year - 1);
    _recompute();
  }

  /// Derives real dividend/JCP ledger entries from `/api/market/events` for held
  /// tickers without duplicating transactions already persisted by the user.
  List<PortfolioTransactionEntity> _mergeEventsIntoTransactions(
    Map<String, List<CorporateEventEntity>> eventsMap,
  ) {
    final bffDivs = _bffDividendsSummary;
    if (bffDivs != null &&
        (bffDivs.incomeBook != null || bffDivs.entries.isNotEmpty)) {
      final nowUtc = DateTime.now().toUtc();
      final ownerId = _assets.isNotEmpty
          ? _assets.first.ownerId
          : (_transactions.isNotEmpty ? _transactions.first.ownerId : '');
      final nonIncomeTxs = _transactions
          .where((tx) => !tx.type.isIncome)
          .toList();
      final bffEntries = bffDivs.entries.map((e) {
        final txType = switch (e.type.toUpperCase()) {
          'JCP' => TransactionType.jcp,
          'RENDIMENTO' => TransactionType.rendimento,
          _ => TransactionType.dividendo,
        };
        return PortfolioTransactionEntity(
          id: e.id.isNotEmpty ? e.id : 'bff_div_${e.ticker}_${e.date}',
          ownerId: ownerId,
          date: e.date,
          group: TransactionGroup.renda,
          type: txType,
          ticker: e.ticker,
          assetClass: e.assetClass,
          quantity: e.quantity,
          unitPrice: e.unitAmountNative,
          currency: CurrencyCode.fromContract(e.currency),
          totalBrl: e.netTotalBrl,
          feesBrl: 0.0,
          status: e.status.trim().isEmpty ? 'Pago' : e.status,
          notes: e.label.isNotEmpty ? e.label : 'Provento consolidado',
          createdAt: nowUtc,
          updatedAt: nowUtc,
        );
      });
      final seen = bffDivs.entries.map((e) => e.id).toSet();
      return [
        ...nonIncomeTxs,
        ...bffEntries,
        if (bffDivs.incomeBook?['complete'] == false)
          ..._transactions.where(
            (tx) =>
                tx.type.isIncome &&
                !seen.contains(tx.id) &&
                !['Cancelado', 'Cancelada'].contains(tx.status),
          ),
      ];
    }

    if (eventsMap.isEmpty) return _transactions;

    final assetByTicker = <String, PortfolioAssetEntity>{
      for (final a in _assets) a.ticker.trim().toUpperCase(): a,
    };
    final existingKeys = <String>{
      for (final tx in _transactions)
        if (tx.type.isIncome && tx.ticker != null) tx.id,
    };

    final txTickers = <String>{
      for (final tx in _transactions)
        if (tx.ticker != null && tx.ticker!.trim().isNotEmpty)
          tx.ticker!.trim().toUpperCase(),
    };
    final txAssetClassByTicker = <String, AssetClass>{
      for (final tx in _transactions)
        if (tx.ticker != null && tx.ticker!.trim().isNotEmpty)
          tx.ticker!.trim().toUpperCase(): tx.assetClass,
    };

    final derived = <PortfolioTransactionEntity>[];
    final nowUtc = DateTime.now().toUtc();

    for (final entry in eventsMap.entries) {
      final ticker = entry.key.toUpperCase();
      final asset = assetByTicker[ticker];
      final hasTxHistory = txTickers.contains(ticker);
      if (asset == null && !hasTxHistory) continue;

      final assetClass =
          asset?.assetClass ??
          txAssetClassByTicker[ticker] ??
          AssetClass.acoesBr;
      final ownerId =
          asset?.ownerId ??
          (_transactions.isNotEmpty ? _transactions.first.ownerId : '');

      final cashEvents = _canonicalizer.canonicalize(
        events: entry.value,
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
                transactions: _transactions,
                ticker: ticker,
                exDate: ev.exDate,
              )
            : 0.0;
        if (qtyOnExDate <= 1e-6) continue;

        final date = ev.paymentDate;
        if (date == null ||
            date.isEmpty ||
            ev.currency.toUpperCase() != 'BRL') {
          continue;
        }
        final dedupKey = 'api_ev_${ev.id}';
        if (!existingKeys.add(dedupKey)) continue;

        final total = amountPerShare * qtyOnExDate;
        final txType = ev.kind == CorporateEventKind.jcp
            ? TransactionType.jcp
            : (assetClass == AssetClass.fiis
                  ? TransactionType.rendimento
                  : TransactionType.dividendo);

        if (_transactions.any(
          (t) =>
              t.ticker?.toUpperCase() == ticker &&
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
              asOf: _asOf,
            ),
            notes: ev.label.isNotEmpty ? ev.label : 'Provento via API .NET 10',
            createdAt: nowUtc,
            updatedAt: nowUtc,
          ),
        );
      }
    }

    if (derived.isEmpty) return _transactions;
    return [..._transactions, ...derived];
  }
}

import 'dart:async';

import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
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
  });

  final TransactionGroup? selectedGroup;
  final String searchQuery;
  final List<PortfolioTransactionEntity> filteredTransactions;
  final DividendsSummaryEntity? summary;
  final Map<String, List<CorporateEventEntity>> corporateEventsByTicker;
  final bool isLoadingEvents;
  final String? eventsErrorMessage;

  @override
  List<Object?> get props => [
        selectedGroup,
        searchQuery,
        filteredTransactions,
        summary,
        corporateEventsByTicker,
        isLoadingEvents,
        eventsErrorMessage,
      ];
}

@injectable
class DividendsLedgerCubit extends Cubit<DividendsLedgerState> {
  DividendsLedgerCubit(
    this._analyticsService, [
    this._marketQuotesRepository,
  ]) : super(const DividendsLedgerState());

  final DividendsAnalyticsService _analyticsService;
  final MarketQuotesRepository? _marketQuotesRepository;

  List<PortfolioAssetEntity> _assets = const [];
  List<PortfolioTransactionEntity> _transactions = const [];
  String _lastFetchedTickersKey = '';

  void syncPortfolioData({
    required List<PortfolioAssetEntity> assets,
    required List<PortfolioTransactionEntity> transactions,
    DateTime? now,
  }) {
    _assets = assets;
    _transactions = transactions;
    _recompute(now: now);

    final tickers = assets
        .map((a) => a.ticker.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    final key = tickers.join(',');
    if (_marketQuotesRepository != null &&
        tickers.isNotEmpty &&
        key != _lastFetchedTickersKey) {
      _lastFetchedTickersKey = key;
      unawaited(loadCorporateEvents(tickers, now: now));
    }
  }

  /// Fetches real dividends, JCP, splits, and bonuses from `GET /api/market/events`
  /// through the authenticated `DioClient` (`.NET 10` API).
  Future<void> loadCorporateEvents(
    List<String> tickers, {
    String range = '5y',
    DateTime? now,
  }) async {
    final repo = _marketQuotesRepository;
    if (repo == null || tickers.isEmpty) return;

    emit(
      DividendsLedgerState(
        selectedGroup: state.selectedGroup,
        searchQuery: state.searchQuery,
        filteredTransactions: state.filteredTransactions,
        summary: state.summary,
        corporateEventsByTicker: state.corporateEventsByTicker,
        isLoadingEvents: true,
      ),
    );

    final result = await repo.fetchCorporateEvents(tickers, range: range);
    if (isClosed) return;

    result.fold(
      onSuccess: (batch) {
        _recompute(
          now: now,
          corporateEventsByTicker: batch.eventsByTicker,
          isLoadingEvents: false,
          clearEventsError: true,
        );
      },
      onFailure: (failure) {
        emit(
          DividendsLedgerState(
            selectedGroup: state.selectedGroup,
            searchQuery: state.searchQuery,
            filteredTransactions: state.filteredTransactions,
            summary: state.summary,
            corporateEventsByTicker: state.corporateEventsByTicker,
            isLoadingEvents: false,
            eventsErrorMessage: failure.message,
          ),
        );
      },
    );
  }

  void setGroupFilter(TransactionGroup? group) {
    final effectiveTx = _mergeEventsIntoTransactions(
      state.corporateEventsByTicker,
    );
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
      ),
    );
  }

  void setSearchQuery(String query) {
    final effectiveTx = _mergeEventsIntoTransactions(
      state.corporateEventsByTicker,
    );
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
      ),
    );
  }

  void _recompute({
    DateTime? now,
    Map<String, List<CorporateEventEntity>>? corporateEventsByTicker,
    bool? isLoadingEvents,
    bool clearEventsError = false,
  }) {
    final eventsMap = corporateEventsByTicker ?? state.corporateEventsByTicker;
    final effectiveTx = _mergeEventsIntoTransactions(eventsMap);
    final summary = _analyticsService.computeSummary(
      assets: _assets,
      transactions: effectiveTx,
      now: now,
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
        eventsErrorMessage: clearEventsError ? null : state.eventsErrorMessage,
      ),
    );
  }

  /// Derives real dividend/JCP ledger entries from `/api/market/events` for held
  /// tickers without duplicating transactions already persisted by the user.
  List<PortfolioTransactionEntity> _mergeEventsIntoTransactions(
    Map<String, List<CorporateEventEntity>> eventsMap,
  ) {
    if (eventsMap.isEmpty) return _transactions;

    final assetByTicker = <String, PortfolioAssetEntity>{
      for (final a in _assets) a.ticker.trim().toUpperCase(): a,
    };
    final existingKeys = <String>{
      for (final tx in _transactions)
        if (tx.type.isIncome && tx.ticker != null)
          '${tx.ticker!.toUpperCase()}_${tx.date}',
    };

    final derived = <PortfolioTransactionEntity>[];
    final nowUtc = DateTime.now().toUtc();

    for (final entry in eventsMap.entries) {
      final ticker = entry.key.toUpperCase();
      final asset = assetByTicker[ticker];
      if (asset == null || asset.quantity <= 0) continue;

      for (final ev in entry.value) {
        if (ev.kind != CorporateEventKind.dividend &&
            ev.kind != CorporateEventKind.jcp) {
          continue;
        }
        final amountPerShare = ev.amountPerShare ?? 0.0;
        if (amountPerShare <= 0) continue;

        final date = (ev.paymentDate != null && ev.paymentDate!.isNotEmpty)
            ? ev.paymentDate!
            : ev.exDate;
        final dedupKey = '${ticker}_$date';
        if (existingKeys.contains(dedupKey)) continue;
        existingKeys.add(dedupKey);

        final total = amountPerShare * asset.quantity;
        final txType = ev.kind == CorporateEventKind.jcp
            ? TransactionType.jcp
            : (asset.assetClass == AssetClass.fiis
                ? TransactionType.rendimento
                : TransactionType.dividendo);

        derived.add(
          PortfolioTransactionEntity(
            id: 'api_ev_${ev.id}',
            ownerId: asset.ownerId,
            date: date,
            group: TransactionGroup.renda,
            type: txType,
            ticker: ticker,
            assetClass: asset.assetClass,
            quantity: asset.quantity,
            unitPrice: amountPerShare,
            totalBrl: total,
            feesBrl: 0.0,
            status: 'Pago',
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

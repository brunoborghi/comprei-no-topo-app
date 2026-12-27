import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show listEquals, visibleForTesting;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/services/dividend_ledger_service.dart';
import '../../domain/services/dividends_analytics_service.dart';
import '../../domain/usecases/load_dividend_events.dart';

sealed class DividendsLedgerEvent {
  const DividendsLedgerEvent();
}

final class DividendPortfolioChanged extends DividendsLedgerEvent {
  DividendPortfolioChanged(
    this.snapshot, {
    required this.ownerId,
    required this.authenticated,
    this.unavailable = false,
    DateTime? asOf,
  }) : asOf = asOf ?? DateTime.now().toUtc();
  final PortfolioSnapshot snapshot;
  final String ownerId;
  final bool authenticated, unavailable;
  final DateTime asOf;
}

final class DividendYearsChanged extends DividendsLedgerEvent {
  const DividendYearsChanged(this.year, this.compareYear);
  final int year, compareYear;
}

final class DividendGroupChanged extends DividendsLedgerEvent {
  const DividendGroupChanged(this.group);
  final TransactionGroup? group;
}

final class DividendSearchChanged extends DividendsLedgerEvent {
  const DividendSearchChanged(this.query);
  final String query;
}

final class DividendEventsRetried extends DividendsLedgerEvent {
  const DividendEventsRetried();
}

final class _Fetch extends DividendsLedgerEvent {
  const _Fetch(this.symbols);
  final List<String> symbols;
}

final class DividendsLedgerState extends Equatable {
  const DividendsLedgerState({
    this.corporateEventsByTicker = const {},
    this.report,
    this.selectedGroup,
    this.searchQuery = '',
    this.filteredTransactions = const [],
    this.isLoadingEvents = false,
    this.eventsFailure,
    this.coverage = DividendCoverage.unconfirmed,
  });
  final DividendEvents corporateEventsByTicker;
  final DividendLedgerReport? report;
  final DividendCoverage coverage;
  final TransactionGroup? selectedGroup;
  final String searchQuery;
  final List<PortfolioTransactionEntity> filteredTransactions;
  final bool isLoadingEvents;
  final Failure? eventsFailure;
  DividendsSummaryEntity? get summary => report?.summary;
  @override
  List<Object?> get props => [
    corporateEventsByTicker,
    report,
    selectedGroup,
    searchQuery,
    filteredTransactions,
    isLoadingEvents,
    eventsFailure,
    coverage,
  ];
}

@injectable
final class DividendsLedgerBloc
    extends Bloc<DividendsLedgerEvent, DividendsLedgerState> {
  @factoryMethod
  DividendsLedgerBloc(DividendLedgerService service, LoadDividendEvents load)
    : this._(service, load);

  @visibleForTesting
  DividendsLedgerBloc.withoutMarket(DividendLedgerService service)
    : this._(service, null);

  DividendsLedgerBloc._(this._service, this._load)
    : super(const DividendsLedgerState()) {
    on<DividendPortfolioChanged>(_sync);
    on<_Fetch>(_fetch, transformer: restartable());
    on<DividendEventsRetried>((event, emit) {
      if (isClosed ||
          _symbols.isEmpty ||
          state.isLoadingEvents ||
          _load == null) {
        return;
      }
      _publish(emit, loading: true, filterOnly: true);
      add(_Fetch(_symbols));
    });
    on<DividendYearsChanged>((event, emit) {
      _year = event.year;
      _compareYear = event.compareYear;
      if (state.summary?.referenceYear == _year &&
          state.summary?.compareYear == _compareYear) {
        return;
      }
      _publish(emit);
    });
    on<DividendGroupChanged>((event, emit) {
      _group = event.group;
      _publish(emit, filterOnly: true);
    });
    on<DividendSearchChanged>((event, emit) {
      _query = event.query;
      _publish(emit, filterOnly: true);
    });
  }

  final DividendLedgerService _service;
  final LoadDividendEvents? _load;
  DividendPortfolioChanged? _input;
  List<String> _symbols = const [];
  DividendEvents _events = const {};
  Failure? _failure;
  int? _year, _compareYear;
  TransactionGroup? _group;
  String _query = '';

  void _sync(
    DividendPortfolioChanged next,
    Emitter<DividendsLedgerState> emit,
  ) {
    final previous = _input;
    final switched =
        previous != null &&
        (previous.ownerId != next.ownerId ||
            previous.authenticated != next.authenticated);
    if (switched) {
      _group = null;
      _query = '';
      _year = _compareYear = null;
    }
    _input = next;
    final symbols = _service.tickersFor(next.snapshot);
    // Public prices/events can be reused within a session. Private quantities,
    // rights, evidence and the cut-off always come from the newest snapshot.
    if (!switched && listEquals(_symbols, symbols)) {
      _publish(emit);
      return;
    }
    _symbols = symbols;
    _events = const {};
    _failure = null;
    final fetch = _load != null && symbols.isNotEmpty;
    final cancel = state.isLoadingEvents;
    _publish(emit, loading: fetch);
    if (!isClosed && (fetch || cancel)) add(_Fetch(symbols));
  }

  Future<void> _fetch(_Fetch event, Emitter<DividendsLedgerState> emit) async {
    final load = _load;
    // Each change of scope owns a distinct immutable list, even A → B → A.
    bool superseded() =>
        emit.isDone || isClosed || !identical(event.symbols, _symbols);
    if (load == null || event.symbols.isEmpty || superseded()) return;
    final merged = {..._events};
    Failure? failure;
    for (
      var i = 0;
      i < event.symbols.length;
      i += LoadDividendEvents.batchSize
    ) {
      final batch = event.symbols
          .skip(i)
          .take(LoadDividendEvents.batchSize)
          .toList(growable: false);
      final result = await load(batch);
      if (superseded()) return;
      final fresh = result.dataOrNull;
      if (fresh == null) {
        failure = result.failureOrNull;
        continue;
      }
      // A successful empty response clears stale entries. A failed batch
      // retains the last confirmed values and marks coverage as partial.
      batch.forEach(merged.remove);
      merged.addAll(fresh);
    }
    _events = Map.unmodifiable(merged);
    _failure = failure;
    _publish(emit, loading: false);
  }

  void _publish(
    Emitter<DividendsLedgerState> emit, {
    bool? loading,
    bool filterOnly = false,
  }) {
    final input = _input;
    final report = filterOnly || input == null
        ? state.report
        : _service.calculate(
            snapshot: input.snapshot,
            ownerId: input.ownerId,
            asOf: input.asOf,
            events: _events,
            year: _year,
            compareYear: _compareYear,
          );
    emit(
      DividendsLedgerState(
        corporateEventsByTicker: _events,
        report: report,
        selectedGroup: _group,
        searchQuery: _query,
        filteredTransactions: _service.filter(report, _group, _query),
        isLoadingEvents: loading ?? state.isLoadingEvents,
        eventsFailure: _failure,
        coverage:
            report?.coverage(
              unavailable: input?.unavailable ?? false,
              failedEvents: _failure != null,
            ) ??
            DividendCoverage.unconfirmed,
      ),
    );
  }
}

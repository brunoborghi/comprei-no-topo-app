import 'package:equatable/equatable.dart';

/// Query parameters for fetching a page or full export from `/api/v1/portfolio/ledger`.
final class LedgerQueryEntity extends Equatable {
  const LedgerQueryEntity({
    required this.view,
    this.filters = const <String, String>{},
    this.searchQuery = '',
    this.cursor,
    this.exportQueryId,
  });

  final String view;
  final Map<String, String> filters;
  final String searchQuery;
  final String? cursor;
  final String? exportQueryId;

  @override
  List<Object?> get props => [
    view,
    filters,
    searchQuery,
    cursor,
    exportQueryId,
  ];
}

/// Single row returned by the server-side portfolio ledger endpoint.
final class LedgerRowEntity extends Equatable {
  const LedgerRowEntity({
    this.id,
    this.date,
    this.instrument,
    this.assetClass,
    this.type,
    this.source,
    this.status,
    this.amountBrl,
  });

  final String? id;
  final String? date;
  final String? instrument;
  final String? assetClass;
  final String? type;
  final String? source;
  final String? status;
  final num? amountBrl;

  @override
  List<Object?> get props => [
    id,
    date,
    instrument,
    assetClass,
    type,
    source,
    status,
    amountBrl,
  ];
}

/// Monthly aggregate row returned by the ledger endpoint.
final class LedgerMonthTotalEntity extends Equatable {
  const LedgerMonthTotalEntity({required this.month, this.amountBrl});

  final String month;
  final num? amountBrl;

  @override
  List<Object?> get props => [month, amountBrl];
}

/// Typed immutable response page from `/api/v1/portfolio/ledger`.
final class LedgerPageEntity extends Equatable {
  const LedgerPageEntity({
    required this.queryId,
    this.revision,
    required this.complete,
    required this.knownCount,
    this.unpriced = 0,
    this.totalCount,
    this.knownAmountBrl,
    this.coverageStart,
    this.nextCursor,
    this.months = const <LedgerMonthTotalEntity>[],
    this.rows = const <LedgerRowEntity>[],
  });

  final String queryId;
  final int? revision;
  final bool complete;
  final int knownCount;
  final int unpriced;
  final int? totalCount;
  final num? knownAmountBrl;
  final String? coverageStart;
  final String? nextCursor;
  final List<LedgerMonthTotalEntity> months;
  final List<LedgerRowEntity> rows;

  @override
  List<Object?> get props => [
    queryId,
    revision,
    complete,
    knownCount,
    unpriced,
    totalCount,
    knownAmountBrl,
    coverageStart,
    nextCursor,
    months,
    rows,
  ];
}

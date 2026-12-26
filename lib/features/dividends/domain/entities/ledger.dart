import 'package:equatable/equatable.dart';

enum LedgerView { transactions, income, rights }

final class LedgerFilters extends Equatable {
  const LedgerFilters({
    required this.view,
    this.from,
    this.to,
    this.status,
    this.assetClass,
    this.source,
    this.instrument,
    this.search,
  });
  final LedgerView view;
  final DateTime? from, to;
  final String? status, assetClass, source, instrument, search;

  @override
  List<Object?> get props => [
    view,
    from,
    to,
    status,
    assetClass,
    source,
    instrument,
    search,
  ];
}

typedef LedgerRow = ({
  String id,
  String date,
  String instrument,
  String assetClass,
  String type,
  String source,
  String status,
  num? amountBrl,
});
typedef LedgerMonth = ({String month, int count, num? amountBrl});

final class LedgerPage extends Equatable {
  LedgerPage({
    required this.revision,
    required this.queryId,
    required this.complete,
    required this.knownCount,
    required this.knownAmountBrl,
    required this.unpriced,
    required List<LedgerMonth> months,
    required List<LedgerRow> rows,
    this.totalCount,
    this.omitted,
    this.coverageStart,
    this.nextCursor,
  }) : months = List.unmodifiable(months),
       rows = List.unmodifiable(rows);

  final int revision, knownCount, unpriced;
  final int? totalCount, omitted;
  final bool complete;
  final num knownAmountBrl;
  final String queryId;
  final String? coverageStart, nextCursor;
  final List<LedgerMonth> months;
  final List<LedgerRow> rows;

  bool matches(LedgerPage previous) =>
      queryId == previous.queryId &&
      revision == previous.revision &&
      complete == previous.complete &&
      knownCount == previous.knownCount &&
      totalCount == previous.totalCount &&
      knownAmountBrl == previous.knownAmountBrl &&
      unpriced == previous.unpriced;

  bool get canExport => complete && totalCount == knownCount;
  bool get isFullExport =>
      canExport &&
      rows.length == totalCount &&
      (omitted == null || omitted == 0) &&
      nextCursor == null;

  @override
  List<Object?> get props => [
    revision,
    queryId,
    complete,
    knownCount,
    totalCount,
    omitted,
    unpriced,
    knownAmountBrl,
    coverageStart,
    nextCursor,
    months,
    rows,
  ];
}

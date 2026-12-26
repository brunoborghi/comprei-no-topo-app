import '../../domain/entities/ledger.dart';

/// The server returns BRL amounts as JSON numbers. Null means no valuation.
LedgerPage decodeLedgerPage(Map<String, Object?> json) {
  final rows = (json['rows'] as List).cast<Map<String, Object?>>();
  final months = (json['months'] as List).cast<Map<String, Object?>>();
  final page = LedgerPage(
    revision: json['revision'] as int,
    queryId: json['queryId'] as String,
    coverageStart: json['coverageStart'] as String?,
    complete: json['complete'] as bool,
    knownCount: json['knownCount'] as int,
    totalCount: json['totalCount'] as int?,
    omitted: json['omitted'] as int?,
    knownAmountBrl: json['knownAmountBrl'] as num,
    unpriced: json['unpriced'] as int,
    nextCursor: json['nextCursor'] as String?,
    months: [
      for (final m in months)
        (
          month: m['month'] as String,
          count: m['count'] as int,
          amountBrl: m['amountBrl'] as num?,
        ),
    ],
    rows: [
      for (final row in rows)
        (
          id: row['id'] as String,
          date: row['date'] as String,
          instrument: row['instrument'] as String,
          assetClass: row['assetClass'] as String,
          type: row['type'] as String,
          source: row['source'] as String,
          status: row['status'] as String,
          amountBrl: row['amountBrl'] as num?,
        ),
    ],
  );
  if (json['currency'] != 'BRL' ||
      page.revision < 0 ||
      page.queryId.trim().isEmpty ||
      page.knownCount < rows.length ||
      page.unpriced < 0 ||
      page.unpriced > page.knownCount ||
      (page.complete && page.totalCount != page.knownCount) ||
      (page.omitted != null && page.omitted != page.knownCount - rows.length) ||
      (page.nextCursor != null && (page.nextCursor!.isEmpty || rows.isEmpty))) {
    throw const FormatException('Página de extrato inconsistente.');
  }
  return page;
}

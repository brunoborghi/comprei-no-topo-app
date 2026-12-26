import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger_entities.dart';

final class LedgerRowModel {
  const LedgerRowModel._();

  static LedgerRowEntity fromJson(Map<String, dynamic> json) {
    return LedgerRowEntity(
      id: json['id']?.toString(),
      date: json['date']?.toString(),
      instrument: json['instrument'] as String?,
      assetClass: json['assetClass'] as String?,
      type: json['type'] as String?,
      source: json['source'] as String?,
      status: json['status'] as String?,
      amountBrl: json['amountBrl'] as num?,
    );
  }
}

final class LedgerMonthTotalModel {
  const LedgerMonthTotalModel._();

  static LedgerMonthTotalEntity fromJson(Map<String, dynamic> json) {
    return LedgerMonthTotalEntity(
      month: json['month']?.toString() ?? '',
      amountBrl: json['amountBrl'] as num?,
    );
  }
}

final class LedgerPageModel {
  const LedgerPageModel._();

  static LedgerPageEntity fromJson(Map<String, dynamic> json) {
    final rawMonths = json['months'] as List<dynamic>? ?? const [];
    final rawRows = json['rows'] as List<dynamic>? ?? const [];

    return LedgerPageEntity(
      queryId: json['queryId']?.toString() ?? '',
      revision: (json['revision'] as num?)?.toInt(),
      complete: json['complete'] == true,
      knownCount: (json['knownCount'] as num?)?.toInt() ?? 0,
      unpriced: (json['unpriced'] as num?)?.toInt() ?? 0,
      totalCount: (json['totalCount'] as num?)?.toInt(),
      knownAmountBrl: json['knownAmountBrl'] as num?,
      coverageStart: json['coverageStart']?.toString(),
      nextCursor: json['nextCursor'] as String?,
      months: rawMonths
          .whereType<Map<String, dynamic>>()
          .map(LedgerMonthTotalModel.fromJson)
          .toList(growable: false),
      rows: rawRows
          .whereType<Map<String, dynamic>>()
          .map(LedgerRowModel.fromJson)
          .toList(growable: false),
    );
  }
}

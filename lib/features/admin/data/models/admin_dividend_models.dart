import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';

/// JSON mappers for Admin dividend reconciliation DTOs (kept strictly in `data/`).
abstract final class AdminDividendModels {
  static AdminCorporateEvent eventFromJson(Map<String, dynamic> json) {
    return AdminCorporateEvent(
      id: json['id']?.toString() ?? '',
      ticker: json['ticker']?.toString() ?? '',
      kind: json['kind']?.toString() ?? 'dividend',
      exDate: json['exDate']?.toString() ?? '',
      paymentDate: json['paymentDate']?.toString(),
      amountPerShare: (json['amountPerShare'] as num?)?.toDouble(),
      currency: json['currency']?.toString() ?? 'BRL',
      source: json['source']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
    );
  }

  static AdminDividendSourceProbe probeFromJson(Map<String, dynamic> json) {
    final rawEvents = json['events'];
    return AdminDividendSourceProbe(
      source: json['source']?.toString() ?? '',
      truncated: json['truncated'] == true,
      status: json['status']?.toString() ?? 'error',
      elapsedMs: (json['elapsedMs'] as num?)?.toInt() ?? 0,
      eventCount: (json['eventCount'] as num?)?.toInt() ?? 0,
      paymentDateCoveragePct:
          (json['paymentDateCoveragePct'] as num?)?.toDouble() ?? 0,
      firstExDate: json['firstExDate']?.toString(),
      lastExDate: json['lastExDate']?.toString(),
      error: json['error']?.toString(),
      applicable: json['applicable'] != false,
      note: json['note']?.toString(),
      events: rawEvents is List
          ? rawEvents
                .whereType<Map>()
                .map((e) => eventFromJson(Map<String, dynamic>.from(e)))
                .toList(growable: false)
          : const [],
    );
  }

  static AdminDividendCacheDocument cacheFromJson(Map<String, dynamic> json) {
    final rawEvents = json['events'];
    return AdminDividendCacheDocument(
      ticker: json['ticker']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString(),
      chosenSource: json['chosenSource']?.toString(),
      chosenBy: json['chosenBy']?.toString(),
      chosenAt: json['chosenAt']?.toString(),
      events: rawEvents is List
          ? rawEvents
                .whereType<Map>()
                .map((e) => eventFromJson(Map<String, dynamic>.from(e)))
                .toList(growable: false)
          : const [],
    );
  }

  static AdminDividendDiagnosis diagnosisFromJson(Map<String, dynamic> json) {
    final rawSources = json['sources'];
    final dumpJson = json['dump'];
    final cacheJson = json['cache'];
    return AdminDividendDiagnosis(
      cacheStatus: json['cacheStatus']?.toString() ?? 'ok',
      cacheElapsedMs: (json['cacheElapsedMs'] as num?)?.toInt() ?? 0,
      ticker: json['ticker']?.toString() ?? '',
      sources: rawSources is List
          ? rawSources
                .whereType<Map>()
                .map((e) => probeFromJson(Map<String, dynamic>.from(e)))
                .toList(growable: false)
          : const [],
      dump: dumpJson is Map
          ? probeFromJson(Map<String, dynamic>.from(dumpJson))
          : const AdminDividendSourceProbe(
              source: 'dump',
              status: 'empty',
              elapsedMs: 0,
              eventCount: 0,
              paymentDateCoveragePct: 0,
              events: [],
            ),
      cache: cacheJson is Map
          ? cacheFromJson(Map<String, dynamic>.from(cacheJson))
          : null,
    );
  }

  static AdminDividendPreview previewFromJson(Map<String, dynamic> json) {
    List<AdminCorporateEvent> parse(String key) {
      final raw = json[key];
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => eventFromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    }

    return AdminDividendPreview(
      version: json['version']?.toString(),
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? ''),
      ticker: json['ticker']?.toString() ?? '',
      chosenSource: json['chosenSource']?.toString() ?? '',
      windowStart: json['windowStart']?.toString() ?? '',
      windowEnd: json['windowEnd']?.toString() ?? '',
      proposedEvents: parse('proposedEvents'),
      keptEvents: parse('keptEvents'),
      removedEvents: parse('removedEvents'),
      unreplacedExits: parse('unreplacedExits'),
      exceedsEventCap: json['exceedsEventCap'] == true,
      proposedCount: (json['proposedCount'] as num?)?.toInt() ?? 0,
    );
  }
}

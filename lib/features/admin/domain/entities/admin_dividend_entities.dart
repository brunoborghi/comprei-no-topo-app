class AdminCorporateEvent {
  const AdminCorporateEvent({
    required this.id,
    required this.ticker,
    required this.kind,
    required this.exDate,
    required this.currency,
    required this.source,
    required this.label,
    this.paymentDate,
    this.amountPerShare,
  });

  final String id;
  final String ticker;
  final String kind;
  final String exDate;
  final String? paymentDate;
  final double? amountPerShare;
  final String currency;
  final String source;
  final String label;

  factory AdminCorporateEvent.fromJson(Map<String, dynamic> json) {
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
}

class AdminDividendSourceProbe {
  const AdminDividendSourceProbe({
    required this.source,
    required this.status,
    required this.elapsedMs,
    required this.eventCount,
    required this.paymentDateCoveragePct,
    required this.events,
    this.firstExDate,
    this.lastExDate,
    this.error,
    this.applicable = true,
    this.note,
    this.truncated = false,
  });

  final String source;
  final String status;
  final int elapsedMs;
  final int eventCount;
  final double paymentDateCoveragePct;
  final String? firstExDate;
  final String? lastExDate;
  final String? error;
  final List<AdminCorporateEvent> events;
  final bool applicable;
  final String? note;
  final bool truncated;

  bool get canWin =>
      applicable &&
      !truncated &&
      eventCount == events.length &&
      status == 'ok' &&
      eventCount > 0 &&
      source != 'dump';

  factory AdminDividendSourceProbe.fromJson(Map<String, dynamic> json) {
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
                .map(
                  (e) => AdminCorporateEvent.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
    );
  }
}

class AdminDividendCacheDocument {
  const AdminDividendCacheDocument({
    required this.ticker,
    required this.events,
    this.updatedAt,
    this.chosenSource,
    this.chosenBy,
    this.chosenAt,
  });

  final String ticker;
  final List<AdminCorporateEvent> events;
  final String? updatedAt;
  final String? chosenSource;
  final String? chosenBy;
  final String? chosenAt;

  factory AdminDividendCacheDocument.fromJson(Map<String, dynamic> json) {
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
                .map(
                  (e) => AdminCorporateEvent.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
    );
  }
}

class AdminDividendDiagnosis {
  const AdminDividendDiagnosis({
    required this.ticker,
    required this.sources,
    required this.dump,
    this.cache,
    this.cacheStatus = 'ok',
    this.cacheElapsedMs = 0,
  });

  final String ticker;
  final List<AdminDividendSourceProbe> sources;
  final AdminDividendSourceProbe dump;
  final AdminDividendCacheDocument? cache;
  final String cacheStatus;
  final int cacheElapsedMs;
  bool get cacheAvailable => cacheStatus == 'ok' || cacheStatus == 'empty';

  factory AdminDividendDiagnosis.fromJson(Map<String, dynamic> json) {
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
                .map(
                  (e) => AdminDividendSourceProbe.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
      dump: dumpJson is Map
          ? AdminDividendSourceProbe.fromJson(
              Map<String, dynamic>.from(dumpJson),
            )
          : const AdminDividendSourceProbe(
              source: 'dump',
              status: 'empty',
              elapsedMs: 0,
              eventCount: 0,
              paymentDateCoveragePct: 0,
              events: [],
            ),
      cache: cacheJson is Map
          ? AdminDividendCacheDocument.fromJson(
              Map<String, dynamic>.from(cacheJson),
            )
          : null,
    );
  }
}

class AdminDividendPreview {
  const AdminDividendPreview({
    required this.ticker,
    required this.chosenSource,
    required this.windowStart,
    required this.windowEnd,
    required this.proposedEvents,
    required this.keptEvents,
    required this.removedEvents,
    required this.unreplacedExits,
    required this.exceedsEventCap,
    required this.proposedCount,
    this.version,
    this.expiresAt,
  });

  final String ticker;
  final String chosenSource;
  final String windowStart;
  final String windowEnd;
  final List<AdminCorporateEvent> proposedEvents;
  final List<AdminCorporateEvent> keptEvents;
  final List<AdminCorporateEvent> removedEvents;
  final List<AdminCorporateEvent> unreplacedExits;
  final bool exceedsEventCap;
  final int proposedCount;
  final String? version;
  final DateTime? expiresAt;
  bool get canConfirm =>
      version?.isNotEmpty == true &&
      expiresAt?.isAfter(DateTime.now()) == true &&
      !exceedsEventCap &&
      unreplacedExits.isEmpty &&
      proposedCount == proposedEvents.length;

  factory AdminDividendPreview.fromJson(Map<String, dynamic> json) {
    List<AdminCorporateEvent> parse(String key) {
      final raw = json[key];
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map(
            (e) => AdminCorporateEvent.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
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

import 'package:equatable/equatable.dart';

class AdminCorporateEvent extends Equatable {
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

  @override
  List<Object?> get props => [
    id,
    ticker,
    kind,
    exDate,
    paymentDate,
    amountPerShare,
    currency,
    source,
    label,
  ];
}

class AdminDividendSourceProbe extends Equatable {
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

  @override
  List<Object?> get props => [
    source,
    status,
    elapsedMs,
    eventCount,
    paymentDateCoveragePct,
    firstExDate,
    lastExDate,
    error,
    events,
    applicable,
    note,
    truncated,
  ];
}

class AdminDividendCacheDocument extends Equatable {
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

  @override
  List<Object?> get props => [
    ticker,
    events,
    updatedAt,
    chosenSource,
    chosenBy,
    chosenAt,
  ];
}

class AdminDividendDiagnosis extends Equatable {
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

  @override
  List<Object?> get props => [
    ticker,
    sources,
    dump,
    cache,
    cacheStatus,
    cacheElapsedMs,
  ];
}

class AdminDividendPreview extends Equatable {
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

  @override
  List<Object?> get props => [
    ticker,
    chosenSource,
    windowStart,
    windowEnd,
    proposedEvents,
    keptEvents,
    removedEvents,
    unreplacedExits,
    exceedsEventCap,
    proposedCount,
    version,
    expiresAt,
  ];
}

import 'package:equatable/equatable.dart';

/// Live quote entry aligned 1:1 with `LiveQuoteEntry` in `openspec/contracts/openapi.yaml`.
final class LiveQuoteEntity extends Equatable {
  const LiveQuoteEntity({
    required this.ticker,
    required this.price,
    required this.currency,
    required this.source,
    required this.updatedAt,
    this.changePct,
    this.sparkline = const [],
    this.clock = const {},
  });

  final String ticker;
  final double price;
  final double? changePct;
  final List<double> sparkline;
  final Map<String, dynamic> clock;
  final String currency;
  final String source;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
    ticker,
    price,
    changePct,
    sparkline,
    clock,
    currency,
    source,
    updatedAt,
  ];
}

final class MarketQuotesBatchEntity extends Equatable {
  const MarketQuotesBatchEntity({
    required this.quotes,
    required this.liveCount,
    required this.requestedCount,
    required this.fetchedAt,
  });

  final Map<String, LiveQuoteEntity> quotes;
  final int liveCount;
  final int requestedCount;
  final DateTime fetchedAt;

  @override
  List<Object?> get props => [quotes, liveCount, requestedCount, fetchedAt];
}

/// Market symbol search item aligned 1:1 with `MarketSearchItem` in `openapi.yaml`.
final class MarketTrace extends Equatable {
  const MarketTrace(this.raw);
  final Map<String, dynamic> raw;
  String? get instrumentId => raw['identity']?['match']?['id'] as String?;
  String state(String name, DateTime now) {
    final field = raw['fields']?[name];
    if (field?['value'] == null) return 'missing';
    if (field['nature'] == 'illustrative') return 'illustrative';
    final until = DateTime.tryParse(field['validUntil'] as String? ?? '');
    if (until != null && !until.isAfter(now)) return 'stale';
    final asOf = DateTime.tryParse(field['asOf'] as String? ?? '');
    return field['nature'] == 'observed' &&
            asOf != null &&
            !asOf.isAfter(now) &&
            until != null &&
            field['coverage'] == 'complete'
        ? 'observed'
        : 'unverified';
  }

  double? value(String name, DateTime now) {
    if (['stale', 'illustrative', 'missing'].contains(state(name, now))) {
      return null;
    }
    return (raw['fields'][name]['value'] as num).toDouble();
  }

  @override
  List<Object?> get props => [raw];
}

final class MarketSearchItemEntity extends Equatable {
  const MarketSearchItemEntity({
    required this.symbol,
    required this.displayTicker,
    required this.name,
    required this.exchange,
    required this.quoteType,
    this.assetClass = '',
    this.currency = 'BRL',
    this.sector = '',
    this.price,
    this.changePct,
    this.volume,
    this.trace,
    this.source = 'brapi',
  });

  final MarketTrace? trace;
  final String symbol;
  final String displayTicker;
  final String name;
  final String exchange;
  final String quoteType;
  final String assetClass;
  final String currency;
  final String sector;
  final double? price;
  final double? changePct;
  final double? volume;
  final String source;

  @override
  List<Object?> get props => [
    trace,
    symbol,
    displayTicker,
    name,
    exchange,
    quoteType,
    assetClass,
    currency,
    sector,
    price,
    changePct,
    volume,
    source,
  ];
}

/// Paginated universal catalog response from `GET /api/market/catalog`.
final class MarketCatalogPageEntity extends Equatable {
  const MarketCatalogPageEntity({
    required this.items,
    required this.totalCount,
    this.status,
    this.nextCursor,
    this.unknownCount = 0,
    required this.sectors,
    required this.brapiTokenConfigured,
    required this.fetchedAt,
  });

  final List<MarketSearchItemEntity> items;
  final int totalCount;
  final String? status;
  final String? nextCursor;
  final int unknownCount;
  final List<String> sectors;
  final bool brapiTokenConfigured;
  final DateTime fetchedAt;

  @override
  List<Object?> get props => [
    items,
    totalCount,
    status,
    nextCursor,
    unknownCount,
    sectors,
    brapiTokenConfigured,
    fetchedAt,
  ];
}

enum CorporateEventKind {
  dividend('dividend'),
  jcp('jcp'),
  split('split'),
  bonus('bonus');

  const CorporateEventKind(this.value);
  final String value;

  static CorporateEventKind fromValue(String? raw) {
    return switch ((raw ?? '').toLowerCase()) {
      'jcp' => CorporateEventKind.jcp,
      'split' => CorporateEventKind.split,
      'bonus' => CorporateEventKind.bonus,
      _ => CorporateEventKind.dividend,
    };
  }
}

/// Corporate event (dividend, JCP, split, bonus) aligned 1:1 with `CorporateEvent` in `openapi.yaml`.
final class CorporateEventEntity extends Equatable {
  const CorporateEventEntity({
    required this.id,
    required this.ticker,
    required this.kind,
    required this.exDate,
    required this.currency,
    required this.label,
    required this.source,
    this.paymentDate,
    this.amountPerShare,
    this.numerator,
    this.denominator,
  });

  final String id;
  final String ticker;
  final CorporateEventKind kind;
  final String exDate;
  final String? paymentDate;
  final double? amountPerShare;
  final double? numerator;
  final double? denominator;
  final String currency;
  final String label;
  final String source;

  @override
  List<Object?> get props => [
    id,
    ticker,
    kind,
    exDate,
    paymentDate,
    amountPerShare,
    numerator,
    denominator,
    currency,
    label,
    source,
  ];
}

/// Batch corporate events response from `GET /api/market/events`.
final class CorporateEventsBatchEntity extends Equatable {
  const CorporateEventsBatchEntity({
    required this.eventsByTicker,
    required this.tickersCount,
    required this.totalEvents,
    required this.range,
    required this.brapiTokenConfigured,
    required this.fetchedAt,
  });

  final Map<String, List<CorporateEventEntity>> eventsByTicker;
  final int tickersCount;
  final int totalEvents;
  final String range;
  final bool brapiTokenConfigured;
  final DateTime fetchedAt;

  @override
  List<Object?> get props => [
    eventsByTicker,
    tickersCount,
    totalEvents,
    range,
    brapiTokenConfigured,
    fetchedAt,
  ];
}

/// Asset fundamentals nested in `DynamicAssetProfile` (`GET /api/market/profile/{ticker}`).
final class AssetFundamentalsEntity extends Equatable {
  const AssetFundamentalsEntity({
    this.pl,
    this.pvp,
    this.lpa,
    this.vpa,
    this.valorMercadoBi,
    this.liquidezMediaM,
    this.sessionVolumeUnits,
    this.roePct,
    this.dividendYieldPct,
  });

  final double? pl;
  final double? pvp;
  final double? lpa;
  final double? vpa;
  final double? valorMercadoBi;
  final double? liquidezMediaM, sessionVolumeUnits;
  final double? roePct;
  final double? dividendYieldPct;

  @override
  List<Object?> get props => [
    pl,
    pvp,
    lpa,
    vpa,
    valorMercadoBi,
    liquidezMediaM,
    sessionVolumeUnits,
    roePct,
    dividendYieldPct,
  ];
}

/// De onde veio o DY que a API completou com a leitura do fundo, ou o da coleta
/// vencida da BRAPI. Sem ela, o DY tem a fonte e a data dos demais indicadores.
final class YieldOrigin extends Equatable {
  const YieldOrigin({
    required this.source,
    this.referenceDate,
    this.collectedAt,
    this.stale = false,
  });

  final String source;
  final DateTime? referenceDate, collectedAt;

  /// A leitura tem mais de um dia.
  final bool stale;

  @override
  List<Object?> get props => [source, referenceDate, collectedAt, stale];
}

/// On-demand asset profile aligned 1:1 with `DynamicAssetProfile` in `openapi.yaml`.
final class DynamicAssetProfileEntity extends Equatable {
  const DynamicAssetProfileEntity({
    required this.ticker,
    required this.name,
    required this.assetClass,
    required this.sector,
    required this.exchange,
    required this.currency,
    required this.price,
    this.priceAvailable = true,
    required this.sparkline,
    required this.annualDps5y,
    required this.fundamentals,
    required this.events,
    required this.source,
    required this.brapiEnhanced,
    required this.fetchedAt,
    this.changePct,
    this.fiftyTwoWeekHigh,
    this.fiftyTwoWeekLow,
    this.dy12m,
    this.yieldOrigin,
  });

  final String ticker;
  final String name;
  final String assetClass;
  final String sector;
  final String exchange;
  final String currency;
  final double price;
  final bool priceAvailable;
  final double? changePct;
  final List<double> sparkline;
  final double? fiftyTwoWeekHigh;
  final double? fiftyTwoWeekLow;
  final double? dy12m;

  /// Só quando [dy12m] veio da leitura do fundo.
  final YieldOrigin? yieldOrigin;
  final List<double> annualDps5y;
  final AssetFundamentalsEntity fundamentals;
  final List<CorporateEventEntity> events;
  final String source;
  final bool brapiEnhanced;
  final DateTime fetchedAt;

  @override
  List<Object?> get props => [
    ticker,
    name,
    assetClass,
    sector,
    exchange,
    currency,
    price,
    priceAvailable,
    changePct,
    sparkline,
    fiftyTwoWeekHigh,
    fiftyTwoWeekLow,
    dy12m,
    yieldOrigin,
    annualDps5y,
    fundamentals,
    events,
    source,
    brapiEnhanced,
    fetchedAt,
  ];
}

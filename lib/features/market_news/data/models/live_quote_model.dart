import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/network/json_values.dart';

/// DTO aligned 1:1 with `LiveQuoteEntry` in `openspec/contracts/openapi.yaml`.
final class LiveQuoteModel {
  const LiveQuoteModel({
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

  factory LiveQuoteModel.fromJson(Map<String, dynamic> json) {
    final history = json['sparkline'];
    final points = history is List
        ? history
              .whereType<num>()
              .where((v) => v.isFinite && v > 0)
              .map((v) => v.toDouble())
              .toList(growable: false)
        : const <double>[];
    return LiveQuoteModel(
      sparkline: points.length >= 2 ? points : const [],
      ticker: ((json['ticker'] as String?) ?? '').trim().toUpperCase(),
      price: (json['price'] is num) ? (json['price'] as num).toDouble() : 0.0,
      clock: (json['clock'] as Map?)?.cast<String, dynamic>() ?? const {},
      changePct: (json['changePct'] is num)
          ? (json['changePct'] as num).toDouble()
          : null,
      currency: ((json['currency'] as String?) ?? 'BRL').toUpperCase(),
      source: (json['source'] as String?) ?? 'unknown',
      updatedAt: json['updatedAt'] is String
          ? (DateTime.tryParse(json['updatedAt'] as String)?.toUtc() ??
                DateTime.now().toUtc())
          : DateTime.now().toUtc(),
    );
  }

  LiveQuoteEntity toEntity() => LiveQuoteEntity(
    ticker: ticker,
    price: price,
    changePct: changePct,
    sparkline: sparkline,
    clock: clock,
    currency: currency,
    source: source,
    updatedAt: updatedAt,
  );
}

/// DTO aligned 1:1 with `MarketSearchItem` in `openspec/contracts/openapi.yaml`.
final class MarketSearchItemModel {
  const MarketSearchItemModel({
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

  factory MarketSearchItemModel.fromJson(Map<String, dynamic> json) {
    final symbol = (json['symbol'] as String?) ?? '';
    return MarketSearchItemModel(
      trace: json["trace"] is Map<String, dynamic>
          ? MarketTrace(json["trace"] as Map<String, dynamic>)
          : null,
      symbol: symbol,
      displayTicker: (json['displayTicker'] as String?) ?? symbol,
      name: (json['name'] as String?) ?? symbol,
      exchange: (json['exchange'] as String?) ?? '',
      quoteType: (json['quoteType'] as String?) ?? 'EQUITY',
      assetClass: (json['assetClass'] as String?) ?? '',
      currency: ((json['currency'] as String?) ?? 'BRL').toUpperCase(),
      sector: (json['sector'] as String?) ?? '',
      price: (json['price'] is num) ? (json['price'] as num).toDouble() : null,
      changePct: (json['changePct'] is num)
          ? (json['changePct'] as num).toDouble()
          : null,
      volume: (json['volume'] is num)
          ? (json['volume'] as num).toDouble()
          : null,
      source: (json['source'] as String?) ?? 'brapi',
    );
  }

  MarketSearchItemEntity toEntity() => MarketSearchItemEntity(
    trace: trace,
    symbol: symbol,
    displayTicker: displayTicker,
    name: name,
    exchange: exchange,
    quoteType: quoteType,
    assetClass: assetClass,
    currency: currency,
    sector: sector,
    price: price,
    changePct: changePct,
    volume: volume,
    source: source,
  );
}

/// DTO aligned 1:1 with `GET /api/market/catalog` response in `openapi.yaml`.
final class MarketCatalogPageModel {
  const MarketCatalogPageModel({
    required this.items,
    required this.totalCount,
    this.status,
    this.nextCursor,
    this.unknownCount = 0,
    required this.sectors,
    required this.brapiTokenConfigured,
    required this.fetchedAt,
  });

  final List<MarketSearchItemModel> items;
  final int totalCount;
  final String? status;
  final String? nextCursor;
  final int unknownCount;
  final List<String> sectors;
  final bool brapiTokenConfigured;
  final DateTime fetchedAt;

  factory MarketCatalogPageModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(MarketSearchItemModel.fromJson)
        .toList(growable: false);
    final rawSectors = json['sectors'] as List<dynamic>? ?? const [];
    return MarketCatalogPageModel(
      items: items,
      status: json['status'] as String?,
      nextCursor: json['nextCursor'] as String?,
      unknownCount: (json['unknownCount'] as num?)?.toInt() ?? 0,
      totalCount: (json['totalCount'] is num)
          ? (json['totalCount'] as num).toInt()
          : items.length,
      sectors: rawSectors.map((e) => e.toString()).toList(growable: false),
      brapiTokenConfigured: (json['brapiTokenConfigured'] as bool?) ?? false,
      fetchedAt: json['fetchedAt'] is String
          ? (DateTime.tryParse(json['fetchedAt'] as String)?.toUtc() ??
                DateTime.now().toUtc())
          : DateTime.now().toUtc(),
    );
  }

  MarketCatalogPageEntity toEntity() => MarketCatalogPageEntity(
    items: items.map((e) => e.toEntity()).toList(growable: false),
    totalCount: totalCount,
    status: status,
    nextCursor: nextCursor,
    unknownCount: unknownCount,
    sectors: sectors,
    brapiTokenConfigured: brapiTokenConfigured,
    fetchedAt: fetchedAt,
  );
}

/// DTO aligned 1:1 with `CorporateEvent` in `openapi.yaml`.
final class CorporateEventModel {
  const CorporateEventModel({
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
  final String kind;
  final String exDate;
  final String? paymentDate;
  final double? amountPerShare;
  final double? numerator;
  final double? denominator;
  final String currency;
  final String label;
  final String source;

  factory CorporateEventModel.fromJson(Map<String, dynamic> json) {
    return CorporateEventModel(
      id: (json['id'] ?? '').toString(),
      ticker: ((json['ticker'] as String?) ?? '').trim().toUpperCase(),
      kind: (json['kind'] as String?) ?? 'dividend',
      exDate: (json['exDate'] as String?) ?? '',
      paymentDate: json['paymentDate']?.toString(),
      amountPerShare: (json['amountPerShare'] is num)
          ? (json['amountPerShare'] as num).toDouble()
          : null,
      numerator: (json['numerator'] is num)
          ? (json['numerator'] as num).toDouble()
          : null,
      denominator: (json['denominator'] is num)
          ? (json['denominator'] as num).toDouble()
          : null,
      currency: ((json['currency'] as String?) ?? 'BRL').toUpperCase(),
      label: (json['label'] as String?) ?? '',
      source: (json['source'] as String?) ?? 'yahoo',
    );
  }

  CorporateEventEntity toEntity() => CorporateEventEntity(
    id: id,
    ticker: ticker,
    kind: CorporateEventKind.fromValue(kind),
    exDate: exDate,
    paymentDate: paymentDate,
    amountPerShare: amountPerShare,
    numerator: numerator,
    denominator: denominator,
    currency: currency,
    label: label,
    source: source,
  );
}

/// DTO aligned 1:1 with `GET /api/market/events` response in `openapi.yaml`.
final class CorporateEventsBatchModel {
  const CorporateEventsBatchModel({
    required this.eventsByTicker,
    required this.tickersCount,
    required this.totalEvents,
    required this.range,
    required this.brapiTokenConfigured,
    required this.fetchedAt,
  });

  final Map<String, List<CorporateEventModel>> eventsByTicker;
  final int tickersCount;
  final int totalEvents;
  final String range;
  final bool brapiTokenConfigured;
  final DateTime fetchedAt;

  factory CorporateEventsBatchModel.fromJson(Map<String, dynamic> json) {
    final rawMap = json['eventsByTicker'] as Map<String, dynamic>? ?? const {};
    final parsed = <String, List<CorporateEventModel>>{};
    var counted = 0;

    for (final entry in rawMap.entries) {
      if (entry.value is List<dynamic>) {
        final list = (entry.value as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .map(CorporateEventModel.fromJson)
            .toList(growable: false);
        parsed[entry.key.toUpperCase()] = list;
        counted += list.length;
      }
    }

    return CorporateEventsBatchModel(
      eventsByTicker: parsed,
      tickersCount: (json['tickersCount'] is num)
          ? (json['tickersCount'] as num).toInt()
          : parsed.length,
      totalEvents: (json['totalEvents'] is num)
          ? (json['totalEvents'] as num).toInt()
          : counted,
      range: (json['range'] as String?) ?? '5y',
      brapiTokenConfigured: (json['brapiTokenConfigured'] as bool?) ?? false,
      fetchedAt: json['fetchedAt'] is String
          ? (DateTime.tryParse(json['fetchedAt'] as String)?.toUtc() ??
                DateTime.now().toUtc())
          : DateTime.now().toUtc(),
    );
  }

  CorporateEventsBatchEntity toEntity() => CorporateEventsBatchEntity(
    eventsByTicker: {
      for (final entry in eventsByTicker.entries)
        entry.key: entry.value.map((e) => e.toEntity()).toList(growable: false),
    },
    tickersCount: tickersCount,
    totalEvents: totalEvents,
    range: range,
    brapiTokenConfigured: brapiTokenConfigured,
    fetchedAt: fetchedAt,
  );
}

/// DTO aligned 1:1 with `DynamicAssetProfile` in `openapi.yaml`.
final class DynamicAssetProfileModel {
  const DynamicAssetProfileModel({required this.entity});

  final DynamicAssetProfileEntity entity;

  factory DynamicAssetProfileModel.fromJson(Map<String, dynamic> json) {
    final rawFundamentals =
        json['fundamentals'] as Map<String, dynamic>? ?? const {};
    final rawSparkline = json['sparkline'] as List<dynamic>? ?? const [];
    final rawAnnualDps = json['annualDps5y'] as List<dynamic>? ?? const [];
    final rawEvents = json['events'] as List<dynamic>? ?? const [];

    double? toDouble(dynamic v) => v is num ? v.toDouble() : null;

    return DynamicAssetProfileModel(
      entity: DynamicAssetProfileEntity(
        ticker: ((json['ticker'] as String?) ?? '').trim().toUpperCase(),
        name: (json['name'] as String?) ?? '',
        assetClass: (json['assetClass'] as String?) ?? '',
        sector: (json['sector'] as String?) ?? '',
        exchange: (json['exchange'] as String?) ?? '',
        currency: ((json['currency'] as String?) ?? 'BRL').toUpperCase(),
        price: toDouble(json['price']) ?? 0.0,
        priceAvailable: toDouble(json['price']) != null,
        changePct: toDouble(json['changePct']),
        sparkline: rawSparkline
            .whereType<num>()
            .map((e) => e.toDouble())
            .toList(growable: false),
        fiftyTwoWeekHigh: toDouble(json['fiftyTwoWeekHigh']),
        fiftyTwoWeekLow: toDouble(json['fiftyTwoWeekLow']),
        dy12m: toDouble(json['dy12m']),
        yieldOrigin: yieldOriginFromJson(json['dividendYieldOrigin']),
        annualDps5y: rawAnnualDps
            .whereType<num>()
            .map((e) => e.toDouble())
            .toList(growable: false),
        fundamentals: AssetFundamentalsEntity(
          pl: toDouble(rawFundamentals['pl']),
          pvp: toDouble(rawFundamentals['pvp']),
          lpa: toDouble(rawFundamentals['lpa']),
          vpa: toDouble(rawFundamentals['vpa']),
          valorMercadoBi: toDouble(rawFundamentals['valorMercadoBi']),
          liquidezMediaM: rawFundamentals.containsKey('sessionVolumeUnits')
              ? toDouble(rawFundamentals['liquidezMediaM'])
              : null,
          sessionVolumeUnits: toDouble(rawFundamentals['sessionVolumeUnits']),
          roePct: toDouble(rawFundamentals['roePct']),
          dividendYieldPct: toDouble(rawFundamentals['dividendYieldPct']),
        ),
        events: rawEvents
            .whereType<Map<String, dynamic>>()
            .map((e) => CorporateEventModel.fromJson(e).toEntity())
            .toList(growable: false),
        source: (json['source'] as String?) ?? 'yahoo',
        brapiEnhanced: (json['brapiEnhanced'] as bool?) ?? false,
        fetchedAt: json['fetchedAt'] is String
            ? (DateTime.tryParse(json['fetchedAt'] as String)?.toUtc() ??
                  DateTime.now().toUtc())
            : DateTime.now().toUtc(),
      ),
    );
  }
}

/// `IndicatorOrigin` do `openapi.yaml`, nos indicadores e no perfil.
YieldOrigin? yieldOriginFromJson(Object? raw) {
  final json = jsonMap(raw);
  final source = jsonText(json['source']);
  return source == null
      ? null
      : YieldOrigin(
          source: source,
          referenceDate: jsonDate(json['referenceDate']),
          collectedAt: jsonDate(json['collectedAt']),
          stale: json['stale'] == true,
        );
}

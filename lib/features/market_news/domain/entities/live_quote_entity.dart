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
  });

  final String ticker;
  final double price;
  final double? changePct;
  final String currency;
  final String source;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
        ticker,
        price,
        changePct,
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
    this.source = 'brapi',
  });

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
    required this.sectors,
    required this.brapiTokenConfigured,
    required this.fetchedAt,
  });

  final List<MarketSearchItemEntity> items;
  final int totalCount;
  final List<String> sectors;
  final bool brapiTokenConfigured;
  final DateTime fetchedAt;

  @override
  List<Object?> get props => [
        items,
        totalCount,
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
    this.roePct,
    this.dividendYieldPct,
  });

  final double? pl;
  final double? pvp;
  final double? lpa;
  final double? vpa;
  final double? valorMercadoBi;
  final double? liquidezMediaM;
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
        roePct,
        dividendYieldPct,
      ];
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
  });

  final String ticker;
  final String name;
  final String assetClass;
  final String sector;
  final String exchange;
  final String currency;
  final double price;
  final double? changePct;
  final List<double> sparkline;
  final double? fiftyTwoWeekHigh;
  final double? fiftyTwoWeekLow;
  final double? dy12m;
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
        changePct,
        sparkline,
        fiftyTwoWeekHigh,
        fiftyTwoWeekLow,
        dy12m,
        annualDps5y,
        fundamentals,
        events,
        source,
        brapiEnhanced,
        fetchedAt,
      ];
}

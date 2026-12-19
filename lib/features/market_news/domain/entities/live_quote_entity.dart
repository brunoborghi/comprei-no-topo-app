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
  });

  final String symbol;
  final String displayTicker;
  final String name;
  final String exchange;
  final String quoteType;

  @override
  List<Object?> get props => [symbol, displayTicker, name, exchange, quoteType];
}

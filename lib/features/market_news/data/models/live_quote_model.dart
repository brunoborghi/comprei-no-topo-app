import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';

/// DTO aligned 1:1 with `LiveQuoteEntry` in `openspec/contracts/openapi.yaml`.
final class LiveQuoteModel {
  const LiveQuoteModel({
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

  factory LiveQuoteModel.fromJson(Map<String, dynamic> json) {
    return LiveQuoteModel(
      ticker: ((json['ticker'] as String?) ?? '').trim().toUpperCase(),
      price: (json['price'] is num) ? (json['price'] as num).toDouble() : 0.0,
      changePct: (json['changePct'] is num)
          ? (json['changePct'] as num).toDouble()
          : null,
      currency: ((json['currency'] as String?) ?? 'BRL').toUpperCase(),
      source: (json['source'] as String?) ?? 'yahoo',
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
  });

  final String symbol;
  final String displayTicker;
  final String name;
  final String exchange;
  final String quoteType;

  factory MarketSearchItemModel.fromJson(Map<String, dynamic> json) {
    final symbol = (json['symbol'] as String?) ?? '';
    return MarketSearchItemModel(
      symbol: symbol,
      displayTicker: (json['displayTicker'] as String?) ?? symbol,
      name: (json['name'] as String?) ?? symbol,
      exchange: (json['exchange'] as String?) ?? '',
      quoteType: (json['quoteType'] as String?) ?? 'EQUITY',
    );
  }

  MarketSearchItemEntity toEntity() => MarketSearchItemEntity(
        symbol: symbol,
        displayTicker: displayTicker,
        name: name,
        exchange: exchange,
        quoteType: quoteType,
      );
}

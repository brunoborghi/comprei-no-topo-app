import 'package:equatable/equatable.dart';

final class CandleBarEntity extends Equatable {
  const CandleBarEntity({
    required this.time,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  final int time;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;

  @override
  List<Object?> get props => [time, open, high, low, close, volume];
}

final class CandleSeriesEntity extends Equatable {
  const CandleSeriesEntity({
    required this.symbol,
    required this.resolvedSymbol,
    required this.name,
    required this.exchange,
    required this.currency,
    required this.range,
    required this.interval,
    required this.isIntraday,
    required this.bars,
    required this.fetchedAt,
    this.regularMarketPrice,
    this.previousClose,
    this.changePct,
    this.dayHigh,
    this.dayLow,
  });

  final String symbol;
  final String resolvedSymbol;
  final String name;
  final String exchange;
  final String currency;
  final double? regularMarketPrice;
  final double? previousClose;
  final double? changePct;
  final double? dayHigh;
  final double? dayLow;
  final String range;
  final String interval;
  final bool isIntraday;
  final List<CandleBarEntity> bars;
  final DateTime fetchedAt;

  @override
  List<Object?> get props => [
        symbol,
        resolvedSymbol,
        name,
        exchange,
        currency,
        regularMarketPrice,
        previousClose,
        changePct,
        dayHigh,
        dayLow,
        range,
        interval,
        isIntraday,
        bars,
        fetchedAt,
      ];
}

final class NewsItemEntity extends Equatable {
  const NewsItemEntity({
    required this.id,
    required this.title,
    required this.publisher,
    required this.link,
    required this.publishedAt,
    required this.category,
    required this.relatedTickers,
    required this.source,
  });

  final String id;
  final String title;
  final String publisher;
  final String link;
  final DateTime publishedAt;
  final String category;
  final List<String> relatedTickers;
  final String source;

  @override
  List<Object?> get props => [
        id,
        title,
        publisher,
        link,
        publishedAt,
        category,
        relatedTickers,
        source,
      ];
}

final class FocusIndicatorEntity extends Equatable {
  const FocusIndicatorEntity({
    required this.name,
    required this.unit,
    required this.value2026,
    required this.value2027,
    required this.trend4Weeks,
  });

  final String name;
  final String unit;
  final double value2026;
  final double value2027;
  final List<double> trend4Weeks;

  @override
  List<Object?> get props => [name, unit, value2026, value2027, trend4Weeks];
}

final class MarketEventEntity extends Equatable {
  const MarketEventEntity({
    required this.id,
    required this.date,
    required this.title,
    required this.category,
    this.ticker,
  });

  final String id;
  final String date;
  final String title;

  /// `Balanços`, `Copom`, `Fed`, `Datas-Com`
  final String category;
  final String? ticker;

  @override
  List<Object?> get props => [id, date, title, category, ticker];
}

/// Enum aligned 1:1 with `AlertRuleType` in `openspec/contracts/firestore-contract.json`.
enum AlertRuleType {
  belowPrice('below_price', 'Preço abaixo de'),
  abovePrice('above_price', 'Preço acima de'),
  belowBazin('below_bazin', 'Abaixo do Preço Bazin'),
  belowGraham('below_graham', 'Abaixo do Preço Graham'),
  pvpBelow('pvp_below', 'P/VP abaixo de');

  const AlertRuleType(this.contractValue, this.label);
  final String contractValue;
  final String label;

  static AlertRuleType fromContract(String? raw) {
    return values.firstWhere(
      (e) => e.contractValue == raw,
      orElse: () => AlertRuleType.belowPrice,
    );
  }
}

/// Domain entity for `/users/{userId}/priceAlerts/{alertId}`.
final class PriceAlertEntity extends Equatable {
  const PriceAlertEntity({
    required this.id,
    required this.ownerId,
    required this.ticker,
    required this.ruleType,
    required this.targetValue,
    required this.note,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String ticker;
  final AlertRuleType ruleType;
  final double targetValue;
  final String note;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;

  PriceAlertEntity copyWith({
    String? id,
    String? ownerId,
    String? ticker,
    AlertRuleType? ruleType,
    double? targetValue,
    String? note,
    bool? active,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PriceAlertEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      ticker: ticker ?? this.ticker,
      ruleType: ruleType ?? this.ruleType,
      targetValue: targetValue ?? this.targetValue,
      note: note ?? this.note,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        ownerId,
        ticker,
        ruleType,
        targetValue,
        note,
        active,
        createdAt,
        updatedAt,
      ];
}

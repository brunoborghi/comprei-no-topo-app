import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/network/json_values.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';

/// DTOs aligned 1:1 with `CandleResponse`, `NewsItem` in `openapi.yaml`
/// and `priceAlerts` in `firestore-contract.json`.
final class CandleSeriesModel {
  const CandleSeriesModel({required this.entity});

  final CandleSeriesEntity entity;

  factory CandleSeriesModel.fromJson(Map<String, dynamic> json) {
    final rawBars = json['bars'] as List<dynamic>? ?? const [];
    final bars = rawBars
        .whereType<Map<String, dynamic>>()
        .map((b) {
          return CandleBarEntity(
            time: (b['time'] is num) ? (b['time'] as num).toInt() : 0,
            open: (b['open'] is num) ? (b['open'] as num).toDouble() : 0.0,
            high: (b['high'] is num) ? (b['high'] as num).toDouble() : 0.0,
            low: (b['low'] is num) ? (b['low'] as num).toDouble() : 0.0,
            close: (b['close'] is num) ? (b['close'] as num).toDouble() : 0.0,
            volume: (b['volume'] is num)
                ? (b['volume'] as num).toDouble()
                : 0.0,
          );
        })
        .toList(growable: false);

    return CandleSeriesModel(
      entity: CandleSeriesEntity(
        symbol: (json['symbol'] as String?) ?? '',
        resolvedSymbol:
            (json['resolvedSymbol'] as String?) ??
            ((json['symbol'] as String?) ?? ''),
        name: (json['name'] as String?) ?? ((json['symbol'] as String?) ?? ''),
        exchange: (json['exchange'] as String?) ?? '',
        currency: (json['currency'] as String?) ?? 'BRL',
        clock: (json['clock'] as Map?)?.cast<String, dynamic>() ?? const {},
        seriesChangePct: (json['seriesChangePct'] as num?)?.toDouble(),
        regularMarketPrice: json['regularMarketPrice'] is num
            ? (json['regularMarketPrice'] as num).toDouble()
            : null,
        previousClose: json['previousClose'] is num
            ? (json['previousClose'] as num).toDouble()
            : null,
        changePct: json['changePct'] is num
            ? (json['changePct'] as num).toDouble()
            : null,
        dayHigh: json['dayHigh'] is num
            ? (json['dayHigh'] as num).toDouble()
            : null,
        dayLow: json['dayLow'] is num
            ? (json['dayLow'] as num).toDouble()
            : null,
        range: (json['range'] as String?) ?? '6mo',
        interval: (json['interval'] as String?) ?? '1d',
        isIntraday: (json['isIntraday'] as bool?) ?? false,
        bars: bars,
        fetchedAt: json['fetchedAt'] is String
            ? (DateTime.tryParse(json['fetchedAt'] as String)?.toUtc() ??
                  DateTime.now().toUtc())
            : DateTime.now().toUtc(),
      ),
    );
  }
}

final class NewsItemModel {
  const NewsItemModel({required this.entity});

  final NewsItemEntity entity;

  factory NewsItemModel.fromJson(Map<String, dynamic> json) {
    final related = (json['relatedTickers'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toList(growable: false);

    return NewsItemModel(
      entity: NewsItemEntity(
        id: (json['id'] as String?) ?? 'news_${json['title'].hashCode}',
        title: (json['title'] as String?) ?? '',
        publisher: (json['publisher'] as String?) ?? 'Mercado',
        language: json['language'] as String?,
        collectedAt: DateTime.tryParse(json['collectedAt']?.toString() ?? '')
            ?.toUtc(),
        link: (json['canonicalUrl'] ?? json['link'])?.toString() ?? '',
        publishedAt: DateTime.tryParse(json['publishedAt']?.toString() ?? '')
            ?.toUtc(),
        category: (json['category'] as String?) ?? 'Macro',
        relatedTickers: related,
        source: (json['source'] as String?) ?? 'local',
        insight: _insight(json),
      ),
    );
  }

  /// Os campos da versão 3. Sem nenhum, nulo.
  static NewsInsight? _insight(Map<String, dynamic> json) {
    final sentiment = jsonMap(json['sentiment']);
    final tone = NewsTone.values.asNameMap()[sentiment['label']];
    final importance = jsonCount(json['importance']);
    final insight = NewsInsight(
      eventType: NewsEventType.values
          .where((type) => type.wire == json['eventType'])
          .firstOrNull,
      sentiment: tone == null
          ? null
          : NewsSentiment(tone, score: jsonNumber(sentiment['score'])),
      importance: importance != null && importance >= 1 && importance <= 5
          ? importance
          : null,
      summary: jsonText(json['summary']),
      keyPoints: jsonTexts(json['keyPoints']),
      sources: [
        for (final row in jsonRows(json['sources']))
          if (jsonText(row['name']) case final name?)
            NewsSource(
              name,
              url: jsonText(row['url']),
              publishedAt: jsonDate(row['publishedAt'])?.toUtc(),
            ),
      ],
      generated: json['generated'] == true,
    );
    return insight == const NewsInsight() ? null : insight;
  }
}

final class PriceAlertModel {
  const PriceAlertModel({required this.entity});

  final PriceAlertEntity entity;

  factory PriceAlertModel.fromFirestore(
    Map<String, dynamic> map, {
    required String documentId,
  }) {
    return PriceAlertModel._fromMap(map, id: documentId);
  }

  factory PriceAlertModel.fromJson(Map<String, dynamic> map) {
    return PriceAlertModel._fromMap(map, id: (map['id'] as String?) ?? 'alert');
  }

  factory PriceAlertModel._fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    return PriceAlertModel(
      entity: PriceAlertEntity(
        id: id,
        ownerId: _clamp((map['ownerId'] as String?) ?? 'guest', 128),
        ticker: _clamp(((map['ticker'] as String?) ?? '').toUpperCase(), 24),
        ruleType: AlertRuleType.fromContract(map['ruleType'] as String?),
        targetValue: map['targetValue'] is num
            ? (map['targetValue'] as num).toDouble()
            : 0.0,
        note: _clamp((map['note'] as String?) ?? '', 200),
        active: map['active'] is bool ? map['active'] as bool : true,
        createdAt: _parseDate(map['createdAt']),
        updatedAt: _parseDate(map['updatedAt']),
        lastFiredAt: map['lastFiredAt'] == null
            ? null
            : _parseDate(map['lastFiredAt']),
        firedValue: jsonNumber(map['firedValue']),
      ),
    );
  }

  /// Sem os campos de disparo: são do servidor, e as regras os recusam aqui.
  Map<String, dynamic> toFirestore({required bool isCreate}) {
    return <String, dynamic>{
      'ownerId': _clamp(entity.ownerId, 128),
      'ticker': _clamp(entity.ticker.toUpperCase(), 24),
      'ruleType': entity.ruleType.contractValue,
      'targetValue': entity.targetValue,
      'note': _clamp(entity.note, 200),
      'active': entity.active,
      if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': entity.id,
    'ownerId': entity.ownerId,
    'ticker': entity.ticker,
    'ruleType': entity.ruleType.contractValue,
    'targetValue': entity.targetValue,
    'note': entity.note,
    'active': entity.active,
    'createdAt': entity.createdAt.toIso8601String(),
    'updatedAt': entity.updatedAt.toIso8601String(),
  };

  static String _clamp(String raw, int max) {
    final t = raw.trim();
    return t.length > max ? t.substring(0, max) : t;
  }

  static DateTime _parseDate(Object? raw) {
    if (raw is Timestamp) return raw.toDate().toUtc();
    if (raw is DateTime) return raw.toUtc();
    if (raw is String) {
      return DateTime.tryParse(raw)?.toUtc() ?? DateTime.now().toUtc();
    }
    return DateTime.now().toUtc();
  }
}

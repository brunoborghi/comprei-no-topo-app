import 'package:comprei_no_topo_app/features/market_news/data/models/live_quote_model.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

final class MarketQuotesRemoteResponse {
  const MarketQuotesRemoteResponse({
    required this.quotes,
    required this.liveCount,
    required this.requestedCount,
    required this.fetchedAt,
  });

  final Map<String, LiveQuoteModel> quotes;
  final int liveCount;
  final int requestedCount;
  final DateTime fetchedAt;
}

abstract interface class MarketRemoteDataSource {
  Future<MarketQuotesRemoteResponse> fetchQuotes(
    List<String> tickers, {
    CancelToken? cancelToken,
  });

  Future<List<MarketSearchItemModel>> searchSymbols(
    String query, {
    CancelToken? cancelToken,
  });
}

@LazySingleton(as: MarketRemoteDataSource)
class MarketRemoteDataSourceImpl implements MarketRemoteDataSource {
  MarketRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<MarketQuotesRemoteResponse> fetchQuotes(
    List<String> tickers, {
    CancelToken? cancelToken,
  }) async {
    final cleaned = tickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .take(35)
        .toList(growable: false);

    if (cleaned.isEmpty) {
      return MarketQuotesRemoteResponse(
        quotes: const {},
        liveCount: 0,
        requestedCount: 0,
        fetchedAt: DateTime.now().toUtc(),
      );
    }

    final response = await _dio.get<Map<String, dynamic>>(
      '/api/market/quotes',
      queryParameters: {'tickers': cleaned.join(',')},
      cancelToken: cancelToken,
    );

    final data = response.data ?? const <String, dynamic>{};
    final rawQuotes = data['quotes'] as Map<String, dynamic>? ?? const {};
    final parsedQuotes = <String, LiveQuoteModel>{};

    for (final entry in rawQuotes.entries) {
      if (entry.value is Map<String, dynamic>) {
        final model = LiveQuoteModel.fromJson(
          entry.value as Map<String, dynamic>,
        );
        final key =
            model.ticker.isNotEmpty ? model.ticker : entry.key.toUpperCase();
        parsedQuotes[key] = model;
      }
    }

    return MarketQuotesRemoteResponse(
      quotes: parsedQuotes,
      liveCount: (data['liveCount'] is num)
          ? (data['liveCount'] as num).toInt()
          : parsedQuotes.length,
      requestedCount: (data['requestedCount'] is num)
          ? (data['requestedCount'] as num).toInt()
          : cleaned.length,
      fetchedAt: data['fetchedAt'] is String
          ? (DateTime.tryParse(data['fetchedAt'] as String)?.toUtc() ??
              DateTime.now().toUtc())
          : DateTime.now().toUtc(),
    );
  }

  @override
  Future<List<MarketSearchItemModel>> searchSymbols(
    String query, {
    CancelToken? cancelToken,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final response = await _dio.get<Map<String, dynamic>>(
      '/api/market/search',
      queryParameters: {'q': trimmed},
      cancelToken: cancelToken,
    );

    final data = response.data ?? const <String, dynamic>{};
    final items = data['items'] as List<dynamic>? ?? const [];

    return items
        .whereType<Map<String, dynamic>>()
        .map(MarketSearchItemModel.fromJson)
        .take(8)
        .toList(growable: false);
  }
}

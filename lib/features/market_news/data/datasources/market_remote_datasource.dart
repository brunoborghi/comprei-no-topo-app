import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/market_news/data/models/dados_de_mercado_models.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/live_quote_model.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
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
    String? market,
    CancelToken? cancelToken,
  });

  Future<MarketCatalogPageModel> fetchCatalog({
    String market = 'todos',
    String? search,
    String? sector,
    int limit = 40,
    int page = 1,
    String? cursor,
    CancelToken? cancelToken,
  });

  Future<DynamicAssetProfileModel> fetchAssetProfile(
    String ticker, {
    CancelToken? cancelToken,
  });

  Future<CorporateEventsBatchModel> fetchCorporateEvents(
    List<String> tickers, {
    String range = '5y',
    CancelToken? cancelToken,
  });

  Future<MacroSnapshotEntity> getMacroSnapshot({CancelToken? cancelToken});

  Future<TreasurySnapshotEntity> getTreasurySnapshot({
    CancelToken? cancelToken,
  });

  Future<InvestorFlowEntity> getInvestorFlow(
    String range, {
    CancelToken? cancelToken,
  });

  Future<CvmFinancialsEntity?> getCvmFinancials(
    String ticker, {
    CancelToken? cancelToken,
  });

  Future<DumpStatusSummaryEntity> getDumpStatus({CancelToken? cancelToken});

  Future<DumpIngestResultEntity> uploadDumpBytes({
    required String fileName,
    required Uint8List bytes,
    String? datasetType,
    CancelToken? cancelToken,
  });

  Future<bool> refreshAdminSnapshots({CancelToken? cancelToken});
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
        .toList(growable: false);

    if (cleaned.length > 35) {
      final quotes = <String, LiveQuoteModel>{};
      DateTime? fetched;
      for (var i = 0; i < cleaned.length; i += 35) {
        final batch = await fetchQuotes(
          cleaned.skip(i).take(35).toList(),
          cancelToken: cancelToken,
        );
        quotes.addAll(batch.quotes);
        fetched = batch.fetchedAt;
      }
      return MarketQuotesRemoteResponse(
        quotes: quotes,
        liveCount: quotes.length,
        requestedCount: cleaned.length,
        fetchedAt: fetched!,
      );
    }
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
        final key = model.ticker.isNotEmpty
            ? model.ticker
            : entry.key.toUpperCase();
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
    String? market,
    CancelToken? cancelToken,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final response = await _dio.get<Map<String, dynamic>>(
      '/api/market/search',
      queryParameters: {
        'q': trimmed,
        if (market != null && market.trim().isNotEmpty) 'market': market.trim(),
      },
      cancelToken: cancelToken,
    );

    final data = response.data ?? const <String, dynamic>{};
    final items = data['items'] as List<dynamic>? ?? const [];

    return items
        .whereType<Map<String, dynamic>>()
        .map(MarketSearchItemModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<MarketCatalogPageModel> fetchCatalog({
    String market = 'todos',
    String? search,
    String? sector,
    int limit = 40,
    int page = 1,
    String? cursor,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/market/catalog',
      queryParameters: {
        'market': market,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (sector != null && sector.trim().isNotEmpty) 'sector': sector.trim(),
        'limit': limit.clamp(1, 60),
        'page': page.clamp(1, 251),
        'cursor': ?cursor,
      },
      cancelToken: cancelToken,
    );

    return MarketCatalogPageModel.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  @override
  Future<DynamicAssetProfileModel> fetchAssetProfile(
    String ticker, {
    CancelToken? cancelToken,
  }) async {
    final normalized = ticker.trim().toUpperCase();
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/market/profile/${Uri.encodeComponent(normalized)}',
      cancelToken: cancelToken,
    );

    return DynamicAssetProfileModel.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  @override
  Future<CorporateEventsBatchModel> fetchCorporateEvents(
    List<String> tickers, {
    String range = '5y',
    CancelToken? cancelToken,
  }) async {
    final cleaned = tickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .take(35)
        .toList(growable: false);

    if (cleaned.isEmpty) {
      return CorporateEventsBatchModel(
        eventsByTicker: const {},
        tickersCount: 0,
        totalEvents: 0,
        range: range,
        brapiTokenConfigured: false,
        fetchedAt: DateTime.now().toUtc(),
      );
    }

    final response = await _dio.get<Map<String, dynamic>>(
      '/api/market/events',
      queryParameters: {'tickers': cleaned.join(','), 'range': range},
      cancelToken: cancelToken,
    );

    return CorporateEventsBatchModel.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  @override
  Future<MacroSnapshotEntity> getMacroSnapshot({
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/market/macro',
      cancelToken: cancelToken,
    );
    return MacroSnapshotModel.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  @override
  Future<TreasurySnapshotEntity> getTreasurySnapshot({
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/market/treasury',
      cancelToken: cancelToken,
    );
    return TreasurySnapshotModel.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  @override
  Future<InvestorFlowEntity> getInvestorFlow(
    String range, {
    CancelToken? cancelToken,
  }) async {
    final normalizedRange = (range == '30d' || range == '12m' || range == '5y')
        ? range
        : '30d';
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/market/investor-flow',
      queryParameters: {'range': normalizedRange},
      cancelToken: cancelToken,
    );
    return InvestorFlowModel.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  @override
  Future<CvmFinancialsEntity?> getCvmFinancials(
    String ticker, {
    CancelToken? cancelToken,
  }) async {
    final clean = ticker.trim().toUpperCase().replaceAll(RegExp(r'\.SA$'), '');
    if (clean.isEmpty) return null;
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/market/financials/${Uri.encodeComponent(clean)}',
        cancelToken: cancelToken,
      );
      if (response.statusCode == 404 || response.data == null) return null;
      return CvmFinancialsModel.fromJson(response.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<DumpStatusSummaryEntity> getDumpStatus({
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/market/dumps/status',
      cancelToken: cancelToken,
    );
    return DumpStatusSummaryModel.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  @override
  Future<DumpIngestResultEntity> uploadDumpBytes({
    required String fileName,
    required Uint8List bytes,
    String? datasetType,
    CancelToken? cancelToken,
  }) async {
    final headers = <String, dynamic>{
      'Content-Type': 'application/octet-stream',
      'x-file-name': fileName,
      if (datasetType != null && datasetType.trim().isNotEmpty)
        'x-dataset-type': datasetType.trim(),
    };

    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/admin/market/dumps/ingest',
      data: Stream<List<int>>.fromIterable([bytes]),
      options: Options(
        headers: headers,
        contentType: 'application/octet-stream',
        sendTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
      cancelToken: cancelToken,
    );

    return DumpIngestResultModel.fromJson(
      response.data ?? const <String, dynamic>{},
      fallbackFileName: fileName,
      fallbackDatasetType: datasetType,
    );
  }

  @override
  Future<bool> refreshAdminSnapshots({CancelToken? cancelToken}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/admin/market/snapshots/refresh',
      cancelToken: cancelToken,
    );
    return response.data?['refreshed'] == true;
  }
}

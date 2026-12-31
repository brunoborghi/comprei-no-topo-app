import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/network/json_values.dart';
import 'package:comprei_no_topo_app/core/network/reading_response.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_reads.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/dados_de_mercado_models.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/follow_up_readings_models.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/fundamentals_readings_models.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/live_quote_model.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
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

  Future<Reading<CvmFinancialsEntity>> getFinancials(
    String ticker,
    StatementPeriod period, {
    CancelToken? cancelToken,
  });

  Future<Reading<CompanyOwnership>> getOwnership(
    String ticker, {
    CancelToken? cancelToken,
  });

  Future<Reading<OptionsOverview>> getOptions(
    String ticker, {
    CancelToken? cancelToken,
  });

  Future<Reading<OptionChain>> getOptionChain(
    String ticker,
    DateTime expiration, {
    OptionSide? side,
    CancelToken? cancelToken,
  });

  Future<Reading<FiiInsight>> getFiiInsight(
    String ticker, {
    CancelToken? cancelToken,
  });

  Future<Reading<ScreenerPage>> searchScreener(
    ScreenerQuery query, {
    CancelToken? cancelToken,
  });

  Future<Reading<TickerFundamentals>> getTickerFundamentals(
    String ticker, {
    CancelToken? cancelToken,
  });

  Future<Reading<List<PositionFundamentals>>> getPortfolioFundamentals(
    String ownerId, {
    CancelToken? cancelToken,
  });
}

@LazySingleton(as: MarketRemoteDataSource)
class MarketRemoteDataSourceImpl implements MarketRemoteDataSource {
  MarketRemoteDataSourceImpl(this._dio);

  final Dio _dio;
  late final _reads = MarketReads(_dio);

  /// A API aceita até 105 cotações por pedido.
  static const _quoteBatch = 100;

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

    if (cleaned.length > _quoteBatch) {
      final generation = _reads.generation;
      final quotes = <String, LiveQuoteModel>{};
      DateTime? fetched;
      for (var i = 0; i < cleaned.length; i += _quoteBatch) {
        _reads.checkSession(generation, '/api/market/quotes');
        final batch = await fetchQuotes(
          cleaned.skip(i).take(_quoteBatch).toList(),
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

    final response = await _reads.get('/api/market/quotes', {
      'tickers': cleaned.join(','),
    }, cancelToken: cancelToken);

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

    final response = await _reads.get('/api/market/search', {
      'q': trimmed,
      if (market != null && market.trim().isNotEmpty) 'market': market.trim(),
    }, cancelToken: cancelToken);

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
    final response = await _reads.get(
      '/api/market/catalog',
      {
        'market': market,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (sector != null && sector.trim().isNotEmpty) 'sector': sector.trim(),
        'limit': limit.clamp(1, 60),
        'page': page.clamp(1, 251),
        'cursor': ?cursor,
      },
      keep: MarketKeep.profile,
      retry: true,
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
    final response = await _reads.get(
      '/api/market/profile/${Uri.encodeComponent(normalized)}',
      const {},
      keep: MarketKeep.profile,
      retry: true,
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

    final response = await _reads.get(
      '/api/market/events',
      {'tickers': cleaned.join(','), 'range': range},
      keep: MarketKeep.events,
      retry: true,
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
    final response = await _reads.macro(cancelToken);
    return MacroSnapshotModel.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  @override
  Future<TreasurySnapshotEntity> getTreasurySnapshot({
    CancelToken? cancelToken,
  }) async {
    final response = await _reads.get(
      '/api/market/treasury',
      const {},
      keep: MarketKeep.macro,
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
    final response = await _reads.get(
      '/api/market/investor-flow',
      {'range': normalizedRange},
      keep: MarketKeep.macro,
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
      final response = await _reads.get(
        '/api/market/financials/${Uri.encodeComponent(clean)}',
        const {},
        keep: MarketKeep.financials,
        retry: true,
        cancelToken: cancelToken,
      );
      if (response.statusCode == 404 || response.data == null) return null;
      return CvmFinancialsModel.fromJson(response.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  /// O corpo de uma leitura, com o ativo conferido quando há um.
  Future<Reading<T>> _reading<T>(
    String path,
    T Function(Map<String, dynamic>) decode, {
    Map<String, String> query = const {},
    String? ticker,
    MarketKeep keep = MarketKeep.profile,
    CancelToken? cancelToken,
  }) => readOrGap(() async {
    final response = await _reads.get(
      path,
      query,
      keep: keep,
      cancelToken: cancelToken,
    );
    final body = response.data ?? const <String, dynamic>{};
    if (ticker != null && jsonText(body['ticker'])?.toUpperCase() != ticker) {
      throw const FormatException('Resposta de outro ativo.');
    }
    return decode(body);
  });

  static String _clean(String ticker) =>
      ticker.trim().toUpperCase().replaceAll(RegExp(r'\.SA$'), '');

  @override
  Future<Reading<CvmFinancialsEntity>> getFinancials(
    String ticker,
    StatementPeriod period, {
    CancelToken? cancelToken,
  }) {
    final clean = _clean(ticker);
    return _reading(
      '/api/market/financials/${Uri.encodeComponent(clean)}',
      CvmFinancialsModel.fromJson,
      query: {'period': period.name},
      ticker: clean,
      keep: MarketKeep.financials,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Reading<FiiInsight>> getFiiInsight(
    String ticker, {
    CancelToken? cancelToken,
  }) {
    final clean = _clean(ticker);
    return _reading(
      '/api/market/fii/${Uri.encodeComponent(clean)}',
      fiiInsightFromJson,
      ticker: clean,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Reading<ScreenerPage>> searchScreener(
    ScreenerQuery query, {
    CancelToken? cancelToken,
  }) => _reading(
    '/api/market/screener',
    (json) => screenerPageFromJson(json, query.market),
    query: screenerQueryToParameters(query),
    cancelToken: cancelToken,
  );

  @override
  Future<Reading<TickerFundamentals>> getTickerFundamentals(
    String ticker, {
    CancelToken? cancelToken,
  }) {
    final clean = _clean(ticker);
    return _reading(
      '/api/market/fundamentals/${Uri.encodeComponent(clean)}',
      tickerFundamentalsFromJson,
      ticker: clean,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Reading<List<PositionFundamentals>>> getPortfolioFundamentals(
    String ownerId, {
    CancelToken? cancelToken,
  }) => readOrGap(() async {
    const path = '/api/v1/portfolio/fundamentals';
    final generation = _reads.generation;
    final response = await _dio.get<List<dynamic>>(
      path,
      cancelToken: cancelToken,
      options: Options(
        extra: {
          'expectedOwnerId': ownerId,
          'sessionGeneration': ?generation,
          'skipAutomaticRetry': true,
        },
      ),
    );
    _reads.checkSession(generation, path);
    return jsonRows(response.data).map(positionFundamentalsFromJson).toList();
  });

  @override
  Future<Reading<CompanyOwnership>> getOwnership(
    String ticker, {
    CancelToken? cancelToken,
  }) {
    final clean = _clean(ticker);
    return _reading(
      '/api/market/ownership/${Uri.encodeComponent(clean)}',
      companyOwnershipFromJson,
      ticker: clean,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Reading<OptionsOverview>> getOptions(
    String ticker, {
    CancelToken? cancelToken,
  }) {
    final clean = _clean(ticker);
    return _reading(
      '/api/market/options/${Uri.encodeComponent(clean)}',
      optionsOverviewFromJson,
      ticker: clean,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Reading<OptionChain>> getOptionChain(
    String ticker,
    DateTime expiration, {
    OptionSide? side,
    CancelToken? cancelToken,
  }) {
    final clean = _clean(ticker);
    return _reading(
      '/api/market/options/${Uri.encodeComponent(clean)}/chain',
      optionChainFromJson,
      query: {'expiration': isoDay(expiration), 'side': ?side?.name},
      ticker: clean,
      cancelToken: cancelToken,
    );
  }
}

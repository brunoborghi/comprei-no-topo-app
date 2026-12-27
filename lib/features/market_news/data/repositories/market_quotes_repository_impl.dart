import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'market_transport.dart';

@LazySingleton(as: MarketQuotesRepository)
class MarketQuotesRepositoryImpl implements MarketQuotesRepository {
  MarketQuotesRepositoryImpl(this._remoteDataSource);

  final MarketRemoteDataSource _remoteDataSource;

  @override
  Future<Result<MarketQuotesBatchEntity>> fetchQuotes(
    List<String> tickers, {
    MarketRead? read,
  }) async {
    try {
      final response = await withMarketRead(
        read,
        (token) => _remoteDataSource.fetchQuotes(tickers, cancelToken: token),
      );
      return Success(
        MarketQuotesBatchEntity(
          quotes: {
            for (final entry in response.quotes.entries)
              entry.key: entry.value.toEntity(),
          },
          liveCount: response.liveCount,
          requestedCount: response.requestedCount,
          fetchedAt: response.fetchedAt,
        ),
      );
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível obter as cotações ao vivo.'),
      );
    }
  }

  @override
  Future<Result<List<MarketSearchItemEntity>>> searchSymbols(
    String query, {
    String? market,
    MarketRead? read,
  }) async {
    try {
      final items = await withMarketRead(
        read,
        (token) => _remoteDataSource.searchSymbols(
          query,
          market: market,
          cancelToken: token,
        ),
      );
      return Success(items.map((m) => m.toEntity()).toList(growable: false));
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível buscar símbolos no mercado.'),
      );
    }
  }

  @override
  Future<Result<MarketCatalogPageEntity>> fetchCatalog({
    String market = 'todos',
    String? search,
    String? sector,
    int limit = 40,
    int page = 1,
    String? cursor,
    MarketRead? read,
  }) async {
    try {
      final catalog = await withMarketRead(
        read,
        (token) => _remoteDataSource.fetchCatalog(
          market: market,
          search: search,
          sector: sector,
          limit: limit,
          page: page,
          cursor: cursor,
          cancelToken: token,
        ),
      );
      return Success(catalog.toEntity());
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } catch (_) {
      return const Err(
        ServerFailure(
          message: 'Não foi possível carregar o catálogo de ativos.',
        ),
      );
    }
  }

  @override
  Future<Result<DynamicAssetProfileEntity>> fetchAssetProfile(
    String ticker, {
    MarketRead? read,
  }) async {
    try {
      final profile = await withMarketRead(
        read,
        (token) =>
            _remoteDataSource.fetchAssetProfile(ticker, cancelToken: token),
      );
      return Success(profile.entity);
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível obter o perfil do ativo.'),
      );
    }
  }

  @override
  Future<Result<CorporateEventsBatchEntity>> fetchCorporateEvents(
    List<String> tickers, {
    String range = '5y',
  }) async {
    try {
      final batch = await _remoteDataSource.fetchCorporateEvents(
        tickers,
        range: range,
      );
      return Success(batch.toEntity());
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } catch (_) {
      return const Err(
        ServerFailure(
          message: 'Não foi possível carregar os eventos corporativos.',
        ),
      );
    }
  }
}

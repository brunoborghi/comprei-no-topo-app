import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'market_transport.dart';

@LazySingleton(as: MarketIntelligenceRepository)
class MarketIntelligenceRepositoryImpl implements MarketIntelligenceRepository {
  MarketIntelligenceRepositoryImpl(this._remoteDataSource);

  final MarketRemoteDataSource _remoteDataSource;

  Future<Result<T>> _series<T>(
    MarketRead? read,
    Future<T> Function(CancelToken?) fetch,
  ) async {
    try {
      return Success(await withMarketRead(read, fetch));
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } catch (_) {
      // Malformed payloads can also produce a TypeError in a JSON adapter.
      return const Err(
        ServerFailure(
          code: 'market_series_invalid',
          message: 'Série de mercado indisponível.',
        ),
      );
    }
  }

  @override
  Future<Result<MacroSnapshotEntity>> getMacroSnapshot({MarketRead? read}) =>
      _series(
        read,
        (token) => _remoteDataSource.getMacroSnapshot(cancelToken: token),
      );

  @override
  Future<Result<TreasurySnapshotEntity>> getTreasurySnapshot({
    MarketRead? read,
  }) => _series(
    read,
    (token) => _remoteDataSource.getTreasurySnapshot(cancelToken: token),
  );

  @override
  Future<Result<InvestorFlowEntity>> getInvestorFlow(
    String range, {
    MarketRead? read,
  }) => _series(
    read,
    (token) => _remoteDataSource.getInvestorFlow(range, cancelToken: token),
  );

  @override
  Future<Result<CvmFinancialsEntity?>> getCvmFinancials(
    String ticker, {
    MarketRead? read,
  }) => _series(
    read,
    (token) => _remoteDataSource.getCvmFinancials(ticker, cancelToken: token),
  );

  @override
  Stream<Result<CvmFinancialsEntity?>> watchCvmFinancials(
    String ticker,
  ) => Stream.multi((sink) async {
    final token = CancelToken();
    sink.onCancel = () => token.cancel();
    try {
      final data = await _remoteDataSource.getCvmFinancials(
        ticker,
        cancelToken: token,
      );
      if (token.isCancelled) return;
      if (data != null && data.ticker != ticker) {
        sink.add(
          const Err(
            ServerFailure(
              code: 'CVM_TICKER_MISMATCH',
              message: 'Demonstrativos incompatíveis com o ativo selecionado.',
            ),
          ),
        );
      } else {
        sink.add(Success(data));
      }
    } catch (_) {
      if (!token.isCancelled) {
        sink.add(
          Err(
            ServerFailure(
              code: 'CVM_UNAVAILABLE',
              message:
                  'Não foi possível carregar demonstrativos CVM de $ticker.',
            ),
          ),
        );
      }
    } finally {
      await sink.close();
    }
  });

  @override
  Future<Result<Reading<CvmFinancialsEntity>>> getFinancials(
    String ticker, {
    StatementPeriod period = StatementPeriod.annual,
    MarketRead? read,
  }) => _series(
    read,
    (token) =>
        _remoteDataSource.getFinancials(ticker, period, cancelToken: token),
  );

  @override
  Future<Result<Reading<FiiInsight>>> getFiiInsight(
    String ticker, {
    MarketRead? read,
  }) => _series(
    read,
    (token) => _remoteDataSource.getFiiInsight(ticker, cancelToken: token),
  );

  @override
  Future<Result<Reading<ScreenerPage>>> searchScreener(
    ScreenerQuery query, {
    MarketRead? read,
  }) => _series(
    read,
    (token) => _remoteDataSource.searchScreener(query, cancelToken: token),
  );

  @override
  Future<Result<Reading<TickerFundamentals>>> getTickerFundamentals(
    String ticker, {
    MarketRead? read,
  }) => _series(
    read,
    (token) =>
        _remoteDataSource.getTickerFundamentals(ticker, cancelToken: token),
  );

  @override
  Future<Result<Reading<List<PositionFundamentals>>>> getPortfolioFundamentals(
    String ownerId, {
    MarketRead? read,
  }) => _series(
    read,
    (token) =>
        _remoteDataSource.getPortfolioFundamentals(ownerId, cancelToken: token),
  );

  @override
  Future<Result<Reading<CompanyOwnership>>> getOwnership(
    String ticker, {
    MarketRead? read,
  }) => _series(
    read,
    (token) => _remoteDataSource.getOwnership(ticker, cancelToken: token),
  );

  @override
  Future<Result<Reading<OptionsOverview>>> getOptions(
    String ticker, {
    MarketRead? read,
  }) => _series(
    read,
    (token) => _remoteDataSource.getOptions(ticker, cancelToken: token),
  );

  @override
  Future<Result<Reading<OptionChain>>> getOptionChain(
    String ticker,
    DateTime expiration, {
    OptionSide? side,
    MarketRead? read,
  }) => _series(
    read,
    (token) => _remoteDataSource.getOptionChain(
      ticker,
      expiration,
      side: side,
      cancelToken: token,
    ),
  );
}

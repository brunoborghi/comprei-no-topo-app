import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'market_transport.dart';

@LazySingleton(as: MarketIntelligenceRepository)
class MarketIntelligenceRepositoryImpl implements MarketIntelligenceRepository {
  MarketIntelligenceRepositoryImpl(this._remoteDataSource);

  final MarketRemoteDataSource _remoteDataSource;

  @override
  Future<MacroSnapshotEntity> getMacroSnapshot() =>
      _remoteDataSource.getMacroSnapshot();

  @override
  Future<TreasurySnapshotEntity> getTreasurySnapshot() =>
      _remoteDataSource.getTreasurySnapshot();

  @override
  Future<InvestorFlowEntity> getInvestorFlow(String range) =>
      _remoteDataSource.getInvestorFlow(range);

  @override
  Future<CvmFinancialsEntity?> getCvmFinancials(
    String ticker, {
    MarketRead? read,
  }) => withMarketRead(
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
      sink.close();
    }
  });
}

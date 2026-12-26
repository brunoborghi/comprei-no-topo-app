import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:injectable/injectable.dart';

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
  Future<CvmFinancialsEntity?> getCvmFinancials(String ticker) =>
      _remoteDataSource.getCvmFinancials(ticker);
}

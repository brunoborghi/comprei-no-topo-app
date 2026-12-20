import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_snapshots_firestore_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: MarketIntelligenceRepository)
class MarketIntelligenceRepositoryImpl implements MarketIntelligenceRepository {
  MarketIntelligenceRepositoryImpl(
    this._remoteDataSource,
    this._snapshotsDataSource,
  );

  final MarketRemoteDataSource _remoteDataSource;
  final MarketSnapshotsFirestoreDataSource _snapshotsDataSource;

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

  @override
  Future<DumpStatusSummaryEntity> getDumpStatus() =>
      _remoteDataSource.getDumpStatus();

  @override
  Future<DumpIngestResultEntity> uploadDumpBytes({
    required String fileName,
    required Uint8List bytes,
    String? datasetType,
  }) =>
      _remoteDataSource.uploadDumpBytes(
        fileName: fileName,
        bytes: bytes,
        datasetType: datasetType,
      );

  @override
  Future<bool> refreshAdminSnapshots() =>
      _remoteDataSource.refreshAdminSnapshots();

  @override
  Future<int> syncSnapshotsToCloud({
    required String uid,
    MacroSnapshotEntity? macro,
    TreasurySnapshotEntity? treasury,
    InvestorFlowEntity? investorFlow,
    DumpStatusSummaryEntity? dumpStatus,
  }) =>
      _snapshotsDataSource.syncBundle(
        uid: uid,
        macro: macro,
        treasury: treasury,
        investorFlow: investorFlow,
        dumpStatus: dumpStatus,
      );
}

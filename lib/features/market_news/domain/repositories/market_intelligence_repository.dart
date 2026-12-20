import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';

/// Domain boundary for shared market intelligence (Macro/Focus, Treasury,
/// B3 Investor Flow, CVM 10y Financials, and Admin Dumps/Snapshots).
abstract interface class MarketIntelligenceRepository {
  Future<MacroSnapshotEntity> getMacroSnapshot();
  Future<TreasurySnapshotEntity> getTreasurySnapshot();
  Future<InvestorFlowEntity> getInvestorFlow(String range);
  Future<CvmFinancialsEntity?> getCvmFinancials(String ticker);
  Future<DumpStatusSummaryEntity> getDumpStatus();
  Future<DumpIngestResultEntity> uploadDumpBytes({
    required String fileName,
    required Uint8List bytes,
    String? datasetType,
  });
  Future<bool> refreshAdminSnapshots();
  Future<int> syncSnapshotsToCloud({
    required String uid,
    MacroSnapshotEntity? macro,
    TreasurySnapshotEntity? treasury,
    InvestorFlowEntity? investorFlow,
    DumpStatusSummaryEntity? dumpStatus,
  });
}

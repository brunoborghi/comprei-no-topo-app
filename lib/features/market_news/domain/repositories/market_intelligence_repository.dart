import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';

/// Domain boundary for shared market intelligence (Macro/Focus, Treasury,
/// B3 Investor Flow, and CVM 10y Financials).
abstract interface class MarketIntelligenceRepository {
  Future<Result<MacroSnapshotEntity>> getMacroSnapshot({MarketRead? read});
  Future<Result<TreasurySnapshotEntity>> getTreasurySnapshot({
    MarketRead? read,
  });
  Future<Result<InvestorFlowEntity>> getInvestorFlow(
    String range, {
    MarketRead? read,
  });

  /// A missing statement is a successful lookup with no data.
  Future<Result<CvmFinancialsEntity?>> getCvmFinancials(
    String ticker, {
    MarketRead? read,
  });

  /// One response. Cancelling the subscription aborts this request only.
  Stream<Result<CvmFinancialsEntity?>> watchCvmFinancials(String ticker);
}

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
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

  /// Demonstrações por exercício ou por trimestre. A ausência é uma leitura
  /// prevista, com o motivo.
  Future<Result<Reading<CvmFinancialsEntity>>> getFinancials(
    String ticker, {
    StatementPeriod period = StatementPeriod.annual,
    MarketRead? read,
  });

  Future<Result<Reading<FiiInsight>>> getFiiInsight(
    String ticker, {
    MarketRead? read,
  });

  Future<Result<Reading<ScreenerPage>>> searchScreener(
    ScreenerQuery query, {
    MarketRead? read,
  });

  /// Indicadores de um ativo, com a origem e a conferência de cada um.
  Future<Result<Reading<TickerFundamentals>>> getTickerFundamentals(
    String ticker, {
    MarketRead? read,
  });

  /// Indicadores de todas as posições de [ownerId], do cálculo próprio da API.
  Future<Result<Reading<List<PositionFundamentals>>>> getPortfolioFundamentals(
    String ownerId, {
    MarketRead? read,
  });

  /// Administradores, acionistas e free float de uma ação da B3.
  Future<Result<Reading<CompanyOwnership>>> getOwnership(
    String ticker, {
    MarketRead? read,
  });

  /// Ativo sem opções é uma leitura pronta, sem vencimentos.
  Future<Result<Reading<OptionsOverview>>> getOptions(
    String ticker, {
    MarketRead? read,
  });

  Future<Result<Reading<OptionChain>>> getOptionChain(
    String ticker,
    DateTime expiration, {
    OptionSide? side,
    MarketRead? read,
  });
}

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';

/// Eligibility and monthly income for the FIRE magic-number grid.
final class MagicNumberService {
  const MagicNumberService();

  bool isEligible(
    PortfolioAssetEntity asset,
    List<PortfolioTransactionEntity> transactions,
  ) {
    if (asset.isCustomCurveAsset) return false;
    if ((asset.dy12m ?? 0) > 0) return true;
    if ((asset.totalDividendsBrl ?? 0) > 0) return true;
    return receivedLast12m(asset.ticker, transactions) > 0;
  }

  double monthlyIncomePerUnit(
    PortfolioAssetEntity asset,
    List<PortfolioTransactionEntity> transactions,
  ) {
    if (asset.quantity <= 0 || asset.currentPrice <= 0) return 0;
    final received = receivedLast12m(asset.ticker, transactions);
    if (received > 0) return (received / asset.quantity) / 12;
    final total = asset.totalDividendsBrl ?? 0;
    if (total > 0) return (total / asset.quantity) / 12;
    final dy = asset.dy12m ?? 0;
    if (dy > 0) return asset.currentPrice * (dy / 100) / 12;
    return 0;
  }

  int magicUnits(
    PortfolioAssetEntity asset,
    List<PortfolioTransactionEntity> transactions,
  ) {
    final monthly = monthlyIncomePerUnit(asset, transactions);
    if (monthly <= 0) return 0;
    return (asset.currentPrice / monthly).ceil();
  }

  double receivedLast12m(
    String ticker,
    List<PortfolioTransactionEntity> transactions,
  ) {
    final key = ticker.trim().toUpperCase();
    final cutoff = DateTime.now().toUtc().subtract(const Duration(days: 365));
    var sum = 0.0;
    for (final tx in transactions) {
      if (!tx.type.isIncome) continue;
      if ((tx.ticker ?? '').toUpperCase() != key) continue;
      final date = DateTime.tryParse(tx.date);
      if (date != null && date.isBefore(cutoff)) continue;
      sum += tx.totalBrl;
    }
    return sum;
  }
}

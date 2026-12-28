import 'package:comprei_no_topo_app/core/utils/magic_number.dart' as rule;
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';

/// Eligibility and monthly income for the FIRE magic-number grid.
final class MagicNumberService {
  const MagicNumberService({this.asOf});
  final DateTime? asOf;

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
    final dy = asset.dy12m;
    if (asset.quantity <= 0 ||
        !asset.quantity.isFinite ||
        !asset.currentPrice.isFinite ||
        asset.currentPrice <= 0 ||
        !asset.fxRate.isFinite ||
        asset.fxRate <= 0 ||
        dy == null ||
        !dy.isFinite ||
        dy <= 0 ||
        asset.isCustomCurveAsset) {
      return 0;
    }
    return rule.monthlyIncomePerUnit(asset.currentPrice * asset.fxRate, dy) ??
        0;
  }

  int magicUnits(
    PortfolioAssetEntity asset,
    List<PortfolioTransactionEntity> transactions,
  ) {
    final monthly = monthlyIncomePerUnit(asset, transactions);
    if (monthly <= 0) return 0;
    return rule.magicNumber(asset.dy12m) ?? 0;
  }

  double receivedLast12m(
    String ticker,
    List<PortfolioTransactionEntity> transactions,
  ) {
    final key = ticker.trim().toUpperCase();
    final now = asOf ?? DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final cutoff = DateTime.utc(now.year - 1, now.month, now.day);
    var sum = 0.0;
    for (final tx in transactions) {
      if (!tx.type.isIncome) continue;
      if ((tx.ticker ?? '').toUpperCase() != key) continue;
      final date = DateTime.tryParse(tx.date);
      if (date == null ||
          !{
            'pago',
            'recebido',
            'confirmado',
            'paid',
            'confirmed',
          }.contains(tx.status.trim().toLowerCase())) {
        continue;
      }
      final day = DateTime.utc(date.year, date.month, date.day);
      if (!day.isAfter(cutoff) || day.isAfter(today)) continue;
      sum += tx.totalBrl;
    }
    return sum;
  }
}

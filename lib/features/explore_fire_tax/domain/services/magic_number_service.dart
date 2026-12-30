import 'package:comprei_no_topo_app/core/utils/magic_number.dart' as rule;
import 'package:comprei_no_topo_app/features/dividends/domain/services/income_status.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';

/// Um ativo com proventos e o caminho dele até o Magic Number.
final class MagicNumberPosition extends Equatable {
  const MagicNumberPosition({
    required this.asset,
    required this.units,
    required this.missingUnits,
    required this.progress,
    required this.yearlyIncomeBrl,
  });

  final PortfolioAssetEntity asset;

  /// Cotas necessárias. Zero quando falta o DY ou o preço, e aí os outros
  /// números também são zero.
  final int units;

  /// Zero ou menos quando já alcançou.
  final int missingUnits;

  /// Cotas de hoje sobre as necessárias. Passa de 1 quando já alcançou.
  final double progress;
  final double yearlyIncomeBrl;

  bool get known => units > 0;
  bool get reached => known && missingUnits <= 0;

  @override
  List<Object?> get props => [
    asset,
    units,
    missingUnits,
    progress,
    yearlyIncomeBrl,
  ];
}

/// Eligibility and monthly income for the FIRE magic-number grid.
final class MagicNumberService {
  const MagicNumberService({this.asOf});
  final DateTime? asOf;

  /// Os ativos elegíveis, na ordem da carteira.
  List<MagicNumberPosition> positions(
    List<PortfolioAssetEntity> assets,
    List<PortfolioTransactionEntity> transactions,
  ) => [
    for (final asset in assets)
      if (isEligible(asset, transactions)) _position(asset, transactions),
  ];

  MagicNumberPosition _position(
    PortfolioAssetEntity asset,
    List<PortfolioTransactionEntity> transactions,
  ) {
    final units = magicUnits(asset, transactions), known = units > 0;
    return MagicNumberPosition(
      asset: asset,
      units: units,
      missingUnits: known ? (units - asset.quantity).ceil() : 0,
      progress: known ? asset.quantity / units : 0,
      yearlyIncomeBrl: known
          ? monthlyIncomePerUnit(asset, transactions) * asset.quantity * 12
          : 0,
    );
  }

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
      if (date == null || !isReceivedIncome(tx.status)) continue;
      final day = DateTime.utc(date.year, date.month, date.day);
      if (!day.isAfter(cutoff) || day.isAfter(today)) continue;
      sum += tx.totalBrl;
    }
    return sum;
  }
}

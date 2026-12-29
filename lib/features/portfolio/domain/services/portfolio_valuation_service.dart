import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';

/// Lightweight quote payload accepted by [PortfolioValuationService] so the
/// portfolio domain stays decoupled from external network models.
final class QuoteUpdateInput {
  const QuoteUpdateInput({
    required this.price,
    this.changePct,
    this.operational = true,
    this.currency,
    this.label = 'Ao vivo',
  });

  final double price;
  final double? changePct;
  final bool operational;
  final String? currency;
  final String label;
}

/// Pure Dart valuation & recalculation service for portfolio KPIs, weights,
/// weighted average price, live quotes, and risk health metrics.
final class PortfolioValuationService {
  const PortfolioValuationService();

  /// Recalculates `weightPct` across [assets] so total weight equals 100% when
  /// total balance is positive.
  List<PortfolioAssetEntity> recalculateWeights(
    List<PortfolioAssetEntity> assets,
  ) {
    final totalBalance = assets.fold<double>(
      0.0,
      (sum, a) => sum + (a.balanceBrl > 0 ? a.balanceBrl : 0.0),
    );
    if (totalBalance <= 0) {
      return assets
          .map((a) => a.copyWith(weightPct: 0.0))
          .toList(growable: false);
    }

    return assets
        .map((asset) {
          final weight = asset.balanceBrl > 0
              ? (asset.balanceBrl / totalBalance) * 100.0
              : 0.0;
          return asset.copyWith(weightPct: weight);
        })
        .toList(growable: false);
  }

  /// Applies live exchange quotes to listed assets while strictly preserving
  /// custom-curve assets (`Previdência / Outros`) untouched.
  List<PortfolioAssetEntity> applyLiveQuotes({
    required List<PortfolioAssetEntity> assets,
    required Map<String, QuoteUpdateInput> quotes,
    double? usdBrlRate,
  }) {
    final updated = assets
        .map((asset) {
          if (asset.manualBalanceBrl != null ||
              asset.isCustomCurveAsset ||
              asset.assetClass == AssetClass.rendaFixa ||
              asset.assetClass == AssetClass.tesouro ||
              asset.assetClass == AssetClass.previdenciaOutros) {
            return asset;
          }

          final quote = quotes[asset.ticker.trim().toUpperCase()];
          final effectiveFx = asset.currency == CurrencyCode.usd
              ? (usdBrlRate ?? asset.fxRate)
              : 1.0;

          if (quote == null &&
              (asset.currency != CurrencyCode.usd || usdBrlRate == null)) {
            return asset;
          }

          final isCryptoUsdToBrl =
              asset.assetClass == AssetClass.cripto &&
              asset.currency == CurrencyCode.brl &&
              quote?.currency?.toUpperCase() == 'USD';
          if (quote != null &&
              (!quote.price.isFinite ||
                  quote.price <= 0 ||
                  (!isCryptoUsdToBrl &&
                      quote.currency != null &&
                      quote.currency!.toUpperCase() != asset.currency.code))) {
            return asset;
          }
          final change = quote?.changePct;
          final observed = change != null && change.isFinite ? change : null;
          // A session move is a price ratio in the instrument's own currency.
          // It can be read after closing without repricing the portfolio.
          if (asset.pricing != null ||
              quote?.operational == false ||
              (isCryptoUsdToBrl && (usdBrlRate == null || usdBrlRate <= 0))) {
            if (quote == null) return asset;
            return asset.copyWith(
              dailyChangePct: observed,
              clearDailyChange: observed == null,
              priceChangePct: observed ?? 0,
            );
          }
          final newPrice = quote != null
              ? (isCryptoUsdToBrl ? quote.price * usdBrlRate! : quote.price)
              : asset.currentPrice;
          final newBalanceBrl = asset.quantity * newPrice * effectiveFx;
          final personalReturn = asset.investedBrl > 0
              ? ((newBalanceBrl - asset.investedBrl) / asset.investedBrl) *
                    100.0
              : asset.personalReturnPct;

          return asset.copyWith(
            currentPrice: newPrice,
            fxRate: effectiveFx,
            balanceBrl: newBalanceBrl,
            dailyChangePct: observed,
            clearDailyChange: quote != null && observed == null,
            priceChangePct: quote == null
                ? asset.priceChangePct
                : observed ?? 0,
            personalReturnPct: personalReturn,
            lastQuoteLabel: quote?.label ?? asset.lastQuoteLabel,
          );
        })
        .toList(growable: false);

    return recalculateWeights(updated);
  }

  /// Applies a buy/sell/contribution/withdrawal operation to [existing] and returns
  /// the updated asset (or `null` if a full sale closed the position).
  PortfolioAssetEntity? applyPositionUpdate({
    required PortfolioAssetEntity existing,
    required TransactionType type,
    required double quantity,
    required double unitPrice,
    required double totalBrl,
    required DateTime timestamp,
  }) {
    switch (type) {
      case TransactionType.compra:
        final newQty = existing.quantity + quantity;
        final newAvgPrice = newQty > 0
            ? ((existing.quantity * existing.avgPrice) +
                      (quantity * unitPrice)) /
                  newQty
            : unitPrice;
        final newInvested = existing.investedBrl + totalBrl;
        final newBalance = newQty * existing.currentPrice * existing.fxRate;
        final returnPct = newInvested > 0
            ? ((newBalance - newInvested) / newInvested) * 100.0
            : 0.0;
        return existing.copyWith(
          quantity: newQty,
          avgPrice: newAvgPrice,
          investedBrl: newInvested,
          balanceBrl: newBalance,
          personalReturnPct: returnPct,
          updatedAt: timestamp,
        );

      case TransactionType.venda:
        final newQty = existing.quantity - quantity;
        if (newQty <= 0.000001) {
          return null;
        }
        final ratio = newQty / existing.quantity;
        final newInvested = existing.investedBrl * ratio;
        final newBalance = newQty * existing.currentPrice * existing.fxRate;
        final returnPct = newInvested > 0
            ? ((newBalance - newInvested) / newInvested) * 100.0
            : 0.0;
        return existing.copyWith(
          quantity: newQty,
          investedBrl: newInvested,
          balanceBrl: newBalance,
          personalReturnPct: returnPct,
          updatedAt: timestamp,
        );

      case TransactionType.aporte:
        final newInvested = existing.investedBrl + totalBrl;
        final newBalance = existing.balanceBrl + totalBrl;
        final returnPct = newInvested > 0
            ? ((newBalance - newInvested) / newInvested) * 100.0
            : 0.0;
        return existing.copyWith(
          investedBrl: newInvested,
          balanceBrl: newBalance,
          personalReturnPct: returnPct,
          updatedAt: timestamp,
        );

      case TransactionType.retirada:
        final newBalance = existing.balanceBrl - totalBrl;
        if (newBalance <= 0.01) {
          return null;
        }
        final ratio = existing.balanceBrl > 0
            ? (newBalance / existing.balanceBrl).clamp(0.0, 1.0)
            : 0.0;
        final newInvested = existing.investedBrl * ratio;
        final returnPct = newInvested > 0
            ? ((newBalance - newInvested) / newInvested) * 100.0
            : 0.0;
        return existing.copyWith(
          investedBrl: newInvested,
          balanceBrl: newBalance,
          personalReturnPct: returnPct,
          updatedAt: timestamp,
        );

      case TransactionType.desdobramento:
      case TransactionType.bonificacao:
        final newQty = existing.quantity + quantity;
        if (newQty <= 0.000001) return existing;
        final newInvested = existing.investedBrl + totalBrl;
        final newAvgPrice = newInvested / newQty;
        final newBalance = newQty * existing.currentPrice * existing.fxRate;
        return existing.copyWith(
          quantity: newQty,
          avgPrice: newAvgPrice,
          investedBrl: newInvested,
          balanceBrl: newBalance,
          updatedAt: timestamp,
        );

      case TransactionType.grupamento:
        final newQty = (existing.quantity - quantity).clamp(
          0.0,
          double.infinity,
        );
        if (newQty <= 0.000001) return existing;
        final newAvgPrice = existing.investedBrl / newQty;
        final newBalance = newQty * existing.currentPrice * existing.fxRate;
        return existing.copyWith(
          quantity: newQty,
          avgPrice: newAvgPrice,
          balanceBrl: newBalance,
          updatedAt: timestamp,
        );

      case TransactionType.amortizacao:
        return existing.copyWith(
          investedBrl: (existing.investedBrl - totalBrl).clamp(
            0.0,
            double.infinity,
          ),
          balanceBrl: (existing.balanceBrl - totalBrl).clamp(
            0.0,
            double.infinity,
          ),
          updatedAt: timestamp,
        );

      case TransactionType.dividendo:
      case TransactionType.rendimento:
      case TransactionType.jcp:
      case TransactionType.taxaCorretagem:
        return existing;
    }
  }

  /// Computes all Executive Overview KPIs, class allocations vs targets, top
  /// movers, and portfolio risk health metrics deterministically.
  PortfolioSummaryEntity computeSummary(PortfolioSnapshot snapshot) {
    final normalizedAssets = recalculateWeights(snapshot.assets);

    final totalBalance = normalizedAssets.fold<double>(
      0.0,
      (sum, a) => sum + a.balanceBrl,
    );
    final totalInvested = normalizedAssets.fold<double>(
      0.0,
      (sum, a) => sum + a.investedBrl,
    );
    final comparable = normalizedAssets
        .where((asset) => !asset.hasPricingGap)
        .toList(growable: false);
    final comparableCost = comparable.fold<double>(
      0,
      (sum, asset) => sum + asset.investedBrl,
    );
    final totalProfit = comparable.fold<double>(
      0,
      (sum, asset) => sum + asset.balanceBrl - asset.investedBrl,
    );
    final totalProfitPct = comparableCost > 0
        ? (totalProfit / comparableCost) * 100.0
        : 0.0;

    // Weighted DY 12m & projected annual dividends
    var weightedDySum = 0.0;
    var projectedDividends = 0.0;
    for (final asset in normalizedAssets) {
      final weightFraction = totalBalance > 0
          ? asset.balanceBrl / totalBalance
          : 0.0;
      final dy = asset.dy12m ?? 0.0;
      weightedDySum += dy * weightFraction;
      projectedDividends += asset.balanceBrl * (dy / 100.0);
    }

    // Class allocations vs targets
    final allocations = AssetClass.values
        .map((assetClass) {
          final classBalance = normalizedAssets
              .where((a) => a.assetClass == assetClass)
              .fold<double>(0.0, (sum, a) => sum + a.balanceBrl);
          final actualPct = totalBalance > 0
              ? (classBalance / totalBalance) * 100.0
              : 0.0;
          final targetPct = snapshot.classTargets[assetClass] ?? 0.0;
          return ClassAllocationEntry(
            assetClass: assetClass,
            balanceBrl: classBalance,
            actualPct: actualPct,
            targetPct: targetPct,
            deviationPp: actualPct - targetPct,
          );
        })
        .toList(growable: false);

    // Movers & Top positions
    final listedAssets = normalizedAssets
        .where(
          (a) =>
              !a.isCustomCurveAsset &&
              a.quantity > 0 &&
              a.manualBalanceBrl == null &&
              a.assetClass != AssetClass.rendaFixa &&
              a.assetClass != AssetClass.tesouro &&
              a.dailyChangePct?.isFinite == true,
        )
        .toList();
    final gainers = [...listedAssets]
      ..sort(
        (a, b) =>
            b.effectiveDailyChangePct.compareTo(a.effectiveDailyChangePct),
      );
    final losers = [...listedAssets]
      ..sort(
        (a, b) =>
            a.effectiveDailyChangePct.compareTo(b.effectiveDailyChangePct),
      );
    final topPositions = [...normalizedAssets]
      ..sort((a, b) => b.balanceBrl.compareTo(a.balanceBrl));

    final top3Concentration = topPositions
        .take(3)
        .fold<double>(0.0, (sum, a) => sum + a.weightPct);

    final risk = PortfolioRiskMetrics(snapshot.returnReport?.risk);
    final estimatedVol = risk.weightedVolatilityPct;
    final estimatedSharpe = risk.estimatedSharpe;

    final bffDivs = snapshot.dividendsSummary;
    final effectiveProjectedDividends =
        (bffDivs != null && bffDivs.projectedAnnualBrl > 0)
        ? bffDivs.projectedAnnualBrl
        : projectedDividends;
    final effectiveWeightedDy =
        (bffDivs != null && bffDivs.projectedAnnualBrl > 0 && totalBalance > 0)
        ? (bffDivs.projectedAnnualBrl / totalBalance) * 100.0
        : weightedDySum;
    final effectiveUpcomingDividends =
        (bffDivs != null && bffDivs.upcomingTotalBrl > 0)
        ? bffDivs.upcomingTotalBrl
        : (bffDivs != null && bffDivs.monthlyAverage12mBrl > 0
              ? bffDivs.monthlyAverage12mBrl
              : effectiveProjectedDividends / 12.0);

    return PortfolioSummaryEntity(
      totalBalanceBrl: totalBalance,
      totalInvestedBrl: totalInvested,
      totalProfitBrl: totalProfit,
      totalProfitPct: totalProfitPct,
      costBasis: (
        count: comparable.length,
        investedBrl: comparableCost,
        ptaxCount: comparable.where((a) => a.estimatedCost).length,
      ),
      weightedDy12mPct: effectiveWeightedDy,
      projectedAnnualDividendsBrl: effectiveProjectedDividends,
      upcomingDividendsBrl: effectiveUpcomingDividends,
      weightedFundamentalScore: null,
      estimatedVolatilityPct: estimatedVol,
      estimatedSharpe: estimatedSharpe,
      top3ConcentrationPct: top3Concentration,
      allocations: allocations,
      topGainers: gainers
          .where((a) => a.effectiveDailyChangePct > 0)
          .take(5)
          .toList(growable: false),
      topLosers: losers
          .where((a) => a.effectiveDailyChangePct < 0)
          .take(5)
          .toList(growable: false),
      topPositions: topPositions.take(5).toList(growable: false),
    );
  }
}

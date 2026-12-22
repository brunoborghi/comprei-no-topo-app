import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:equatable/equatable.dart';

final class CerradoAssetAllocation extends Equatable {
  const CerradoAssetAllocation({
    required this.ticker,
    required this.name,
    required this.assetClass,
    required this.score,
    required this.currentBalanceBrl,
    required this.currentWeightPct,
    required this.idealWeightPct,
    required this.gapPp,
    required this.suggestedContributionBrl,
  });

  final String ticker;
  final String name;
  final AssetClass assetClass;

  /// Conviction score from 1 to 10.
  final int score;
  final double currentBalanceBrl;
  final double currentWeightPct;
  final double idealWeightPct;

  /// `currentWeightPct - idealWeightPct` (negative means underweight -> priority for buys).
  final double gapPp;
  final double suggestedContributionBrl;

  @override
  List<Object?> get props => [
        ticker,
        name,
        assetClass,
        score,
        currentBalanceBrl,
        currentWeightPct,
        idealWeightPct,
        gapPp,
        suggestedContributionBrl,
      ];
}

final class RiskMetricsSummary extends Equatable {
  const RiskMetricsSummary({
    this.weightedVolatilityPct,
    this.weightedBeta,
    this.estimatedSharpe,
    required this.top3ConcentrationPct,
    required this.correlationClasses,
    required this.correlationMatrix,
    required this.cerradoAllocations,
  });

  final double? weightedVolatilityPct;
  final double? weightedBeta;
  final double? estimatedSharpe;
  final double top3ConcentrationPct;
  final List<AssetClass> correlationClasses;
  final List<List<double>> correlationMatrix;
  final List<CerradoAssetAllocation> cerradoAllocations;

  @override
  List<Object?> get props => [
        weightedVolatilityPct,
        weightedBeta,
        estimatedSharpe,
        top3ConcentrationPct,
        correlationClasses,
        correlationMatrix,
        cerradoAllocations,
      ];
}

/// Pure Dart quantitative risk & Diagrama do Cerrado engine per
/// `openspec/specs/risk-and-cerrado/spec.md`.
final class RiskCerradoService {
  const RiskCerradoService();

  static const double defaultSelicRefPct = 11.25;

  RiskMetricsSummary compute({
    required List<PortfolioAssetEntity> assets,
    required Map<String, int> cerradoNotes,
    double newContributionBrl = 0.0,
    double selicRefPct = defaultSelicRefPct,
  }) {
    final totalBalance = assets.fold<double>(
      0.0,
      (sum, a) => sum + (a.balanceBrl > 0 ? a.balanceBrl : 0.0),
    );
    final totalInvested = assets.fold<double>(
      0.0,
      (sum, a) => sum + (a.investedBrl > 0 ? a.investedBrl : 0.0),
    );

    final weightedVol = _weightedRealizedVolatility(assets, totalBalance);
    // Beta vs IBOV needs the index series. Without it the metric stays unavailable.
    const double? weightedBeta = null;

    final portfolioReturnPct = totalInvested > 0
        ? ((totalBalance - totalInvested) / totalInvested) * 100.0
        : 0.0;

    final sharpe = weightedVol != null && weightedVol > 0
        ? ((portfolioReturnPct - selicRefPct) / weightedVol).clamp(-3.0, 5.0)
        : null;

    final sortedByBalance = [...assets]
      ..sort((a, b) => b.balanceBrl.compareTo(a.balanceBrl));
    final top3Conc = totalBalance > 0
        ? sortedByBalance
            .take(3)
            .fold<double>(0.0, (s, a) => s + (a.balanceBrl / totalBalance) * 100.0)
        : 0.0;

    final cerradoAllocations = computeCerradoContribution(
      assets: assets,
      cerradoNotes: cerradoNotes,
      newContributionBrl: newContributionBrl,
    );

    const classes = AssetClass.values;
    final matrix = List<List<double>>.generate(
      classes.length,
      (r) => List<double>.generate(
        classes.length,
        (c) => _correlationBetween(classes[r], classes[c]),
      ),
    );

    return RiskMetricsSummary(
      weightedVolatilityPct: weightedVol,
      weightedBeta: weightedBeta,
      estimatedSharpe: sharpe,
      top3ConcentrationPct: top3Conc,
      correlationClasses: classes,
      correlationMatrix: matrix,
      cerradoAllocations: cerradoAllocations,
    );
  }

  /// Computes Diagrama do Cerrado ideal weights (`score / sum(scores)`) and
  /// allocates [newContributionBrl] to underweight assets (largest negative gap first,
  /// never recommending negative buys).
  List<CerradoAssetAllocation> computeCerradoContribution({
    required List<PortfolioAssetEntity> assets,
    required Map<String, int> cerradoNotes,
    required double newContributionBrl,
  }) {
    if (assets.isEmpty) return const [];

    final safeContribution = newContributionBrl > 0 ? newContributionBrl : 0.0;
    final totalBalance = assets.fold<double>(
      0.0,
      (sum, a) => sum + (a.balanceBrl > 0 ? a.balanceBrl : 0.0),
    );
    final futureTotal = totalBalance + safeContribution;

    final scores = <String, int>{
      for (final a in assets)
        a.ticker.toUpperCase():
            (cerradoNotes[a.ticker.toUpperCase()] ?? 5).clamp(1, 10),
    };
    final totalScore = scores.values.fold<int>(0, (s, v) => s + v);

    // Compute monetary deficit against future total: max(0, idealFutureBrl - currentBalanceBrl)
    final deficits = <String, double>{};
    var totalDeficit = 0.0;

    for (final asset in assets) {
      final key = asset.ticker.toUpperCase();
      final idealFraction = totalScore > 0 ? scores[key]! / totalScore : 0.0;
      final idealFutureBrl = futureTotal * idealFraction;
      final deficit = idealFutureBrl - asset.balanceBrl;
      final positiveDeficit = deficit > 0 ? deficit : 0.0;
      deficits[key] = positiveDeficit;
      totalDeficit += positiveDeficit;
    }

    final result = assets.map((asset) {
      final key = asset.ticker.toUpperCase();
      final score = scores[key]!;
      final currentWeight =
          totalBalance > 0 ? (asset.balanceBrl / totalBalance) * 100.0 : 0.0;
      final idealWeight = totalScore > 0 ? (score / totalScore) * 100.0 : 0.0;
      final gap = currentWeight - idealWeight;

      double suggested = 0.0;
      if (safeContribution > 0) {
        if (totalDeficit > 0) {
          suggested = safeContribution * (deficits[key]! / totalDeficit);
        } else if (totalScore > 0) {
          suggested = safeContribution * (score / totalScore);
        }
      }

      return CerradoAssetAllocation(
        ticker: asset.ticker,
        name: asset.name,
        assetClass: asset.assetClass,
        score: score,
        currentBalanceBrl: asset.balanceBrl,
        currentWeightPct: currentWeight,
        idealWeightPct: idealWeight,
        gapPp: gap,
        suggestedContributionBrl: suggested < 0 ? 0.0 : suggested,
      );
    }).toList();

    // Sort by largest negative gap first (most underweight at top)
    result.sort((a, b) => a.gapPp.compareTo(b.gapPp));
    return result;
  }

  /// Annualized realized volatility from the stored price series.
  /// Returns null when any funded position lacks at least 5 positive prices.
  double? _weightedRealizedVolatility(
    List<PortfolioAssetEntity> assets,
    double totalBalance,
  ) {
    if (assets.isEmpty || totalBalance <= 0) return null;
    var weighted = 0.0;
    for (final asset in assets) {
      if (asset.balanceBrl <= 0) continue;
      final vol = _realizedVolatilityPct(asset.sparkline);
      if (vol == null) return null;
      weighted += vol * (asset.balanceBrl / totalBalance);
    }
    return weighted;
  }

  double? _realizedVolatilityPct(List<double> prices) {
    if (prices.length < 5) return null;
    final returns = <double>[];
    for (var i = 1; i < prices.length; i++) {
      final previous = prices[i - 1];
      final current = prices[i];
      if (previous <= 0 || current <= 0) return null;
      returns.add(math.log(current / previous));
    }
    if (returns.length < 2) return null;
    final mean = returns.reduce((a, b) => a + b) / returns.length;
    var variance = 0.0;
    for (final value in returns) {
      final delta = value - mean;
      variance += delta * delta;
    }
    final stdev = math.sqrt(variance / (returns.length - 1));
    return stdev * math.sqrt(252) * 100;
  }

  double _correlationBetween(AssetClass a, AssetClass b) {
    if (a == b) return 1.0;
    final pair = {a, b};
    if (pair.containsAll({AssetClass.acoesBr, AssetClass.fiis})) return 0.58;
    if (pair.containsAll({AssetClass.acoesBr, AssetClass.stocksEua})) return 0.34;
    if (pair.containsAll({AssetClass.acoesBr, AssetClass.tesouro})) return -0.18;
    if (pair.containsAll({AssetClass.acoesBr, AssetClass.rendaFixa})) return -0.12;
    if (pair.containsAll({AssetClass.fiis, AssetClass.tesouro})) return 0.22;
    if (pair.containsAll({AssetClass.tesouro, AssetClass.rendaFixa})) return 0.85;
    if (pair.containsAll({AssetClass.tesouro, AssetClass.previdenciaOutros})) {
      return 0.72;
    }
    if (pair.containsAll({AssetClass.rendaFixa, AssetClass.previdenciaOutros})) {
      return 0.78;
    }
    return 0.15;
  }
}

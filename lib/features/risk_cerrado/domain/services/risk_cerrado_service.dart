import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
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
    this.report,
    this.estimatedSharpe,
    required this.top3ConcentrationPct,
    required this.correlationClasses,
    required this.correlationMatrix,
    required this.cerradoAllocations,
  });

  final double? weightedVolatilityPct;
  final RiskReport? report;
  String caption(String key) => portfolioCaption(report, key);

  static String portfolioCaption(RiskReport? report, String key) =>
      PortfolioRiskMetrics.portfolioCaption(report, key);

  static String sampleCaption(RiskMetric? metric) =>
      PortfolioRiskMetrics.sampleCaption(metric);

  RiskMetric? pair(int x, int y) {
    final a = correlationClasses[x].label, b = correlationClasses[y].label;
    for (final p in report?.pairs ?? const <RiskPair>[]) {
      if (p.scope == 'class' &&
          ((p.left == a && p.right == b) || (p.left == b && p.right == a))) {
        return p.correlation;
      }
    }
    return null;
  }

  final double? weightedBeta;
  final double? estimatedSharpe;
  final double top3ConcentrationPct;
  double get hhi => PortfolioRiskMetrics.hhi(
    cerradoAllocations.map((row) => row.currentWeightPct),
  );
  final List<AssetClass> correlationClasses;
  final List<List<double?>> correlationMatrix;
  final List<CerradoAssetAllocation> cerradoAllocations;

  /// The two different classes that moved together the most.
  ({int left, int right, double value})? get closestPair {
    ({int left, int right, double value})? closest;
    for (var i = 0; i < correlationMatrix.length; i++) {
      for (var j = i + 1; j < correlationMatrix.length; j++) {
        final value = correlationMatrix[i][j];
        if (value != null && (closest == null || value > closest.value)) {
          closest = (left: i, right: j, value: value);
        }
      }
    }
    return closest;
  }

  @override
  List<Object?> get props => [
    weightedVolatilityPct,
    report,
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

  static ({
    double exposed,
    double impact,
    double projected,
    double covered,
    double observedImpact,
  })
  simulate({
    required List<CerradoAssetAllocation> rows,
    required double total,
    required double equityShock,
    double? duration,
    List<RateExposure> rates = const [],
  }) {
    final fixed = duration != null;
    final exposed = rows
        .where(
          (row) => fixed
              ? const {
                  AssetClass.tesouro,
                  AssetClass.rendaFixa,
                }.contains(row.assetClass)
              : const {
                  AssetClass.etfs,
                  AssetClass.acoesBr,
                  AssetClass.fiis,
                  AssetClass.fundosListados,
                  AssetClass.bdrs,
                  AssetClass.stocksEua,
                  AssetClass.cripto,
                }.contains(row.assetClass),
        )
        .fold<double>(
          0,
          (sum, row) => sum + math.max(0.0, row.currentBalanceBrl),
        );
    double covered = 0, observedImpact = 0;
    if (fixed) {
      for (final r in rates) {
        final amount = r.balance, impact = r.impact200Bp;
        if (impact == null || amount == null) continue;
        if (amount <= 0 || covered + amount > exposed + 0.001) continue;
        covered += amount;
        observedImpact += impact;
      }
    }
    final impact = duration == null
        ? exposed * equityShock.clamp(-1.0, 0.0)
        : observedImpact - (exposed - covered) * .02 * duration.clamp(0, 10);
    return (
      covered: covered,
      observedImpact: observedImpact,
      exposed: exposed,
      impact: impact,
      projected: math.max(0.0, total + impact),
    );
  }

  RiskMetricsSummary compute({
    required List<PortfolioAssetEntity> assets,
    required Map<String, int> cerradoNotes,
    double newContributionBrl = 0.0,
    RiskReport? report,
    double? selicRefPct,
  }) {
    final metrics = PortfolioRiskMetrics(report);

    final cerradoAllocations = computeCerradoContribution(
      assets: assets,
      cerradoNotes: cerradoNotes,
      newContributionBrl: newContributionBrl,
    );

    const classes = AssetClass.values;
    final matrix = List.generate(
      classes.length,
      (_) => List<double?>.filled(classes.length, null),
    );
    for (final p in report?.pairs ?? const <RiskPair>[]) {
      if (p.scope != 'class') continue;
      final i = classes.indexWhere((c) => c.label == p.left),
          j = classes.indexWhere((c) => c.label == p.right);
      if (i >= 0 && j >= 0) {
        matrix[i][j] = matrix[j][i] = PortfolioRiskMetrics.read(p.correlation);
      }
    }
    return RiskMetricsSummary(
      report: report,
      weightedVolatilityPct: metrics.weightedVolatilityPct,
      weightedBeta: metrics.weightedBeta,
      estimatedSharpe: metrics.estimatedSharpe,
      top3ConcentrationPct: PortfolioRiskMetrics.topThreePct(assets),
      correlationClasses: classes,
      correlationMatrix: matrix,
      cerradoAllocations: cerradoAllocations,
    );
  }

  /// Preserve the confirmed row order during editing, even when gaps change.
  List<CerradoAssetAllocation> preview({
    required List<PortfolioAssetEntity> assets,
    required Map<String, int> notes,
    required double contribution,
    required List<CerradoAssetAllocation> original,
  }) {
    final rows = computeCerradoContribution(
      assets: assets,
      cerradoNotes: notes,
      newContributionBrl: contribution,
    );
    final byTicker = {for (final row in rows) row.ticker: row};
    return [for (final row in original) byTicker[row.ticker] ?? row];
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

    final safeContribution =
        newContributionBrl.isFinite && newContributionBrl > 0
        ? newContributionBrl
        : 0.0;
    final totalBalance = PortfolioRiskMetrics.positiveBalance(assets);
    final futureTotal = totalBalance + safeContribution;

    final scores = <String, int>{
      for (final a in assets)
        a.ticker.toUpperCase(): (cerradoNotes[a.ticker.toUpperCase()] ?? 5)
            .clamp(1, 10),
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

    // Reconcile the displayed amounts to the contribution, including cents.
    final cents = (safeContribution * 100).round();
    final amounts = <String, int>{};
    if (totalDeficit > 0) {
      final exact = deficits.map(
        (k, v) => MapEntry(k, cents * (v / totalDeficit)),
      );
      amounts.addAll(exact.map((k, v) => MapEntry(k, v.floor())));
      final order = exact.keys.toList()
        ..sort((a, b) {
          final cmp = (exact[b]! - amounts[b]!).compareTo(
            exact[a]! - amounts[a]!,
          );
          return cmp == 0 ? a.compareTo(b) : cmp;
        });
      for (final k in order.take(
        cents - amounts.values.fold<int>(0, (a, b) => a + b),
      )) {
        amounts[k] = amounts[k]! + 1;
      }
    }
    final result = assets.map((asset) {
      final key = asset.ticker.toUpperCase();
      final score = scores[key]!;
      final currentWeight = PortfolioRiskMetrics.weightPct(
        asset.balanceBrl,
        totalBalance,
      );
      final idealWeight = totalScore > 0 ? (score / totalScore) * 100.0 : 0.0;
      final gap = currentWeight - idealWeight;

      double suggested = 0.0;
      if (safeContribution > 0) {
        if (totalDeficit > 0) {
          suggested = (amounts[key] ?? 0) / 100;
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
}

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
    this.report,
    this.estimatedSharpe,
    required this.top3ConcentrationPct,
    required this.correlationClasses,
    required this.correlationMatrix,
    required this.cerradoAllocations,
  });

  final double? weightedVolatilityPct;
  final Map? report;
  String caption(String key) => portfolioCaption(report, key);

  static String portfolioCaption(Map? report, String key) {
    final metric = report?['portfolio']?[key];
    if (key == 'beta' &&
        metric?['value'] == null &&
        (metric?['n'] ?? 0) == 0 &&
        report?['benchmarkSource'] == null) {
      return 'Sem histórico do IBOV';
    }
    final prefix = key == 'sharpe' ? 'Excesso sobre CDI · ' : '';
    final source = metric?['estimate'] == 'daily_twr_with_rdb'
        ? 'Estimado · TWR com RDB · '
        : '';
    final sample = metric?['value'] == null
        ? sampleCaption(metric)
        : "${metric['n']} meses";
    return '$prefix$source$sample';
  }

  static String sampleCaption(Object? metric) {
    final map = metric is Map ? metric : null;
    final n = map?['n'] ?? 0;
    final reason = switch (map?['reason']) {
      'constant_benchmark' => 'IBOV sem variância',
      'constant_series' => 'Série constante',
      'constant_excess' => 'Excesso constante',
      _ => map?['value'] == null ? 'Mínimo de 12 meses' : 'Meses comuns',
    };
    return '$reason · n=$n';
  }

  Map? pair(int x, int y) {
    final a = correlationClasses[x].label, b = correlationClasses[y].label;
    for (final p in (report?['pairs'] as List? ?? const []).whereType<Map>()) {
      if (p['scope'] == 'class' &&
          ((p['left'] == a && p['right'] == b) ||
              (p['left'] == b && p['right'] == a))) {
        return p['correlation'] as Map?;
      }
    }
    return null;
  }

  final double? weightedBeta;
  final double? estimatedSharpe;
  final double top3ConcentrationPct;
  double get hhi => cerradoAllocations.fold<double>(
    0,
    (sum, row) => row.currentWeightPct > 0
        ? sum + row.currentWeightPct * row.currentWeightPct
        : sum,
  );
  final List<AssetClass> correlationClasses;
  final List<List<double?>> correlationMatrix;
  final List<CerradoAssetAllocation> cerradoAllocations;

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
    List rates = const [],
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
      for (final r in rates.whereType<Map>()) {
        if (r['impact200Bp'] is! num || r['balance'] is! num) continue;
        final amount = (r['balance'] as num).toDouble();
        if (amount <= 0 || covered + amount > exposed + 0.001) continue;
        covered += amount;
        observedImpact += (r['impact200Bp'] as num).toDouble();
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
    Map? report,
    double? selicRefPct,
  }) {
    final totalBalance = assets.fold<double>(
      0.0,
      (sum, a) => sum + (a.balanceBrl > 0 ? a.balanceBrl : 0.0),
    );
    double? read(Object? metric) {
      if (metric is! Map ||
          metric['n'] is! num ||
          (metric['n'] as num) < 12 ||
          metric['value'] is! num) {
        return null;
      }
      final v = (metric['value'] as num).toDouble();
      return v.isFinite ? v : null;
    }

    final stats = report?['portfolio'];
    final weightedVol = read(stats?['volatility']);
    final weightedBeta = read(stats?['beta']);
    final sharpe = read(stats?['sharpe']);

    final sortedByBalance = assets.where((a) => a.balanceBrl > 0).toList()
      ..sort((a, b) => b.balanceBrl.compareTo(a.balanceBrl));
    final top3Conc = totalBalance > 0
        ? sortedByBalance
              .take(3)
              .fold<double>(
                0.0,
                (s, a) => s + (a.balanceBrl / totalBalance) * 100.0,
              )
        : 0.0;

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
    for (final p in (report?['pairs'] as List? ?? const []).whereType<Map>()) {
      if (p['scope'] != 'class') continue;
      final i = classes.indexWhere((c) => c.label == p['left']),
          j = classes.indexWhere((c) => c.label == p['right']);
      if (i >= 0 && j >= 0) {
        matrix[i][j] = matrix[j][i] = read(p['correlation']);
      }
    }
    return RiskMetricsSummary(
      report: report,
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

    final safeContribution =
        newContributionBrl.isFinite && newContributionBrl > 0
        ? newContributionBrl
        : 0.0;
    final totalBalance = assets.fold<double>(
      0.0,
      (sum, a) => sum + (a.balanceBrl > 0 ? a.balanceBrl : 0.0),
    );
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
      final currentWeight = totalBalance > 0
          ? (asset.balanceBrl / totalBalance) * 100.0
          : 0.0;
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

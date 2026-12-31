import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';

/// Observed metrics and weights shared by valuation, overview and risk.
/// A missing or insufficient sample stays distinct from a zero return.
final class PortfolioRiskMetrics {
  const PortfolioRiskMetrics(this.report);

  final RiskReport? report;
  double? get weightedVolatilityPct => read(report?.portfolio?.volatility);
  double? get weightedBeta => read(report?.portfolio?.beta);
  double? get estimatedSharpe => read(report?.portfolio?.sharpe);

  static double? read(RiskMetric? metric) {
    final value = metric?.value;
    return (metric?.n ?? 0) >= 12 && value != null && value.isFinite
        ? value
        : null;
  }

  static String portfolioCaption(RiskReport? report, String key) {
    final metric = report?.portfolio?.metric(key);
    if (key == 'beta' &&
        metric?.value == null &&
        (metric?.n ?? 0) == 0 &&
        report?.benchmarkSource == null) {
      return 'Sem histórico do Ibovespa';
    }
    final source = metric?.estimate == 'daily_twr_with_rdb'
        ? 'Estimado · '
        : '';
    final sample = metric?.value == null
        ? sampleCaption(metric)
        : '${metric?.n} meses analisados';
    return '$source$sample';
  }

  /// O selo vem com o valor. Sem ele, vale só o que falta.
  static String sampleCaption(RiskMetric? metric) {
    final n = metric?.n ?? 0;
    return switch (metric?.reason) {
      'constant_benchmark' => 'Ibovespa sem variação no período',
      'constant_series' ||
      'constant_excess' => 'Resultado sem variação no período',
      _ when metric?.value == null => 'Precisa de 12 meses. Há $n',
      _ => '${metric?.estimate == null ? '' : 'Estimado · '}$n meses em comum',
    };
  }

  /// "5 de 14 meses estimados". Nulo quando a API não diz quantos.
  static String? estimatedMonths(RiskMetric? metric) =>
      switch (metric?.estimatedN) {
        final count? when count > 0 =>
          '$count de ${metric?.n ?? count} meses '
              '${count == 1 ? 'estimado' : 'estimados'}',
        _ => null,
      };

  /// Same bands wherever the diversification is shown.
  static String diversification(double hhi) => hhi <= 0
      ? 'Sem posição'
      : hhi < 1500
      ? 'Diversificada'
      : hhi < 2500
      ? 'Moderada'
      : 'Concentrada';

  /// The number behind [diversification], for the explanation.
  static String? diversificationDetail(double hhi) =>
      hhi <= 0 ? null : 'Índice da sua carteira: ${hhi.round()} de 10.000';

  /// Readings compare with a reference and never judge the result.
  static String? betaReading(double? beta) => beta == null
      ? null
      : beta < .95
      ? 'Oscila menos que o Ibovespa'
      : beta > 1.05
      ? 'Oscila mais que o Ibovespa'
      : 'Oscila como o Ibovespa';

  /// Zero equals the CDI. Anything shown as 0,00 reads as equal.
  static String? sharpeReading(double? sharpe) => sharpe == null
      ? null
      : sharpe >= .005
      ? 'Rendeu acima do CDI'
      : sharpe <= -.005
      ? 'Rendeu abaixo do CDI'
      : 'Rendeu igual ao CDI';

  static double topThreePct(List<PortfolioAssetEntity> assets) {
    final total = positiveBalance(assets);
    final balances = [
      for (final a in assets)
        if (a.balanceBrl > 0) a.balanceBrl,
    ]..sort((a, b) => b.compareTo(a));
    return balances
        .take(3)
        .fold<double>(0, (sum, balance) => sum + weightPct(balance, total));
  }

  static double positiveBalance(List<PortfolioAssetEntity> assets) =>
      assets.fold<double>(
        0.0,
        (sum, a) => sum + (a.balanceBrl > 0 ? a.balanceBrl : 0.0),
      );

  static double weightPct(double balance, double total) =>
      total > 0 ? (balance / total) * 100.0 : 0.0;

  static double hhi(Iterable<double> weights) => weights.fold<double>(
    0,
    (sum, weight) => weight > 0 ? sum + weight * weight : sum,
  );

  static double concentration(List<PortfolioAssetEntity> assets) {
    final total = positiveBalance(assets);
    return hhi(assets.map((a) => weightPct(a.balanceBrl, total)));
  }
}

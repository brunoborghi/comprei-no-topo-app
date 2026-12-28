import 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_contribution.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_risk_return_scatter.dart';

import '../../domain/entities/management_report.dart';
import '../../domain/entities/portfolio_enums.dart';
import '../../domain/entities/portfolio_reports.dart';
import '../../domain/entities/portfolio_snapshot.dart';
import '../../domain/services/management_volatility.dart';
import '../../domain/services/portfolio_risk_metrics.dart';

/// O que os blocos das lentes desenham, tirado do que o servidor já calculou.
/// Só organiza: a tela guarda o resultado enquanto a carteira for a mesma.
final class OverviewLensData {
  const OverviewLensData._({
    required this.months,
    required this.risk,
    required this.contribution,
    required this.volatility,
  });

  factory OverviewLensData.of(
    PortfolioSnapshot snapshot,
    PortfolioSummaryEntity? summary,
  ) {
    final report = snapshot.returnReport;
    return OverviewLensData._(
      months: _months(snapshot.managementReturns.primary, report),
      risk: summary == null ? null : _risk(snapshot, summary),
      contribution: _contribution(snapshot),
      volatility: _volatility(report),
    );
  }

  /// Retorno de cada mês, com o CDI. Nulo sem a série mensal.
  final List<CntMonthReturn>? months;

  /// Nulo sem o relatório de risco.
  final ({List<CntRiskPoint> classes, CntRiskReference portfolio})? risk;

  /// Valor atual menos custo, por classe. Cada posição sem preço entra nula.
  final List<CntContributionPart> contribution;

  /// A mesma oscilação de "Saúde e risco da carteira".
  final ({double? pct, String caption}) volatility;

  static ({double? pct, String caption}) _volatility(ReturnReport? report) {
    final observed = PortfolioRiskMetrics(report?.risk).weightedVolatilityPct;
    final estimate = report?.risk?.portfolio?.volatility?.value == null
        ? estimateVolatility(report)
        : null;
    return (
      pct: observed ?? estimate?.pct,
      caption: estimate == null
          ? PortfolioRiskMetrics.portfolioCaption(report?.risk, 'volatility')
          : 'Estimado · ${estimate.months} meses analisados',
    );
  }

  static List<CntMonthReturn>? _months(
    ManagementWindow? series,
    ReturnReport? report,
  ) {
    if (series == null) return null;
    final cdi = {
      for (final point in report?.portfolio?.points ?? const <ReturnPoint>[])
        ?point.input.month: point.input.cdiPct,
    };
    return [
      for (final m in series.months)
        if (ManagementReport.monthIndex(m.month) case final index?)
          CntMonthReturn(
            year: index ~/ 12,
            month: index % 12 + 1,
            pct: m.available ? m.returnPct : null,
            cdiPct: cdi[m.month],
            open: m.provisional || _running(m.month, series.through),
          ),
    ];
  }

  /// [through] cai em [month] antes do último dia dele.
  static bool _running(String month, String through) {
    final day = through.startsWith('$month-')
        ? DateTime.tryParse(through)
        : null;
    return day != null && day.day < DateTime(day.year, day.month + 1, 0).day;
  }

  static ({List<CntRiskPoint> classes, CntRiskReference portfolio})? _risk(
    PortfolioSnapshot snapshot,
    PortfolioSummaryEntity summary,
  ) {
    final report = snapshot.returnReport, risk = report?.risk;
    final through = risk?.through;
    final end = through == null || through.length < 7
        ? null
        : ManagementReport.monthIndex(through.substring(0, 7));
    if (report == null || risk == null || end == null) return null;

    // Todos nos mesmos 12 meses fechados, até o último do relatório de risco.
    double? year(Map<int, double> returns) =>
        compoundPct([for (var i = end - 11; i <= end; i++) returns[i]]);
    int run(Map<int, double> returns) {
      var n = 0;
      while (returns.containsKey(end - n)) {
        n++;
      }
      return n;
    }

    Map<int, double> byMonth(ReturnSeries? series) => {
      for (final p in series?.points ?? const <ReturnPoint>[])
        if ((ManagementReport.monthIndex(p.input.month), p.returnPct)
            case (final index?, final pct?) when p.gap == null)
          index: pct,
    };

    return (
      classes: [
        for (final entry in summary.allocations)
          if (entry.balanceBrl > 0)
            () {
              final label = entry.assetClass.label;
              final volatility = risk.rows
                  .where((r) => r.scope == 'class' && r.key == label)
                  .firstOrNull
                  ?.volatility;
              final returns = byMonth(
                report.classes.where((s) => s.key == label).firstOrNull,
              );
              final measured = volatility?.n ?? 0, known = run(returns);
              return CntRiskPoint(
                label: label,
                volatilityPct: PortfolioRiskMetrics.read(volatility),
                returnPct: year(returns),
                weightPct: entry.actualPct,
                months: measured < known ? measured : known,
              );
            }(),
      ],
      portfolio: CntRiskReference(
        'Carteira',
        volatilityPct: _volatility(report).pct,
        returnPct: year({
          for (final m
              in snapshot.managementReturns.primary?.months ??
                  const <ManagementMonth>[])
            if ((ManagementReport.monthIndex(m.month), m.returnPct)
                case (final index?, final pct?)
                when m.available && !m.provisional)
              index: pct,
        }),
      ),
    );
  }

  static List<CntContributionPart> _contribution(PortfolioSnapshot snapshot) {
    final results = <AssetClass, double>{};
    final unpriced = <CntContributionPart>[];
    for (final asset in snapshot.assets) {
      if (asset.lacksValuation) {
        unpriced.add(CntContributionPart(asset.ticker, null));
      } else if (!asset.hasPricingGap) {
        results.update(
          asset.assetClass,
          (sum) => sum + asset.profitBrl,
          ifAbsent: () => asset.profitBrl,
        );
      }
    }
    return [
      for (final MapEntry(:key, :value) in results.entries)
        CntContributionPart(key.label, value),
      ...unpriced,
    ];
  }
}

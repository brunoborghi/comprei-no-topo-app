import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/overview_income.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

/// Leva à Visão geral os números da tela Proventos, com o mesmo serviço. Guarda
/// a última conta: uma cotação nova não muda provento nem custo.
class OverviewIncomeReader {
  static const _ledger = DividendLedgerService(DividendsAnalyticsService());

  List<Object?>? _inputs;
  OverviewIncome? _income;

  /// Nulo quando a conta ainda depende dos eventos que só a tela Proventos busca.
  OverviewIncome? read(
    PortfolioSnapshot snapshot,
    String ownerId, {
    DateTime? now,
  }) {
    final asOf = now ?? DateTime.now();
    final invested = snapshot.assets.fold(0.0, (sum, a) => sum + a.investedBrl);
    final inputs = <Object?>[
      snapshot.dividendsSummary,
      snapshot.transactions,
      snapshot.returnReport,
      snapshot.revision,
      ownerId,
      invested,
      snapshot.assets.length,
      DateTime(asOf.year, asOf.month, asOf.day),
    ];
    final last = _inputs;
    if (last != null &&
        inputs.indexed.every(
          (e) => identical(e.$2, last[e.$1]) || e.$1 > 2 && e.$2 == last[e.$1],
        )) {
      return _income;
    }
    _inputs = inputs;
    return _income = _calculate(snapshot, ownerId, asOf, invested);
  }

  static OverviewIncome? _calculate(
    PortfolioSnapshot snapshot,
    String ownerId,
    DateTime asOf,
    double invested,
  ) {
    if (_ledger.tickersFor(snapshot).isNotEmpty) return null;
    final report = _ledger.calculate(
      snapshot: snapshot,
      ownerId: ownerId,
      asOf: asOf,
    );
    final summary = report.summary;
    return OverviewIncome(
      year: summary.referenceYear,
      receivedByMonth: summary.monthlyComparison.map((m) => m.currentYearBrl),
      announcedByMonth: summary.announcedByMonth,
      averageYearBrl: summary.averagePerMonthBrl,
      received12mBrl: summary.total12mBrl,
      average12mBrl: summary.monthlyAverageBrl,
      yieldOnCostPct: invested > 0 ? summary.averageYocPct : null,
      currentMonth: asOf.month - 1,
      partial: report.partialBook,
    );
  }
}

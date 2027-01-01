import 'package:comprei_no_topo_app/features/dividends/domain/services/income_status.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_input.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';

/// A API devolve no máximo tantos proventos, do mais recente ao mais antigo.
const _entriesLimit = 500;
const _year = 12;

/// Os campos da carteira que alimentam os achados.
Object insightFields(PortfolioView view) => (
  view.ownerId,
  view.isAuthenticated,
  view.status,
  view.readInProgress,
  view.readFailed,
  view.snapshot.revision,
  view.snapshot.wealthRevision,
  view.snapshot.assets,
  view.snapshot.returnReport,
  view.snapshot.dividendsSummary,
  view.snapshot.fromPeakPct,
  view.snapshot.hasOwnTargets,
  view.summary?.allocations,
  view.summary?.top3ConcentrationPct,
);

/// Traduz a leitura da carteira para o motor. Nula enquanto ela não chegou. [now]
/// é o instante atual.
InsightInput? insightReading(
  PortfolioView view, {
  DateTime? now,
  List<InsightShare>? sectors,
  List<Thesis>? theses,
  Map<String, List<InsightVacancy>>? vacancy,
}) {
  final summary = view.summary, snapshot = view.snapshot;
  if (summary == null) return null;
  // O dia é o de Brasília, como na Travessia.
  final today = (now ?? DateTime.now()).toUtc().subtract(
    const Duration(hours: 3),
  );
  final total = PortfolioRiskMetrics.positiveBalance(snapshot.assets);
  final dividends = snapshot.dividendsSummary;
  final entries =
      dividends?.entries ?? const <ConsolidatedDividendEntryEntity>[];
  return InsightInput(
    // A revisão só vem quando a API confirma que a história está inteira.
    complete: snapshot.revision != null,
    now: today,
    assets: [
      for (final asset in snapshot.assets)
        (
          ticker: asset.ticker.trim().toUpperCase(),
          assetClass: asset.assetClass,
          sector: asset.sector.trim().isEmpty ? null : asset.sector,
          weightPct: PortfolioRiskMetrics.weightPct(asset.balanceBrl, total),
        ),
    ],
    classes: [
      // Sem meta gravada, as sugeridas não valem como meta.
      for (final item
          in snapshot.hasOwnTargets
              ? summary.allocations
              : const <ClassAllocationEntry>[])
        (
          assetClass: item.assetClass,
          actualPct: item.actualPct,
          targetPct: item.targetPct,
          deviationPp: item.deviationPp,
        ),
    ],
    topThreePct: total > 0 ? summary.top3ConcentrationPct : null,
    incomeShare: _shares(dividends),
    incomeEntries: [
      for (final entry in entries)
        if (_day(entry.date) case final date?)
          (
            ticker: entry.ticker.trim().toUpperCase(),
            date: date,
            exDate: _day(entry.exDate),
            totalBrl: entry.netTotalBrl,
            received: isReceivedIncome(entry.status),
          ),
    ],
    incomeEntriesSince: entries.length < _entriesLimit
        ? null
        : _day(entries.last.date),
    pairs: [
      for (final pair
          in snapshot.returnReport?.risk?.pairs ?? const <RiskPair>[])
        if ((pair.left, pair.right, PortfolioRiskMetrics.read(pair.correlation))
            case (final left?, final right?, final value?)
            when pair.scope == 'instrument')
          (
            first: left,
            second: right,
            correlation: value,
            months: pair.correlation!.n!,
          ),
    ],
    fromPeakPct: snapshot.fromPeakPct,
    months: _months(snapshot, today),
    sectors: sectors,
    theses: theses,
    vacancy: vacancy,
  );
}

/// A parte de cada ativo nos últimos 12 meses. O `sharePct` da leitura é sobre
/// a história inteira.
List<InsightShare> _shares(DividendsConsolidatedSummaryEntity? dividends) {
  final payers = [
    for (final item
        in dividends?.byTicker ?? const <ConsolidatedDividendsByTickerEntity>[])
      if (item.total12mBrl.isFinite && item.total12mBrl > 0) item,
  ];
  final total = payers.fold<double>(0, (sum, item) => sum + item.total12mBrl);
  return [
    for (final item in payers)
      (
        name: item.ticker.trim().toUpperCase(),
        sharePct: item.total12mBrl / total * 100,
      ),
  ];
}

/// Os 12 últimos meses fechados com o CDI publicado, com o retorno de cada um: os mesmos números da
/// pergunta sobre os índices. `monthlyProfitability` traz o acumulado.
List<InsightMonth> _months(PortfolioSnapshot snapshot, DateTime today) {
  final report = snapshot.returnReport;
  final through = DateTime.tryParse(report?.through ?? '');
  if (report == null || through == null) return const [];
  final whole =
      through.day == DateTime.utc(through.year, through.month + 1, 0).day;
  final covered = through.year * 12 + through.month - 1 - (whole ? 0 : 1);
  final ended = today.year * 12 + today.month - 2;
  final last = covered < ended ? covered : ended;
  final cdi = {
    for (final point in report.portfolio?.points ?? const <ReturnPoint>[])
      if (point.input.cdiPct case final rate? when rate.isFinite)
        point.input.month: rate,
  };
  final months = [
    for (final item
        in snapshot.managementReturns.primary?.months ??
            const <ManagementMonth>[])
      if ((ManagementReport.monthIndex(item.month), item.returnPct)
          case (final index?, final rate?)
          when index <= last &&
              item.available &&
              !item.provisional &&
              rate.isFinite)
        (month: item.month, portfolioPct: rate, cdiPct: cdi[item.month]),
  ]..sort((a, b) => a.month.compareTo(b.month));
  // O CDI do último mês chega depois. Até lá, vale a janela que já fechou.
  while (months.isNotEmpty && months.last.cdiPct == null) {
    months.removeLast();
  }
  return months.length <= _year
      ? months
      : months.sublist(months.length - _year);
}

/// A vacância publicada de um fundo. Vazia quando ele não tem imóveis ou a fonte
/// não a traz.
List<InsightVacancy> vacancyReading(FiiInsight? fund) => [
  for (final point in fund?.vacancyHistory ?? const <FiiVacancyPoint>[])
    if (point.vacancyPct case final pct?)
      (
        month: point.referenceDate.toIso8601String().substring(0, 7),
        vacancyPct: pct,
      ),
];

DateTime? _day(String raw) {
  final date = DateTime.tryParse(raw.trim());
  return date == null ? null : DateTime.utc(date.year, date.month, date.day);
}

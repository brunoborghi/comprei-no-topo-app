import 'package:comprei_no_topo_app/app/landing/candles.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/asset_class_summary_service.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/asset_class_row.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/position_summit.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/purchase_reading_scope.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/statement_widgets.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/asset_comparison.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/fire_answer.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/findings_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_line_tab.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_portfolio_chips.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_indices_and_news_row.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_issues.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/allocation_goals_card.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_issue_details.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/models/risk_drawdown_view.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/widgets/risk_drawdown_card.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_topos_fixture.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_market.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_portfolio.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_snapshot.dart';
import 'package:material_ui/material_ui.dart';

/// Os blocos de uma miniatura, um embaixo do outro.
Widget _stack(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  mainAxisSize: MainAxisSize.min,
  spacing: CntSpace.x3,
  children: children,
);

/// A altura do desenho no palco: o que sobra de [room] depois de [chrome], os
/// textos e as folgas da miniatura. Sem [room], a do próprio gráfico.
double? _plot(BuildContext context, double? room, double chrome) => room == null
    ? null
    : (room - chrome * MediaQuery.textScalerOf(context).scale(1)).clamp(
        _leastPlot,
        CntChartTheme.heightCompact,
      );
const _leastPlot = 72.0;

/// O ativo de que a miniatura fala: selo de letras, código, nome e um valor.
class _AssetHeading extends StatelessWidget {
  const _AssetHeading(this.asset, {required this.value, required this.change});

  final PortfolioAssetEntity asset;
  final double value;
  final double change;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Row(
      spacing: CntSpace.x3,
      children: [
        CntAssetLogo(
          ticker: asset.ticker,
          accentColor: context.cnt.assetClassColor(asset.assetClass.label),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(asset.ticker, style: t.sectionTitle),
              Text(asset.name, style: t.label),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(CntFormat.brl(value), style: t.bodyStrong),
            CntDelta(change),
          ],
        ),
      ],
    );
  }
}

/// Cotação e velas. Sem o gráfico do TradingView: ele é uma WebView e pede dado
/// da API.
class MarketMiniature extends StatelessWidget {
  const MarketMiniature({super.key, this.room});

  /// A altura disponível no palco. Nula no painel de detalhe.
  final double? room;

  /// Pregões à vista: um trimestre no palco e seis meses no painel.
  static const _few = 62, _many = 124;

  @override
  Widget build(BuildContext context) {
    final asset = showcaseSnapshot.assets.first;
    final large = room == null;
    final bars = showcaseCandles.sublist(
      showcaseCandles.length - (large ? _many : _few),
    );
    return CntSectionCard(
      child: _stack([
        _AssetHeading(
          asset,
          value: asset.currentPrice,
          change: asset.priceChangePct,
        ),
        SampleCandles(
          bars: bars,
          height: _plot(context, room, 128) ?? CntChartTheme.heightMedium,
          interactive: large,
        ),
        // Trocar de ativo pediria outra série.
        if (large)
          IgnorePointer(
            child: ExcludeFocus(
              child: MarketQuoteStrip(
                quotes: showcaseQuotes,
                selectedSymbol: asset.ticker,
                nowUtc: showcaseNow,
                onSelectSymbol: (_) {},
              ),
            ),
          ),
      ]),
    );
  }
}

/// A posição contra o topo dela, com um alfinete por compra. No painel, também o
/// que as compras dizem e as classes da carteira.
class AssetsMiniature extends StatelessWidget {
  const AssetsMiniature({super.key, this.room});

  /// A altura disponível no palco. Nula no painel de detalhe.
  final double? room;

  static final _groups = const AssetClassSummaryService().groupByClass(
    showcaseSnapshot.assets,
    portfolioTotalBrl: showcaseSummary.totalBalanceBrl,
  );

  @override
  Widget build(BuildContext context) {
    final asset = showcaseSnapshot.assets.first;
    final large = room == null;
    final purchases = [
      for (final tx in showcasePurchases)
        if (tx.ticker == asset.ticker) tx,
    ];
    return PurchaseReadingHost(
      ticker: asset.ticker,
      transactions: purchases,
      load: () => const LoadMarketCandles(ShowcaseMarket()),
      child: _stack([
        CntSectionCard(
          child: _stack([
            _AssetHeading(
              asset,
              value: asset.balanceBrl,
              change: asset.personalReturnPct!,
            ),
            if (large)
              PositionSummit(
                asset: asset,
                points: showcasePositionMonths,
                transactions: purchases,
                masked: false,
              )
            else
              PositionSummit.chart(
                asset: asset,
                points: showcasePositionMonths,
                transactions: purchases,
                masked: false,
                plotHeight: _plot(context, room, 108),
              ),
          ]),
        ),
        if (large)
          CntCardSurface(
            padding: const EdgeInsets.symmetric(vertical: CntSpace.x2),
            child: Column(
              children: [
                for (final group in _groups)
                  AssetClassRow(
                    group: group,
                    classReturn: group.profitabilityPct,
                    expanded: false,
                    onToggle: null,
                  ),
              ],
            ),
          ),
      ]),
    );
  }
}

/// A maior queda. No painel, também quanto cada classe está longe da meta.
class RiskMiniature extends StatelessWidget {
  const RiskMiniature({super.key, this.room});

  /// A altura disponível no palco. Nula no painel de detalhe.
  final double? room;

  static final _drawdown = RiskDrawdownView.of(
    showcaseSnapshot,
    showcaseValuation,
  )!;

  @override
  Widget build(BuildContext context) => _stack([
    RiskDrawdownCard(_drawdown, plotHeight: _plot(context, room, 154)),
    if (room == null)
      CntSectionCard(
        title: CntTerm.desvioDaMeta.label,
        child: AllocationGaps(
          summary: showcaseValuation,
          targets: showcaseSnapshot.classTargets,
        ),
      ),
  ]);
}

/// Os proventos do ano, mês a mês. No painel, também os últimos recebidos.
class DividendsMiniature extends StatelessWidget {
  const DividendsMiniature({super.key, this.room});

  /// A altura disponível no palco. Nula no painel de detalhe.
  final double? room;

  static final _months = [
    for (var month = 1; month <= 12; month++)
      () {
        double of(AssetClass assetClass) => showcaseIncome
            .where(
              (tx) =>
                  tx.assetClass == assetClass && tx.parsedDate!.month == month,
            )
            .fold(0, (sum, tx) => sum + tx.totalBrl);
        final classes = {
          for (final asset in showcaseSnapshot.assets)
            if (of(asset.assetClass) case final total when total > 0)
              asset.assetClass.label: total,
        };
        return MonthlyDividendBarPoint(
          monthLabel: CntFormat.month(DateTime(2026, month)),
          received: classes.values.fold(0, (sum, value) => sum + value),
          announced: 0,
          estimated: 0,
          receivedByClass: classes,
        );
      }(),
  ];
  static const _chrome = 108.0;
  static final _total = _months.fold<double>(0, (sum, m) => sum + m.received);

  @override
  Widget build(BuildContext context) => _stack([
    CntSectionCard(
      title: 'Proventos em 2026',
      // No palco o desenho vem sem a leitura, e o total sobe para cá.
      subtitle: room == null ? null : '${CntFormat.brl(_total)} recebidos',
      child: SizedBox(
        height: _plot(context, room, _chrome),
        child: CntStackedDividendsChart(
          data: _months,
          isMasked: false,
          totalLabel: 'Total de 2026',
          averageBrl: _total / _months.length,
        ),
      ),
    ),
    if (room == null)
      CntSectionCard(
        title: 'Últimos recebidos',
        child: IgnorePointer(
          child: ExcludeFocus(
            child: StatementList(
              items: showcaseIncome.take(4).toList(),
              filterKey: 'exemplo',
              onOpen: (_) {},
            ),
          ),
        ),
      ),
  ]);
}

/// A aba Linha da Travessia. É um sliver, e aqui a rolagem é de quem a mostra.
/// No palco, só a leitura e o gráfico.
class JourneyMiniature extends StatelessWidget {
  const JourneyMiniature({super.key, this.room});

  /// A altura disponível no palco. Nula no painel de detalhe.
  final double? room;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    primary: false,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    slivers: [
      JourneyLineTab(
        journeyLinePrototype,
        plotHeight: _plot(context, room, 116),
      ),
    ],
  );
}

/// Os indicadores do alto e a evolução do patrimônio.
class OverviewMiniature extends StatelessWidget {
  const OverviewMiniature({super.key, required this.large});

  final bool large;

  static final _months = [
    for (final point in showcaseMonthlyWealth)
      WealthPoint(
        label: CntFormat.monthKey(point.label),
        wealth: point.wealth,
        invested: point.invested,
      ),
  ];

  static final _yieldOnCost =
      showcaseIncome.fold<double>(0, (sum, tx) => sum + tx.totalBrl) /
      showcaseSummary.totalInvestedBrl *
      100;

  @override
  Widget build(BuildContext context) => _stack([
    if (large)
      ExecutiveKpiStrip(
        summary: showcaseValuation,
        assetCount: showcaseSnapshot.assets.length,
        totalProfitabilityPct: showcaseOverview.returnPct,
        quotedAt: '30/12 às 18:05',
        yieldOnCostPct: _yieldOnCost,
      ),
    CntSectionCard(
      title: 'Evolução do patrimônio',
      child: CntSummitChart(data: _months, isMasked: false),
    ),
  ]);
}

/// Os achados da Bússola.
class CompassMiniature extends StatelessWidget {
  const CompassMiniature({super.key, required this.large});

  final bool large;

  static FindingView _finding(
    InsightKind kind,
    InsightTarget target,
    Map<String, num> metrics, {
    String subject = '',
    InsightLevel level = InsightLevel.info,
  }) => FindingView(
    Insight(
      id: insightId(kind, subject: subject, period: '2026T4'),
      kind: kind,
      level: level,
      subject: subject,
      metrics: metrics,
      target: target,
    ),
  );

  static final _findings = [
    _finding(
      InsightKind.assetWeight,
      InsightTarget.asset,
      {InsightMetric.pct: 31, InsightMetric.limit: 25},
      subject: 'TOPO3',
      level: InsightLevel.attention,
    ),
    _finding(InsightKind.belowPeak, InsightTarget.journeyLine, {
      InsightMetric.pct: 2.7,
    }),
    _finding(InsightKind.incomeRaise, InsightTarget.asset, {
      InsightMetric.pct: 22,
    }, subject: 'CUME11'),
  ];

  @override
  Widget build(BuildContext context) => FindingsTab(
    FindingsView(findings: large ? _findings : _findings.sublist(0, 2)),
  );
}

/// As movimentações, com o total do período em cima.
class StatementMiniature extends StatelessWidget {
  const StatementMiniature({super.key, required this.large});

  final bool large;

  static final _entries = [...showcaseIncome, ...showcasePurchases]
    ..sort((a, b) => b.date.compareTo(a.date));
  static final _totals = StatementTotals.calculate(_entries, showcaseNow);

  @override
  Widget build(BuildContext context) => CntSectionCard(
    child: _stack([
      if (large)
        StatementSummary(summary: _totals, payerOnly: false, loading: false),
      StatementList(
        items: _entries.take(large ? 7 : 4).toList(),
        filterKey: 'exemplo',
        onOpen: (_) {},
      ),
    ]),
  );
}

/// Uma pendência, com os ativos a conferir.
class IssuesMiniature extends StatelessWidget {
  const IssuesMiniature({super.key});

  static const _kind = IssueKind.paymentReview;

  @override
  Widget build(BuildContext context) => CntSectionCard(
    title: _kind.title,
    subtitle: _kind.effect,
    child: const IssueDetails(
      kind: _kind,
      items: [
        (label: 'CUME11 · 14/09/2026', ticker: 'CUME11', month: null),
        (label: 'TOPO3 · 28/09/2026', ticker: 'TOPO3', month: null),
        (label: 'TRVS34 · 20/05/2026', ticker: 'TRVS34', month: null),
      ],
    ),
  );
}

/// Os índices do dia, as projeções do Focus e as notícias.
class NewsMiniature extends StatelessWidget {
  const NewsMiniature({super.key});

  @override
  Widget build(BuildContext context) => MarketIndicesAndNewsRow(
    liveQuotes: showcaseIndices,
    isWide: false,
    news: showcaseNews,
    focusIndicators: showcaseFocus,
  );
}

/// A comparação de dois ativos.
class ExploreMiniature extends StatelessWidget {
  const ExploreMiniature({super.key});

  @override
  Widget build(BuildContext context) => const AssetComparison(
    tickers: ['TOPO3', 'PICO4'],
    rows: [
      ComparisonRow(
        group: 'Mercado',
        label: 'Cotação',
        values: [r'R$ 38,40', r'R$ 12,31'],
        periods: ['30/12/2026', '30/12/2026'],
      ),
      ComparisonRow(
        group: 'Preço',
        label: 'P/L',
        values: ['14,20', '9,80'],
        periods: ['2025', '2025'],
      ),
      ComparisonRow(
        group: 'Rentabilidade',
        label: 'ROE',
        values: ['18,4%', '12,1%'],
        periods: ['2025', '2025'],
      ),
      ComparisonRow(
        group: 'Renda',
        label: 'DY',
        values: ['2,4%', '7,9%'],
        periods: ['12 meses', '12 meses'],
      ),
    ],
  );
}

/// Quando a renda do patrimônio cobriria as despesas.
class FireMiniature extends StatelessWidget {
  const FireMiniature({super.key, required this.large});

  final bool large;

  static const _income = 8000.0, _monthly = 3000.0;
  static const _realReturn = 6.5, _withdrawal = 4.0, _horizon = 25;

  static final _result = const FireProjectionService().project(
    currentBalanceBrl: showcaseSummary.totalBalanceBrl,
    monthlyContributionBrl: _monthly,
    targetMonthlyIncomeBrl: _income,
    expectedRealReturnPct: _realReturn,
    swrPct: _withdrawal,
    horizonYears: _horizon,
  );

  @override
  Widget build(BuildContext context) {
    return _stack([
      FireAnswerPanel(
        FireAnswer(
          contributionBrl: _monthly,
          neededBrl: _result.fireNumberBrl,
          balanceBrl: showcaseSummary.totalBalanceBrl,
          progressPct: _result.currentProgressPct,
          years: _result.yearsToFireBase,
          horizonYears: _horizon,
          realReturnPct: _realReturn,
          withdrawalPct: _withdrawal,
          now: showcaseNow,
        ),
      ),
      if (large)
        CntSectionCard(
          title: 'Projeção',
          child: CntFireProjectionChart(
            data: [
              for (final point in _result.trajectory)
                FireChartPoint(
                  yearLabel: '${showcaseNow.year + point.year}',
                  baseBrl: point.baseBrl,
                  conservativeBrl: point.conservativeBrl,
                  optimisticBrl: point.optimisticBrl,
                ),
            ],
            fireTargetBrl: _result.fireNumberBrl,
            isMasked: false,
            showScenarios: true,
          ),
        ),
    ]);
  }
}

/// A conferência de um arquivo antes de gravar.
class ImportMiniature extends StatelessWidget {
  const ImportMiniature({super.key});

  /// Três compras lidas do arquivo, e a do meio já registrada. A situação e o
  /// motivo são os que a conferência do app dá.
  static final _rows = () {
    final read = showcasePurchases.take(3).toList();
    return const ImportDeduplicationService().reconcileNativeBackup(
      backupSnapshot: PortfolioSnapshot(
        revision: 1,
        targetRevision: 1,
        transactions: read,
      ),
      existingSnapshot: PortfolioSnapshot(
        revision: 1,
        targetRevision: 1,
        assets: showcaseSnapshot.assets,
        transactions: [read[1]],
      ),
    );
  }();

  @override
  Widget build(BuildContext context) => CntSectionCard(
    title: 'Conferência da importação',
    child: Column(
      children: [
        for (final (i, row) in _rows.indexed)
          ImportReviewRow(row: row, line: i + 2),
      ],
    ),
  );
}

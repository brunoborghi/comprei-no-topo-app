import 'dart:math' as math;

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_indices_and_news_row.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/overview_income.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_issues_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_overview_page.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_portfolio.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_fixtures.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_remote_settings.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Visão geral e Pendências.
const visaoGeralScreens = <ScreenStory>[
  ScreenStory('Visão geral, tela', [
    ScreenState('Pronta', _overview),
    ScreenState('Carregando', _overviewLoading),
    ScreenState('Vazia', _overviewEmpty),
    ScreenState('Falha', _overviewFailed),
    ScreenState('Dado antigo', _overviewStale),
    ScreenState('Valores ocultos', _overview, masked: true),
    ScreenState('Sem conexão', _overviewOffline),
    ScreenState('Dado antigo sem conexão', _overviewStaleOffline),
    ScreenState('Falha sem conexão', _overviewFailedOffline),
    ScreenState('Recursos desligados', _overviewReduced),
  ]),
  ScreenStory('Pendências, tela', [
    ScreenState('Pronta', _issues),
    ScreenState('Carregando', _issuesLoading),
    ScreenState('Vazia', _issuesEmpty),
    ScreenState('Falha', _issuesFailed),
    ScreenState('Dado antigo', _issuesStale),
    ScreenState('Valores ocultos', _issues, masked: true),
    ScreenState('Sem conexão', _issuesOffline),
    ScreenState('Dado antigo sem conexão', _issuesStaleOffline),
    ScreenState('Falha sem conexão', _issuesFailedOffline),
  ]),
];

Widget _overview(BuildContext _) => const _Screen(_Case.ready);
Widget _overviewLoading(BuildContext _) => const _Screen(_Case.loading);
Widget _overviewEmpty(BuildContext _) => const _Screen(_Case.empty);
Widget _overviewFailed(BuildContext _) => const _Screen(_Case.failed);
Widget _overviewStale(BuildContext _) => const _Screen(_Case.stale);
Widget _overviewOffline(BuildContext _) => const _Screen(_Case.offline);
Widget _overviewStaleOffline(BuildContext _) =>
    const _Screen(_Case.staleOffline);
Widget _overviewFailedOffline(BuildContext _) =>
    const _Screen(_Case.failedOffline);
Widget _overviewReduced(BuildContext _) => const WithSettings(
  RemoteSettings(riskEnabled: false, fireEnabled: false, newsEnabled: false),
  child: _Screen(_Case.ready),
);
Widget _issues(BuildContext _) => const _Screen(_Case.ready, issues: true);
Widget _issuesLoading(BuildContext _) =>
    const _Screen(_Case.loading, issues: true);
Widget _issuesEmpty(BuildContext _) => const _Screen(_Case.empty, issues: true);
Widget _issuesFailed(BuildContext _) =>
    const _Screen(_Case.failed, issues: true);
Widget _issuesStale(BuildContext _) => const _Screen(_Case.stale, issues: true);
Widget _issuesOffline(BuildContext _) =>
    const _Screen(_Case.offline, issues: true);
Widget _issuesStaleOffline(BuildContext _) =>
    const _Screen(_Case.staleOffline, issues: true);
Widget _issuesFailedOffline(BuildContext _) =>
    const _Screen(_Case.failedOffline, issues: true);

enum _Case {
  ready,
  loading,
  empty,
  failed,
  stale,
  offline(disconnected: true),
  staleOffline(disconnected: true),
  failedOffline(disconnected: true);

  const _Case({this.disconnected = false});
  final bool disconnected;
}

/// A página de verdade, na moldura, com um estado fixo da carteira.
class _Screen extends StatefulWidget {
  const _Screen(this.at, {this.issues = false});

  final _Case at;
  final bool issues;

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  late var _portfolio = _FixedPortfolio(_stateOf(widget.at));

  // Os atalhos da tela precisam de um roteador. Aqui eles não levam a nada.
  final _router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => const SizedBox())],
  );

  @override
  void didUpdateWidget(_Screen old) {
    super.didUpdateWidget(old);
    if (old.at == widget.at) return;
    _portfolio.close();
    _portfolio = _FixedPortfolio(_stateOf(widget.at));
  }

  @override
  void dispose() {
    _portfolio.close();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InheritedGoRouter(
    goRouter: _router,
    child: ConnectionScope(
      signal: FixedConnection(offline: widget.at.disconnected),
      child: PortfolioEntryActions(
        compose: (_) {},
        importData: (_) {},
        child: AppPortfolioScope.value(
          key: ValueKey(widget.at),
          value: _portfolio,
          child: CatalogShellPreview(
            body: widget.issues
                ? const PortfolioIssuesPage()
                : PortfolioOverviewPage(
                    benchmark: () => null,
                    wealthDaily: () => null,
                    activeAlertTickersFor: (_) => const ['ABCD3', 'IJKL11'],
                    incomeFor: (_) => _income,
                    marketPanel:
                        ({
                          required state,
                          required pendingPortfolio,
                          required isWide,
                        }) => MarketIndicesAndNewsRow(
                          pendingPortfolio: pendingPortfolio,
                          quotesPending: !state.quotesSettled,
                          liveQuotes: state.liveQuotes,
                          isWide: isWide,
                          news: _news,
                          focusIndicators: _focus,
                        ),
                  ),
          ),
        ),
      ),
    ),
  );
}

class _FixedPortfolio extends Cubit<PortfolioState> implements PortfolioBloc {
  _FixedPortfolio(super.state);

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

PortfolioState _stateOf(_Case at) => switch (at) {
  _Case.loading => const PortfolioState(
    isAuthenticated: true,
    status: PortfolioLoadStatus.loading,
    readInProgress: true,
  ),
  _Case.failed || _Case.failedOffline => const PortfolioState(
    isAuthenticated: true,
    status: PortfolioLoadStatus.failure,
    readFailed: true,
  ),
  _Case.empty => PortfolioState(
    isAuthenticated: true,
    status: PortfolioLoadStatus.ready,
    quotesSettled: true,
    summary: const PortfolioValuationService().computeSummary(
      const PortfolioSnapshot(),
    ),
  ),
  _Case.ready ||
  _Case.stale ||
  _Case.offline ||
  _Case.staleOffline => PortfolioState(
    isAuthenticated: true,
    status: PortfolioLoadStatus.ready,
    readFailed: at == _Case.stale || at == _Case.staleOffline,
    quotesSettled: true,
    lastQuotesUpdatedAt: DateTime(2026, 12, 28, 14, 2),
    lastReadAt: DateTime(2026, 12, 28, 13, 40),
    liveQuotes: _quotes,
    snapshot: _snapshot,
    summary: const PortfolioValuationService().computeSummary(_snapshot),
  ),
};

final _day = DateTime.utc(2026, 12, 28);

PortfolioAssetEntity _asset(
  String ticker,
  String name,
  AssetClass kind,
  double invested,
  double balance, {
  double? day,
}) => PortfolioAssetEntity(
  id: ticker,
  ownerId: 'catalogo',
  ticker: ticker,
  name: name,
  assetClass: kind,
  sector: '',
  currency: CurrencyCode.brl,
  quantity: 100,
  avgPrice: invested / 100,
  currentPrice: balance / 100,
  fxRate: 1,
  balanceBrl: balance,
  investedBrl: invested,
  dailyChangePct: day,
  createdAt: _day,
  updatedAt: _day,
);

double _returnOf(int month) => 1 + math.sin(month * 1.7) * 2.4;

ReturnSeries _returns(
  String scope,
  String? key,
  double Function(int month) pct,
) => ReturnSeries(
  scope: scope,
  key: key,
  points: [
    for (final (i, point) in showcaseMonthlyWealth.indexed)
      ReturnPoint(
        input: ReturnInput(month: point.label, cdiPct: .9),
        returnPct: pct(i),
      ),
  ],
);

RiskRow _risk(String scope, String key, double value) => RiskRow(
  scope: scope,
  key: key,
  volatility: RiskMetric(value: value, n: 23),
);

const _received = <double>[
  2180, 2240, 2310, 2290, 2420, 2510, 2480, 2560, 2610, 2590, 2720, 2930, //
];

final _income = OverviewIncome(
  year: 2026,
  receivedByMonth: _received,
  announcedByMonth: const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 640],
  averageYearBrl: 2486.67,
  received12mBrl: 29840,
  average12mBrl: 2486.67,
  yieldOnCostPct: 8.26,
  currentMonth: 11,
);

final _snapshot = PortfolioSnapshot(
  assets: [
    _asset(
      'ABCD3',
      'Companhia A',
      AssetClass.acoesBr,
      128000,
      162400,
      day: 1.2,
    ),
    _asset('IJKL11', 'Fundo B', AssetClass.fiis, 92000, 95100, day: -.4),
    _asset('EFGH', 'Company C', AssetClass.stocksEua, 61200, 79800, day: .7),
    _asset(
      'TESOURO-IPCA',
      'Tesouro IPCA+ 2035',
      AssetClass.tesouro,
      55000,
      60000,
    ),
    _asset('BTC', 'Bitcoin', AssetClass.cripto, 25000, 31450.42, day: -2.1),
  ],
  consolidatedHistory: [
    for (final point in showcaseMonthlyWealth)
      MonthlyWealthPointEntity(
        month: point.label,
        label: point.label,
        wealthBrl: point.wealth!,
        investedBrl: point.invested!,
      ),
  ],
  returnReport: ReturnReport(
    revision: 'catalogo',
    through: '2026-12-28',
    legacy: false,
    portfolio: _returns('portfolio', null, _returnOf),
    classes: [
      _returns('class', AssetClass.acoesBr.label, (_) => 1),
      _returns('class', AssetClass.fiis.label, (_) => .6),
      _returns('class', AssetClass.stocksEua.label, (_) => 1.4),
      _returns('class', AssetClass.tesouro.label, (_) => .8),
      _returns('class', AssetClass.cripto.label, (_) => -.9),
    ],
    management: ManagementReport(
      ManagementWindow(
        revision: 'catalogo',
        through: '2026-12-28',
        daily: true,
        rdbSource: null,
        lastQuoteDate: '2026-12-28',
        lastCdiDate: '2026-12-28',
        lastPtaxDate: null,
        referencePaymentsThrough: null,
        fromOrigin: false,
        months: [
          for (final (i, point) in showcaseMonthlyWealth.indexed)
            ManagementMonth(
              month: point.label,
              quality: 'verified',
              provisional: i == showcaseMonthlyWealth.length - 1,
              returnPct: _returnOf(i),
            ),
        ],
      ),
      null,
      true,
    ),
    risk: RiskReport(
      revision: 'catalogo',
      from: '2025-01',
      through: '2026-11',
      minimum: 12,
      portfolio: _risk('portfolio', 'portfolio', 11),
      rows: [
        _risk('class', AssetClass.acoesBr.label, 18),
        _risk('class', AssetClass.fiis.label, 7),
        _risk('class', AssetClass.stocksEua.label, 21),
        _risk('class', AssetClass.tesouro.label, 4),
        _risk('class', AssetClass.cripto.label, 46),
      ],
    ),
  ),
  dividendsSummary: DividendsConsolidatedSummaryEntity(
    totalAllTimeBrl: 48210,
    total12mBrl: 29840,
    monthlyAverage12mBrl: 2486.67,
    yoyGrowthPct: 0,
    projectedAnnualBrl: 31720,
    upcomingTotalBrl: 640,
    monthlySeries: const [],
    byTicker: const [],
    entries: const [],
    incomeBook: IncomeBook(
      through: '2026-12-28',
      complete: true,
      unresolved: [
        // Há mais de 90 dias pede conferência. O recente espera a fonte.
        for (final (ticker, date) in const [
          ('ABCD3', '2025-08-14'),
          ('IJKL11', '2026-06-05'),
          ('IJKL11', '2026-12-01'),
        ])
          IncomeRight(
            ticker: ticker,
            type: 'Rendimento',
            status: 'missing_payment',
            recordDate: date,
            exDate: date,
          ),
      ],
    ),
  ),
);

final _quotes = {
  for (final (symbol, price, change) in const [
    ('^BVSP', 158420.0, .62),
    ('USDBRL=X', 5.41, -.18),
    ('^GSPC', 6912.4, .31),
    ('IFIX.SA', 3684.2, .09),
  ])
    symbol: LiveQuoteEntity(
      ticker: symbol,
      price: price,
      changePct: change,
      currency: symbol == '^GSPC' ? 'USD' : 'BRL',
      source: 'catalogo',
      updatedAt: _day,
    ),
};

const _focus = [
  FocusIndicatorEntity(
    name: 'Selic',
    unit: '%',
    value2026: 14,
    value2027: 12,
    trend4Weeks: [],
  ),
  FocusIndicatorEntity(
    name: 'IPCA',
    unit: '%',
    value2026: 4.3,
    value2027: 4,
    trend4Weeks: [],
  ),
];

final _news = [
  for (final (i, title) in const [
    'Bolsa fecha o dia em alta com ações de bancos',
    'Juros futuros recuam depois da ata do Copom',
    'Fundos imobiliários de logística anunciam rendimentos de dezembro',
    'Dólar cai com a entrada de recursos de estrangeiros',
  ].indexed)
    NewsItemEntity(
      id: '$i',
      title: title,
      publisher: 'Agência fictícia',
      link: '',
      publishedAt: DateTime(2026, 12, 28, 13 - i, 10),
      category: 'Mercado',
      relatedTickers: const [],
      source: 'catalogo',
    ),
];

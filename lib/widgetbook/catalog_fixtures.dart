import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/fire_answer.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/app/portfolio_entry.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/live_refresh_status.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_welcome_overlay.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_portfolio_chips.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const catalogSummary = PortfolioSummaryEntity(
  totalBalanceBrl: 428750.42,
  totalInvestedBrl: 361200,
  totalProfitBrl: 67550.42,
  totalProfitPct: 18.7,
  weightedDy12mPct: 7.4,
  projectedAnnualDividendsBrl: 31720,
  weightedFundamentalScore: 78,
  estimatedVolatilityPct: 14.2,
  estimatedSharpe: 1.18,
  top3ConcentrationPct: 41.5,
  allocations: [],
  topGainers: [],
  topLosers: [],
  topPositions: [],
);

const catalogWealth = <WealthPoint>[
  WealthPoint(label: 'Jan', wealth: 280000, invested: 250000),
  WealthPoint(label: 'Abr', wealth: 312000, invested: 275000),
  WealthPoint(label: 'Jul', wealth: 348500, invested: 301000),
  WealthPoint(label: 'Out', wealth: 401200, invested: 340000),
  WealthPoint(label: 'Dez', wealth: 428750, invested: 361200),
];

/// Fechamentos mensais de 2025 e 2026. O topo é agosto de 2026 e o último
/// ponto é o patrimônio de [catalogSummary].
const catalogMonthlyWealth = <WealthPoint>[
  WealthPoint(label: '2025-01', wealth: 231400, invested: 215000),
  WealthPoint(label: '2025-02', wealth: 236900, invested: 221500),
  WealthPoint(label: '2025-03', wealth: 233200, invested: 228000),
  WealthPoint(label: '2025-04', wealth: 241800, invested: 233500),
  WealthPoint(label: '2025-05', wealth: 252600, invested: 240000),
  WealthPoint(label: '2025-06', wealth: 249100, invested: 246500),
  WealthPoint(label: '2025-07', wealth: 258700, invested: 252000),
  WealthPoint(label: '2025-08', wealth: 268300, invested: 258500),
  WealthPoint(label: '2025-09', wealth: 266900, invested: 265000),
  WealthPoint(label: '2025-10', wealth: 276200, invested: 271000),
  WealthPoint(label: '2025-11', wealth: 288400, invested: 277500),
  WealthPoint(label: '2025-12', wealth: 296500, invested: 284000),
  WealthPoint(label: '2026-01', wealth: 312000, invested: 290500),
  WealthPoint(label: '2026-02', wealth: 308400, invested: 297000),
  WealthPoint(label: '2026-03', wealth: 326700, invested: 303000),
  WealthPoint(label: '2026-04', wealth: 345900, invested: 310000),
  WealthPoint(label: '2026-05', wealth: 368200, invested: 316500),
  WealthPoint(label: '2026-06', wealth: 391400, invested: 323000),
  WealthPoint(label: '2026-07', wealth: 417800, invested: 329000),
  WealthPoint(label: '2026-08', wealth: 440600, invested: 335500),
  WealthPoint(label: '2026-09', wealth: 421300, invested: 342000),
  WealthPoint(label: '2026-10', wealth: 404700, invested: 348000),
  WealthPoint(label: '2026-11', wealth: 412900, invested: 355000),
  WealthPoint(label: '2026-12', wealth: 428750.42, invested: 361200),
];

/// Percentuais por classe, na ordem fixa do contrato visual.
const catalogAllocation = <String, double>{
  'Ações BR': 34,
  'FIIs': 21,
  'Stocks EUA': 12,
  'BDRs': 5,
  'ETFs': 7,
  'Cripto': 4,
  'Tesouro': 8,
  'Renda Fixa': 6,
  'Previdência / Outros': 3,
};

/// Números da primeira dobra que não fazem parte de [catalogSummary].
const catalogOverview = (
  dayChangeBrl: 2895.84,
  dayChangePct: .68,
  income12mBrl: 29840.0,
  returnPct: 21.3,
  returnAboveCdiPp: 5.8,
  nextIncomeBrl: 2310.0,
  independencePct: 15.0,
  triggeredAlerts: 2,
);

class CatalogShellPreview extends StatelessWidget {
  const CatalogShellPreview({super.key, required this.body, this.alerts = 0});

  final Widget body;
  final int alerts;

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentIndex: 0,
      onSelectDestination: (_) {},
      onOpenComposer: () {},
      onOpenCommandSearch: () {},
      onRefreshQuotes: () {},
      onOpenAccountSheet: () {},
      triggeredAlertsCount: alerts,
      body: body,
      profileName: 'Bruno',
      profileInitials: 'BR',
      isAccountConnected: true,
      liveQuotesCount: 18,
    );
  }
}

enum CatalogSectionState { empty, populated, privacy }

enum CatalogSection {
  visaoGeral('Visão geral', 'KPIs, patrimônio e alocação fictícios'),
  meusAtivos('Meus ativos', 'Posições, filtros e pesos da carteira'),
  proventos('Proventos e extrato', 'Agenda, pagadores e renda fictícios'),
  risco('Risco e metas', 'Sharpe, volatilidade e Cerrado fictícios'),
  mercado('Mercado', 'Cotações, faixa e busca com fixtures'),
  noticias('Notícias', 'Feed, Focus e calendário fictícios'),
  explorar('Explorar ativos', 'Screener, P/L, ROE e FIIs fictícios'),
  fire('Simulador FIRE', 'Projeção de independência com dados fictícios'),
  ir('Imposto de Renda', 'Conferência de bens e rendimentos');

  const CatalogSection(this.label, this.subtitle);

  final String label;
  final String subtitle;
}

const _catalogPositions = <_CatalogPosition>[
  _CatalogPosition(
    ticker: 'WEGE3',
    name: 'WEG',
    weightPct: 31.3,
    dyPct: 2.4,
    balanceBrl: 134198.38,
    variationPct: 1.12,
    profitabilityPct: 22.4,
    sparkline: [32.1, 33.4, 34.0, 35.2, 36.8, 38.4],
  ),
  _CatalogPosition(
    ticker: 'HGLG11',
    name: 'CSHG Logística',
    weightPct: 18.6,
    dyPct: 8.7,
    balanceBrl: 79747.58,
    variationPct: -0.42,
    profitabilityPct: 9.8,
    sparkline: [162, 161, 159, 160, 158, 157],
  ),
  _CatalogPosition(
    ticker: 'AAPL',
    name: 'Apple',
    weightPct: 12.1,
    dyPct: 0.5,
    balanceBrl: 51878.80,
    variationPct: 0.86,
    profitabilityPct: 14.2,
    sparkline: [178, 181, 179, 184, 186, 188],
  ),
];

class _CatalogPosition {
  const _CatalogPosition({
    required this.ticker,
    required this.name,
    required this.weightPct,
    required this.dyPct,
    required this.balanceBrl,
    required this.variationPct,
    required this.profitabilityPct,
    required this.sparkline,
  });

  final String ticker;
  final String name;
  final double weightPct;
  final double dyPct;
  final double balanceBrl;
  final double variationPct;
  final double profitabilityPct;
  final List<double> sparkline;
}

class CatalogSectionCanvas extends StatelessWidget {
  const CatalogSectionCanvas({
    super.key,
    required this.section,
    required this.state,
  });

  final CatalogSection section;
  final CatalogSectionState state;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return CatalogScope(
      masked: state == CatalogSectionState.privacy,
      child: CatalogShellPreview(
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(section.label, style: t.pageTitle),
            const SizedBox(height: 4),
            Text(section.subtitle, style: t.label),
            const SizedBox(height: 16),
            _CatalogSectionBody(section: section, state: state),
          ],
        ),
      ),
    );
  }
}

class _CatalogSectionBody extends StatelessWidget {
  const _CatalogSectionBody({required this.section, required this.state});

  final CatalogSection section;
  final CatalogSectionState state;

  @override
  Widget build(BuildContext context) {
    if (state == CatalogSectionState.empty) {
      return AppPortfolioEntry(child: _emptyFor(section));
    }
    return switch (section) {
      CatalogSection.visaoGeral => const _OverviewFixture(),
      CatalogSection.meusAtivos => const _AssetsFixture(),
      CatalogSection.proventos => const _DividendsFixture(),
      CatalogSection.risco => const _RiskFixture(),
      CatalogSection.mercado => const _MarketFixture(),
      CatalogSection.noticias => const _NewsFixture(),
      CatalogSection.explorar => const _ExploreFixture(),
      CatalogSection.fire => const _FireFixture(),
      CatalogSection.ir => const _TaxFixture(),
    };
  }

  Widget _emptyFor(CatalogSection section) {
    return switch (section) {
      CatalogSection.visaoGeral => const CntEmptyPortfolioState.start(
        title: 'Sua carteira ainda está vazia',
      ),
      CatalogSection.meusAtivos => const CntEmptyPortfolioState.start(
        title: 'Nenhuma posição na carteira',
      ),
      CatalogSection.proventos => const CntEmptyPortfolioState(
        title: 'Nenhuma renda recebida neste ano',
        message: 'Importe o extrato, lance um provento ou explore pagadores para começar a agenda.',
      ),
      CatalogSection.risco => const CntEmptyPortfolioState(
        title: 'Sem posições para o Diagrama do Cerrado',
        message:
            'Adicione ativos à carteira para calcular o Diagrama do Cerrado.',
      ),
      CatalogSection.mercado => const _MarketFixture(emptyWallet: true),
      CatalogSection.noticias => const CntSectionCard(
        title: 'Feed de Notícias em Tempo Real',
        child: Text('Nenhuma notícia disponível no momento.'),
      ),
      CatalogSection.explorar => const CntSectionCard(
        title: 'Buscador Fundamentalista (Screener)',
        child: Text('Nenhum ativo atende a esses critérios.'),
      ),
      CatalogSection.fire => const CntEmptyPortfolioState(
        title: 'Sem patrimônio para projetar o FIRE',
        message: 'Importe a carteira ou lance a primeira posição para calcular o progresso FIRE.',
      ),
      CatalogSection.ir => const CntSectionCard(
        title: 'Renda variável',
        child: Text('Sem vendas identificadas nas classes monitoradas.'),
      ),
    };
  }
}

class CatalogKpiPreview extends StatelessWidget {
  const CatalogKpiPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final masked = context.select((PrivacyCubit c) => c.state);
    Widget title(String text) => Semantics(
      header: true,
      child: Text(text, style: context.cntText.sectionTitle),
    );
    return Material(
      color: context.cnt.canvas,
      child: ListView(
        padding: EdgeInsets.all(context.cntDensity.cardPadding),
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              title('Carteira de exemplo'),
              TextButton.icon(
                onPressed: () =>
                    context.read<PrivacyCubit>().setMasked(!masked),
                icon: Icon(
                  masked ? LucideIcons.eye : LucideIcons.eyeOff,
                  size: 16,
                ),
                label: Text(masked ? 'Mostrar valores' : 'Ocultar valores'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (_, box) => ExecutiveKpiStrip(
              summary: catalogSummary,
              assetCount: 18,
              columns: box.maxWidth >= 1040
                  ? 4
                  : box.maxWidth >= 328
                  ? 2
                  : 1,
              totalProfitabilityPct: 21.31,
              monthlyReturn: -.64,
              monthLabel: 'dez/2026',
            ),
          ),
          const SizedBox(height: 24),
          title('Carteira com ativos sem preço'),
          const SizedBox(height: 12),
          const ExecutiveKpiStrip(
            summary: catalogSummary,
            assetCount: 18,
            unpricedCount: 2,
            partial: true,
            columns: 1,
          ),
          const SizedBox(height: 24),
          title('Resumo do dia'),
          const SizedBox(height: 12),
          AiBriefingContent(
            AiMarketBriefingEntity(
              headline: 'Juros parados e petróleo em alta',
              summary: 'O Banco Central manteve a Selic e indicou cautela com a inflação.',
              sentiment: 'Neutro',
              macroHighlights: const ['Selic mantida'],
              portfolioImpact: 'A renda fixa segue com peso maior na carteira.',
              watchToday: const ['Divulgação do IPCA'],
              generatedAt: DateTime.utc(2026, 12, 23, 17),
              model: 'modelo-exemplo',
              usedFallback: true,
              cached: false,
            ),
          ),
          const SizedBox(height: 24),
          title('Atualização do mercado'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final condition in LiveRefreshCondition.values)
                CntIsolatedLiveCountdown(
                  intervalSeconds: 15,
                  isPaused: condition == LiveRefreshCondition.paused,
                  condition: condition,
                  reference: DateTime(2026, 12, 23, 14, 7),
                  onTogglePause: () {},
                  onRefreshTick: () {},
                ),
            ],
          ),
          const SizedBox(height: 24),
          title('Independência financeira'),
          const SizedBox(height: 12),
          for (final years in [21 + 10 / 12, null]) ...[
            FireAnswerPanel(
              FireAnswer(
                contributionBrl: 3000,
                neededBrl: 2400000,
                balanceBrl: 428640,
                progressPct: 17.86,
                years: years,
                horizonYears: 30,
                realReturnPct: 6.5,
                withdrawalPct: 4,
                now: DateTime(2026, 12),
              ),
            ),
            const SizedBox(height: 24),
          ],
          const FireKpiStrip(
            data: (
              fireNumberBrl: 2400000.0,
              progressPct: 17.86,
              baseTimeLabel: '14 anos e 5 meses',
              optimisticTimeLabel: '11 anos e 8 meses',
              baseMonth: 'mai/2041',
              optimisticMonth: 'ago/2038',
              finalMonthlyIncome: 8934.90,
            ),
          ),
          const SizedBox(height: 24),
          title('Risco da carteira'),
          const SizedBox(height: 12),
          RiskKpiStrip(
            summary: RiskMetricsSummary(
              weightedVolatilityPct: 14.2,
              weightedBeta: .92,
              estimatedSharpe: 1.18,
              top3ConcentrationPct: 41.5,
              correlationClasses: [],
              correlationMatrix: [],
              cerradoAllocations: [],
              report: RiskReport(
                benchmarkSource: 'IBOV',
                portfolio: const RiskRow(
                  sharpe: RiskMetric(n: 36, value: 1.18),
                  beta: RiskMetric(n: 36, value: .92),
                  volatility: RiskMetric(n: 36, value: 14.2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewFixture extends StatelessWidget {
  const _OverviewFixture();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ExecutiveKpiStrip(
          summary: catalogSummary,
          assetCount: 18,
          activeAlertsCount: 2,
          columns: 2,
          totalProfitabilityPct: 18.7,
        ),
        const SizedBox(height: 16),
        CntSectionCard(
          title: 'Evolução',
          child: CntWealthEvolutionChart(
            data: catalogWealth,
            isMasked: context.select<PrivacyCubit, bool>((c) => c.state),
          ),
        ),
        const SizedBox(height: 16),
        CntSectionCard(
          title: 'Maiores posições',
          child: Column(
            children: [
              for (final position in _catalogPositions)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      CntAssetLogo(ticker: position.ticker),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          position.ticker,
                          style: context.cntText.bodySemiBold,
                        ),
                      ),
                      CntMaskedValue(
                        AppFormatters.brl(position.balanceBrl),
                        style: context.cntText.tableValue,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AssetsFixture extends StatelessWidget {
  const _AssetsFixture();

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            CntFilterChip(
              label: 'Todas as classes',
              selected: true,
              onTap: () {},
            ),
            CntFilterChip(
              label: 'Pagadores de proventos',
              selected: false,
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 12),
        CntSectionCard(
          title: 'Ações BR',
          subtitle: isMasked
              ? '•••% da carteira'
              : '${CntFormat.percent(31.3, decimals: 1)} da carteira',
          child: Column(
            children: [
              for (final position in _catalogPositions)
                _CatalogAssetRow(position: position, isMasked: isMasked),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text('DY público permanece visível na linha', style: t.micro),
      ],
    );
  }
}

class _CatalogAssetRow extends StatelessWidget {
  const _CatalogAssetRow({required this.position, required this.isMasked});

  final _CatalogPosition position;
  final bool isMasked;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final c = context.cnt;
    final variationPositive = position.variationPct >= 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CntAssetLogo(ticker: position.ticker),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMasked
                      ? '${position.ticker} · •••%'
                      : '${position.ticker} · ${CntFormat.percent(position.weightPct, decimals: 1)}',
                  style: t.labelSemiBold,
                ),
                Text(
                  '${position.name} · DY ${CntFormat.percent(position.dyPct, decimals: 1)}',
                  style: t.label.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          if (!isMasked && MediaQuery.sizeOf(context).width >= 420) ...[
            CntMicroSparkline(
              values: position.sparkline,
              positive: position.sparkline.last >= position.sparkline.first,
              width: 44,
              height: 20,
            ),
            const SizedBox(width: 10),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CntMaskedValue(
                AppFormatters.brl(position.balanceBrl),
                placeholder: r'R$ •••••',
                style: t.tableValue,
              ),
              Text(
                'Sobre o custo ${CntFormat.percent(position.variationPct)}',
                style: t.labelSemiBold.copyWith(
                  color: variationPositive ? c.positive : c.negative,
                ),
              ),
              CntMaskedValue(
                'Rentabilidade ${CntFormat.percent(position.profitabilityPct)}',
                placeholder: 'Rentabilidade •••',
                style: t.labelSemiBold,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DividendsFixture extends StatelessWidget {
  const _DividendsFixture();

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _CatalogKpi(
              label: 'Recebido em 2026 (Líquido)',
              value: CntMaskedValue(
                AppFormatters.brl(18420.35),
                style: t.kpiValueSm,
              ),
              caption: CntMaskedValue(
                '${CntFormat.percent(12.4)} YoY',
                placeholder: '••• YoY',
                style: t.label,
              ),
            ),
            _CatalogKpi(
              label: 'Yield on Cost (YoC)',
              value: Text(CntFormat.percent(8.12), style: t.kpiValueSm),
              caption: Text('DY ${CntFormat.percent(7.40)}', style: t.label),
            ),
            _CatalogKpi(
              label: 'Renda diária média',
              value: CntMaskedValue(
                '${AppFormatters.brl(50.47)}/dia',
                placeholder: r'R$ ••/dia',
                style: t.kpiValueSm,
              ),
              caption: CntMaskedValue(
                '35,5% · Progresso FIRE',
                placeholder: '•••% · Progresso FIRE',
                style: t.label,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CntSectionCard(
          title: 'Agenda de pagadores',
          child: Column(
            children: [
              for (final ticker in const ['HGLG11', 'WEGE3', 'ITUB4'])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      CntAssetLogo(ticker: ticker),
                      const SizedBox(width: 12),
                      Expanded(child: Text(ticker, style: t.bodySemiBold)),
                      CntMaskedValue(
                        AppFormatters.brl(ticker == 'HGLG11' ? 312.40 : 186.10),
                        style: t.tableValue,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RiskFixture extends StatelessWidget {
  const _RiskFixture();

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _CatalogKpi(
              label: 'Índice de Sharpe',
              value: Text('1,18', style: t.kpiValueSm),
              caption: const Text('Base Selic 13,25%'),
            ),
            _CatalogKpi(
              label: 'Volatilidade Anual',
              value: Text(CntFormat.percent(14.2), style: t.kpiValueSm),
              caption: const Text('Série da carteira'),
            ),
            _CatalogKpi(
              label: 'Beta vs IBOV',
              value: Text('0,92', style: t.kpiValueSm),
              caption: const Text('Pregão de referência'),
            ),
            _CatalogKpi(
              label: 'Concentração Top 3',
              value: CntMaskedValue(
                CntFormat.percent(41.5, decimals: 1),
                placeholder: '•••%',
                style: t.kpiValueSm,
              ),
              caption: const Text('WEGE3, HGLG11 e AAPL'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CntSectionCard(
          title: 'Diagrama do Cerrado',
          child: Column(
            children: [
              for (final position in _catalogPositions)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(position.ticker, style: t.bodySemiBold),
                      ),
                      Text('Nota 7', style: t.label),
                      const SizedBox(width: 12),
                      CntMaskedValue(
                        CntFormat.percent(position.weightPct, decimals: 1),
                        placeholder: '•••%',
                        style: t.tableValue,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const CntSectionCard(
          title: 'Aporte sugerido',
          child: CntMaskedValue(r'R$ 5.000,00', placeholder: r'R$ •••••'),
        ),
      ],
    );
  }
}

class _MarketFixture extends StatelessWidget {
  const _MarketFixture({this.emptyWallet = false});

  final bool emptyWallet;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntSectionCard(
          title: 'Faixa de referência',
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              Text('IBOV 128.450', style: t.tableValue),
              Text(r'S&P 500 US$ 5.412,10', style: t.tableValue),
              Text(r'Dólar R$ 5,48', style: t.tableValue),
              Text('IFIX 3.412', style: t.tableValue),
              Text(r'BTC R$ 612.400,00', style: t.tableValue),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CntSectionCard(
          title: emptyWallet ? 'IBOV' : 'WEGE3',
          subtitle: emptyWallet
              ? 'Índice de referência sem carteira listada'
              : 'Maior peso listado da carteira fictícia',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                emptyWallet ? '128.450 pts' : r'R$ 38,40',
                style: t.kpiValue,
              ),
              Text(
                emptyWallet
                    ? 'Variação ${CntFormat.percent(0.64)}'
                    : 'Variação ${CntFormat.percent(1.12)}',
                style: t.label,
              ),
              const SizedBox(height: 8),
              Text(
                emptyWallet
                    ? 'O gráfico abre no índice quando a carteira está vazia.'
                    : 'O gráfico abre no ativo listado de maior peso.',
                style: t.body,
              ),
            ],
          ),
        ),
        if (!emptyWallet) ...[
          const SizedBox(height: 16),
          CntSectionCard(title: 'Carteira', child: _MarketQuoteExample()),
        ],
      ],
    );
  }
}

class _MarketQuoteExample extends StatefulWidget {
  @override
  State<_MarketQuoteExample> createState() => _MarketQuoteExampleState();
}

class _MarketQuoteExampleState extends State<_MarketQuoteExample> {
  String selected = 'WEGE3';

  @override
  Widget build(BuildContext context) => MarketQuoteStrip(
    quotes: const [
      (ticker: 'WEGE3', change: 1.12),
      (ticker: 'AMR', change: 15.20),
      (ticker: 'ANT', change: 6.68),
      (ticker: 'AURE3', change: 2.47),
      (ticker: 'B3SA3', change: 4.43),
      (ticker: 'BBAS3', change: -2.88),
      (ticker: 'BBSE3', change: 3.65),
      (ticker: 'BRK-B', change: 5.40),
      (ticker: 'BTC-USD', change: -1.27),
    ],
    selectedSymbol: selected,
    nowUtc: DateTime.utc(2026, 12, 18, 23),
    onSelectSymbol: (ticker) => setState(() => selected = ticker),
  );
}

class _NewsFixture extends StatelessWidget {
  const _NewsFixture();

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntSectionCard(
          title: 'Feed de Notícias em Tempo Real',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('WEG anuncia expansão fabril no Sul', style: t.bodySemiBold),
              Text('Valor · WEGE3', style: t.label),
              const SizedBox(height: 12),
              Text(
                'FII de logística reduz vacância no trimestre',
                style: t.bodySemiBold,
              ),
              Text('InfoMoney · HGLG11', style: t.label),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CntSectionCard(
          title: 'Boletim Focus',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('IPCA 2026 · 4,21%', style: t.tableValue),
              Text('Selic 2026 · 13,25%', style: t.tableValue),
              Text('PIB 2026 · 2,10%', style: t.tableValue),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExploreFixture extends StatelessWidget {
  const _ExploreFixture();

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return CntSectionCard(
      title: 'Buscador Fundamentalista (Screener)',
      subtitle: '3 ativo(s) encontrado(s) no universo de mercado',
      child: Column(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              CntFilterChip(label: 'P/L máx. 12', selected: true, onTap: () {}),
              CntFilterChip(
                label: 'ROE mín. 15%',
                selected: true,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final row in const [
            ('BBAS3', 'P/L 5,18', 'ROE 18,4%', 'DY 9,2%'),
            ('ITUB4', 'P/L 8,40', 'ROE 19,1%', 'DY 6,8%'),
            ('HGLG11', 'P/VP 0,98', 'Vacância 2,1%', 'DY 8,7%'),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  CntAssetLogo(ticker: row.$1),
                  const SizedBox(width: 10),
                  Expanded(child: Text(row.$1, style: t.bodySemiBold)),
                  Text(row.$2, style: t.tableValue),
                  const SizedBox(width: 8),
                  Text(row.$3, style: t.label),
                  const SizedBox(width: 8),
                  Text(row.$4, style: t.label),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FireFixture extends StatelessWidget {
  const _FireFixture();

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _CatalogKpi(
              label: 'Quanto você precisa juntar',
              value: CntMaskedValue(
                AppFormatters.brl(2400000),
                style: t.kpiValueSm,
              ),
              caption: CntMaskedValue(
                'Progresso FIRE ${CntFormat.percent(17.9, decimals: 1)}',
                placeholder: 'Progresso FIRE •••%',
                style: t.label,
              ),
            ),
            _CatalogKpi(
              label: 'Prazo base',
              value: Text('11a 4m', style: t.kpiValueSm),
              caption: Text(
                'Juro real ${CntFormat.percent(5.0, decimals: 1)} a.a.',
                style: t.label,
              ),
            ),
            _CatalogKpi(
              label: 'Renda Passiva',
              value: CntMaskedValue(
                '${AppFormatters.brl(8000)}/mês',
                placeholder: r'R$ •••/mês',
                style: t.kpiValueSm,
              ),
              caption: const Text('Ao fim do horizonte'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CntSectionCard(
          title: 'Projeção',
          child: CntFireProjectionChart(
            data: const [
              FireChartPoint(
                yearLabel: '2026',
                baseBrl: 428750,
                conservativeBrl: 390000,
                optimisticBrl: 470000,
              ),
              FireChartPoint(
                yearLabel: '2030',
                baseBrl: 890000,
                conservativeBrl: 760000,
                optimisticBrl: 1020000,
              ),
              FireChartPoint(
                yearLabel: '2035',
                baseBrl: 1620000,
                conservativeBrl: 1310000,
                optimisticBrl: 1980000,
              ),
            ],
            fireTargetBrl: 2400000,
            isMasked: context.select<PrivacyCubit, bool>((c) => c.state),
            showScenarios: true,
          ),
        ),
      ],
    );
  }
}

class _TaxFixture extends StatelessWidget {
  const _TaxFixture();

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntSectionCard(
          title: 'Imposto de Renda · Revisão necessária',
          child: Text(
            'Relatório de conferência. Campos em branco não significam zero, isenção ou quitação.',
            style: t.body,
          ),
        ),
        const SizedBox(height: 16),
        CntSectionCard(
          title: 'Bens e Direitos',
          child: Text(
            'CDB · Confira o contrato e o informe da instituição.',
            style: t.body,
          ),
        ),
      ],
    );
  }
}

class _CatalogKpi extends StatelessWidget {
  const _CatalogKpi({
    required this.label,
    required this.value,
    required this.caption,
  });

  final String label;
  final Widget value;
  final Widget caption;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 220,
    child: CntKpiCard(label: label, value: value, caption: caption),
  );
}

class CatalogLoginPreview extends StatelessWidget {
  const CatalogLoginPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthLoginGate(child: SizedBox.shrink());
  }
}

class CatalogAdminPreview extends StatelessWidget {
  const CatalogAdminPreview({
    super.key,
    this.state = CatalogSectionState.populated,
  });

  final CatalogSectionState state;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return CatalogScope(
      masked: state == CatalogSectionState.privacy,
      child: CatalogShellPreview(
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Administração', style: t.pageTitle),
            const SizedBox(height: 4),
            Text(
              'Disponibilidade da API e perfil de acesso com dados fictícios',
              style: t.label,
            ),
            const SizedBox(height: 16),
            CntSectionCard(
              title: 'Status da API',
              action: const Icon(LucideIcons.shield, size: 18),
              child: Text(
                state == CatalogSectionState.empty
                    ? 'Indisponível'
                    : 'Online · Administrador',
                style: t.body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CatalogWelcomePreview extends StatefulWidget {
  const CatalogWelcomePreview({super.key});

  @override
  State<CatalogWelcomePreview> createState() => _CatalogWelcomePreviewState();
}

class _CatalogWelcomePreviewState extends State<CatalogWelcomePreview> {
  int _run = 1;
  bool _playing = true;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ColoredBox(
        color: context.cnt.canvas,
        child: Center(
          child: OutlinedButton.icon(
            onPressed: () => setState(() {
              _run++;
              _playing = true;
            }),
            icon: const Icon(LucideIcons.rotateCcw),
            label: const Text('Repetir boas-vindas'),
          ),
        ),
      ),
      if (_playing)
        AuthWelcomeOverlay(
          key: ValueKey(_run),
          firstName: 'Marina',
          onDone: () => setState(() => _playing = false),
        ),
    ],
  );
}

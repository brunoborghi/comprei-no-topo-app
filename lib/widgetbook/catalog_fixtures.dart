import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

class CatalogFoundations extends StatelessWidget {
  const CatalogFoundations({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Grafite / Papel', style: t.pageTitle),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _swatch('Canvas', c.canvas, c.textPrimary),
            _swatch('Card', c.card, c.textPrimary),
            _swatch('Chrome', c.chrome, c.chromeText),
            _swatch('CTA', c.primaryButtonBg, c.primaryButtonFg),
          ],
        ),
        const SizedBox(height: 24),
        Text('Título de página', style: t.pageTitle),
        Text('Título de seção', style: t.sectionTitle),
        Text('Corpo editorial', style: t.body),
        Text('R\$ 428.750,42', style: t.kpiValue),
      ],
    );
  }

  Widget _swatch(String label, Color color, Color fg) {
    return Container(
      width: 140,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: Text(label, style: TextStyle(color: fg)),
    );
  }
}

class CatalogPrimitives extends StatelessWidget {
  const CatalogPrimitives({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const CntBrandMark(size: 44),
        const SizedBox(height: 16),
        CntSectionCard(
          title: 'Posição',
          subtitle: 'WEGE3 · Ações BR',
          child: Row(
            children: [
              const CntAssetLogo(ticker: 'WEGE3'),
              const SizedBox(width: 12),
              CntMaskedValue('R\$ 38,40', style: context.cntText.kpiValueSm),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CntPager(page: 1, totalPages: 3, totalItems: 47, onPageChanged: (_) {}),
        const SizedBox(height: 16),
        SizedBox(
          height: 360,
          child: CntPagedList<String>(
            items: List<String>.generate(24, (i) => 'Ativo ${i + 1}'),
            itemBuilder: (context, item, index) => ListTile(title: Text(item)),
          ),
        ),
      ],
    );
  }
}

class CatalogCharts extends StatelessWidget {
  const CatalogCharts({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        CntSectionCard(
          title: 'Patrimônio',
          child: CntWealthEvolutionChart(data: catalogWealth, isMasked: false),
        ),
        const SizedBox(height: 16),
        CntSectionCard(
          title: 'Alocação',
          child: CntAllocationDonutChart(
            totalBrl: 428750.42,
            slices: [
              AllocationSlice(
                label: 'Ações BR',
                valueBrl: 180000,
                percentage: 42,
                color: context.cnt.primary,
              ),
              AllocationSlice(
                label: 'FIIs',
                valueBrl: 128750,
                percentage: 30,
                color: context.cnt.positive,
              ),
              AllocationSlice(
                label: 'Exterior',
                valueBrl: 120000,
                percentage: 28,
                color: context.cnt.info,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CatalogShellPreview extends StatelessWidget {
  const CatalogShellPreview({super.key, required this.body});

  final Widget body;

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentIndex: 0,
      onSelectDestination: (_) {},
      body: body,
      profileName: 'Bruno',
      profileInitials: 'BR',
      isCloudSynced: true,
      liveQuotesCount: 18,
    );
  }
}

enum CatalogSectionState { empty, populated, privacy }

enum CatalogSection {
  visaoGeral('Visão Geral', 'KPIs, patrimônio e alocação fictícios'),
  meusAtivos('Meus Ativos', 'Posições, filtros e pesos da carteira'),
  proventos('Proventos e Extrato', 'Agenda, pagadores e renda fictícios'),
  risco('Risco e Metas', 'Sharpe, volatilidade e Cerrado fictícios'),
  mercado('Mercado ao Vivo', 'Cotações, faixa e busca com fixtures'),
  noticias('Notícias', 'Feed, Focus e calendário fictícios'),
  explorar('Explorar Ativos', 'Screener, P/L, ROE e FIIs fictícios'),
  fire('Simulador FIRE', 'Projeção de independência com dados fictícios'),
  ir('Imposto de Renda', 'DARF, isenções e compensações fictícias');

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
      return _emptyFor(section);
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
      CatalogSection.visaoGeral => const CntEmptyPortfolioState(
        title: 'Sua carteira ainda está vazia',
        message: 'Importe um arquivo, lance a primeira operação ou explore o mercado para começar.',
      ),
      CatalogSection.meusAtivos => const CntEmptyPortfolioState(
        title: 'Nenhuma posição na carteira',
        message: 'Importe um arquivo, lance a primeira operação ou explore o mercado para começar.',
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
        title: 'Apuração Mensal de Ganho de Capital & DARF (6015)',
        child: Text('Nenhuma venda registrada para apuração de DARF.'),
      ),
    };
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
          if (MediaQuery.sizeOf(context).width >= 420) ...[
            CntMicroSparkline(
              values: position.sparkline,
              positive: position.profitabilityPct >= 0,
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
                'Var. ${CntFormat.percent(position.variationPct)}',
                style: t.labelSemiBold.copyWith(
                  color: variationPositive ? c.positive : c.negative,
                ),
              ),
              CntMaskedValue(
                'Rent. ${CntFormat.percent(position.profitabilityPct)}',
                placeholder: 'Rent. •••',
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
                    ? 'Var. ${CntFormat.percent(0.64)}'
                    : 'Var. ${CntFormat.percent(1.12)}',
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
          CntSectionCard(
            title: 'Carteira',
            child: Wrap(
              spacing: 8,
              children: [
                for (final position in _catalogPositions)
                  Text(position.ticker, style: t.labelSemiBold),
              ],
            ),
          ),
        ],
      ],
    );
  }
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
          title: 'Boletim Focus BCB',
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
              label: 'Patrimônio FIRE',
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
              label: 'Prazo Base',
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
          title: 'Premissas da simulação de Imposto de Renda',
          child: Text(
            'Não é parecer fiscal. A faixa de isenção de ações BR permanece R\$ 20.000/mês.',
            style: t.body,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _CatalogKpi(
              label: 'DARF Total Apurado (2026)',
              value: CntMaskedValue(
                AppFormatters.brl(842.16),
                style: t.kpiValueSm,
              ),
              caption: const Text('DARF 6015'),
            ),
            _CatalogKpi(
              label: 'Prejuízo Compensável Ações',
              value: CntMaskedValue(
                AppFormatters.brl(1200),
                style: t.kpiValueSm,
              ),
              caption: const Text('Carry da carteira'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CntSectionCard(
          title: 'Controle Mensal de Isenção — Ações BR (R\$ 20.000/mês)',
          child: CntMaskedValue(
            'Vendas no mês ${AppFormatters.brl(14800)}',
            placeholder: r'Vendas no mês R$ •••••',
            style: t.tableValue,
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
  Widget build(BuildContext context) {
    final t = context.cntText;
    return SizedBox(
      width: 220,
      child: CntSectionCard(
        title: label,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            value,
            const SizedBox(height: 6),
            DefaultTextStyle.merge(style: t.label, child: caption),
          ],
        ),
      ),
    );
  }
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
              'Snapshots, dumps e saúde da API com dados fictícios',
              style: t.label,
            ),
            const SizedBox(height: 16),
            CntSectionCard(
              title: 'Saúde do catálogo',
              action: const Icon(LucideIcons.shield, size: 18),
              child: Text(
                state == CatalogSectionState.empty
                    ? 'Nenhum snapshot local'
                    : 'API mock · 4 snapshots · dump 2026-12',
                style: t.body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CatalogOverlayPreview extends StatelessWidget {
  const CatalogOverlayPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CntPressable(
        onTap: () {
          showCntRightDrawer<void>(
            context: context,
            title: 'Conta, Nuvem & Preferências',
            subtitle: 'Fixture do catálogo',
            body: const Text(
              'Drawer de conteúdo em papel, sem chrome grafite.',
            ),
          );
        },
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text('Abrir overlay'),
        ),
      ),
    );
  }
}

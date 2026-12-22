import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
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

class CatalogSectionCanvas extends StatelessWidget {
  const CatalogSectionCanvas({
    super.key,
    required this.title,
    required this.subtitle,
    required this.state,
    this.chart,
  });

  final String title;
  final String subtitle;
  final CatalogSectionState state;
  final Widget? chart;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return CatalogScope(
      masked: state == CatalogSectionState.privacy,
      child: CatalogShellPreview(
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(title, style: t.pageTitle),
            const SizedBox(height: 4),
            Text(subtitle, style: t.label),
            const SizedBox(height: 16),
            if (state == CatalogSectionState.empty)
              const CntSectionCard(
                title: 'Sem dados fictícios',
                child: Text(
                  'Nenhuma posição nesta fixture. Use o estado populado para ver a identidade.',
                ),
              )
            else ...[
              ExecutiveKpiStrip(
                summary: catalogSummary,
                assetCount: 18,
                activeAlertsCount: 2,
                columns: 2,
                totalProfitabilityPct: 18.7,
              ),
              const SizedBox(height: 16),
              CntSectionCard(
                title: 'Carteira fictícia',
                child: Column(
                  children: [
                    for (final ticker in const ['WEGE3', 'HGLG11', 'AAPL'])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            CntAssetLogo(ticker: ticker),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(ticker, style: t.bodySemiBold),
                            ),
                            CntMaskedValue(
                              'R\$ 12.480,00',
                              style: t.tableValue,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (chart != null) ...[const SizedBox(height: 16), chart!],
            ],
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
    return CatalogSectionCanvas(
      title: 'Administração',
      subtitle: 'Snapshots, dumps e saúde da API com dados fictícios',
      state: state,
      chart: CntSectionCard(
        title: 'Saúde do catálogo',
        action: const Icon(LucideIcons.shield, size: 18),
        child: Text(
          state == CatalogSectionState.empty
              ? 'Nenhum snapshot local'
              : 'API mock · 4 snapshots · dump 2026-12',
          style: context.cntText.body,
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

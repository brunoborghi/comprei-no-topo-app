import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/cubit/dividends_ledger_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _DividendsSubTab { analise, extrato, mapa }

enum _YoyChartMode { anual, mensal }

enum _DividendYear { y2026('2026', 1.0), y2025('2025', 0.84);
  const _DividendYear(this.label, this.factor);
  final String label;
  final double factor;
}

enum _TaxBasis { liquido('Líquido', 1.0), bruto('Bruto', 1.085);
  const _TaxBasis(this.label, this.factor);
  final String label;
  final double factor;
}

enum _HeatmapScale { global, row }

/// Proventos & Extrato workspace aligned 1:1 with
/// `openspec/_web_ref/src/views/FluxoRendaView.tsx`.
class DividendsLedgerPage extends StatelessWidget {
  const DividendsLedgerPage({super.key, this.initialMonth});

  final String? initialMonth;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DividendsLedgerCubit>(
      create: (context) {
        final cubit = getIt<DividendsLedgerCubit>();
        final snap = context.read<PortfolioBloc>().state.snapshot;
        cubit.syncPortfolioData(
          assets: snap.assets,
          transactions: snap.transactions,
          bffDividendsSummary: snap.dividendsSummary,
        );
        return cubit;
      },
      child: BlocListener<PortfolioBloc, PortfolioState>(
        listenWhen: (prev, curr) => prev.snapshot != curr.snapshot,
        listener: (context, state) {
          context.read<DividendsLedgerCubit>().syncPortfolioData(
                assets: state.snapshot.assets,
                transactions: state.snapshot.transactions,
                bffDividendsSummary: state.snapshot.dividendsSummary,
              );
        },
        child: _DividendsLedgerView(initialMonth: initialMonth),
      ),
    );
  }
}

class _DividendsLedgerView extends StatefulWidget {
  const _DividendsLedgerView({this.initialMonth});

  final String? initialMonth;

  @override
  State<_DividendsLedgerView> createState() => _DividendsLedgerViewState();
}

class _DividendsLedgerViewState extends State<_DividendsLedgerView> {
  static const _months = [
    'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
    'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
  ];

  final TextEditingController _searchCtrl = TextEditingController();

  _DividendsSubTab _subTab = _DividendsSubTab.analise;
  _YoyChartMode _yoyMode = _YoyChartMode.anual;
  _DividendYear _year = _DividendYear.y2026;
  _TaxBasis _taxBasis = _TaxBasis.liquido;
  _HeatmapScale _heatmapScale = _HeatmapScale.global;
  int? _selectedMonthIdx;

  @override
  void initState() {
    super.initState();
    _applyInitialMonth(widget.initialMonth, initial: true);
  }

  @override
  void didUpdateWidget(covariant _DividendsLedgerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialMonth != widget.initialMonth) {
      _applyInitialMonth(widget.initialMonth);
    }
  }

  void _applyInitialMonth(String? rawMonth, {bool initial = false}) {
    if (rawMonth == null || rawMonth.trim().isEmpty) return;
    final parts = rawMonth.trim().split('-');
    if (parts.length < 2) return;
    final m = int.tryParse(parts[1]);
    if (m == null || m < 1 || m > 12) return;
    void apply() {
      _subTab = _DividendsSubTab.extrato;
      _selectedMonthIdx = m - 1;
      if (parts[0] == '2025') {
        _year = _DividendYear.y2025;
      } else if (parts[0] == '2026') {
        _year = _DividendYear.y2026;
      }
    }

    if (initial) {
      apply();
    } else {
      setState(apply);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final portfolioState = context.watch<PortfolioBloc>().state;
    final assets = portfolioState.snapshot.assets;
    final allTransactions = portfolioState.snapshot.transactions;

    return BlocBuilder<DividendsLedgerCubit, DividendsLedgerState>(
      builder: (context, state) {
        final summary = state.summary;
        if (summary == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final bffDivs = portfolioState.snapshot.dividendsSummary;
        final monthlyBars = _buildMonthlyBars(
          summary,
          _taxBasis.factor,
          bffDivs: bffDivs,
        );
        final receivedTotal = monthlyBars.fold<double>(
          0,
          (s, p) => s + p.received,
        );
        final announcedTotal = monthlyBars.fold<double>(
          0,
          (s, p) => s + p.announced,
        );
        final estimatedTotal = monthlyBars.fold<double>(
          0,
          (s, p) => s + p.estimated,
        );
        final monthlyAvg = receivedTotal / 12;
        final dailyAvg = receivedTotal / 365;
        final bestMonth = monthlyBars.reduce(
          (a, b) => a.received >= b.received ? a : b,
        );
        final fireCoveragePct = ((monthlyAvg /
                    FireTargetDefaults.monthlyIncomeBrl) *
                100)
            .clamp(0.0, 100.0);

        final monthFilteredTx = _selectedMonthIdx == null
            ? state.filteredTransactions
            : state.filteredTransactions.where((tx) {
                final parts = tx.date.split('-');
                if (parts.length < 2) return false;
                final m = int.tryParse(parts[1]);
                return m == (_selectedMonthIdx! + 1);
              }).toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isDesktop = width >= 1040;
            final isTablet = width >= 680;
            final pad = isTablet ? 24.0 : 16.0;

            return SingleChildScrollView(
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. FIVE ROBUST DIVIDEND KPI CARDS
                  _buildFiveKpiCards(
                    context,
                    summary: summary,
                    receivedTotal: receivedTotal,
                    announcedTotal: announcedTotal,
                    estimatedTotal: estimatedTotal,
                    monthlyAvg: monthlyAvg,
                    dailyAvg: dailyAvg,
                    bestMonth: bestMonth,
                    fireCoveragePct: fireCoveragePct,
                    width: width,
                  ),
                  const SizedBox(height: 16),

                  // 2. CLICKABLE MONTHLY STACKED BAR CHART
                  _buildMonthlyStackedChartCard(
                    context,
                    monthlyBars: monthlyBars,
                    isMasked: isMasked,
                  ),
                  const SizedBox(height: 18),

                  // 3. WORKSPACE SWITCHER + CTA
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      CntUnderlineTabs<_DividendsSubTab>(
                        selected: _subTab,
                        onChanged: (t) => setState(() => _subTab = t),
                        items: [
                          const (
                            id: _DividendsSubTab.analise,
                            label: 'Análise & Ano a Ano',
                            count: null,
                          ),
                          (
                            id: _DividendsSubTab.extrato,
                            label: 'Extrato & Fluxos',
                            count: monthFilteredTx.length,
                          ),
                          (
                            id: _DividendsSubTab.mapa,
                            label: 'Mapa Anual (Heatmap)',
                            count: summary.heatmapRows.length,
                          ),
                        ],
                      ),
                      OutlinedButton.icon(
                        onPressed: () => QuickComposerSheet.show(context),
                        icon: const Icon(LucideIcons.plus, size: 15),
                        label: const Text('Registrar aporte / provento'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_subTab == _DividendsSubTab.analise)
                    _buildAnalysisTab(
                      context,
                      summary: summary,
                      assets: assets,
                      monthlyBars: monthlyBars,
                      isMasked: isMasked,
                      isDesktop: isDesktop,
                    )
                  else if (_subTab == _DividendsSubTab.extrato)
                    _buildExtratoTab(
                      context,
                      cubitState: state,
                      allTransactions: allTransactions,
                      filteredTransactions: monthFilteredTx,
                      isTablet: isTablet,
                    )
                  else
                    _buildHeatmapTab(
                      context,
                      summary: summary,
                      assets: assets,
                      transactions: allTransactions,
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFiveKpiCards(
    BuildContext context, {
    required DividendsSummaryEntity summary,
    required double receivedTotal,
    required double announcedTotal,
    required double estimatedTotal,
    required double monthlyAvg,
    required double dailyAvg,
    required MonthlyDividendBarPoint bestMonth,
    required double fireCoveragePct,
    required double width,
  }) {
    final c = context.cnt;

    final isMobile = width < 680;
    final kpiFontSize = isMobile ? 17.0 : 20.0;

    final cards = [
      _DivKpiCard(
        compact: isMobile,
        topLeft: isMobile
            ? 'Recebido (${_year.label})'
            : 'Recebido em ${_year.label} (${_taxBasis.label})',
        topRight: Text(
          isMobile
              ? AppFormatters.percent(summary.yoyGrowthPct, decimals: 1)
              : '${AppFormatters.percent(summary.yoyGrowthPct)} YoY',
          style: CntTheme.monoNum(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: summary.yoyGrowthPct >= 0 ? c.positive : c.negative,
          ),
        ),
        mainWidget: CntMaskedValue(
          AppFormatters.brl(receivedTotal),
          style: CntTheme.monoNum(
            fontSize: kpiFontSize,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        bottomWidget: Text(
          'Projeção: ${CntFormat.percent(summary.averageDyPct, decimals: 2)} DY',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11, color: c.textSecondary),
        ),
      ),
      _DivKpiCard(
        compact: isMobile,
        topLeft: 'Média mensal',
        topRight: Text(
          isMobile ? bestMonth.monthLabel : 'Recorde: ${bestMonth.monthLabel}',
          style: CntTheme.monoNum(fontSize: 11, color: c.textSecondary),
        ),
        mainWidget: CntMaskedValue(
          AppFormatters.brl(monthlyAvg),
          style: CntTheme.monoNum(
            fontSize: kpiFontSize,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        bottomWidget: Row(
          children: [
            Text(
              'Melhor: ',
              style: TextStyle(fontSize: 11, color: c.textSecondary),
            ),
            Flexible(
              child: CntMaskedValue(
                AppFormatters.brl(bestMonth.received),
                placeholder: 'R\$ •••',
                style: CntTheme.monoNum(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
      _DivKpiCard(
        compact: isMobile,
        topLeft: isMobile ? 'YoC' : 'Yield on Cost (YoC)',
        topRight: Text(
          'DY ${CntFormat.percent(summary.averageDyPct, decimals: 2)}',
          style: CntTheme.monoNum(fontSize: 11, color: c.textSecondary),
        ),
        mainWidget: Text(
          CntFormat.percent(summary.averageYocPct, decimals: 2),
          style: CntTheme.monoNum(
            fontSize: kpiFontSize,
            fontWeight: FontWeight.w700,
            color: c.positive,
          ),
        ),
        bottomWidget: Text(
          isMobile
              ? 'Isentos · CDI líq. ~11,7%'
              : 'Proventos isentos · ref. CDI líq. ~11,7%',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11, color: c.textSecondary),
        ),
      ),
      _DivKpiCard(
        compact: isMobile,
        topLeft: isMobile ? 'Renda diária' : 'Renda diária média',
        topRight: Text(
          '${CntFormat.percent(fireCoveragePct, decimals: 1)} FIRE',
          style: CntTheme.monoNum(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: c.accent,
          ),
        ),
        mainWidget: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: CntMaskedValue(
                AppFormatters.brl(dailyAvg),
                placeholder: 'R\$ ••',
                style: CntTheme.monoNum(
                  fontSize: kpiFontSize,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ),
            Text(
              '/dia',
              style: TextStyle(fontSize: 11, color: c.textSecondary),
            ),
          ],
        ),
        bottomWidget: Text(
          isMobile
              ? 'Meta ${CntFormat.brlCompact(FireTargetDefaults.monthlyIncomeBrl)}/mês'
              : 'Cobertura sobre meta de ${CntFormat.brlCompact(FireTargetDefaults.monthlyIncomeBrl)}/mês',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11, color: c.textSecondary),
        ),
      ),
      _DivKpiCard(
        topLeft: 'Provisionados (separados)',
        topRight: Icon(LucideIcons.info, size: 13, color: c.textSecondary),
        mainWidget: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Anunciado',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.info,
                  ),
                ),
                CntMaskedValue(
                  AppFormatters.brl(announcedTotal),
                  placeholder: 'R\$ •••',
                  style: CntTheme.monoNum(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Estimado',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.warning,
                  ),
                ),
                CntMaskedValue(
                  AppFormatters.brl(estimatedTotal),
                  placeholder: 'R\$ •••',
                  style: CntTheme.monoNum(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
        bottomWidget: Text(
          'Nunca somados ao Recebido',
          style: TextStyle(fontSize: 11, color: c.textSecondary),
        ),
      ),
    ];

    if (width >= 1260) {
      return CntEqualHeightRow(gap: 12, children: cards);
    }

    if (width >= 680) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 12),
              Expanded(child: cards[1]),
              const SizedBox(width: 12),
              Expanded(child: cards[2]),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: cards[3]),
              const SizedBox(width: 12),
              Expanded(child: cards[4]),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 10),
              Expanded(child: cards[1]),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cards[2]),
              const SizedBox(width: 10),
              Expanded(child: cards[3]),
            ],
          ),
        ),
        const SizedBox(height: 10),
        cards[4],
      ],
    );
  }

  Widget _buildMonthlyStackedChartCard(
    BuildContext context, {
    required List<MonthlyDividendBarPoint> monthlyBars,
    required bool isMasked,
  }) {
    final c = context.cnt;

    return CntSectionCard(
      title: 'Evolução Mensal de Proventos (${_year.label} · ${_taxBasis.label})',
      subtitle: _selectedMonthIdx != null
          ? 'Mês selecionado: ${_months[_selectedMonthIdx!]}/${_year.label} — extrato filtrado automaticamente.'
          : 'Clique em qualquer barra mensal para filtrar os lançamentos do extrato abaixo.',
      action: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (_selectedMonthIdx != null)
            CntPressable(
              borderRadius: BorderRadius.circular(8),
              haptic: CntHapticLevel.selection,
              onTap: () => setState(() => _selectedMonthIdx = null),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: c.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.primary.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.x, size: 13, color: c.accent),
                    const SizedBox(width: 4),
                    Text(
                      _months[_selectedMonthIdx!],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          CntSegmentedTabs<_DividendYear>(
            selected: _year,
            onChanged: (y) => setState(() {
              _year = y;
              _selectedMonthIdx = null;
            }),
            items: const [
              (id: _DividendYear.y2026, label: '2026'),
              (id: _DividendYear.y2025, label: '2025'),
            ],
          ),
          CntSegmentedTabs<_TaxBasis>(
            selected: _taxBasis,
            onChanged: (b) => setState(() => _taxBasis = b),
            items: const [
              (id: _TaxBasis.liquido, label: 'Líquido'),
              (id: _TaxBasis.bruto, label: 'Bruto'),
            ],
          ),
        ],
      ),
      child: Column(
        children: [
          CntStackedDividendsChart(
            data: monthlyBars,
            isMasked: isMasked,
            selectedMonthIndex: _selectedMonthIdx,
            onMonthTapped: (idx) => setState(() => _selectedMonthIdx = idx),
            height: 255,
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: c.borderSubtle),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  _LegendSwatch(
                    color: CntColors.chartPortfolioFill,
                    label: 'Recebido',
                  ),
                  _LegendSwatch(color: c.info, label: 'Anunciado'),
                  _LegendSwatch(color: c.warning, label: 'Estimado'),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.calendar, size: 13, color: c.textSecondary),
                  const SizedBox(width: 5),
                  Text(
                    'Toque em um mês para filtrar o extrato',
                    style: TextStyle(fontSize: 11, color: c.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisTab(
    BuildContext context, {
    required DividendsSummaryEntity summary,
    required List<PortfolioAssetEntity> assets,
    required List<MonthlyDividendBarPoint> monthlyBars,
    required bool isMasked,
    required bool isDesktop,
  }) {
    final c = context.cnt;
    final annualSeries = _buildAnnualYoySeries(summary, _taxBasis.factor);

    final yoyCard = CntSectionCard(
      title: _yoyMode == _YoyChartMode.anual
          ? 'Evolução Anual de Proventos (2023–2026)'
          : 'Comparativo Mensal: 2025 vs 2026',
      subtitle: _yoyMode == _YoyChartMode.anual
          ? 'Crescimento anual composto por classe pagadora.'
          : 'Compare mês a mês o avanço dos proventos recebidos em 2026 frente a 2025.',
      action: CntSegmentedTabs<_YoyChartMode>(
        selected: _yoyMode,
        onChanged: (m) => setState(() => _yoyMode = m),
        items: const [
          (id: _YoyChartMode.anual, label: 'Anual (4 anos)'),
          (id: _YoyChartMode.mensal, label: '2025 vs 2026'),
        ],
      ),
      child: Column(
        children: [
          if (_yoyMode == _YoyChartMode.anual)
            CntAnnualDividendsChart(
              data: annualSeries,
              isMasked: isMasked,
              height: 250,
            )
          else
            CntMonthlyComparisonBarChart(
              data: monthlyBars,
              isMasked: isMasked,
              height: 250,
            ),
          const SizedBox(height: 12),
          Divider(height: 1, color: c.borderSubtle),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: _yoyMode == _YoyChartMode.anual
                ? [
                    _LegendSwatch(
                      color: CntColors.assetClassColors['Ações BR'] ?? c.primary,
                      label: 'Ações BR',
                    ),
                    _LegendSwatch(
                      color: CntColors.assetClassColors['FIIs'] ?? c.info,
                      label: 'FIIs',
                    ),
                    _LegendSwatch(
                      color: CntColors.assetClassColors['Stocks EUA'] ??
                          c.positive,
                      label: 'Stocks EUA',
                    ),
                  ]
                : [
                    _LegendSwatch(
                      color: c.textSecondary.withValues(alpha: 0.5),
                      label: '2025',
                    ),
                    const _LegendSwatch(
                      color: CntColors.chartPortfolioFill,
                      label: '2026',
                    ),
                  ],
          ),
        ],
      ),
    );

    final classBreakdownCard = _buildClassIncomeCard(context, assets);
    final topPayersCard = _buildTopPayersCard(context, summary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isDesktop)
          CntEqualHeightRow(
            flexes: const [8, 4],
            children: [yoyCard, classBreakdownCard],
          )
        else ...[
          yoyCard,
          const SizedBox(height: 16),
          classBreakdownCard,
        ],
        const SizedBox(height: 16),
        topPayersCard,
      ],
    );
  }

  Widget _buildClassIncomeCard(
    BuildContext context,
    List<PortfolioAssetEntity> assets,
  ) {
    final c = context.cnt;
    final byClass = <AssetClass, double>{};
    double total = 0;

    for (final a in assets) {
      final estAnnual = a.balanceBrl * ((a.dy12m ?? 0) / 100);
      if (estAnnual <= 0) continue;
      byClass[a.assetClass] = (byClass[a.assetClass] ?? 0) + estAnnual;
      total += estAnnual;
    }

    final entries = byClass.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return CntSectionCard(
      title: 'Proventos por Classe',
      subtitle: 'Origem da renda passiva anualizada',
      child: entries.isEmpty
          ? Text(
              'Nenhum provento projetado.',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            )
          : Column(
              children: [
                for (var i = 0; i < entries.length; i++) ...[
                  () {
                    final cls = entries[i].key;
                    final val = entries[i].value * _year.factor * _taxBasis.factor;
                    final pct = total > 0 ? (entries[i].value / total) * 100 : 0.0;
                    final color =
                        CntColors.assetClassColors[cls.label] ?? c.primary;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  cls.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                CntMaskedValue(
                                  AppFormatters.brl(val),
                                  placeholder: 'R\$ •••',
                                  style: CntTheme.monoNum(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${pct.toStringAsFixed(0)}%',
                                  style: CntTheme.monoNum(
                                    fontSize: 11,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: (pct / 100).clamp(0.0, 1.0),
                            minHeight: 6,
                            backgroundColor: c.elevated,
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                      ],
                    );
                  }(),
                  if (i < entries.length - 1) const SizedBox(height: 14),
                ],
              ],
            ),
    );
  }

  Widget _buildTopPayersCard(
    BuildContext context,
    DividendsSummaryEntity summary,
  ) {
    final c = context.cnt;
    final payers = summary.topPayers;
    final total = payers.fold<double>(0, (s, p) => s + p.totalBrl);

    return CntSectionCard(
      title: 'Top Pagadores de Proventos',
      subtitle: 'Ranking por volume distribuído nos últimos 12 meses',
      child: payers.isEmpty
          ? Text(
              'Registre dividendos ou rendimentos para visualizar o ranking.',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            )
          : Column(
              children: [
                for (var i = 0; i < payers.length && i < 6; i++) ...[
                  () {
                    final payer = payers[i];
                    final share = total > 0 ? (payer.totalBrl / total) * 100 : 0.0;
                    final classColor =
                        CntColors.assetClassColors[payer.assetClass.label] ??
                            c.primary;
                    return Row(
                      children: [
                        CntAssetMonogram(
                          ticker: payer.ticker,
                          accentColor: classColor,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    payer.ticker,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    payer.assetClass.label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: (share / 100).clamp(0.0, 1.0),
                                  minHeight: 4,
                                  backgroundColor: c.elevated,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(classColor),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            CntMaskedValue(
                              AppFormatters.brl(payer.totalBrl),
                              placeholder: 'R\$ •••',
                              style: CntTheme.monoNum(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.positive,
                              ),
                            ),
                            Text(
                              '${share.toStringAsFixed(1)}% do total',
                              style: CntTheme.monoNum(
                                fontSize: 11,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  }(),
                  if (i < math.min(payers.length, 6) - 1)
                    Divider(height: 18, color: c.borderSubtle),
                ],
              ],
            ),
    );
  }

  Widget _buildExtratoTab(
    BuildContext context, {
    required DividendsLedgerState cubitState,
    required List<PortfolioTransactionEntity> allTransactions,
    required List<PortfolioTransactionEntity> filteredTransactions,
    required bool isTablet,
  }) {
    final c = context.cnt;
    final cubit = context.read<DividendsLedgerCubit>();

    double aportes = 0;
    double retiradas = 0;
    for (final tx in allTransactions) {
      if (tx.type == TransactionType.aporte ||
          tx.type == TransactionType.compra) {
        aportes += tx.totalBrl;
      } else if (tx.type == TransactionType.retirada ||
          tx.type == TransactionType.venda) {
        retiradas += tx.totalBrl;
      }
    }
    final netFlow = aportes - retiradas;

    final chips = <CntActiveFilterChip>[
      if (cubitState.selectedGroup != null)
        CntActiveFilterChip(
          id: 'group',
          label: 'Grupo: ${cubitState.selectedGroup!.label}',
          onRemove: () => cubit.setGroupFilter(null),
        ),
      if (_selectedMonthIdx != null)
        CntActiveFilterChip(
          id: 'month',
          label: 'Mês: ${_months[_selectedMonthIdx!]}/${_year.label}',
          onRemove: () => setState(() => _selectedMonthIdx = null),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // External Flow Summary Strip
        if (isTablet)
          Row(
            children: [
              Expanded(
                child: _FlowMiniCard(
                  label: 'Aportes & Compras',
                  value: AppFormatters.brl(aportes),
                  color: c.positive,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FlowMiniCard(
                  label: 'Retiradas & Vendas',
                  value: AppFormatters.brl(retiradas),
                  color: c.negative,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FlowMiniCard(
                  label: 'Fluxo Líquido',
                  value: AppFormatters.brl(netFlow),
                  color: netFlow >= 0 ? c.info : c.warning,
                ),
              ),
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _FlowMiniCard(
                      label: 'Aportes & Compras',
                      value: AppFormatters.brl(aportes),
                      color: c.positive,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _FlowMiniCard(
                      label: 'Retiradas & Vendas',
                      value: AppFormatters.brl(retiradas),
                      color: c.negative,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _FlowMiniCard(
                label: 'Fluxo Líquido',
                value: AppFormatters.brl(netFlow),
                color: netFlow >= 0 ? c.info : c.warning,
              ),
            ],
          ),
        const SizedBox(height: 16),

        CntSectionCard(
          title: 'Extrato Completo de Lançamentos',
          subtitle: '${filteredTransactions.length} movimentação(ões) exibida(s)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CntFilterBar(
                searchController: _searchCtrl,
                onSearchChanged: cubit.setSearchQuery,
                searchPlaceholder: 'Filtrar por ticker, tipo ou observação...',
                chips: chips,
                onClearAll: () {
                  _searchCtrl.clear();
                  cubit.setSearchQuery('');
                  cubit.setGroupFilter(null);
                  setState(() => _selectedMonthIdx = null);
                },
                panelTitle: 'Filtrar extrato por grupo',
                panelContent: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Todos'),
                      selected: cubitState.selectedGroup == null,
                      onSelected: (_) => cubit.setGroupFilter(null),
                    ),
                    for (final group in TransactionGroup.values)
                      ChoiceChip(
                        label: Text(group.label),
                        selected: cubitState.selectedGroup == group,
                        onSelected: (_) => cubit.setGroupFilter(group),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (filteredTransactions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    'Nenhum lançamento corresponde aos filtros selecionados.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: c.textSecondary),
                  ),
                )
              else
                Column(
                  children: [
                    for (var i = 0; i < filteredTransactions.length; i++) ...[
                      _LedgerRow(tx: filteredTransactions[i]),
                      if (i < filteredTransactions.length - 1)
                        Divider(height: 16, color: c.borderSubtle),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeatmapTab(
    BuildContext context, {
    required DividendsSummaryEntity summary,
    required List<PortfolioAssetEntity> assets,
    required List<PortfolioTransactionEntity> transactions,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    final isMobile = MediaQuery.sizeOf(context).width < 768;
    final rows = summary.heatmapRows;
    final assetByTicker = {
      for (final a in assets) a.ticker.toUpperCase(): a,
    };
    final nowMonthIdx = DateTime.now().month - 1;
    final isCurrentYear = _year == _DividendYear.y2026;

    double globalMax = 1;
    for (final row in rows) {
      for (final val in row.monthlyValues) {
        if (val > globalMax) globalMax = val;
      }
    }

    Widget buildHeatmapTable() {
      return Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: {
          0: const FixedColumnWidth(148),
          for (var i = 1; i <= 12; i++) i: const FlexColumnWidth(1),
          13: const FixedColumnWidth(104),
        },
        children: [
          TableRow(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.borderSubtle)),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 10, right: 8),
                child: Text('Ativo', style: t.micro),
              ),
              for (final m in _months)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    m,
                    textAlign: TextAlign.center,
                    style: t.micro.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 10, left: 8),
                child: Text(
                  'Recebido',
                  textAlign: TextAlign.right,
                  style: t.micro.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          for (final row in rows)
            () {
              final asset = assetByTicker[row.ticker.toUpperCase()];
              final classColor = asset != null
                  ? (CntColors.assetClassColors[asset.assetClass.label] ??
                      c.primary)
                  : c.primary;
              final rowMax = row.monthlyValues.fold<double>(
                1,
                (prev, v) => math.max(prev, v),
              );
              final denom =
                  _heatmapScale == _HeatmapScale.global ? globalMax : rowMax;
              final rowTotal = row.monthlyValues.fold<double>(
                0,
                (s, v) => s + v,
              );

              return TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 5,
                      horizontal: 2,
                    ),
                    child: Row(
                      children: [
                        CntAssetMonogram(
                          ticker: row.ticker,
                          accentColor: classColor,
                          size: 30,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.ticker,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.labelSemiBold,
                              ),
                              if (asset != null)
                                Text(
                                  asset.assetClass.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.micro.copyWith(fontSize: 10),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (var mIdx = 0; mIdx < 12; mIdx++)
                    () {
                      final v = mIdx < row.monthlyValues.length
                          ? row.monthlyValues[mIdx]
                          : 0.0;
                      final level = _heatLevelIndex(v, denom);
                      final bg = c.heatLevels[level];
                      final isAnnounced = isCurrentYear &&
                          mIdx > nowMonthIdx &&
                          v > 0;
                      final isEmpty = v <= 0;
                      final textColor = level >= 3
                          ? Colors.white
                          : (isEmpty
                              ? c.textSecondary.withValues(alpha: 0.55)
                              : c.textPrimary);

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2.5,
                          vertical: 4,
                        ),
                        child: CntPressable(
                          borderRadius: BorderRadius.circular(8),
                          haptic: CntHapticLevel.selection,
                          onTap: () => _openHeatmapCellAudit(
                            context,
                            ticker: row.ticker,
                            asset: asset,
                            monthIdx: mIdx,
                            amountBrl: v,
                            annualTotalBrl: rowTotal,
                            isAnnounced: isAnnounced,
                            transactions: transactions,
                          ),
                          child: Container(
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isAnnounced
                                    ? c.info
                                    : (isEmpty
                                        ? c.borderSubtle.withValues(alpha: 0.7)
                                        : c.borderSubtle),
                                width: isAnnounced ? 1.4 : 0.8,
                              ),
                            ),
                            child: v > 0
                                ? Text(
                                    CntFormat.decimal(v, decimals: 0),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: CntTheme.monoNum(
                                      fontSize: 11,
                                      fontWeight: level >= 4
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: textColor,
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      );
                    }(),
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: CntMaskedValue(
                        AppFormatters.brl(rowTotal),
                        placeholder: 'R\$ •••',
                        style: t.tableValue.copyWith(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              );
            }(),
        ],
      );
    }

    return CntSectionCard(
      title: 'Mapa Anual de Proventos (Heatmap)',
      subtitle:
          'Clique em qualquer célula para auditar os eventos do mês (${_year.label})',
      action: CntSegmentedTabs<_HeatmapScale>(
        selected: _heatmapScale,
        onChanged: (s) => setState(() => _heatmapScale = s),
        items: const [
          (id: _HeatmapScale.global, label: 'Escala Global'),
          (id: _HeatmapScale.row, label: 'Por Ativo'),
        ],
      ),
      child: rows.isEmpty
          ? Text(
              'Sem dados mensais suficientes para o heatmap.',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isMobile)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: 880,
                      child: buildHeatmapTable(),
                    ),
                  )
                else
                  buildHeatmapTable(),
                const SizedBox(height: 16),
                Divider(height: 1, color: c.borderSubtle),
                const SizedBox(height: 12),
                // Full Heatmap Footer Legend
                Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Intensidade:', style: t.micro),
                        const SizedBox(width: 8),
                        for (var lvl = 0; lvl < c.heatLevels.length; lvl++) ...[
                          Container(
                            width: 18,
                            height: 14,
                            decoration: BoxDecoration(
                              color: c.heatLevels[lvl],
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: c.borderSubtle),
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        const SizedBox(width: 4),
                        Text('Menor → Maior', style: t.micro),
                      ],
                    ),
                    Wrap(
                      spacing: 14,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 24,
                              height: 16,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: c.heatLevels[0],
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: c.borderSubtle),
                              ),
                              child: Text(
                                'N/D',
                                style: t.micro.copyWith(fontSize: 8),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text('Sem provento', style: t.micro),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 18,
                              height: 16,
                              decoration: BoxDecoration(
                                color: c.heatLevels[2],
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: c.info, width: 1.4),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text('Anunciado / Estimado', style: t.micro),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  void _openHeatmapCellAudit(
    BuildContext context, {
    required String ticker,
    required PortfolioAssetEntity? asset,
    required int monthIdx,
    required double amountBrl,
    required double annualTotalBrl,
    required bool isAnnounced,
    required List<PortfolioTransactionEntity> transactions,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    final monthLabel = _months[monthIdx];
    final monthNum = (monthIdx + 1).toString().padLeft(2, '0');
    final yearMonthPrefix = '${_year.label}-$monthNum';
    final classColor = asset != null
        ? (CntColors.assetClassColors[asset.assetClass.label] ?? c.primary)
        : c.primary;

    final matchingEvents = transactions.where((tx) {
      final isIncome = tx.type == TransactionType.dividendo ||
          tx.type == TransactionType.jcp ||
          tx.type == TransactionType.rendimento;
      return isIncome &&
          tx.ticker?.toUpperCase() == ticker.toUpperCase() &&
          tx.date.startsWith(yearMonthPrefix);
    }).toList();

    final sharePct =
        annualTotalBrl > 0 ? (amountBrl / annualTotalBrl) * 100 : 0.0;
    final statusLabel = amountBrl <= 0
        ? 'Sem registro (N/D)'
        : (isAnnounced ? 'Anunciado / Estimado' : 'Recebido');

    showCntRightDrawer<void>(
      context: context,
      title: 'Auditoria · $ticker',
      subtitle: '$monthLabel/${_year.label} · Mapa Anual de Proventos',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.borderSubtle),
            ),
            child: Row(
              children: [
                CntAssetMonogram(
                  ticker: ticker,
                  accentColor: classColor,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ticker, style: t.sectionTitle),
                      Text(
                        asset?.name ?? 'Ativo da carteira',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.label,
                      ),
                    ],
                  ),
                ),
                CntStatusText(statusLabel),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total em $monthLabel', style: t.micro),
                      const SizedBox(height: 4),
                      CntMaskedValue(
                        AppFormatters.brl(amountBrl),
                        style: t.kpiValueSm.copyWith(
                          color: amountBrl > 0 ? c.positive : c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Peso no ano do ativo', style: t.micro),
                      const SizedBox(height: 4),
                      Text(
                        '${sharePct.toStringAsFixed(1)}%',
                        style: t.kpiValueSm,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Eventos registrados (${matchingEvents.length})',
            style: t.labelSemiBold,
          ),
          const SizedBox(height: 10),
          if (matchingEvents.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.elevated.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.borderSubtle),
              ),
              child: Text(
                amountBrl > 0
                    ? 'Valor consolidado pela série histórica/projeção de proventos deste ativo para $monthLabel/${_year.label}.'
                    : 'Nenhum pagamento de dividendo, JCP ou rendimento registrado para $ticker em $monthLabel/${_year.label}.',
                style: t.label.copyWith(height: 1.45),
              ),
            )
          else
            for (final ev in matchingEvents)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.borderSubtle),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ev.type.label, style: t.labelSemiBold),
                          Text(ev.date, style: t.micro),
                        ],
                      ),
                    ),
                    CntMaskedValue(
                      AppFormatters.brl(ev.totalBrl),
                      style: t.tableValue.copyWith(color: c.positive),
                    ),
                  ],
                ),
              ),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                context.go('/assets?ticker=${Uri.encodeComponent(ticker)}');
              },
              icon: const Icon(LucideIcons.search, size: 15),
              label: Text('Abrir Raio-X de $ticker'),
            ),
          ),
        ],
      ),
    );
  }

  int _heatLevelIndex(double value, double denom) {
    if (value <= 0) return 0;
    final ratio = (value / math.max(1, denom)).clamp(0.0, 1.0);
    if (ratio < 0.22) return 1;
    if (ratio < 0.45) return 2;
    if (ratio < 0.72) return 3;
    if (ratio < 0.90) return 4;
    return 5;
  }

  List<MonthlyDividendBarPoint> _buildMonthlyBars(
    DividendsSummaryEntity summary,
    double taxFactor, {
    DividendsConsolidatedSummaryEntity? bffDivs,
  }) {
    final comp = summary.monthlyComparison;
    final now = DateTime.now();
    final targetYear = _year == _DividendYear.y2026 ? 2026 : 2025;

    // Real announced ('A Receber') totals by month (1..12) from BFF
    final upcomingByMonth = <int, double>{};
    if (bffDivs != null) {
      for (final e in bffDivs.entries) {
        if (e.status.toLowerCase() != 'a receber') continue;
        final parts = e.date.split('-');
        if (parts.length < 2) continue;
        final y = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        if (y == targetYear && m != null && m >= 1 && m <= 12) {
          upcomingByMonth[m] = (upcomingByMonth[m] ?? 0.0) + e.netTotalBrl;
        }
      }
    }

    return [
      for (var i = 0; i < 12; i++)
        () {
          final monthNum = i + 1;
          final rawCurr = i < comp.length ? comp[i].currentYearBrl : 0.0;
          final rawPrev = i < comp.length ? comp[i].previousYearBrl : 0.0;
          final rawVal = targetYear == 2026 ? rawCurr : rawPrev;
          final scaled = rawVal * taxFactor;
          final upcomingFromSummary = targetYear == summary.referenceYear &&
                  monthNum - 1 < summary.announcedByMonth.length
              ? summary.announcedByMonth[monthNum - 1]
              : 0.0;
          final upcoming = ((upcomingFromSummary > 0
                      ? upcomingFromSummary
                      : (upcomingByMonth[monthNum] ?? 0.0)) *
                  taxFactor);
          final isFutureMonth =
              targetYear > now.year || (targetYear == now.year && monthNum > now.month);

          // `computeSummary` already excludes `A Receber` and future dates from
          // received monthly totals. Do not subtract announced amounts again.
          final received = isFutureMonth ? 0.0 : scaled;

          return MonthlyDividendBarPoint(
            monthLabel: _months[i],
            received: received,
            announced: upcoming,
            estimated: isFutureMonth ? scaled : 0.0,
            prevYear: rawPrev * taxFactor,
          );
        }(),
    ];
  }

  List<AnnualDividendBarPoint> _buildAnnualYoySeries(
    DividendsSummaryEntity summary,
    double taxFactor,
  ) {
    final bffDivs = context.read<PortfolioBloc>().state.snapshot.dividendsSummary;
    if (bffDivs != null && bffDivs.monthlySeries.isNotEmpty) {
      final byYear = <int, ({double acoes, double fiis, double stocks})>{};
      for (final m in bffDivs.monthlySeries) {
        final parts = m.month.split('-');
        final y = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
        if (y == null || y < 2023) continue;
        final cur = byYear[y] ?? (acoes: 0.0, fiis: 0.0, stocks: 0.0);
        var acoes = cur.acoes;
        var fiis = cur.fiis;
        var stocks = cur.stocks;
        for (final entry in m.byClass.entries) {
          final v = entry.value * taxFactor;
          switch (entry.key) {
            case AssetClass.fiis:
              fiis += v;
            case AssetClass.stocksEua:
            case AssetClass.bdrs:
            case AssetClass.cripto:
              stocks += v;
            default:
              acoes += v;
          }
        }
        byYear[y] = (acoes: acoes, fiis: fiis, stocks: stocks);
      }

      if (byYear.isNotEmpty) {
        final years = byYear.keys.toList()..sort();
        return [
          for (final y in years)
            AnnualDividendBarPoint(
              yearLabel: '$y',
              acoesBr: byYear[y]!.acoes,
              fiis: byYear[y]!.fiis,
              stocksEua: byYear[y]!.stocks,
            ),
        ];
      }
    }

    final base2026 = math.max(1200.0, summary.total12mBrl) * taxFactor;
    return [
      AnnualDividendBarPoint(
        yearLabel: '2026',
        acoesBr: base2026 * 0.48,
        fiis: base2026 * 0.40,
        stocksEua: base2026 * 0.12,
      ),
    ];
  }
}

class _DivKpiCard extends StatelessWidget {
  const _DivKpiCard({
    required this.topLeft,
    required this.topRight,
    required this.mainWidget,
    required this.bottomWidget,
    this.compact = false,
  });

  final String topLeft;
  final Widget topRight;
  final Widget mainWidget;
  final Widget bottomWidget;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    return Container(
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  topLeft,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: c.textSecondary),
                ),
              ),
              const SizedBox(width: 4),
              topRight,
            ],
          ),
          SizedBox(height: compact ? 6 : 8),
          compact
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: mainWidget,
                )
              : mainWidget,
          SizedBox(height: compact ? 4 : 6),
          bottomWidget,
        ],
      ),
    );
  }
}

class _FlowMiniCard extends StatelessWidget {
  const _FlowMiniCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: c.textSecondary),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CntMaskedValue(
              value,
              style: CntTheme.monoNum(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({required this.tx});

  final PortfolioTransactionEntity tx;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final isInbound = tx.type.isIncome ||
        tx.type == TransactionType.aporte ||
        tx.type == TransactionType.compra;
    final accent = tx.type.isIncome
        ? c.positive
        : tx.type == TransactionType.venda || tx.type == TransactionType.retirada
            ? c.negative
            : c.info;

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Icon(
            tx.type.isIncome
                ? LucideIcons.coins
                : isInbound
                    ? LucideIcons.arrowDownLeft
                    : LucideIcons.arrowUpRight,
            size: 16,
            color: accent,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    (tx.ticker ?? '').isNotEmpty ? tx.ticker! : tx.type.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '· ${tx.type.label}',
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${CntFormat.dateBr(tx.date)} · ${tx.group.label}${tx.notes.isNotEmpty ? ' · ${tx.notes}' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: c.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        CntMaskedValue(
          AppFormatters.brl(tx.totalBrl),
          placeholder: 'R\$ •••',
          style: CntTheme.monoNum(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: accent,
          ),
        ),
      ],
    );
  }
}

class _LegendSwatch extends StatelessWidget {
  const _LegendSwatch({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: context.cnt.textSecondary),
        ),
      ],
    );
  }
}

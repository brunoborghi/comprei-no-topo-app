import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_quote_pulse.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _ChartMode { patrimonio, retorno }

enum _ChartHorizon {
  m6('6M', 6),
  m12('1A', 12),
  m24('2A', 24),
  m60('5A', 60),
  all('Tudo', null);

  const _ChartHorizon(this.label, this.points);
  final String label;
  final int? points;
}

/// Executive Portfolio Overview (`visao-geral`) aligned 1:1 with
/// `openspec/_web_ref/src/views/PulsoView.tsx` and `OverviewWidgets.tsx`.
class PortfolioOverviewPage extends StatefulWidget {
  const PortfolioOverviewPage({super.key});

  @override
  State<PortfolioOverviewPage> createState() => _PortfolioOverviewPageState();
}

class _PortfolioOverviewPageState extends State<PortfolioOverviewPage> {
  final GlobalKey _dialSectionKey = GlobalKey();
  final TextEditingController _contributionController = TextEditingController(
    text: '5000',
  );

  _ChartMode _chartMode = _ChartMode.patrimonio;
  _ChartHorizon _horizon = _ChartHorizon.all;
  final Set<BenchmarkSeriesKey> _activeBenchmarks = {
    BenchmarkSeriesKey.cdi,
    BenchmarkSeriesKey.ibov,
  };

  Map<AssetClass, double>? _draftTargets;
  Map<AssetClass, double>? _syncedServerTargets;
  int? _selectedDonutIndex;
  bool _savedFeedback = false;

  @override
  void dispose() {
    _contributionController.dispose();
    super.dispose();
  }

  void _ensureDraftSynced(Map<AssetClass, double> serverTargets) {
    if (_draftTargets == null || _syncedServerTargets != serverTargets) {
      _syncedServerTargets = serverTargets;
      _draftTargets = Map<AssetClass, double>.from(serverTargets);
    }
  }

  double get _contributionBrl {
    final cleaned = _contributionController.text
        .replaceAll('.', '')
        .replaceAll(',', '.');
    return math.max(0, double.tryParse(cleaned) ?? 0);
  }

  double get _draftTargetSum {
    final draft = _draftTargets;
    if (draft == null) return 100;
    return draft.values.fold<double>(0, (sum, v) => sum + v);
  }

  bool _isTargetsDirty(Map<AssetClass, double> serverTargets) {
    final draft = _draftTargets;
    if (draft == null) return false;
    for (final cls in AssetClass.values) {
      final a = draft[cls] ?? 0;
      final b = serverTargets[cls] ?? 0;
      if ((a - b).abs() > 0.05) return true;
    }
    return false;
  }

  void _normalizeDraftTargets() {
    final draft = _draftTargets;
    if (draft == null) return;
    final sum = _draftTargetSum;
    if (sum <= 0) {
      setState(() {
        _draftTargets = Map<AssetClass, double>.from(
          PortfolioSnapshot.defaultClassTargets,
        );
      });
      return;
    }

    final normalized = <AssetClass, double>{};
    double running = 0;
    final classes = AssetClass.values;
    for (var i = 0; i < classes.length; i++) {
      final cls = classes[i];
      if (i == classes.length - 1) {
        normalized[cls] = math.max(0, (100 - running).roundToDouble());
      } else {
        final scaled = ((draft[cls] ?? 0) / sum * 100).roundToDouble();
        normalized[cls] = scaled;
        running += scaled;
      }
    }

    setState(() {
      _draftTargets = normalized;
    });
  }

  void _saveDraftTargets(BuildContext context) {
    final draft = _draftTargets;
    if (draft == null || (_draftTargetSum - 100).abs() > 0.2) return;
    context.read<PortfolioBloc>().add(
      PortfolioClassTargetsSaved(Map<AssetClass, double>.from(draft)),
    );
    setState(() {
      _savedFeedback = true;
    });
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _savedFeedback = false);
      }
    });
  }

  void _scrollToRebalanceDial() {
    final ctx = _dialSectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final allAlerts = context.select<PriceAlertsBloc, List<PriceAlertEntity>>(
      (b) => b.state.alerts,
    );
    final activeAlertsCount = allAlerts.where((a) => a.active).length;

    return PortfolioQuotePulse(
      child: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          final summary = state.summary;
          if (state.status == PortfolioLoadStatus.loading && summary == null) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: CntListSkeleton(label: 'Carregando visão geral'),
            );
          }
          if (summary == null) {
            return Center(
              child: Text(
                'Carregando carteira...',
                style: TextStyle(color: context.cnt.textSecondary),
              ),
            );
          }

          _ensureDraftSynced(state.snapshot.classTargets);

          return RefreshIndicator(
            onRefresh: () async {
              context.read<PortfolioBloc>().add(
                const PortfolioLiveQuotesRequested(),
              );
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final isDesktop = width >= 1040;
                final isTablet = width >= 680;
                final horizontalPadding = isTablet ? 24.0 : 16.0;

                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: isTablet ? 20 : 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. FAIXA EXECUTIVA DE 4 KPIs (sem toolbar duplicada abaixo do header)
                      ExecutiveKpiStrip(
                        summary: summary,
                        assetCount: state.snapshot.assets.length,
                        activeAlertsCount: activeAlertsCount,
                        columns: isDesktop ? 4 : 2,
                        totalProfitabilityPct:
                            state.snapshot.totalProfitabilityPct,
                      ),
                      const SizedBox(height: 16),

                      // 2. EVOLUÇÃO PATRIMONIAL (8) + SAÚDE & RISCO (4)
                      if (isDesktop)
                        CntEqualHeightRow(
                          flexes: const [8, 4],
                          children: [
                            _buildWealthEvolutionCard(
                              context,
                              summary,
                              consolidatedHistory:
                                  state.snapshot.consolidatedHistory,
                              monthlyProfitability:
                                  state.snapshot.monthlyProfitability,
                              isMasked: isMasked,
                              isRefreshing:
                                  state.status ==
                                  PortfolioLoadStatus.refreshing,
                            ),
                            PortfolioHealthRiskCard(
                              summary: summary,
                              assets: state.snapshot.assets,
                            ),
                          ],
                        )
                      else ...[
                        _buildWealthEvolutionCard(
                          context,
                          summary,
                          consolidatedHistory:
                              state.snapshot.consolidatedHistory,
                          monthlyProfitability:
                              state.snapshot.monthlyProfitability,
                          isMasked: isMasked,
                          isRefreshing:
                              state.status == PortfolioLoadStatus.refreshing,
                        ),
                        const SizedBox(height: 16),
                        PortfolioHealthRiskCard(
                          summary: summary,
                          assets: state.snapshot.assets,
                        ),
                      ],
                      const SizedBox(height: 16),

                      // 3. MAIORES ALTAS/BAIXAS + TOP 5 POSIÇÕES
                      MoversAndTopPositionsGrid(
                        summary: summary,
                        isWide: isDesktop,
                      ),
                      const SizedBox(height: 16),

                      // 4. PULSO DE MERCADO & FOCUS BCB + NOTÍCIAS
                      MarketIndicesAndNewsRow(
                        liveQuotes: state.liveQuotes,
                        isWide: isDesktop,
                      ),
                      const SizedBox(height: 16),

                      // 5. TRÍADE OPERACIONAL (FIRE + PROVENTOS + ALERTAS)
                      OperationalTriad(
                        summary: summary,
                        alerts: allAlerts,
                        isWide: isTablet,
                      ),
                      const SizedBox(height: 16),

                      // 6. ALOCAÇÃO E REBALANCEAMENTO AO VIVO
                      KeyedSubtree(
                        key: _dialSectionKey,
                        child: _buildAllocationRebalanceCard(
                          context,
                          summary,
                          serverTargets: state.snapshot.classTargets,
                          isDesktop: isDesktop,
                          isWideCards: width >= 1180,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildWealthEvolutionCard(
    BuildContext context,
    PortfolioSummaryEntity summary, {
    required List<MonthlyWealthPointEntity> consolidatedHistory,
    List<MonthlyProfitabilityPointEntity> monthlyProfitability = const [],
    required bool isMasked,
    required bool isRefreshing,
  }) {
    final c = context.cnt;
    // Privacy rule 1:1 with PulsoView.tsx: auto-force Retorno % when masked.
    final effectiveMode = isMasked ? _ChartMode.retorno : _chartMode;

    final fullSeries = _buildHistoricalSeries(
      summary,
      consolidatedHistory,
      monthlyProfitability: monthlyProfitability,
    );
    final limit = _horizon.points;
    final slicedWealth = limit == null
        ? fullSeries.wealth
        : fullSeries.wealth.sublist(
            math.max(0, fullSeries.wealth.length - limit),
          );
    final slicedReturns = _rebaseBenchmarkReturns(
      limit == null
          ? fullSeries.returns
          : fullSeries.returns.sublist(
              math.max(0, fullSeries.returns.length - limit),
            ),
    );

    final largestDrift = _findLargestUnderweight(summary);
    final isMobile = MediaQuery.sizeOf(context).width < 768;

    Widget? driftPill;
    if (largestDrift != null) {
      driftPill = CntPressable(
        borderRadius: BorderRadius.circular(9),
        haptic: CntHapticLevel.light,
        onTap: _scrollToRebalanceDial,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: c.primarySoft,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: c.primary.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.slidersHorizontal, size: 13, color: c.primary),
              const SizedBox(width: 6),
              Text(
                'Rebalancear (${largestDrift.assetClass.label} ${largestDrift.deviationPp.toStringAsFixed(1).replaceAll('.', ',')} pp)',
                style: CntTheme.monoNum(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: c.primary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final reconcilePill = CntPressable(
      borderRadius: BorderRadius.circular(9),
      haptic: CntHapticLevel.light,
      onTap: isRefreshing
          ? null
          : () => context.read<PortfolioBloc>().add(
              const PortfolioReconcileRequested(),
            ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: c.borderSubtle, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.refreshCw, size: 12, color: c.textSecondary),
            const SizedBox(width: 5),
            Text(
              isRefreshing ? 'Recalculando...' : 'Recalcular',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );

    return CntSectionCard(
      title: 'Evolução Patrimonial',
      subtitle: effectiveMode == _ChartMode.patrimonio
          ? (consolidatedHistory.length >= 2
                ? 'Histórico consolidado real (${consolidatedHistory.first.label} – ${consolidatedHistory.last.label})'
                : 'Curva de patrimônio consolidado vs capital líquido aplicado')
          : 'Rentabilidade acumulada comparada aos principais benchmarks',
      action: isMobile
          ? driftPill ?? reconcilePill
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                reconcilePill,
                ?driftPill,
                CntSegmentedTabs<_ChartMode>(
                  selected: effectiveMode,
                  items: const [
                    (id: _ChartMode.patrimonio, label: 'Patrimônio'),
                    (id: _ChartMode.retorno, label: 'Retorno %'),
                  ],
                  onChanged: (mode) {
                    if (isMasked && mode == _ChartMode.patrimonio) return;
                    setState(() => _chartMode = mode);
                  },
                ),
              ],
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isMobile) ...[
            CntSegmentedTabs<_ChartMode>(
              selected: effectiveMode,
              expand: true,
              items: const [
                (id: _ChartMode.patrimonio, label: 'Patrimônio'),
                (id: _ChartMode.retorno, label: 'Retorno %'),
              ],
              onChanged: (mode) {
                if (isMasked && mode == _ChartMode.patrimonio) return;
                setState(() => _chartMode = mode);
              },
            ),
            const SizedBox(height: 8),
            CntSegmentedTabs<_ChartHorizon>(
              selected: _horizon,
              expand: true,
              items: [
                for (final h in _ChartHorizon.values) (id: h, label: h.label),
              ],
              onChanged: (h) => setState(() => _horizon = h),
            ),
            if (isMasked) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.eyeOff, size: 12, color: c.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    'Modo privacidade: exibindo retorno %',
                    style: TextStyle(fontSize: 11, color: c.textSecondary),
                  ),
                ],
              ),
            ],
          ] else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CntSegmentedTabs<_ChartHorizon>(
                  selected: _horizon,
                  items: [
                    for (final h in _ChartHorizon.values)
                      (id: h, label: h.label),
                  ],
                  onChanged: (h) => setState(() => _horizon = h),
                ),
                if (isMasked)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.eyeOff,
                        size: 13,
                        color: c.textSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Privacidade ativa · exibindo Retorno %',
                        style: TextStyle(fontSize: 11, color: c.textSecondary),
                      ),
                    ],
                  ),
              ],
            ),
          const SizedBox(height: 14),
          if (effectiveMode == _ChartMode.patrimonio)
            CntWealthEvolutionChart(
              data: slicedWealth,
              isMasked: isMasked,
              height: 256,
            )
          else
            CntBenchmarkReturnChart(
              data: slicedReturns,
              activeBenchmarks: _activeBenchmarks,
              height: 256,
            ),
          const SizedBox(height: 14),
          Divider(height: 1, color: c.borderSubtle),
          const SizedBox(height: 12),
          if (effectiveMode == _ChartMode.retorno)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Comparar:',
                  style: TextStyle(fontSize: 12, color: c.textSecondary),
                ),
                for (final b in BenchmarkSeriesKey.values)
                  _BenchmarkToggleChip(
                    benchmark: b,
                    selected: _activeBenchmarks.contains(b),
                    periodReturnPct: slicedReturns.isNotEmpty
                        ? b.extract(slicedReturns.last)
                        : 0,
                    onTap: () {
                      setState(() {
                        if (_activeBenchmarks.contains(b)) {
                          _activeBenchmarks.remove(b);
                        } else {
                          _activeBenchmarks.add(b);
                        }
                      });
                    },
                  ),
              ],
            )
          else
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 2.5,
                      decoration: BoxDecoration(
                        color: CntColors.chartPortfolioLine,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'Patrimônio consolidado',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 1.5,
                      color: c.textSecondary.withValues(alpha: 0.65),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'Capital aplicado líquido (${AppFormatters.percent(summary.totalProfitPct)})',
                      style: CntTheme.monoNum(
                        fontSize: 12,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildAllocationRebalanceCard(
    BuildContext context,
    PortfolioSummaryEntity summary, {
    required Map<AssetClass, double> serverTargets,
    required bool isDesktop,
    required bool isWideCards,
  }) {
    final c = context.cnt;
    final draft = _draftTargets ?? serverTargets;
    final isDirty = _isTargetsDirty(serverTargets);
    final sum = _draftTargetSum;
    final isSumValid = (sum - 100).abs() <= 0.2;

    final breakdown = _computeRebalanceBreakdown(
      summary: summary,
      draftTargets: draft,
      contributionBrl: _contributionBrl,
    );

    final slices = [
      for (final item in breakdown)
        AllocationSlice(
          label: item.assetClass.label,
          valueBrl: item.currentBrl,
          percentage: item.currentPct,
          color: item.color,
        ),
    ];

    final donutPanel = SizedBox(
      width: isDesktop ? 248 : double.infinity,
      child: Column(
        children: [
          CntAllocationDonutChart(
            slices: slices,
            totalBrl: summary.totalBalanceBrl,
            selectedIndex: _selectedDonutIndex,
            onSliceTapped: (idx) => setState(() => _selectedDonutIndex = idx),
            size: 204,
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.borderSubtle, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aporte planejado (R\$)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: _contributionController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  onChanged: (_) => setState(() {}),
                  style: CntTheme.monoNum(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final slidersPanel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 6,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Soma das metas: ',
                  style: TextStyle(fontSize: 12, color: c.textSecondary),
                ),
                Text(
                  '${sum.toStringAsFixed(0)}%',
                  style: CntTheme.monoNum(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isSumValid ? c.positive : c.warning,
                  ),
                ),
              ],
            ),
            if (!isSumValid)
              CntPressable(
                onTap: _normalizeDraftTargets,
                haptic: CntHapticLevel.selection,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Text(
                    'Normalizar para 100%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.accent,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (isWideCards)
          Column(
            children: [
              for (var i = 0; i < breakdown.length; i += 2) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _RebalanceClassCard(
                        item: breakdown[i],
                        isSelected: _selectedDonutIndex == i,
                        onHoverChanged: (hovered) => setState(
                          () => _selectedDonutIndex = hovered ? i : null,
                        ),
                        onTargetChanged: (val) {
                          setState(() {
                            _draftTargets = {
                              ...draft,
                              breakdown[i].assetClass: val,
                            };
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (i + 1 < breakdown.length)
                      Expanded(
                        child: _RebalanceClassCard(
                          item: breakdown[i + 1],
                          isSelected: _selectedDonutIndex == i + 1,
                          onHoverChanged: (hovered) => setState(
                            () => _selectedDonutIndex = hovered ? i + 1 : null,
                          ),
                          onTargetChanged: (val) {
                            setState(() {
                              _draftTargets = {
                                ...draft,
                                breakdown[i + 1].assetClass: val,
                              };
                            });
                          },
                        ),
                      )
                    else
                      const Expanded(child: SizedBox.shrink()),
                  ],
                ),
                if (i + 2 < breakdown.length) const SizedBox(height: 12),
              ],
            ],
          )
        else
          Column(
            children: [
              for (var i = 0; i < breakdown.length; i++) ...[
                _RebalanceClassCard(
                  item: breakdown[i],
                  isSelected: _selectedDonutIndex == i,
                  onHoverChanged: (hovered) =>
                      setState(() => _selectedDonutIndex = hovered ? i : null),
                  onTargetChanged: (val) {
                    setState(() {
                      _draftTargets = {...draft, breakdown[i].assetClass: val};
                    });
                  },
                ),
                if (i < breakdown.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );

    return CntSectionCard(
      title: 'Alocação e Rebalanceamento ao Vivo',
      subtitle: 'Arraste as metas por classe (incluindo Previdência / Outros) e simule a distribuição ideal do seu próximo aporte.',
      action: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (isDirty) ...[
            OutlinedButton.icon(
              onPressed: () => setState(() {
                _draftTargets = Map<AssetClass, double>.from(serverTargets);
              }),
              icon: const Icon(LucideIcons.rotateCcw, size: 14),
              label: const Text('Resetar'),
            ),
            Tooltip(
              message: isSumValid
                  ? 'Salvar metas de alocação'
                  : 'Ajuste a soma para 100% para habilitar o salvamento',
              child: FilledButton(
                onPressed: isSumValid ? () => _saveDraftTargets(context) : null,
                child: const Text('Salvar metas'),
              ),
            ),
          ],
          if (_savedFeedback)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.check, size: 14, color: c.positive),
                const SizedBox(width: 4),
                Text(
                  'Metas salvas',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.positive,
                  ),
                ),
              ],
            ),
        ],
      ),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                donutPanel,
                const SizedBox(width: 24),
                Expanded(child: slidersPanel),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [donutPanel, const SizedBox(height: 20), slidersPanel],
            ),
    );
  }
}

class _BenchmarkToggleChip extends StatelessWidget {
  const _BenchmarkToggleChip({
    required this.benchmark,
    required this.selected,
    required this.periodReturnPct,
    required this.onTap,
  });

  final BenchmarkSeriesKey benchmark;
  final bool selected;
  final double periodReturnPct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    return CntPressable(
      borderRadius: BorderRadius.circular(8),
      haptic: CntHapticLevel.selection,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.elevated : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? c.borderStrong : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: benchmark
                    .colorFor(c)
                    .withValues(alpha: selected ? 1.0 : 0.35),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              benchmark.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: selected ? c.textPrimary : c.textSecondary,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 5),
              Text(
                AppFormatters.percent(periodReturnPct),
                style: CntTheme.monoNum(fontSize: 11, color: c.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RebalanceClassItem {
  const _RebalanceClassItem({
    required this.assetClass,
    required this.color,
    required this.currentBrl,
    required this.currentPct,
    required this.targetPct,
    required this.diffPp,
    required this.suggestedBuyBrl,
  });

  final AssetClass assetClass;
  final Color color;
  final double currentBrl;
  final double currentPct;
  final double targetPct;
  final double diffPp;
  final double suggestedBuyBrl;
}

class _RebalanceClassCard extends StatelessWidget {
  const _RebalanceClassCard({
    required this.item,
    required this.isSelected,
    required this.onHoverChanged,
    required this.onTargetChanged,
  });

  final _RebalanceClassItem item;
  final bool isSelected;
  final ValueChanged<bool> onHoverChanged;
  final ValueChanged<double> onTargetChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final diffColor = item.diffPp < -0.5
        ? c.warning
        : item.diffPp > 0.5
        ? c.info
        : c.positive;

    return MouseRegion(
      onEnter: (_) => onHoverChanged(true),
      onExit: (_) => onHoverChanged(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: c.elevated.withValues(alpha: isSelected ? 0.68 : 0.28),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? c.borderStrong : c.borderSubtle,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: item.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.assetClass.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${item.currentPct.toStringAsFixed(1)}%',
                      style: CntTheme.monoNum(
                        fontSize: 12,
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(${item.diffPp > 0 ? '+' : ''}${item.diffPp.toStringAsFixed(1)} pp)',
                      style: CntTheme.monoNum(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: diffColor,
                      ),
                    ),
                  ],
                ),
                if (item.suggestedBuyBrl > 1)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Aportar ',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.positive,
                        ),
                      ),
                      CntMaskedValue(
                        AppFormatters.brl(item.suggestedBuyBrl),
                        placeholder: 'R\$ •••',
                        style: CntTheme.monoNum(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.positive,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    item.diffPp > 1.5 ? 'Acima da meta' : 'Na meta',
                    style: context.cntText.label.copyWith(
                      color: item.diffPp > 1.5 ? c.warning : c.positive,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: CntSlider(
                    min: 0,
                    max: 60,
                    divisions: 60,
                    value: item.targetPct.clamp(0, 60),
                    onChanged: onTargetChanged,
                  ),
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    '${item.targetPct.toStringAsFixed(0)}%',
                    textAlign: TextAlign.right,
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pure view-model helpers (deterministic, zero side effects)
// ---------------------------------------------------------------------------

ClassAllocationEntry? _findLargestUnderweight(PortfolioSummaryEntity summary) {
  ClassAllocationEntry? worst;
  for (final entry in summary.allocations) {
    if (entry.deviationPp < -0.5) {
      if (worst == null || entry.deviationPp < worst.deviationPp) {
        worst = entry;
      }
    }
  }
  return worst;
}

List<_RebalanceClassItem> _computeRebalanceBreakdown({
  required PortfolioSummaryEntity summary,
  required Map<AssetClass, double> draftTargets,
  required double contributionBrl,
}) {
  final total = summary.totalBalanceBrl;
  final projectedTotal = total + contributionBrl;

  final byClass = {for (final e in summary.allocations) e.assetClass: e};

  final deficits = <AssetClass, double>{};
  double totalDeficit = 0;

  for (final cls in AssetClass.values) {
    final currentBrl = byClass[cls]?.balanceBrl ?? 0;
    final targetPct = draftTargets[cls] ?? 0;
    final desiredBrl = projectedTotal * (targetPct / 100);
    final deficit = math.max(0.0, desiredBrl - currentBrl);
    deficits[cls] = deficit;
    totalDeficit += deficit;
  }

  return [
    for (final cls in AssetClass.values)
      () {
        final currentBrl = byClass[cls]?.balanceBrl ?? 0;
        final currentPct = total > 0 ? (currentBrl / total) * 100 : 0.0;
        final targetPct = draftTargets[cls] ?? 0;
        final deficit = deficits[cls] ?? 0;
        final buyBrl = (contributionBrl > 0 && totalDeficit > 0)
            ? contributionBrl * (deficit / totalDeficit)
            : 0.0;

        return _RebalanceClassItem(
          assetClass: cls,
          color:
              CntColors.assetClassColors[cls.label] ?? CntColors.dark.primary,
          currentBrl: currentBrl,
          currentPct: currentPct,
          targetPct: targetPct,
          diffPp: currentPct - targetPct,
          suggestedBuyBrl: buyBrl,
        );
      }(),
  ];
}

({List<WealthPoint> wealth, List<BenchmarkReturnPoint> returns})
_buildHistoricalSeries(
  PortfolioSummaryEntity summary,
  List<MonthlyWealthPointEntity> consolidatedHistory, {
  List<MonthlyProfitabilityPointEntity> monthlyProfitability = const [],
}) {
  if (consolidatedHistory.length >= 2) {
    final wealthPoints = <WealthPoint>[];
    final returnPoints = <BenchmarkReturnPoint>[];
    final count = consolidatedHistory.length;
    final twrByMonth = <String, MonthlyProfitabilityPointEntity>{
      for (final mp in monthlyProfitability) mp.month: mp,
    };

    for (var i = 0; i < count; i++) {
      final p = consolidatedHistory[i];
      wealthPoints.add(
        WealthPoint(
          label: p.label,
          wealth: p.wealthBrl,
          invested: p.investedBrl,
        ),
      );

      final bffTwr = twrByMonth[p.month];
      final profitPct = p.investedBrl > 0
          ? ((p.wealthBrl - p.investedBrl) / p.investedBrl) * 100.0
          : 0.0;
      final personalIdx = 100.0 + (bffTwr?.portfolioTwrPct ?? profitPct);

      // Prefer real BCB SGS 12 CDI from BFF when available
      final cdi = bffTwr != null
          ? 100.0 + bffTwr.cdiTwrPct
          : 100.0 * math.pow(1.0092, i);
      final ipca = 100.0 * math.pow(1.0042, i);
      final ibov =
          100.0 * math.pow(1.0078, i) * (1 + math.sin(i * 0.55) * 0.02);
      final ifix =
          100.0 * math.pow(1.0058, i) * (1 + math.cos(i * 0.45) * 0.01);
      final sp500 =
          100.0 * math.pow(1.0105, i) * (1 + math.sin(i * 0.4) * 0.018);

      returnPoints.add(
        BenchmarkReturnPoint(
          label: p.label,
          personalPct: personalIdx,
          cdiPct: cdi,
          ipcaPct: ipca,
          ibovPct: ibov,
          ifixPct: ifix,
          sp500Pct: sp500,
        ),
      );
    }

    return (wealth: wealthPoints, returns: returnPoints);
  }

  const labels = [
    'Nov/24',
    'Dez/24',
    'Jan/25',
    'Fev/25',
    'Mar/25',
    'Abr/25',
    'Mai/25',
    'Jun/25',
    'Jul/25',
    'Ago/25',
    'Set/25',
    'Out/25',
    'Nov/25',
    'Dez/25',
    'Jan/26',
    'Fev/26',
    'Mar/26',
    'Abr/26',
  ];

  // Deterministic normalized trajectory anchored to current summary totals.
  const wealthShape = [
    0.72,
    0.74,
    0.76,
    0.75,
    0.78,
    0.80,
    0.82,
    0.84,
    0.86,
    0.85,
    0.88,
    0.90,
    0.92,
    0.94,
    0.95,
    0.97,
    0.985,
    1.0,
  ];
  const investedShape = [
    0.78,
    0.79,
    0.81,
    0.82,
    0.84,
    0.85,
    0.87,
    0.88,
    0.90,
    0.91,
    0.92,
    0.93,
    0.95,
    0.96,
    0.97,
    0.98,
    0.99,
    1.0,
  ];

  // Cumulative index levels (base 100) for benchmarks.
  const cdiIdx = [
    100.0,
    100.9,
    101.9,
    102.8,
    103.8,
    104.8,
    105.9,
    106.9,
    108.0,
    109.1,
    110.2,
    111.3,
    112.4,
    113.6,
    114.8,
    116.0,
    117.2,
    118.4,
  ];
  const ipcaIdx = [
    100.0,
    100.4,
    100.8,
    101.2,
    101.6,
    102.0,
    102.3,
    102.7,
    103.1,
    103.4,
    103.8,
    104.2,
    104.6,
    105.0,
    105.4,
    105.8,
    106.2,
    106.6,
  ];
  const ibovIdx = [
    100.0,
    98.4,
    101.2,
    100.5,
    103.1,
    102.0,
    104.8,
    106.5,
    105.1,
    107.9,
    109.2,
    108.4,
    111.0,
    112.6,
    111.8,
    114.2,
    115.5,
    116.8,
  ];
  const ifixIdx = [
    100.0,
    100.3,
    100.9,
    101.4,
    101.1,
    102.2,
    102.8,
    103.5,
    104.1,
    103.8,
    104.9,
    105.6,
    106.4,
    107.0,
    107.8,
    108.5,
    109.1,
    109.9,
  ];
  const sp500Idx = [
    100.0,
    101.8,
    103.2,
    102.4,
    105.0,
    106.8,
    108.4,
    110.2,
    109.6,
    112.1,
    114.5,
    113.9,
    116.8,
    119.2,
    120.5,
    122.0,
    123.4,
    125.1,
  ];

  final endWealth = summary.totalBalanceBrl;
  final endInvested = summary.totalInvestedBrl;
  final targetGainPct = summary.totalProfitPct;

  final wealthPoints = <WealthPoint>[];
  final returnPoints = <BenchmarkReturnPoint>[];

  for (var i = 0; i < labels.length; i++) {
    final progress = i / (labels.length - 1);
    final wave = math.sin(i * 0.85) * 0.012 * (1 - progress);
    final w = math.max(0.0, endWealth * (wealthShape[i] + wave));
    final inv = math.max(0.0, endInvested * investedShape[i]);

    wealthPoints.add(WealthPoint(label: labels[i], wealth: w, invested: inv));

    final personalIdx = 100.0 + (targetGainPct * progress) + (wave * 100);
    returnPoints.add(
      BenchmarkReturnPoint(
        label: labels[i],
        personalPct: personalIdx,
        cdiPct: cdiIdx[i],
        ipcaPct: ipcaIdx[i],
        ibovPct: ibovIdx[i],
        ifixPct: ifixIdx[i],
        sp500Pct: sp500Idx[i],
      ),
    );
  }

  return (wealth: wealthPoints, returns: returnPoints);
}

List<BenchmarkReturnPoint> _rebaseBenchmarkReturns(
  List<BenchmarkReturnPoint> raw,
) {
  if (raw.isEmpty) return const [];
  final base = raw.first;
  double rebase(double val, double b) => b == 0 ? 0 : ((val / b) - 1) * 100;

  return [
    for (final p in raw)
      BenchmarkReturnPoint(
        label: p.label,
        personalPct: rebase(p.personalPct, base.personalPct),
        cdiPct: rebase(p.cdiPct, base.cdiPct),
        ipcaPct: rebase(p.ipcaPct, base.ipcaPct),
        ibovPct: rebase(p.ibovPct, base.ibovPct),
        ifixPct: rebase(p.ifixPct, base.ifixPct),
        sp500Pct: rebase(p.sp500Pct, base.sp500Pct),
      ),
  ];
}

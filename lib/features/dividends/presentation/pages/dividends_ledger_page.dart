import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_read_status.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_filters.dart';

import 'dart:math' as math;

import 'package:dio/dio.dart';

import 'ledger_panel.dart';
import '../widgets/monthly_income_summary.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/cubit/dividends_ledger_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _DividendsSubTab { analise, extrato, mapa }

enum _YoyChartMode { anual, mensal }

enum _PayerSort { valor, participacao, dy, yoc }

enum _PayerStatus { recebido, anunciado }

enum _HeatmapScale { global, row }

/// Proventos & Extrato workspace aligned 1:1 with
/// `openspec/_web_ref/src/views/FluxoRendaView.tsx`.
class DividendsLedgerPage extends StatelessWidget {
  const DividendsLedgerPage({
    super.key,
    this.initialMonth,
    this.openLedger = false,
  });
  final bool openLedger;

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
        child: _DividendsLedgerView(
          initialMonth: initialMonth,
          openLedger: openLedger,
        ),
      ),
    );
  }
}

class _DividendsLedgerView extends StatefulWidget {
  const _DividendsLedgerView({this.initialMonth, required this.openLedger});
  final bool openLedger;

  final String? initialMonth;

  @override
  State<_DividendsLedgerView> createState() => _DividendsLedgerViewState();
}

class _DividendsLedgerViewState extends State<_DividendsLedgerView> {
  static const _months = [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];

  final _scroll = ScrollController();
  void _top() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  final TextEditingController _searchCtrl = TextEditingController();

  _DividendsSubTab _subTab = _DividendsSubTab.analise;
  _YoyChartMode _yoyMode = _YoyChartMode.anual;
  int _year = DateTime.now().year;
  int _compareYear = DateTime.now().year - 1;
  _HeatmapScale _heatmapScale = _HeatmapScale.global;
  int? _selectedMonthIdx;
  String? _incomeTicker;
  void _clearMonth() {
    _incomeTicker = null;
    _selectedMonthIdx = null;
  }

  AssetClass? _payerClassFilter;
  _PayerStatus _payerStatus = _PayerStatus.recebido;
  _PayerSort _payerSort = _PayerSort.valor;
  int _heatmapPage = 1;
  int _heatmapLots = 1;

  @override
  void initState() {
    super.initState();
    if (widget.openLedger) _subTab = _DividendsSubTab.extrato;
    _applyInitialMonth(widget.initialMonth, initial: true);
  }

  @override
  void didUpdateWidget(covariant _DividendsLedgerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.openLedger && !oldWidget.openLedger) {
      setState(() => _subTab = _DividendsSubTab.extrato);
    }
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
      _incomeTicker = null;
      _selectedMonthIdx = m - 1;
      final parsedYear = int.tryParse(parts[0]);
      if (parsedYear != null) {
        _year = parsedYear;
        _compareYear = parsedYear - 1;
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
    _scroll.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final portfolioState = context.watch<PortfolioBloc>().state;
    final assets = portfolioState.snapshot.assets;

    return BlocBuilder<DividendsLedgerCubit, DividendsLedgerState>(
      builder: (context, state) {
        final source = state.summary;
        final cubit = context.read<DividendsLedgerCubit>();
        final allTransactions = cubit.ledger;
        final noData =
            assets.isEmpty &&
            allTransactions.isEmpty &&
            portfolioState.snapshot.dividendsSummary == null;
        if ((source == null || noData) && portfolioState.unavailable) {
          return const SingleChildScrollView(child: PortfolioReadFailure());
        }
        final summary =
            noData && (portfolioState.pending || state.isLoadingEvents)
            ? null
            : source;
        final loading = summary == null;
        if (state.selectedYear != _year || state.compareYear != _compareYear) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            context.read<DividendsLedgerCubit>().setAnalysisYears(
              year: _year,
              compareYear: _compareYear,
            );
          });
        }

        final monthlyBars = loading
            ? const <MonthlyDividendBarPoint>[]
            : _buildMonthlyBars(summary);
        final receivedTotal = monthlyBars.fold<double>(
          0,
          (s, p) => s + p.received,
        );
        final announcedTotal = monthlyBars.fold<double>(
          0,
          (s, p) => s + p.announced,
        );

        final monthlyAvg = receivedTotal / 12;
        final dailyAvg =
            receivedTotal /
            DateTime.utc(_year + 1).difference(DateTime.utc(_year)).inDays;
        final bestMonth = monthlyBars.isEmpty
            ? null
            : monthlyBars.reduce((a, b) => a.received >= b.received ? a : b);
        final walletBalanceBrl = assets.fold<double>(
          0,
          (sum, asset) => sum + asset.balanceBrl,
        );
        final goal = FireGoal.read(
          context.watch<PortfolioBloc>().state.snapshot.fire,
        );
        final fireCoveragePct = goal.progress(walletBalanceBrl);

        final monthFilteredTx = _selectedMonthIdx == null
            ? state.filteredTransactions
            : state.filteredTransactions.where((tx) {
                if (_incomeTicker != null &&
                    (!(tx.type.isIncome ||
                            tx.group == TransactionGroup.renda) ||
                        (tx.ticker ?? 'OUTROS').toUpperCase() !=
                            _incomeTicker)) {
                  return false;
                }
                final parts = tx.date.split('-');
                if (parts.length < 2) return false;
                final m = int.tryParse(parts[1]);
                return int.tryParse(parts.first) == _year &&
                    m == (_selectedMonthIdx! + 1);
              }).toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isDesktop = width >= 1040;
            final isTablet = width >= 680;
            final pad = isTablet ? 24.0 : 16.0;

            return SingleChildScrollView(
              controller: _scroll,
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (portfolioState.unavailable)
                    const PortfolioReadFailure(stale: true),
                  if (state.isLoadingEvents)
                    const CntRefreshMark(label: 'Atualizando proventos'),
                  if (state.eventsErrorMessage != null &&
                      !state.isLoadingEvents)
                    CntLoadFailure(
                      subject: 'todos os eventos de proventos',
                      onRetry: cubit.retryEvents,
                      stale: true,
                    ),
                  if (portfolioState
                          .snapshot
                          .dividendsSummary
                          ?.incomeBook?['complete'] ==
                      false)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: CntNotice(
                        type: CntNoticeType.info,
                        message: 'Cobertura parcial. Os totais incluem os pagamentos disponíveis e podem mudar.',
                      ),
                    ),
                  _navigation(
                    context,
                    loading ? null : monthFilteredTx.length,
                    summary?.heatmapRows.length,
                  ),
                  const SizedBox(height: 16),

                  if (_subTab == _DividendsSubTab.analise) ...[
                    _buildFiveKpiCards(
                      context,
                      summary: summary,
                      receivedTotal: receivedTotal,
                      announcedTotal: announcedTotal,

                      monthlyAvg: monthlyAvg,
                      dailyAvg: dailyAvg,
                      bestMonth: bestMonth,
                      fireCoveragePct: fireCoveragePct,
                      goal: goal,
                      width: width,
                    ),
                    const SizedBox(height: 16),

                    _buildMonthlyStackedChartCard(
                      context,
                      loading: loading,
                      monthlyBars: monthlyBars,
                      isMasked: isMasked,
                    ),
                    const SizedBox(height: 18),
                  ],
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
                      loading: loading,
                    )
                  else ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final year in summary?.availableYears ?? [_year])
                          CntFilterChip(
                            label: '$year',
                            selected: _year == year,
                            onTap: () {
                              if (_year == year) return;
                              setState(() {
                                if (_compareYear == year) _compareYear = _year;
                                _year = year;
                                _clearMonth();
                                _heatmapPage = 1;
                                _heatmapLots = 1;
                              });
                              cubit.setAnalysisYears(
                                year: year,
                                compareYear: _compareYear,
                              );
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildHeatmapTab(
                      context,
                      summary: summary,
                      assets: assets,
                      complete:
                          portfolioState.unavailable ||
                              state.eventsErrorMessage != null
                          ? false
                          : switch (portfolioState
                                .snapshot
                                .dividendsSummary
                                ?.incomeBook?['complete']) {
                              bool flag => flag,
                              _ => null,
                            },
                      isMasked: isMasked,
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _navigation(
    BuildContext context,
    int? transactions,
    int? payers,
  ) => Wrap(
    spacing: 12,
    runSpacing: 10,
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      CntUnderlineTabs<_DividendsSubTab>(
        wrap: MediaQuery.sizeOf(context).width < 768,
        selected: _subTab,
        onChanged: (t) => setState(() => _subTab = t),
        items: [
          const (id: _DividendsSubTab.analise, label: 'Análise', count: null),
          (id: _DividendsSubTab.extrato, label: 'Extrato', count: transactions),
          (id: _DividendsSubTab.mapa, label: 'Mapa anual', count: payers),
        ],
      ),
      OutlinedButton.icon(
        onPressed: () => QuickComposerSheet.show(context),
        icon: const Icon(LucideIcons.plus, size: 15),
        label: const Text('Registrar aporte / provento'),
      ),
    ],
  );

  Widget _buildFiveKpiCards(
    BuildContext context, {
    required DividendsSummaryEntity? summary,
    required double receivedTotal,
    required double announcedTotal,

    required double monthlyAvg,
    required double dailyAvg,
    required MonthlyDividendBarPoint? bestMonth,
    required double fireCoveragePct,
    required FireGoal goal,
    required double width,
  }) {
    final c = context.cnt;

    final isMobile = width < 680;
    final kpiFontSize = isMobile ? 17.0 : 20.0;

    final hasBase =
        summary != null &&
        summary.monthlyComparison.any((m) => m.previousYearBrl > 0);
    final cards = [
      DividendKpiCard(
        compact: isMobile,
        topLeft: isMobile
            ? 'Recebido (${'$_year'})'
            : 'Recebido em ${'$_year'}',
        topRight: summary == null
            ? null
            : CntMaskedValue(
                !hasBase
                    ? 'Sem base'
                    : isMobile || _compareYear != _year - 1
                    ? AppFormatters.percent(summary.yoyGrowthPct, decimals: 1)
                    : '${AppFormatters.percent(summary.yoyGrowthPct)} YoY',
                placeholder: '••• YoY',
                style: CntTheme.monoNum(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: !hasBase
                      ? c.textSecondary
                      : summary.yoyGrowthPct >= 0
                      ? c.positive
                      : c.negative,
                ),
              ),
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                AppFormatters.brl(receivedTotal),
                style: CntTheme.monoNum(
                  fontSize: kpiFontSize,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
        bottomWidget: summary == null
            ? null
            : Text(
                'Recebimentos em BRL · comparação com $_compareYear',
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
      ),
      DividendKpiCard(
        topLeft: 'A receber em $_year',
        topRight: summary == null
            ? null
            : Icon(LucideIcons.info, size: 13, color: c.textSecondary),
        mainWidget: summary == null
            ? null
            : Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 6,
                      runSpacing: 4,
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
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Estimado',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.warning,
                          ),
                        ),
                        Text(
                          'N/D',
                          style: CntTheme.monoNum(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
        bottomWidget: summary == null
            ? null
            : Text(
                'Fora do total recebido',
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
      ),
      DividendKpiCard(
        compact: isMobile,
        topLeft: isMobile ? 'Média mensal' : 'Média mensal · 12 meses',
        topRight: summary == null
            ? null
            : Text(
                bestMonth == null || bestMonth.received <= 0
                    ? '—'
                    : isMobile
                    ? bestMonth.monthLabel
                    : 'Recorde: ${bestMonth.monthLabel}',
                style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
              ),
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                AppFormatters.brl(monthlyAvg),
                style: CntTheme.monoNum(
                  fontSize: kpiFontSize,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
        bottomWidget: summary == null
            ? null
            : Row(
                children: [
                  Text(
                    'Melhor: ',
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                  Flexible(
                    child: CntMaskedValue(
                      bestMonth == null ? '—' : AppFormatters.brl(bestMonth.received),
                      placeholder: 'R\$ •••',
                      style: CntTheme.monoNum(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
      ),
      DividendKpiCard(
        compact: isMobile,
        topLeft: isMobile ? 'YoC' : 'Yield on Cost (YoC)',
        topRight: summary == null
            ? null
            : CntMaskedValue(
                'DY ${CntFormat.percent(summary.averageDyPct, decimals: 2)}',
                placeholder: 'DY •••%',
                style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
              ),
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                CntFormat.percent(summary.averageYocPct, decimals: 2),
                placeholder: '•••%',
                style: CntTheme.monoNum(
                  fontSize: kpiFontSize,
                  fontWeight: FontWeight.w700,
                  color: c.positive,
                ),
              ),
        bottomWidget: summary == null
            ? null
            : Text(
                'Base de custo · 12 meses',
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
      ),
      DividendKpiCard(
        compact: isMobile,
        topLeft: isMobile ? 'Renda diária' : 'Renda diária média',
        topRight: summary == null
            ? null
            : CntMaskedValue(
                isMobile
                    ? 'FIRE · ${CntFormat.percent(fireCoveragePct, decimals: 1)}'
                    : '${CntFormat.percent(fireCoveragePct, decimals: 1)} · Progresso FIRE',
                placeholder: '•••% · Progresso FIRE',
                style: CntTheme.monoNum(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: c.accent,
                ),
              ),
        mainWidget: summary == null
            ? null
            : Row(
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
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                ],
              ),
        bottomWidget: summary == null
            ? null
            : Text(
                '${goal.revision == null ? 'Meta padrão' : 'Meta da carteira'} · ${CntFormat.brlCompact(goal.capital)}',
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
      ),
    ];

    return _dividendGrid(cards, width);
  }

  static Widget _dividendGrid(List<Widget> cards, double width) {
    if (width >= 1260) {
      return CntEqualHeightRow(gap: 12, children: cards);
    }

    if (width >= 680) {
      return Column(
        children: [
          CntEqualHeightRow(gap: 12, children: cards.take(3).toList()),
          const SizedBox(height: 12),
          CntEqualHeightRow(gap: 12, children: cards.skip(3).toList()),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cards[0],
        const SizedBox(height: 10),
        cards[1],
        const SizedBox(height: 10),
        if (width < 360) ...[
          cards[2],
          const SizedBox(height: 10),
          cards[3],
        ] else
          CntEqualHeightRow(gap: 10, children: [cards[2], cards[3]]),
        const SizedBox(height: 10),
        cards[4],
      ],
    );
  }

  Widget _buildMonthlyStackedChartCard(
    BuildContext context, {
    required bool loading,
    required List<MonthlyDividendBarPoint> monthlyBars,
    required bool isMasked,
  }) {
    final c = context.cnt;

    return CntSectionCard(
      loadingPlaceholder: loading ? const CntBone(1, 255) : null,
      title: 'Evolução Mensal de Proventos (${'$_year'})',
      subtitle: _selectedMonthIdx != null
          ? 'Mês selecionado: ${_months[_selectedMonthIdx!]}/${'$_year'} — extrato filtrado automaticamente.'
          : 'Selecione uma barra para abrir o extrato do mês.',
      action: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (_selectedMonthIdx != null)
            CntPressable(
              borderRadius: BorderRadius.circular(8),
              haptic: CntHapticLevel.selection,
              onTap: () => setState(_clearMonth),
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
          Wrap(
            spacing: 6,
            children: [
              for (final year in () {
                final years =
                    context
                        .read<DividendsLedgerCubit>()
                        .state
                        .summary
                        ?.availableYears ??
                    const <int>[];
                return years.isEmpty ? <int>[_year] : years;
              }())
                CntPressable(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    setState(() {
                      if (_compareYear == year) _compareYear = _year;
                      _year = year;
                      _clearMonth();
                      _heatmapPage = 1;
                      _heatmapLots = 1;
                    });
                    context.read<DividendsLedgerCubit>().setAnalysisYears(
                      year: year,
                      compareYear: _compareYear,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: year == _year ? c.primarySoft : c.elevated,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: year == _year ? c.primary : c.borderSubtle,
                      ),
                    ),
                    child: Text(
                      '$year',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: year == _year ? c.accent : c.textPrimary,
                      ),
                    ),
                  ),
                ),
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
            onMonthTapped: (idx) {
              setState(() {
                _incomeTicker = null;
                _selectedMonthIdx = idx;
                _subTab = _DividendsSubTab.extrato;
              });
              _top();
            },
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.calendar, size: 13, color: c.textSecondary),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'Toque em um mês para filtrar o extrato',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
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

  Widget _buildAnalysisTab(
    BuildContext context, {
    required DividendsSummaryEntity? summary,
    required List<PortfolioAssetEntity> assets,
    required List<MonthlyDividendBarPoint> monthlyBars,
    required bool isMasked,
    required bool isDesktop,
  }) {
    final c = context.cnt;
    final annualSeries = _buildAnnualYoySeries()
        .where((p) => p.yearLabel == '$_year' || p.yearLabel == '$_compareYear')
        .toList(growable: false);

    final yoyCard = CntSectionCard(
      loadingPlaceholder: summary == null ? const CntBone(1, 250) : null,
      title: _yoyMode == _YoyChartMode.anual
          ? 'Evolução Anual de Proventos'
          : 'Comparativo Mensal: $_compareYear vs $_year',
      subtitle: _yoyMode == _YoyChartMode.anual
          ? 'Valores recebidos por classe em $_compareYear e $_year.'
          : 'Compare mês a mês os proventos recebidos em $_year frente a $_compareYear.',
      action: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          CntSegmentedTabs<_YoyChartMode>(
            selected: _yoyMode,
            onChanged: (m) => setState(() => _yoyMode = m),
            items: [
              (id: _YoyChartMode.anual, label: 'Anual'),
              (id: _YoyChartMode.mensal, label: '$_compareYear vs $_year'),
            ],
          ),
          for (final year
              in summary?.availableYears.where((y) => y != _year) ??
                  const <int>[])
            CntPressable(
              onTap: () {
                setState(() => _compareYear = year);
                context.read<DividendsLedgerCubit>().setAnalysisYears(
                  year: _year,
                  compareYear: year,
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(
                  '$year',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: year == _compareYear
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: year == _compareYear ? c.accent : c.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
      child: Column(
        children: [
          if (_yoyMode == _YoyChartMode.anual)
            CntAnnualDividendsChart(
              data: annualSeries,
              otherLabel: "Outras classes",
              isMasked: isMasked,
              height: 250,
            )
          else
            CntMonthlyComparisonBarChart(
              previousLabel: '$_compareYear',
              currentLabel: '$_year',
              data: monthlyBars,
              isMasked: isMasked,
              height: 250,
            ),
        ],
      ),
    );

    final classBreakdownCard = _buildClassIncomeCard(context, summary);
    final topPayersCard = _buildTopPayersCard(context, summary, assets);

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
    DividendsSummaryEntity? summary,
  ) {
    final c = context.cnt;
    final byClass = Map<AssetClass, double>.from(
      summary?.distributionByClass ?? const {},
    )..removeWhere((_, value) => value <= 0);
    final total = byClass.values.fold<double>(0, (s, v) => s + v);

    final entries = byClass.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return CntSectionCard(
      title: 'Proventos por Classe',
      loadingPlaceholder: summary == null
          ? Column(
              spacing: 14,
              children: [
                for (int i = 0; i < 4; i++)
                  const Column(
                    spacing: 6,
                    children: [
                      Row(
                        children: [
                          Expanded(child: CntBone(.5, 14)),
                          SizedBox(width: 80, child: CntBone(1, 14)),
                        ],
                      ),
                      CntBone(1, 6),
                    ],
                  ),
              ],
            )
          : null,
      subtitle: 'Renda recebida no ano selecionado',
      child: entries.isEmpty
          ? Text(
              'Nenhuma renda recebida neste ano.',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            )
          : Column(
              children: [
                for (var i = 0; i < entries.length; i++) ...[
                  () {
                    final cls = entries[i].key;
                    final val = entries[i].value;
                    final pct = total > 0
                        ? (entries[i].value / total) * 100
                        : 0.0;
                    final color =
                        CntColors.assetClassColors[cls.label] ?? c.primary;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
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
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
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
                                CntMaskedValue(
                                  CntFormat.percent(
                                    pct,
                                    decimals: 0,
                                    showPlusSign: false,
                                  ),
                                  style: CntTheme.monoNum(
                                    fontSize: 12,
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
    DividendsSummaryEntity? summary,
    List<PortfolioAssetEntity> assets,
  ) {
    final c = context.cnt;
    final assetByTicker = {for (final a in assets) a.ticker.toUpperCase(): a};
    var payers = <DividendPayerRank>[...?summary?.topPayers];
    if (_payerStatus == _PayerStatus.anunciado) {
      final announced = <String, DividendPayerRank>{};
      final txs = context.read<DividendsLedgerCubit>().ledger;
      for (final tx in txs) {
        if (!(tx.group == TransactionGroup.renda || tx.type.isIncome)) continue;
        if (!_upcoming(tx)) continue;
        final parsed = tx.parsedDate;
        if (parsed == null || parsed.year != _year) continue;
        final ticker = (tx.ticker ?? 'OUTROS').toUpperCase();
        final prev = announced[ticker];
        announced[ticker] = DividendPayerRank(
          ticker: ticker,
          assetClass: tx.assetClass,
          totalBrl: (prev?.totalBrl ?? 0) + tx.totalBrl,
          sharePct: 0,
        );
      }
      final announcedTotal = announced.values.fold<double>(
        0,
        (s, p) => s + p.totalBrl,
      );
      payers = announced.values
          .map(
            (p) => DividendPayerRank(
              ticker: p.ticker,
              assetClass: p.assetClass,
              totalBrl: p.totalBrl,
              sharePct: announcedTotal > 0
                  ? (p.totalBrl / announcedTotal) * 100
                  : 0,
            ),
          )
          .toList();
    }
    if (_payerClassFilter != null) {
      payers = payers
          .where((p) => p.assetClass == _payerClassFilter)
          .toList(growable: false);
    }
    payers.sort((a, b) {
      final assetA = assetByTicker[a.ticker.toUpperCase()];
      final assetB = assetByTicker[b.ticker.toUpperCase()];
      return switch (_payerSort) {
        _PayerSort.valor => b.totalBrl.compareTo(a.totalBrl),
        _PayerSort.participacao => b.sharePct.compareTo(a.sharePct),
        _PayerSort.dy => (assetB?.dy12m ?? 0).compareTo(assetA?.dy12m ?? 0),
        _PayerSort.yoc => (assetB?.yoc12m ?? 0).compareTo(assetA?.yoc12m ?? 0),
      };
    });
    final total = payers.fold<double>(0, (s, p) => s + p.totalBrl);

    return CntSectionCard(
      title: 'Top Pagadores de Proventos',
      subtitle: 'Selecione um pagador para conferir os lançamentos de $_year.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Classe',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              CntFilterChip(
                label: 'Todas as classes',
                selected: _payerClassFilter == null,
                onTap: () => setState(() => _payerClassFilter = null),
              ),
              for (final cls in AssetClass.values)
                CntFilterChip(
                  label: cls.label,
                  selected: _payerClassFilter == cls,
                  onTap: () => setState(() => _payerClassFilter = cls),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Status',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              CntFilterChip(
                label: 'Recebido',
                selected: _payerStatus == _PayerStatus.recebido,
                onTap: () =>
                    setState(() => _payerStatus = _PayerStatus.recebido),
              ),
              CntFilterChip(
                label: 'Anunciado',
                selected: _payerStatus == _PayerStatus.anunciado,
                onTap: () =>
                    setState(() => _payerStatus = _PayerStatus.anunciado),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Ordenar',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final sort in _PayerSort.values)
                CntFilterChip(
                  label: switch (sort) {
                    _PayerSort.valor => 'Valor',
                    _PayerSort.participacao => 'Participação',
                    _PayerSort.dy => 'DY',
                    _PayerSort.yoc => 'YoC',
                  },
                  selected: _payerSort == sort,
                  onTap: () => setState(() => _payerSort = sort),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (summary == null)
            CntAreaSkeleton.custom(
              label: 'Carregando pagadores',
              child: Column(
                children: [
                  for (int i = 0; i < 3; i++)
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: SizedBox(width: 36, child: CntBone(1, 36)),
                      title: CntBone(.6, 14),
                      subtitle: CntBone(.8, 12),
                      trailing: SizedBox(width: 78, child: CntBone(1, 16)),
                    ),
                ],
              ),
            )
          else if (payers.isEmpty)
            Text(
              'Nenhum pagador corresponde aos filtros atuais.',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            )
          else
            CntPagedList<DividendPayerRank>(
              items: payers,
              filterKey:
                  '${_payerClassFilter?.name}|${_payerStatus.name}|${_payerSort.name}|$_year',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, payer, index) {
                final share = total > 0 ? (payer.totalBrl / total) * 100 : 0.0;
                final classColor =
                    CntColors.assetClassColors[payer.assetClass.label] ??
                    c.primary;
                return CntPressable(
                  onTap: () => _payerDetail(context, payer),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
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
                              Wrap(
                                spacing: 8,
                                runSpacing: 2,
                                children: [
                                  Text(
                                    payer.ticker,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    payer.assetClass.label,
                                    style: TextStyle(
                                      fontSize: 12,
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
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    classColor,
                                  ),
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
                            CntMaskedValue(
                              '${CntFormat.decimal(share, decimals: 1)}% do total',
                              style: CntTheme.monoNum(
                                fontSize: 12,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void _payerDetail(BuildContext context, DividendPayerRank payer) {
    final t = context.cntText;
    final announced = _payerStatus == _PayerStatus.anunciado;
    final events =
        context
            .read<DividendsLedgerCubit>()
            .ledger
            .where(
              (tx) =>
                  (tx.type.isIncome || tx.group == TransactionGroup.renda) &&
                  (tx.ticker ?? 'OUTROS').toUpperCase() ==
                      payer.ticker.toUpperCase() &&
                  tx.parsedDate?.year == _year &&
                  _upcoming(tx) == announced,
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    showCntRightDrawer<void>(
      context: context,
      title: payer.ticker,
      subtitle:
          '${announced ? 'Anunciado' : 'Recebido'} · $_year · ${payer.assetClass.label}',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntMaskedValue(
            AppFormatters.brl(payer.totalBrl),
            style: t.kpiValueSm,
          ),
          const SizedBox(height: 18),
          Text(
            CntFormat.plural(events.length, 'lançamento', 'lançamentos'),
            style: t.labelSemiBold,
          ),
          for (final tx in events) ...[
            const Divider(height: 24),
            CntPressable(
              onTap: () => _transactionDetail(context, tx, nested: true),
              child: _LedgerRow(tx: tx),
            ),
          ],
        ],
      ),
    );
  }

  void _showAsset(
    BuildContext context,
    PortfolioAssetEntity asset, {
    bool nested = false,
  }) {
    final desktop = MediaQuery.sizeOf(context).width >= 768;
    final nav = Navigator.of(context, rootNavigator: true);
    final ticker = Uri.encodeComponent(asset.ticker);
    void leave(String destination) {
      final router = GoRouter.of(context);
      // Dismiss only the asset, transaction and optional parent audit routes.
      for (var i = 0; i < (nested ? 3 : 2) && nav.canPop(); i++) {
        nav.pop();
      }
      router.go(destination);
    }

    final pane = SecurityRaioXPane(
      asset: asset,
      embedInDrawer: desktop,
      showBackHeader: !desktop,
      onChart: () => leave('${AppDestination.mercado.path}?symbol=$ticker'),
      onAlert: () =>
          leave('${AppDestination.explorar.path}?tab=alertas&ticker=$ticker'),
    );
    if (desktop) {
      showCntRightDrawer<void>(
        context: context,
        title: asset.ticker,
        subtitle: asset.assetClass.label,
        width: 520,
        scrollBody: false,
        body: pane,
      );
    } else {
      nav.push(
        MaterialPageRoute<void>(
          builder: (ctx) => Scaffold(
            backgroundColor: ctx.cnt.canvas,
            body: SafeArea(child: pane),
          ),
        ),
      );
    }
  }

  void _transactionDetail(
    BuildContext context,
    PortfolioTransactionEntity tx, {
    bool nested = false,
  }) {
    final t = context.cntText;
    final masked = context.read<PrivacyCubit>().state;
    final ticker = tx.ticker;
    final book = context
        .read<PortfolioBloc>()
        .state
        .snapshot
        .dividendsSummary
        ?.incomeBook;
    final right = (book?['rights'] as List?)
        ?.whereType<Map<String, dynamic>>()
        .where(
          (r) =>
              r['ticker'] == ticker &&
              (r['transactionId'] == tx.id ||
                  "${r['eventId']}#${r['installment']}" == tx.id),
        )
        .firstOrNull;
    String native(String key) => masked
        ? '•••'
        : "${right?['currency']} ${CntFormat.decimal((right![key] as num).toDouble(), decimals: 2)}";
    final entry = tx.type.isIncome
        ? context
              .read<PortfolioBloc>()
              .state
              .snapshot
              .dividendsSummary
              ?.entries
              .where(
                (e) =>
                    e.id.isNotEmpty &&
                    e.id == tx.id &&
                    e.ticker == ticker &&
                    e.date == tx.date,
              )
              .firstOrNull
        : null;
    final asset = context
        .read<PortfolioBloc>()
        .state
        .snapshot
        .assets
        .where((a) => a.ticker == ticker)
        .firstOrNull;
    showCntRightDrawer<void>(
      context: context,
      title: tx.type.label,
      subtitle: [
        if (ticker != null && ticker.isNotEmpty) ticker,
        CntFormat.dateBr(tx.date),
      ].join(' · '),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Valor do lançamento', style: t.micro),
          CntMaskedValue(AppFormatters.brl(tx.totalBrl), style: t.kpiValueSm),
          const SizedBox(height: 20),
          for (final entry in <String, String>{
            'Grupo': tx.group.label,
            if (entry != null && entry.exDate.isNotEmpty)
              'Data ex': CntFormat.dateBr(entry.exDate),
            if (right != null) ...{
              'Data de direito': CntFormat.dateBr(right['recordDate']),
              'Parcela': right['installment'] as String,
              'Bruto': native('grossNative'),
              right['estimatedTax'] == true
                  ? 'Retenção estimada'
                  : 'Retenção informada': native(
                'withholdingNative',
              ),
              'Outros descontos': native('feesNative'),
              'Líquido na moeda de origem': native('netNative'),
              if (right['fxSource'] != null)
                'Referência cambial':
                    "${right['fxSource']} · ${right['fxMonth']}",
            },
            if (entry != null && entry.source.isNotEmpty)
              'Origem': entry.source,
            if (entry != null &&
                entry.currency.toUpperCase() == 'USD' &&
                entry.fxRate > 0 &&
                entry.fxRate != 1)
              'Câmbio USD/BRL': CntFormat.decimal(entry.fxRate, decimals: 4),
            'Classe': tx.assetClass.label,
            if (tx.status.trim().isNotEmpty) 'Situação': tx.status,
            if (tx.quantity != null && (entry == null || tx.quantity != 0))
              'Quantidade': masked
                  ? '•••'
                  : CntFormat.decimal(tx.quantity!, decimals: 6),
            if (tx.unitPrice != null && (entry == null || tx.unitPrice != 0))
              'Valor unitário': masked
                  ? '•••'
                  : '${tx.currency.code} ${CntFormat.decimal(tx.unitPrice!, decimals: 6)}',
            if (tx.feesBrl != 0)
              'Taxas': masked ? '•••' : AppFormatters.brl(tx.feesBrl),
            if (tx.notes.isNotEmpty) 'Observações': masked ? '•••' : tx.notes,
          }.entries) ...[
            Text(entry.key, style: t.micro),
            const SizedBox(height: 4),
            Text(entry.value, style: t.labelSemiBold),
            const Divider(height: 26),
          ],
        ],
      ),
      footer: asset == null
          ? null
          : OutlinedButton(
              onPressed: () => _showAsset(context, asset, nested: nested),
              child: Text('Abrir Raio-X de $ticker'),
            ),
    );
  }

  Widget _buildExtratoTab(
    BuildContext context, {
    required DividendsLedgerState cubitState,
    required List<PortfolioTransactionEntity> allTransactions,
    required List<PortfolioTransactionEntity> filteredTransactions,
    required bool isTablet,
    bool loading = false,
  }) {
    final c = context.cnt;
    final cubit = context.read<DividendsLedgerCubit>();

    double sum(TransactionType type) => filteredTransactions
        .where((tx) => tx.type == type)
        .fold(0.0, (acc, tx) => acc + tx.totalBrl);
    final buys = sum(TransactionType.compra),
        sells = sum(TransactionType.venda);
    final external =
        sum(TransactionType.aporte) - sum(TransactionType.retirada);
    final payerView = _incomeTicker != null && _selectedMonthIdx != null;
    final paid = filteredTransactions
        .where(
          (tx) =>
              (tx.type.isIncome || tx.group == TransactionGroup.renda) &&
              !_upcoming(tx),
        )
        .toList();
    final paidTotal = paid.fold<double>(0, (acc, tx) => acc + tx.totalBrl);
    final expected = payerView
        ? filteredTransactions.where(_upcoming).toList()
        : const <PortfolioTransactionEntity>[];
    final expectedTotal = expected.fold<double>(
      0,
      (acc, tx) => acc + tx.totalBrl,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Movimentações do período filtrado',
          style: context.cntText.labelSemiBold,
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) {
            final n = !payerView && isTablet && box.maxWidth >= 740 ? 4 : 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final item in [
                  if (!payerView) ('Aportes − retiradas', external, c.info),
                  if (!payerView || paid.isNotEmpty)
                    (
                      'Proventos recebidos',
                      paidTotal,
                      paidTotal < 0 ? c.negative : c.positive,
                    ),
                  if (expected.isNotEmpty)
                    ('Proventos previstos', expectedTotal, c.info),
                  if (!payerView) ('Compras', buys, c.textPrimary),
                  if (!payerView) ('Vendas', sells, c.textPrimary),
                ])
                  SizedBox(
                    width: (box.maxWidth - 10 * (n - 1)) / n,
                    child: _FlowMiniCard(
                      label: item.$1,
                      value: loading ? null : AppFormatters.brl(item.$2),
                      color: item.$3,
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),

        CntSectionCard(
          title: 'Extrato de lançamentos',
          action:
              getIt.isRegistered<Dio>() &&
                  const bool.fromEnvironment(
                    'LEDGER_TRANSACTIONS',
                    defaultValue: true,
                  )
              ? LedgerPanel(
                  dio: getIt<Dio>(),
                  initialView: 'transactions',
                  year: _selectedMonthIdx == null ? null : _year,
                  month: _selectedMonthIdx == null
                      ? null
                      : _selectedMonthIdx! + 1,
                  instrument: _incomeTicker,
                  masked: context.watch<PrivacyCubit>().state,
                )
              : null,
          subtitle: loading
              ? 'Carregando extrato'
              : '${CntFormat.plural(filteredTransactions.length, 'movimentação', 'movimentações')} · ${_selectedMonthIdx == null ? 'Todos os períodos' : '${_months[_selectedMonthIdx!]}/$_year'}',
          child: CntSearchRegion(
            query: cubitState.searchQuery,
            children: [
              if (_incomeTicker != null && _selectedMonthIdx != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: InputChip(
                    label: Text('Proventos · $_incomeTicker'),
                    deleteButtonTooltipMessage: 'Remover filtro de pagador',
                    onDeleted: () => setState(() => _incomeTicker = null),
                  ),
                ),
              PortfolioFilters(
                area: FilterArea.ledger,
                controller: _searchCtrl,
                applied: PortfolioCriteria(
                  group: cubitState.selectedGroup,
                  month: _selectedMonthIdx == null
                      ? null
                      : '${_months[_selectedMonthIdx!]}/$_year',
                ),
                onSearch: cubit.setSearchQuery,
                onApply: (next, q) {
                  if (q != cubitState.searchQuery) cubit.setSearchQuery(q);
                  if (next.group != cubitState.selectedGroup) {
                    cubit.setGroupFilter(next.group);
                  }
                  if (next.month == null && _selectedMonthIdx != null) {
                    setState(_clearMonth);
                  }
                },
              ),
              const SizedBox(height: 14),
              if (loading)
                CntAreaSkeleton.custom(
                  area: SkeletonArea.ledger,
                  label: 'Carregando extrato',
                  child: Column(
                    children: [
                      for (int i = 0; i < 5; i++) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 6),
                          child: _LedgerRow(tx: null),
                        ),
                        if (i < 4) Divider(height: 16, color: c.borderSubtle),
                      ],
                    ],
                  ),
                )
              else if (filteredTransactions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    allTransactions.isEmpty
                        ? 'Seu extrato ainda não tem lançamentos.'
                        : 'Nenhum lançamento corresponde aos filtros selecionados.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: c.textSecondary),
                  ),
                )
              else
                CntPagedList<PortfolioTransactionEntity>(
                  items: filteredTransactions,
                  filterKey:
                      '${cubitState.selectedGroup?.name}|${cubitState.searchQuery}|$_selectedMonthIdx|$_year|$_incomeTicker',
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, tx, index) => Column(
                    children: [
                      CntPressable(
                        onTap: () => _transactionDetail(context, tx),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: _LedgerRow(tx: tx),
                        ),
                      ),
                      if (index < filteredTransactions.length - 1)
                        Divider(height: 16, color: c.borderSubtle),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeatmapTab(
    BuildContext context, {
    required DividendsSummaryEntity? summary,
    required List<PortfolioAssetEntity> assets,
    required bool? complete,
    required bool isMasked,
  }) {
    final c = context.cnt;
    final t = context.cntText;

    final allRows = summary?.mapRows ?? const <DividendHeatmapRow>[];
    final receivedTickers =
        (summary?.heatmapRows ?? const <DividendHeatmapRow>[])
            .map((row) => row.ticker)
            .toSet();
    String annual(DividendHeatmapRow row) =>
        receivedTickers.contains(row.ticker)
        ? AppFormatters.brl(row.annualTotalBrl)
        : (complete == true ? '—' : 'N/D');
    String cell(String ticker, int index, double value) {
      if (isMasked) return '•••';
      final month = summary?.incomeMonths[(ticker, index + 1)];
      if (month == null) return complete == true ? '—' : 'N/D';
      if (month.received.isEmpty) return 'Prev.';
      final amount = CntFormat.decimal(
        value,
        decimals: value != 0 && value.abs() < 1 ? 2 : 0,
      );
      return month.expected.isEmpty ? amount : '$amount*';
    }

    final usePager = MediaQuery.sizeOf(context).width >= 768;
    final pageSize = watchPageSize(context);
    final totalPages = allRows.isEmpty
        ? 0
        : ((allRows.length + pageSize - 1) ~/ pageSize);
    final safePage = _heatmapPage.clamp(1, totalPages == 0 ? 1 : totalPages);
    final rows = usePager
        ? allRows.skip((safePage - 1) * pageSize).take(pageSize).toList()
        : allRows.take(_heatmapLots * pageSize).toList();
    final assetByTicker = {for (final a in assets) a.ticker.toUpperCase(): a};
    double globalMax = 1;
    for (final row in allRows) {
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
              final denom = _heatmapScale == _HeatmapScale.global
                  ? globalMax
                  : rowMax;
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
                      final level = isMasked ? 0 : _heatLevelIndex(v, denom);
                      final bg = c.heatLevels[level];

                      final textColor = _cellInk(bg);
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

                            income:
                                summary?.incomeMonths[(row.ticker, mIdx + 1)] ??
                                const IncomeMonth(),
                            complete: complete,
                          ),
                          child: Container(
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: c.borderSubtle,
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              cell(row.ticker, mIdx, v),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: CntTheme.monoNum(
                                fontSize: 12,
                                fontWeight: level >= 4
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                          ),
                        ),
                      );
                    }(),
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: CntMaskedValue(
                        annual(row),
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
      title: 'Mapa de recebimentos · $_year',
      loadingPlaceholder: summary == null
          ? Column(
              spacing: 12,
              children: [
                for (int i = 0; i < 4; i++)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      const CntBone(.20, 14),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (final month in _months)
                            SizedBox(
                              width: 44,
                              child: Column(
                                spacing: 4,
                                children: [
                                  Text(month, style: context.cntText.label),
                                  const CntBone(1, 28),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
              ],
            )
          : null,
      subtitle: rows.isEmpty
          ? null
          : isMasked
          ? 'Selecione um mês para conferir os lançamentos protegidos.'
          : 'Recebido em reais, com arredondamento. Prev. indica previsão e * indica previsão além do recebido. Selecione um mês para conferir.',
      action: rows.isEmpty || isMasked
          ? null
          : CntSegmentedTabs<_HeatmapScale>(
              selected: _heatmapScale,
              onChanged: (s) => setState(() => _heatmapScale = s),
              items: const [
                (id: _HeatmapScale.global, label: 'Escala Global'),
                (id: _HeatmapScale.row, label: 'Por Ativo'),
              ],
            ),
      child: rows.isEmpty
          ? Text(
              'Não há dados suficientes para confirmar os recebimentos deste ano.',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (ctx, box) {
                    if (box.maxWidth >= 980) return buildHeatmapTable();
                    return Column(
                      children: [
                        for (final row in rows) ...[
                          Row(
                            children: [
                              Expanded(
                                child: Text(row.ticker, style: t.labelSemiBold),
                              ),
                              CntMaskedValue(
                                annual(row),
                                style: t.labelSemiBold,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (int i = 0; i < 12; i++)
                                Builder(
                                  builder: (_) {
                                    final value = row.monthlyValues[i];
                                    final level = isMasked
                                        ? 0
                                        : _heatLevelIndex(
                                            value,
                                            _heatmapScale ==
                                                    _HeatmapScale.global
                                                ? globalMax
                                                : row.monthlyValues.reduce(
                                                    math.max,
                                                  ),
                                          );
                                    final ink = _cellInk(c.heatLevels[level]);
                                    return SizedBox(
                                      width:
                                          (box.maxWidth + 6) /
                                              (box.maxWidth < 360
                                                  ? 3
                                                  : box.maxWidth < 600
                                                  ? 4
                                                  : 6) -
                                          6,
                                      child: CntPressable(
                                        onTap: () => _openHeatmapCellAudit(
                                          context,
                                          ticker: row.ticker,
                                          asset:
                                              assetByTicker[row.ticker
                                                  .toUpperCase()],
                                          monthIdx: i,
                                          amountBrl: value,
                                          annualTotalBrl: row.monthlyValues
                                              .fold<double>(0, (a, b) => a + b),
                                          income:
                                              summary?.incomeMonths[(
                                                row.ticker,
                                                i + 1,
                                              )] ??
                                              const IncomeMonth(),
                                          complete: complete,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: c.heatLevels[level],
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: c.borderSubtle,
                                            ),
                                          ),
                                          child: Column(
                                            children: [
                                              Text(
                                                _months[i],
                                                style: t.micro.copyWith(
                                                  color: ink,
                                                ),
                                              ),
                                              Text(
                                                cell(row.ticker, i, value),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: t.labelSemiBold.copyWith(
                                                  color: ink,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                          Divider(height: 28, color: c.borderSubtle),
                        ],
                      ],
                    );
                  },
                ),
                if (usePager && totalPages > 0)
                  CntPager(
                    page: safePage,
                    totalPages: totalPages,
                    totalItems: allRows.length,
                    pageSize: pageSize,
                    onPageSizeChanged: (size) {
                      try {
                        context.read<PageSizeCubit>().setPageSize(size);
                      } catch (_) {}
                      setState(() => _heatmapPage = 1);
                    },
                    onPageChanged: (page) =>
                        setState(() => _heatmapPage = page),
                  )
                else if (!usePager && rows.length < allRows.length)
                  CntPressable(
                    onTap: () => setState(() => _heatmapLots += 1),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Carregar mais'),
                    ),
                  ),
                const SizedBox(height: 16),
                Divider(height: 1, color: c.borderSubtle),
                const SizedBox(height: 12),
                Text(
                  isMasked
                      ? 'Modo privacidade ativo. Valores e intensidade das cores estão ocultos.'
                      : 'Quanto mais intensa a cor, maior o valor recebido. O traço indica um mês sem lançamentos. N/D indica cobertura incompleta ou não confirmada.',
                  style: t.micro,
                ),
              ],
            ),
    );
  }

  bool _upcoming(PortfolioTransactionEntity tx) {
    final now = DateTime.now().toUtc();
    final day = tx.parsedDate;
    return tx.status.trim().toLowerCase() == 'a receber' ||
        (day != null &&
            DateTime.utc(
              day.year,
              day.month,
              day.day,
            ).isAfter(DateTime.utc(now.year, now.month, now.day)));
  }

  void _openHeatmapCellAudit(
    BuildContext context, {
    required String ticker,
    required PortfolioAssetEntity? asset,
    required int monthIdx,
    required double amountBrl,
    required double annualTotalBrl,

    required IncomeMonth income,
    required bool? complete,
  }) {
    final t = context.cntText;
    final period = '${_months[monthIdx]}/$_year';
    showCntRightDrawer<void>(
      context: context,
      title: 'Proventos do mês',
      subtitle: asset?.name,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MonthlyIncomeSummary(
            ticker: ticker,
            period: period,
            receivedBrl: amountBrl,
            receivedCount: income.received.length,
            expectedBrl: income.expectedBrl,
            expectedCount: income.expected.length,
            complete: complete,
            onOpenLedger: () {
              Navigator.of(context, rootNavigator: true).pop();
              _searchCtrl.clear();
              context.read<DividendsLedgerCubit>()
                ..setGroupFilter(null)
                ..setSearchQuery('');
              setState(() {
                _incomeTicker = ticker;
                _selectedMonthIdx = monthIdx;
                _subTab = _DividendsSubTab.extrato;
              });
              _top();
            },
          ),
          if (annualTotalBrl > 0 && income.received.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Peso no ano do ativo', style: t.label),
            CntMaskedValue(
              CntFormat.percent(
                amountBrl / annualTotalBrl * 100,
                decimals: 1,
                showPlusSign: false,
              ),
              style: t.tableValue,
            ),
          ],
          for (final (label, events) in [
            ('Recebidos', income.received),
            ('Previstos', income.expected),
          ])
            if (events.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text('$label (${events.length})', style: t.labelSemiBold),
              for (final ev in events)
                CntPressable(
                  onTap: () => _transactionDetail(context, ev, nested: true),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Text(
                          '${ev.type.label} · ${CntFormat.dateBr(ev.date)}',
                          style: t.label,
                        ),
                        CntMaskedValue(
                          AppFormatters.brl(ev.totalBrl),
                          style: t.tableValue,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
        ],
      ),
      footer: asset == null
          ? null
          : Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showAsset(context, asset),
                    icon: const Icon(LucideIcons.search, size: 15),
                    label: Text('Abrir Raio-X de $ticker'),
                  ),
                ),
              ],
            ),
    );
  }

  Color _cellInk(Color background) =>
      Color.alphaBlend(background, context.cnt.card).computeLuminance() > .18
      ? Colors.black
      : Colors.white;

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
  ) => [
    for (final m in summary.monthlyComparison)
      MonthlyDividendBarPoint(
        monthLabel: _months[m.month - 1],
        received: m.currentYearBrl,
        prevYear: m.previousYearBrl,
        announced: summary.announcedByMonth[m.month - 1],
        estimated: 0,
      ),
  ];

  List<AnnualDividendBarPoint> _buildAnnualYoySeries() {
    final txs = context.read<DividendsLedgerCubit>().ledger;
    final byYear = <int, ({double acoes, double fiis, double stocks})>{};
    for (final tx in txs) {
      if (!(tx.group == TransactionGroup.renda || tx.type.isIncome)) continue;
      if (_upcoming(tx)) continue;
      final parsed = tx.parsedDate;
      if (parsed == null) continue;
      final cur = byYear[parsed.year] ?? (acoes: 0.0, fiis: 0.0, stocks: 0.0);
      final v = tx.totalBrl;
      switch (tx.assetClass) {
        case AssetClass.fiis:
          byYear[parsed.year] = (
            acoes: cur.acoes,
            fiis: cur.fiis + v,
            stocks: cur.stocks,
          );
        case AssetClass.acoesBr:
          byYear[parsed.year] = (
            acoes: cur.acoes + v,
            fiis: cur.fiis,
            stocks: cur.stocks,
          );
        default:
          byYear[parsed.year] = (
            acoes: cur.acoes,
            fiis: cur.fiis,
            stocks: cur.stocks + v,
          );
      }
    }
    if (byYear.isEmpty) return const [];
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

class DividendKpiCard extends StatelessWidget {
  const DividendKpiCard({
    super.key,
    required this.topLeft,
    this.topRight,
    this.mainWidget,
    this.bottomWidget,
    this.compact = false,
  });

  final String topLeft;
  final Widget? topRight;
  final Widget? mainWidget;
  final Widget? bottomWidget;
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
          if (compact) ...[
            Text(
              topLeft,
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
            const SizedBox(height: 4),
            topRight ?? const CntBone(.5, 14),
          ] else
            Row(
              children: [
                Expanded(
                  child: Text(
                    topLeft,
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(child: topRight ?? const CntBone(.5, 14)),
              ],
            ),
          SizedBox(height: compact ? 6 : 8),
          mainWidget == null
              ? CntAreaSkeleton.custom(
                  area: SkeletonArea.ledger,
                  label: 'Carregando $topLeft',
                  child: CntBone(.65, compact ? 20 : 24),
                )
              : compact
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: mainWidget!,
                )
              : mainWidget!,
          SizedBox(height: compact ? 4 : 6),
          bottomWidget ?? const CntBone(.7, 14),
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
  final String? value;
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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 6),
          if (value == null)
            const CntBone(.8, 20)
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: CntMaskedValue(
                value!,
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

  final PortfolioTransactionEntity? tx;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final tx = this.tx;
    final isInbound =
        tx != null &&
        (tx.type.isIncome ||
            tx.type == TransactionType.aporte ||
            tx.type == TransactionType.compra);
    final accent = tx == null
        ? c.textSecondary
        : tx.type.isIncome
        ? c.positive
        : tx.type == TransactionType.venda ||
              tx.type == TransactionType.retirada
        ? c.negative
        : c.info;

    return Row(
      children: [
        if (tx == null)
          const SizedBox(width: 34, child: CntBone(1, 34))
        else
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
          child: tx == null
              ? const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    CntBone(.55, 14),
                    CntBone(.8, 12),
                    CntBone(.65, 12),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 2,
                      children: [
                        Text(
                          (tx.ticker ?? '').isNotEmpty
                              ? tx.ticker!
                              : tx.type.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                        if ((tx.ticker ?? '').isNotEmpty)
                          Text(
                            '· ${tx.type.label}',
                            style: TextStyle(
                              fontSize: 12,
                              color: c.textSecondary,
                            ),
                          ),
                      ],
                    ),
                    if (tx.status.trim().isNotEmpty)
                      Text(tx.status, style: context.cntText.micro),
                    const SizedBox(height: 2),
                    Text(
                      '${CntFormat.dateBr(tx.date)} · ${tx.group.label}${tx.notes.isNotEmpty && !context.watch<PrivacyCubit>().state ? ' · ${tx.notes}' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ),
        ),
        const SizedBox(width: 12),
        if (tx == null)
          const SizedBox(width: 78, child: CntBone(1, 16))
        else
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

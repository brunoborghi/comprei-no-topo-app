import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_read_status.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';

import 'dart:math' as math;

import '../cubit/ledger_cubit.dart';
import 'ledger_panel.dart';
import '../widgets/payment_reconciliation_card.dart';
import '../widgets/stock_income_card.dart';
import '../widgets/dividend_payers_card.dart';
import '../widgets/income_heatmap.dart';
import '../widgets/monthly_income_summary.dart';
import '../widgets/position_income_summary.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_size.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';

import '../widgets/statement_widgets.dart';

import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/income_by_position.dart';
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

enum _HeatmapScale { global, row }

/// Separate shell branches share the reconciled ledger and detail widgets.
class DividendsLedgerPage extends StatelessWidget {
  const DividendsLedgerPage({
    super.key,
    this.initialMonth,
    this.initialSearch,
    this.openLedger = false,
    this.initialTicker,
    this.showMap = false,
  });
  final String? initialTicker;
  final bool showMap;
  final bool openLedger;

  final String? initialMonth;
  final String? initialSearch;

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
          incomeEvidence: snap.returnReport?['incomeEvidence'] as Map?,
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
            incomeEvidence:
                state.snapshot.returnReport?['incomeEvidence'] as Map?,
          );
        },
        child: _DividendsLedgerView(
          initialTicker: initialTicker,
          showMap: showMap,
          initialMonth: initialMonth,
          initialSearch: initialSearch,
          openLedger: openLedger,
        ),
      ),
    );
  }
}

class _DividendsLedgerView extends StatefulWidget {
  const _DividendsLedgerView({
    this.initialMonth,
    this.initialSearch,
    required this.openLedger,
    this.initialTicker,
    required this.showMap,
  });
  final String? initialTicker;
  final bool showMap;
  final bool openLedger;

  final String? initialMonth;
  final String? initialSearch;

  @override
  State<_DividendsLedgerView> createState() => _DividendsLedgerViewState();
}

class _DividendsLedgerViewState extends State<_DividendsLedgerView> {
  static const _months = IncomeHeatmap.months;

  final _scroll = ScrollController();
  void _top() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _mapSearch = TextEditingController();
  bool _onlyHeld = false, _frequencyFirst = false;
  void _resetMapPage() {
    _heatmapPage = 1;
    _heatmapLots = 1;
  }

  void _openLedger({int? monthIndex, String? ticker}) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(_ledgerPath(monthIndex, ticker));
      return;
    }
    // Standalone embedding without the app shell.
    _searchCtrl.clear();
    context.read<DividendsLedgerCubit>()
      ..setGroupFilter(null)
      ..setSearchQuery('');
    setState(() {
      _selectedMonthIdx = monthIndex;
      _incomeTicker = ticker;
      _subTab = _DividendsSubTab.extrato;
    });
    _top();
  }

  String _ledgerPath(int? monthIndex, String? ticker) => Uri(
    path: AppDestination.extrato.path,
    queryParameters: monthIndex == null
        ? null
        : {
            'month': '$_year-${(monthIndex + 1).toString().padLeft(2, '0')}',
            'ticker': ?ticker,
          },
  ).toString();

  void _removeLedgerFilter({required bool clearMonth}) {
    final router = GoRouter.maybeOf(context);
    if (router != null && widget.openLedger) {
      router.go(_ledgerPath(clearMonth ? null : _selectedMonthIdx, null));
      return;
    }
    setState(() {
      _incomeTicker = null;
      if (clearMonth) _selectedMonthIdx = null;
    });
  }

  void _changeMapQuery(String query) {
    setState(_resetMapPage);
    if (widget.initialTicker != null && query.isEmpty) {
      GoRouter.maybeOf(context)
          ?.go('${AppDestination.proventos.path}?tab=mapa');
    }
  }

  void _applyDestination() {
    _mapSearch.text = widget.openLedger ? '' : widget.initialTicker ?? '';
    _resetMapPage();
    _clearMonth();
    _subTab = widget.openLedger
        ? _DividendsSubTab.extrato
        : widget.showMap || _mapSearch.text.isNotEmpty
        ? _DividendsSubTab.mapa
        : _DividendsSubTab.analise;
    _applyInitialMonth(widget.initialMonth);
    if (widget.openLedger && _selectedMonthIdx != null) {
      _incomeTicker = widget.initialTicker?.toUpperCase();
    }
    // Search includes purchases and sales. A payer filter only covers income.
    if (widget.openLedger && widget.initialSearch != null) {
      _searchCtrl.text = widget.initialSearch!.trim();
      context.read<DividendsLedgerCubit>()
        ..setGroupFilter(null)
        ..setSearchQuery(_searchCtrl.text);
    }
  }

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

  Widget _yearSelector(
    BuildContext context, {
    bool comparison = false,
    bool compact = false,
  }) {
    final cubit = context.read<DividendsLedgerCubit>();
    final years =
        <int>{
            ...?cubit.state.summary?.availableYears,
            _year,
            if (comparison) _compareYear,
          }.where((year) => !comparison || year != _year).toList()
          ..sort((a, b) => b.compareTo(a));
    final selected = comparison ? _compareYear : _year;
    void selectYear(int year) {
      if (selected == year) return;
      setState(() {
        if (comparison) {
          _compareYear = year;
        } else {
          if (_compareYear == year) _compareYear = _year;
          _year = year;
          _clearMonth();
          _resetMapPage();
        }
      });
      cubit.setAnalysisYears(year: _year, compareYear: _compareYear);
    }

    if (compact || comparison || years.length > 6) {
      return CntFilterMenu<int>(
        tooltip: comparison ? 'Ano de comparação' : 'Ano de referência',
        icon: compact ? null : LucideIcons.calendarDays,
        compact: compact,
        selected: selected,
        options: {
          for (final year in years)
            year: comparison ? 'Comparar com $year' : '$year',
        },
        onSelected: selectYear,
      );
    }
    return CntSegmentedTabs<int>(
      selected: selected,
      items: [for (final year in years) (id: year, label: '$year')],
      onChanged: selectYear,
    );
  }

  AssetClass? _payerClassFilter;
  bool _announcedPayers = false;
  PayerSort _payerSort = PayerSort.valor;
  bool _ascendingPayers = false;
  int _heatmapPage = 1;
  int _heatmapLots = 1;

  @override
  void initState() {
    super.initState();
    _applyDestination();
  }

  @override
  void didUpdateWidget(covariant _DividendsLedgerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.openLedger != oldWidget.openLedger ||
        widget.initialMonth != oldWidget.initialMonth ||
        widget.initialTicker != oldWidget.initialTicker ||
        widget.initialSearch != oldWidget.initialSearch ||
        widget.showMap != oldWidget.showMap) {
      _onlyHeld = false;
      final newPeriod = oldWidget.initialMonth != widget.initialMonth;
      final focusMonth =
          widget.initialMonth != null &&
          (newPeriod || widget.initialTicker != null);
      if (widget.openLedger &&
          widget.initialSearch == null &&
          (oldWidget.initialSearch != null || focusMonth)) {
        _searchCtrl.clear();
        final cubit = context.read<DividendsLedgerCubit>();
        if (newPeriod || focusMonth) cubit.setGroupFilter(null);
        cubit.setSearchQuery('');
      }
      _applyDestination();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _top();
      });
    }
  }

  void _applyInitialMonth(String? rawMonth) {
    if (rawMonth == null || rawMonth.trim().isEmpty) return;
    final parts = rawMonth.trim().split('-');
    if (parts.length < 2) return;
    final m = int.tryParse(parts[1]);
    if (m == null || m < 1 || m > 12) return;
    _subTab = _DividendsSubTab.extrato;
    _selectedMonthIdx = m - 1;
    final parsedYear = int.tryParse(parts[0]);
    if (parsedYear != null) {
      _year = parsedYear;
      _compareYear = parsedYear - 1;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _searchCtrl.dispose();
    _mapSearch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final portfolioSlice = context.select(
      (PortfolioBloc b) => (
        assets: b.state.snapshot.assets,
        dividendsSummary: b.state.snapshot.dividendsSummary,
        fire: b.state.snapshot.fire,
        incomeEvidence:
            b.state.snapshot.returnReport?['incomeEvidence'] as Map?,
        status: b.state.status,
        unavailable: b.state.unavailable,
        pending: b.state.pending,
      ),
    );
    final assets = portfolioSlice.assets;

    return BlocBuilder<DividendsLedgerCubit, DividendsLedgerState>(
      builder: (context, state) {
        final source = state.summary;
        final cubit = context.read<DividendsLedgerCubit>();
        final allTransactions = cubit.ledger;
        final noData =
            assets.isEmpty &&
            allTransactions.isEmpty &&
            portfolioSlice.dividendsSummary == null;
        final statement = _subTab == _DividendsSubTab.extrato;
        final refreshing =
            portfolioSlice.status == PortfolioLoadStatus.refreshing;
        final unavailable = portfolioSlice.unavailable && !refreshing;
        if ((source == null || noData) && unavailable) {
          const failure = SingleChildScrollView(child: PortfolioReadFailure());
          return ColoredBox(color: context.cnt.card, child: failure);
        }
        final summary =
            noData &&
                (portfolioSlice.pending || refreshing || state.isLoadingEvents)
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
        final goal = FireGoal.read(portfolioSlice.fire);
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
            final isTablet = constraints.maxWidth >= 680;
            final pad = isTablet ? 24.0 : 16.0;
            final width =
                (constraints.maxWidth - 2 * pad) /
                MediaQuery.textScalerOf(context).scale(1);
            final isDesktop = width >= 1040;
            final page = SingleChildScrollView(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(pad, 12, pad, pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (unavailable) const PortfolioReadFailure(stale: true),
                  if (state.isLoadingEvents)
                    const CntRefreshMark(label: 'Atualizando proventos'),
                  if (state.eventsErrorMessage != null &&
                      !state.isLoadingEvents)
                    CntLoadFailure(
                      subject: 'todos os eventos de proventos',
                      onRetry: cubit.retryEvents,
                      stale: true,
                    ),
                  if (statement)
                    _statementHeader(
                      context,
                      count: loading ? null : monthFilteredTx.length,
                      masked: isMasked,
                    )
                  else
                    _navigation(context),
                  if (portfolioSlice
                          .dividendsSummary
                          ?.incomeBook?['complete'] ==
                      false)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.info,
                            size: 16,
                            color: context.cnt.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              statement
                                  ? 'Cobertura parcial de proventos. Os totais incluem os pagamentos disponíveis e podem mudar.'
                                  : 'Cobertura parcial. Os totais incluem os pagamentos disponíveis e podem mudar.',
                              style: context.cntText.label,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),

                  if (_subTab == _DividendsSubTab.analise) ...[
                    if (!isMasked && cubit.paymentLines.isNotEmpty)
                      PaymentReconciliationCard(
                        key: ValueKey(_year),
                        lines: cubit.paymentLines,
                        year: _year,
                        through: cubit.referenceThrough,
                      ),
                    StockIncomeCard(
                      ledger: allTransactions,
                      year: _year,
                      data: portfolioSlice.incomeEvidence,
                      masked: isMasked,
                    ),
                    _buildFiveKpiCards(
                      context,
                      masked: isMasked,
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
                    _sectionBreak(context),

                    _buildMonthlyStackedChartCard(
                      context,
                      loading: loading,
                      monthlyBars: monthlyBars,
                      isMasked: isMasked,
                    ),
                    _sectionBreak(context),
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
                      loading: loading,
                    )
                  else ...[
                    _buildHeatmapTab(
                      context,
                      summary: summary,
                      assets: assets,
                      complete:
                          portfolioSlice.unavailable ||
                              state.eventsErrorMessage != null
                          ? false
                          : switch (portfolioSlice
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
            return ColoredBox(color: context.cnt.card, child: page);
          },
        );
      },
    );
  }

  Widget _statementHeader(
    BuildContext context, {
    required int? count,
    required bool masked,
  }) {
    final period = _selectedMonthIdx == null
        ? 'Todos os períodos'
        : '${_months[_selectedMonthIdx!]}/$_year';
    final t = context.cntText;
    final hasHistory =
        getIt.isRegistered<LedgerCubit>() &&
        const bool.fromEnvironment('LEDGER_TRANSACTIONS', defaultValue: true);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final compact = width < 540;
        final stacked = width < (hasHistory ? 348 : 285);
        return Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text.rich(
                  TextSpan(
                    text: count == null
                        ? 'Carregando extrato'
                        : statementCount(
                            count,
                            'movimentação',
                            'movimentações',
                          ),
                    style: t.tableValue.copyWith(fontSize: compact ? 15 : 18),
                    children: [
                      if (count != null)
                        TextSpan(
                          text: stacked ? '\n$period' : ' · $period',
                          style: t.label,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (hasHistory)
              LedgerPanel(
                initialView: 'transactions',
                year: _selectedMonthIdx == null ? null : _year,
                month: _selectedMonthIdx == null
                    ? null
                    : _selectedMonthIdx! + 1,
                instrument: _incomeTicker,
                masked: masked,
                compact: compact,
              ),
          ],
        );
      },
    );
  }

  Widget _navigation(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final tabs = CntUnderlineTabs<_DividendsSubTab>.labels(
          selected: _subTab,
          onChanged: _showIncome,
          items: const [
            (id: _DividendsSubTab.analise, label: 'Análise'),
            (id: _DividendsSubTab.mapa, label: 'Mapa anual'),
          ],
        );
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            tabs,
            _yearSelector(context, compact: width < 620),
          ],
        );
      },
    );
  }

  Widget _sectionBreak(BuildContext context) {
    final c = context.cnt;
    return Divider(
      height: context.cntDensity.compact ? 29 : 41,
      thickness: 1,
      color: c.highContrast
          ? c.borderSubtle
          : c.borderSubtle.withValues(alpha: c.borderSubtle.a * .6),
    );
  }

  void _showIncome(_DividendsSubTab tab) {
    if (_subTab == tab) return;
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      final path = AppDestination.proventos.path;
      router.go(tab == _DividendsSubTab.mapa ? '$path?tab=mapa' : path);
    } else {
      setState(() => _subTab = tab);
    }
  }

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
    required bool masked,
  }) {
    final c = context.cnt;
    final isMobile = width < 680;
    final hasBase =
        summary != null &&
        summary.monthlyComparison.any((m) => m.previousYearBrl > 0);
    final note = CntMetric.captionStyle(context)
        .copyWith(fontWeight: FontWeight.w600);
    final cards = [
      DividendKpiCard(
        featured: true,
        icon: LucideIcons.wallet,
        topLeft: isMobile ? 'Recebido ($_year)' : 'Recebido em $_year',
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                AppFormatters.brl(receivedTotal),
                overflow: TextOverflow.visible,
              ),
        topRight: summary == null
            ? null
            : CntMetricChange(
                change: masked || !hasBase ? null : summary.yoyGrowthPct,
                child: CntMaskedValue(
                  !hasBase
                      ? 'Sem base'
                      : isMobile || _compareYear != _year - 1
                      ? AppFormatters.percent(summary.yoyGrowthPct, decimals: 1)
                      : '${AppFormatters.percent(summary.yoyGrowthPct)} YoY',
                  placeholder: '••• YoY',
                  maxLines: null,
                  overflow: TextOverflow.visible,
                ),
              ),
        bottomWidget: Text('Comparação com $_compareYear'),
      ),
      DividendKpiCard(
        icon: LucideIcons.calendarClock,
        topLeft: 'A receber em $_year',
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                AppFormatters.brl(announcedTotal),
                placeholder: 'R\$ •••',
                overflow: TextOverflow.visible,
              ),
        topRight: Wrap(
          spacing: 10,
          runSpacing: 3,
          children: [
            Text('Anunciado', style: note.copyWith(color: c.info)),
            Wrap(
              spacing: 4,
              children: [
                const Text('Estimado'),
                Text('N/D', style: note),
              ],
            ),
          ],
        ),
        bottomWidget: const Text('Fora do total recebido'),
      ),
      DividendKpiCard(
        icon: LucideIcons.calendarDays,
        topLeft: 'Média mensal',
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                AppFormatters.brl(monthlyAvg),
                overflow: TextOverflow.visible,
              ),
        topRight: const Text('12 meses'),
        bottomWidget: CntMaskedValue(
          bestMonth == null || bestMonth.received <= 0
              ? 'Melhor mês · —'
              : 'Recorde em ${bestMonth.monthLabel} · ${AppFormatters.brl(bestMonth.received)}',
          placeholder: 'Melhor mês · R\$ •••',
          maxLines: null,
          overflow: TextOverflow.visible,
          style: note,
        ),
      ),
      DividendKpiCard(
        icon: LucideIcons.chartLine,
        topLeft: isMobile ? 'YoC' : 'Yield on Cost (YoC)',
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                CntFormat.percent(summary.averageYocPct, decimals: 2),
                placeholder: '•••%',
                overflow: TextOverflow.visible,
              ),
        topRight: summary == null
            ? null
            : CntMaskedValue(
                'DY ${CntFormat.percent(summary.averageDyPct, decimals: 2)}',
                placeholder: 'DY •••%',
                style: note,
                maxLines: null,
                overflow: TextOverflow.visible,
              ),
        bottomWidget: const Text('Base de custo · 12 meses'),
      ),
      DividendKpiCard(
        icon: LucideIcons.coins,
        topLeft: isMobile ? 'Renda diária' : 'Renda diária média',
        mainWidget: summary == null
            ? null
            : CntMaskedValue(
                '${AppFormatters.brl(dailyAvg)}/dia',
                placeholder: 'R\$ ••/dia',
                overflow: TextOverflow.visible,
              ),
        topRight: CntMaskedValue(
          isMobile
              ? 'FIRE · ${CntFormat.percent(fireCoveragePct, decimals: 1)}'
              : '${CntFormat.percent(fireCoveragePct, decimals: 1)} · Progresso FIRE',
          placeholder: '•••% · Progresso FIRE',
          style: note.copyWith(color: c.accent),
          maxLines: null,
          overflow: TextOverflow.visible,
        ),
        bottomWidget: CntMaskedValue(
          '${goal.revision == null ? 'Meta padrão' : 'Meta da carteira'} · ${CntFormat.brlCompact(goal.capital)}',
          placeholder: 'Meta · R\$ •••',
          maxLines: null,
          overflow: TextOverflow.visible,
        ),
      ),
    ];
    return _dividendGrid(context, cards, width);
  }

  Widget _dividendGrid(
    BuildContext context,
    List<Widget> metrics,
    double width,
  ) {
    final c = context.cnt;
    final rule = c.borderSubtle.withValues(alpha: c.borderSubtle.a * .65);
    Widget line(List<Widget> items) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, metric) in items.indexed) ...[
          if (index != 0)
            Container(
              width: 1,
              height: 80,
              color: rule,
              margin: EdgeInsets.symmetric(
                horizontal: width >= 680 ? 16 : 10,
                vertical: 8,
              ),
            ),
          Expanded(child: metric),
        ],
      ],
    );
    if (width >= 1160) return line(metrics);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        if (width >= 680) ...[
          line(metrics.take(3).toList()),
          line(metrics.skip(3).toList()),
        ] else if (width >= 280) ...[
          metrics.first,
          line(metrics.sublist(1, 3)),
          line(metrics.sublist(3)),
        ] else
          ...metrics,
      ],
    );
  }

  Widget _buildMonthlyStackedChartCard(
    BuildContext context, {
    required bool loading,
    required List<MonthlyDividendBarPoint> monthlyBars,
    required bool isMasked,
  }) {
    return CntSectionCard(
      embedded: true,
      loadingPlaceholder: loading ? const CntBone(1, 255) : null,
      title: 'Evolução Mensal de Proventos · $_year',
      subtitle: 'Selecione um mês para conferir os lançamentos.',
      child: CntStackedDividendsChart(
        data: monthlyBars,
        isMasked: isMasked,
        selectedMonthIndex: _selectedMonthIdx,
        onMonthTapped: (idx) => _openLedger(monthIndex: idx),
        height: 255,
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
    final annualSeries = _buildAnnualYoySeries()
        .where((p) => p.yearLabel == '$_year' || p.yearLabel == '$_compareYear')
        .toList(growable: false);

    final yoyCard = CntSectionCard(
      embedded: true,
      loadingPlaceholder: summary == null ? const CntBone(1, 250) : null,
      title: _yoyMode == _YoyChartMode.anual
          ? 'Evolução Anual de Proventos'
          : 'Comparativo mensal · $_year',
      subtitle: _yoyMode == _YoyChartMode.anual
          ? 'Valores recebidos por classe em $_compareYear e $_year.'
          : 'Recebimentos mensais em $_compareYear e $_year.',
      action: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          CntUnderlineTabs<_YoyChartMode>.labels(
            selected: _yoyMode,
            onChanged: (m) => setState(() => _yoyMode = m),
            items: const [
              (id: _YoyChartMode.anual, label: 'Anual'),
              (id: _YoyChartMode.mensal, label: 'Mensal'),
            ],
          ),
          _yearSelector(context, comparison: true),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: yoyCard),
              const SizedBox(width: 44),
              Expanded(child: classBreakdownCard),
            ],
          )
        else ...[
          yoyCard,
          _sectionBreak(context),
          classBreakdownCard,
        ],
        _sectionBreak(context),
        DividendPayersCard(
          year: _year,
          summary: summary,
          assets: assets,
          assetClass: _payerClassFilter,
          announced: _announcedPayers,
          sort: _payerSort,
          ascending: _ascendingPayers,
          onClassChanged: (value) => setState(() => _payerClassFilter = value),
          onStatusChanged: (value) => setState(() => _announcedPayers = value),
          onSort: (value) => setState(() {
            _ascendingPayers = value == _payerSort && !_ascendingPayers;
            _payerSort = value;
          }),
          onOpen: (payer, events) => _payerDetail(context, payer, events),
        ),
      ],
    );
  }

  Widget _buildClassIncomeCard(
    BuildContext context,
    DividendsSummaryEntity? summary,
  ) {
    final c = context.cnt, t = context.cntText;
    final masked = context.select<PrivacyCubit, bool>((c) => c.state);
    final entries =
        (summary?.distributionByClass.entries
                  .where((e) => e.value > 0)
                  .toList() ??
              <MapEntry<AssetClass, double>>[])
          ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (sum, entry) => sum + entry.value);
    final slices = [
      for (final e in entries)
        AllocationSlice(
          label: e.key.label,
          valueBrl: e.value,
          percentage: 100 * e.value / total,
          color: c.assetClassColor(e.key.label),
        ),
    ];
    final selected = entries.indexWhere((e) => e.key == _payerClassFilter);
    void filter(int? i) => setState(() {
      _payerClassFilter = i == null ? null : entries[i].key;
    });

    return CntSectionCard(
      embedded: true,
      title: 'Proventos por Classe',
      subtitle: 'Renda recebida no ano selecionado',
      loadingPlaceholder: summary == null ? const CntBone(1, 150) : null,
      child: entries.isEmpty
          ? Text('Nenhuma renda recebida neste ano.', style: t.label)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!masked) ...[
                  Center(
                    child: LayoutBuilder(
                      builder: (context, box) => CntAllocationDonutChart(
                        slices: slices,
                        totalBrl: total,
                        size: math.min(208, box.maxWidth),
                        selectedIndex: selected < 0 ? null : selected,
                        onSliceTapped: filter,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                for (final (i, slice) in slices.indexed)
                  Tooltip(
                    message: selected == i
                        ? 'Mostrar pagadores de todas as classes'
                        : 'Filtrar pagadores de ${slice.label}',
                    child: CntPressable(
                      selected: selected == i,
                      onTap: () => filter(selected == i ? null : i),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 46),
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 4,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 4,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 8,
                                children: [
                                  CircleAvatar(
                                    radius: 5,
                                    backgroundColor: slice.color,
                                  ),
                                  Flexible(
                                    child: Text(
                                      slice.label,
                                      style: t.labelSemiBold,
                                    ),
                                  ),
                                  if (selected == i)
                                    Icon(
                                      LucideIcons.check,
                                      size: 15,
                                      color: c.accent,
                                    ),
                                ],
                              ),
                              Wrap(
                                spacing: 12,
                                children: [
                                  CntMaskedValue(
                                    AppFormatters.brl(slice.valueBrl),
                                    style: t.labelSemiBold,
                                  ),
                                  CntMaskedValue(
                                    CntFormat.percent(
                                      slice.percentage,
                                      decimals: 0,
                                    ),
                                    placeholder: '•••%',
                                    style: t.label,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  void _payerDetail(
    BuildContext context,
    DividendPayerRank payer,
    List<PortfolioTransactionEntity> events,
  ) {
    final t = context.cntText;
    final announced = _announcedPayers;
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
              child: StatementRecord(tx: tx),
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
    String native(String key) {
      if (masked) return '•••';
      final n = right?[key];
      if (n is! num) return 'N/D';
      final currency =
          (right?['currency'] as String?)?.toUpperCase() ?? tx.currency.code;
      return currency == 'BRL'
          ? AppFormatters.brl(n.toDouble())
          : '$currency ${CntFormat.decimal(n.toDouble())}';
    }

    String precision(double value, {bool money = false}) {
      final raw = CntFormat.decimal(value, decimals: 6);
      return money
          ? raw.replaceFirst(RegExp(r'0{1,4}$'), '')
          : raw
                .replaceFirst(RegExp(r'0+$'), '')
                .replaceFirst(RegExp(r',$'), '');
    }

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
      useCardSurface: true,
      width: 540,
      subtitle: [
        if (ticker != null && ticker.isNotEmpty) ticker,
        CntFormat.dateBr(tx.date),
      ].join(' · '),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Valor do lançamento', style: t.micro),
          CntMaskedValue(AppFormatters.brl(tx.totalBrl), style: t.kpiValueSm),
          const SizedBox(height: 12),
          Divider(height: 16, color: context.cnt.borderSubtle),
          for (final entry in <String, String>{
            'Grupo': tx.group.label,
            'Classe': tx.assetClass.label,
            if (tx.status.trim().isNotEmpty)
              'Situação': statementStatus(tx.status),
            if (entry != null && entry.exDate.isNotEmpty)
              'Data ex': CntFormat.dateBr(entry.exDate),
            if (right != null) ...{
              'Data de direito': CntFormat.dateBr(right['recordDate']),
              if (right['installment'] != null)
                'Parcela': right['installment'].toString(),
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
              'Origem': entry.source.toLowerCase() == 'b3'
                  ? 'B3'
                  : entry.source,
            if (entry != null &&
                entry.currency.toUpperCase() == 'USD' &&
                entry.fxRate > 0 &&
                entry.fxRate != 1)
              'Câmbio USD/BRL': CntFormat.decimal(entry.fxRate, decimals: 4),
            if (tx.quantity != null && (entry == null || tx.quantity != 0))
              'Quantidade': masked ? '•••' : precision(tx.quantity!),
            if (tx.unitPrice != null && (entry == null || tx.unitPrice != 0))
              'Valor unitário': masked
                  ? '•••'
                  : '${tx.currency == CurrencyCode.brl ? 'R\$' : tx.currency.code} ${precision(tx.unitPrice!, money: true)}',
            if (tx.feesBrl != 0)
              'Taxas': masked ? '•••' : AppFormatters.brl(tx.feesBrl),
            if (tx.notes.isNotEmpty) 'Observações': masked ? '•••' : tx.notes,
          }.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 4,
                children: [
                  Text(entry.key, style: t.label),
                  Text(entry.value, style: t.labelSemiBold),
                ],
              ),
            ),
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
    bool loading = false,
  }) {
    final cubit = context.read<DividendsLedgerCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StatementSummary(
          items: filteredTransactions,
          payerOnly: _incomeTicker != null && _selectedMonthIdx != null,
          isUpcoming: _upcoming,
          loading: loading,
        ),
        _sectionBreak(context),
        CntSearchRegion(
          query: cubitState.searchQuery,
          children: [
            StatementFilters(
              controller: _searchCtrl,
              group: cubitState.selectedGroup,
              onSearch: (query) {
                cubit.setSearchQuery(query);
                if (query.isEmpty && widget.initialSearch != null) {
                  GoRouter.maybeOf(context)
                      ?.go(_ledgerPath(_selectedMonthIdx, _incomeTicker));
                }
              },
              onGroup: cubit.setGroupFilter,
            ),
            if (_selectedMonthIdx != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_incomeTicker != null)
                      CntFilterChip(
                        label: 'Proventos · $_incomeTicker',
                        selected: true,
                        removeTooltip: 'Remover filtro de pagador',
                        onTap: () => _removeLedgerFilter(clearMonth: false),
                      ),
                    if (cubitState.selectedGroup != null)
                      CntFilterChip(
                        label: '${_months[_selectedMonthIdx!]}/$_year',
                        selected: true,
                        removeTooltip: 'Remover mês',
                        onTap: () => _removeLedgerFilter(clearMonth: true),
                      ),
                    TextButton.icon(
                      onPressed: () {
                        cubit.setGroupFilter(null);
                        _removeLedgerFilter(clearMonth: true);
                      },
                      icon: const Icon(LucideIcons.x, size: 15),
                      label: const Text('Limpar filtros'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            if (loading)
              const CntAreaSkeleton.custom(
                area: SkeletonArea.ledger,
                label: 'Carregando extrato',
                child: Column(
                  spacing: 18,
                  children: [
                    CntBone(1, 44),
                    CntBone(1, 44),
                    CntBone(1, 44),
                    CntBone(1, 44),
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
                  style: context.cntText.label,
                ),
              )
            else
              StatementList(
                items: filteredTransactions,
                filterKey:
                    '${cubitState.selectedGroup?.name}|${cubitState.searchQuery}|$_selectedMonthIdx|$_year|$_incomeTicker',
                onOpen: (tx) => _transactionDetail(context, tx),
              ),
          ],
        ),
      ],
    );
  }

  Widget _mapControls(BuildContext context, {required bool masked}) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final compact = width < 620;
        final search = TextField(
          controller: _mapSearch,
          onChanged: _changeMapQuery,
          decoration: cntSearchDecoration(
            context,
            hintText: 'Buscar ativo ou empresa',
            suffixIcon: _mapSearch.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar busca',
                    onPressed: () {
                      _mapSearch.clear();
                      _changeMapQuery('');
                    },
                    icon: const Icon(LucideIcons.x, size: 17),
                  ),
          ),
        );
        final positions = CntFilterMenu<bool>(
          tooltip: 'Filtrar posições',
          compact: compact,
          icon: compact ? null : LucideIcons.wallet,
          options: width < 320
              ? const {false: 'Todas', true: 'Só atuais'}
              : const {false: 'Todas as posições', true: 'Só posições atuais'},
          selected: _onlyHeld,
          active: _onlyHeld,
          onSelected: (value) => setState(() {
            _onlyHeld = value;
            _resetMapPage();
          }),
        );
        final sort = CntFilterMenu<bool>(
          tooltip: 'Ordenar pagamentos',
          compact: compact,
          icon: compact ? null : LucideIcons.arrowDown,
          options: {
            false: 'Maior renda',
            true: width < 320 ? 'Frequência' : 'Mais frequentes',
          },
          selected: _frequencyFirst,
          active: _frequencyFirst,
          onSelected: (value) => setState(() {
            _frequencyFirst = value;
            _resetMapPage();
          }),
        );
        final colors = CntSegmentedTabs<_HeatmapScale>(
          expand: compact,
          selected: _heatmapScale,
          onChanged: (value) => setState(() => _heatmapScale = value),
          items: const [
            (id: _HeatmapScale.global, label: 'Escala Global'),
            (id: _HeatmapScale.row, label: 'Por Ativo'),
          ],
        );
        if (width >= 930 || (masked && !compact)) {
          return Row(
            spacing: 12,
            children: [
              Expanded(child: search),
              positions,
              if (!masked) ...[sort, colors],
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            search,
            if (compact && width >= 255 && !masked) ...[
              Row(
                spacing: 8,
                children: [
                  Expanded(child: positions),
                  Expanded(child: sort),
                ],
              ),
              colors,
            ] else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  positions,
                  if (!masked) ...[sort, colors],
                ],
              ),
          ],
        );
      },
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

    final report = IncomeByPosition(
      summary: summary,
      assets: assets,
      year: _year,
      query: _mapSearch.text,
      onlyHeld: _onlyHeld,
      frequencyFirst: _frequencyFirst && !isMasked,
    );
    final allRows = report.rows;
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (summary != null &&
            !isMasked &&
            (assets.isNotEmpty || summary.mapRows.isNotEmpty)) ...[
          PositionIncomeSummary(
            report: report,
            year: _year,
            complete: complete == true,
            filtered: _onlyHeld || _mapSearch.text.trim().isNotEmpty,
          ),
          _sectionBreak(context),
        ],
        _mapControls(context, masked: isMasked),
        const SizedBox(height: 20),
        if (summary == null)
          CntAreaSkeleton.custom(
            label: 'Carregando mapa de recebimentos',
            child: const Column(
              spacing: 8,
              children: [
                CntBone(1, 44),
                CntBone(1, 44),
                CntBone(1, 44),
                CntBone(1, 44),
              ],
            ),
          )
        else if (rows.isEmpty)
          Text(
            _mapSearch.text.isEmpty
                ? 'Não há dados suficientes para confirmar os recebimentos deste ano.'
                : 'Nenhum ativo encontrado.',
            style: t.label,
          )
        else ...[
          IncomeHeatmap(
            summary: summary,
            report: report,
            rows: rows,
            classes: {
              for (final p in summary.topPayers) p.ticker: p.assetClass,
              for (final a in assets) a.ticker.toUpperCase(): a.assetClass,
            },
            byAsset: _heatmapScale == _HeatmapScale.row,
            masked: isMasked,
            complete: complete == true,
            onOpen: (row, i, income) => _openHeatmapCellAudit(
              context,
              ticker: row.ticker,
              asset: assetByTicker[row.ticker],
              monthIdx: i,
              amountBrl: row.monthlyValues[i],
              annualTotalBrl: row.annualTotalBrl,
              income: income,
              complete: complete,
            ),
          ),
          const SizedBox(height: 12),
          if (usePager && totalPages > 0)
            CntPager(
              page: safePage,
              totalPages: totalPages,
              totalItems: allRows.length,
              pageSize: pageSize,
              onPageSizeChanged: (size) {
                context.read<PageSizeCubit?>()?.setPageSize(size);
                setState(_resetMapPage);
              },
              onPageChanged: (page) => setState(() => _heatmapPage = page),
            )
          else if (rows.length < allRows.length)
            TextButton(
              onPressed: () => setState(() => _heatmapLots++),
              child: const Text('Carregar mais'),
            ),
          const SizedBox(height: 14),
          if (isMasked)
            Text(
              'Modo privacidade ativo. Valores e intensidade das cores estão ocultos.',
              style: t.micro,
            )
          else ...[
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Text('Menor', style: t.micro),
                    for (final color in c.heatLevels.skip(1))
                      Container(
                        width: 17,
                        height: 12,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    Text('Maior', style: t.micro),
                  ],
                ),
                Text(
                  _heatmapScale == _HeatmapScale.global
                      ? 'A cor compara todos os ativos da seleção.'
                      : 'A cor compara os meses de cada ativo.',
                  style: t.micro,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Valores em reais, arredondados. Selecione um mês para ver os lançamentos. Prev. indica previsão e * indica previsão além do recebido. O traço indica um mês sem lançamentos. N/D indica cobertura incompleta ou não confirmada.',
              style: t.micro,
            ),
          ],
        ],
      ],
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
              _openLedger(monthIndex: monthIdx, ticker: ticker);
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
    this.icon,
    this.featured = false,
  });

  final String topLeft;
  final Widget? topRight;
  final Widget? mainWidget;
  final Widget? bottomWidget;
  final bool compact;
  final IconData? icon;
  final bool featured;

  @override
  Widget build(BuildContext context) => CntMetric(
    loadingArea: SkeletonArea.ledger,
    label: topLeft,
    icon: icon,
    tone: featured ? CntCardTone.featured : CntCardTone.standard,
    value: mainWidget,
    caption: Wrap(
      spacing: compact ? 6 : 10,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [?topRight, ?bottomWidget],
    ),
  );
}

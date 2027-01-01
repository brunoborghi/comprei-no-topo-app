import 'package:comprei_no_topo_app/core/navigation/cnt_insight_signals.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';

import '../bloc/ledger_bloc.dart';

import 'dart:math' as math;

import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';

import '../../domain/entities/ledger.dart';
import '../../domain/services/dividend_ledger_service.dart';

import '../dividends_surfaces.dart';
import '../models/dividends_opening.dart';
import 'ledger_panel.dart';
import '../widgets/payment_reconciliation_card.dart';
import '../widgets/stock_income_card.dart';
import '../widgets/dividend_payers_card.dart';
import '../widgets/income_heatmap.dart';
import '../widgets/monthly_income_summary.dart';
import '../widgets/position_income_summary.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_route.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';

import '../widgets/statement_widgets.dart';

import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/income_by_position.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'dividends_ledger_page_layout.dart';
part 'dividends_ledger_page_navigation.dart';
part 'dividends_ledger_page_income.dart';
part 'dividends_ledger_page_details.dart';
part 'dividends_ledger_page_statement.dart';
part 'dividends_ledger_page_heatmap.dart';

enum _DividendsSubTab { analise, extrato, mapa }

enum _YoyChartMode { anual, mensal }

enum _HeatmapScale { global, row }

/// Separate shell branches share the reconciled ledger and detail widgets.
class DividendsLedgerPage extends StatelessWidget {
  const DividendsLedgerPage({
    super.key,
    this.initialMonth,
    this.history = ScreenFactory.ledgerFactory,
    this.initialSearch,
    this.openLedger = false,
    this.openReceivables = false,
    this.initialTicker,
    this.showMap = false,
    this.nextStep,
    this.today,
  });
  final LedgerBloc Function()? Function() history;
  final String? initialTicker;
  final bool showMap;
  final bool openLedger;

  /// O endereço pede a seção A receber do Extrato (`?tab=a-receber`).
  final bool openReceivables;

  final String? initialMonth;
  final String? initialSearch;

  /// Abaixo dos indicadores da análise. Traz o próprio respiro acima e, sem o
  /// que mostrar, não ocupa altura.
  final Widget? nextStep;

  /// A data de referência. Nula, a do aparelho. O catálogo a fixa, para as
  /// imagens não mudarem com o dia.
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final session = context.select<PortfolioFeed, (String, bool)>(
      (feed) => (feed.state.ownerId, feed.state.isAuthenticated),
    );
    DividendPortfolioChanged changed(PortfolioView state) =>
        DividendPortfolioChanged(
          state.snapshot,
          ownerId: state.ownerId,
          authenticated: state.isAuthenticated,
          unavailable: state.unavailable,
          asOf: today,
        );
    return BlocProvider<DividendsLedgerBloc>(
      key: ValueKey(session),
      create: (context) =>
          ScreenFactory.dividendsLedgerBloc()
            ..add(changed(context.read<PortfolioFeed>().state)),
      child: BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (prev, curr) =>
            prev.snapshot != curr.snapshot ||
            prev.unavailable != curr.unavailable,
        listener: (context, state) {
          if ((state.ownerId, state.isAuthenticated) == session) {
            context.read<DividendsLedgerBloc>().add(changed(state));
          }
        },
        child: _DividendsLedgerView(
          createLedger: history(),
          initialTicker: initialTicker,
          showMap: showMap,
          initialMonth: initialMonth,
          initialSearch: initialSearch,
          openLedger: openLedger,
          openReceivables: openReceivables,
          nextStep: nextStep,
          today: today,
        ),
      ),
    );
  }
}

class _DividendsLedgerView extends StatefulWidget {
  final LedgerBloc Function()? createLedger;
  const _DividendsLedgerView({
    required this.createLedger,
    this.initialMonth,
    this.initialSearch,
    required this.openLedger,
    required this.openReceivables,
    this.initialTicker,
    required this.showMap,
    this.nextStep,
    this.today,
  });
  final DateTime? today;
  final Widget? nextStep;
  final String? initialTicker;
  final bool showMap;
  final bool openLedger, openReceivables;

  final String? initialMonth;
  final String? initialSearch;

  @override
  State<_DividendsLedgerView> createState() => _DividendsLedgerViewState();
}

class _DividendsLedgerViewState extends State<_DividendsLedgerView> {
  void _updateView(VoidCallback update) {
    if (mounted) setState(update);
  }

  /// `mai/2026`.
  String _period(int month) => CntFormat.month(DateTime(_year, month + 1));

  final _scroll = ScrollController();
  void _top() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  final _classesKey = GlobalKey(), _receivablesKey = GlobalKey();

  /// Trocar de aba troca o andaime. As abas são as mesmas e guardam o foco.
  final _tabsKey = GlobalKey();

  /// O endereço pediu a seção A receber, e o extrato ainda não a mostrou.
  late bool _receivablesPending = widget.openReceivables;

  /// O filtro em que a seção A receber foi pedida: nele, ela vem aberta.
  String? _receivablesFilter;

  /// Quantas vezes ela foi pedida: recolhida, o caminho a abre de novo.
  int _receivablesAsked = 0;

  /// Mostra [block] e rola até ele, mesmo oculto na organização da pessoa.
  Future<void> _revealBlock(String surface, String block, GlobalKey section) {
    context.read<ArrangeHub?>()?.want(surface, block);
    return _reveal(section);
  }

  /// Rola até [section]. A lista só monta o que está perto da tela: o que está
  /// longe é alcançado uma tela por vez.
  Future<void> _reveal(GlobalKey section) async {
    final frames = WidgetsBinding.instance;
    await frames.endOfFrame;
    while (mounted && section.currentContext == null) {
      if (!_scroll.hasClients) return;
      final at = _scroll.position;
      if (at.pixels >= at.maxScrollExtent) return;
      at.jumpTo(math.min(at.pixels + at.viewportDimension, at.maxScrollExtent));
      await frames.endOfFrame;
    }
    final target = section.currentContext;
    if (target == null || !target.mounted) return;
    await Scrollable.ensureVisible(
      target,
      duration: CntMotion.of(target).base,
      curve: CntMotion.standard,
    );
  }

  /// Tira o pedido do endereço, sem entrada no histórico: assim o mesmo caminho
  /// vale de novo, e voltar ao Extrato pelo menu não rola a tela.
  void _clearReceivablesAddress() {
    final router = GoRouter.maybeOf(context);
    if (router == null || !widget.openReceivables) return;
    final uri = router.state.uri;
    if (uri.path != AppDestination.extrato.path) return;
    final rest = {...uri.queryParameters}..remove('tab');
    Router.neglect(
      context,
      () => router.go(
        Uri(
          path: uri.path,
          queryParameters: rest.isEmpty ? null : rest,
        ).toString(),
      ),
    );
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
    context.read<DividendsLedgerBloc>()
      ..add(const DividendGroupChanged(null))
      ..add(const DividendSearchChanged(''));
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
      GoRouter.maybeOf(context)?.go(incomeTabPath(_DividendsSubTab.mapa.name));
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
        : _addressTab == _DividendsSubTab.analise.name
        ? _DividendsSubTab.analise
        : _firstTab;
    _applyInitialMonth(widget.initialMonth);
    context.read<DividendsLedgerBloc>().add(
      DividendYearsChanged(_year, _compareYear),
    );
    if (widget.openLedger && _selectedMonthIdx != null) {
      _incomeTicker = widget.initialTicker?.toUpperCase();
    }
    // Search includes purchases and sales. A payer filter only covers income.
    if (widget.openLedger && widget.initialSearch != null) {
      _searchCtrl.text = widget.initialSearch!.trim();
      context.read<DividendsLedgerBloc>()
        ..add(const DividendGroupChanged(null))
        ..add(DividendSearchChanged(_searchCtrl.text));
    }
  }

  /// A aba que o endereço nomeia. Nula, vale a primeira da ordem da pessoa.
  String? _addressTab;

  /// Com outra tela à vista, o endereço não é desta: vale o último.
  String? _readAddressTab() {
    final uri = GoRouter.maybeOf(context)?.state.uri;
    return uri?.path == AppDestination.proventos.path
        ? uri!.queryParameters['tab']
        : _addressTab;
  }

  /// A primeira aba na ordem da pessoa, lida fora da montagem.
  _DividendsSubTab get _firstTab {
    final form = CntLayoutForm.forWidth(MediaQuery.sizeOf(context).width);
    final order = context.arrangeOrigin(incomeTabs, form).values.single.base;
    return _DividendsSubTab.values.byName(order.order.first);
  }

  _DividendsSubTab _subTab = _DividendsSubTab.analise;
  bool _placed = false;
  _YoyChartMode _yoyMode = _YoyChartMode.anual;
  late final _today = widget.today ?? DateTime.now();
  late int _year = _today.year;
  late int _compareYear = _today.year - 1;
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
    final bloc = context.read<DividendsLedgerBloc>();
    final years =
        <int>{
            ...?bloc.state.summary?.availableYears,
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
      bloc.add(DividendYearsChanged(_year, _compareYear));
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_placed) return;
    _placed = true;
    _addressTab = _readAddressTab();
    _applyDestination();
  }

  @override
  void didUpdateWidget(covariant _DividendsLedgerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.openReceivables && !oldWidget.openReceivables) {
      _receivablesPending = true;
      // Um filtro deixado na tela poderia esconder a seção.
      if (widget.initialSearch == null) {
        _searchCtrl.clear();
        context.read<DividendsLedgerBloc>()
          ..add(const DividendGroupChanged(null))
          ..add(const DividendSearchChanged(''));
      }
    }
    final addressTab = _readAddressTab();
    final newTab = !widget.openLedger && addressTab != _addressTab;
    _addressTab = addressTab;
    if (newTab ||
        widget.openLedger != oldWidget.openLedger ||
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
        final bloc = context.read<DividendsLedgerBloc>();
        if (newPeriod || focusMonth) bloc.add(const DividendGroupChanged(null));
        bloc.add(const DividendSearchChanged(''));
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
  Widget build(BuildContext context) => _content(context);
}

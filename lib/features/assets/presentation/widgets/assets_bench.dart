import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_sparkline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_data_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lens_switch.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/bench_positions.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/position_insights.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/assets_surfaces.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bench_choice.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/position_fundamentals_cubit.dart';
import 'asset_perspectives.dart';
import 'bench_column_cells.dart';
import 'quick_composer_sheet.dart';
import 'security_raiox_pane.dart';

/// Liga e desliga a tabela. Só aparece no computador.
class BenchToggle extends StatelessWidget {
  const BenchToggle({super.key});

  /// A tabela existe nesta largura e está ligada.
  static bool openOf(BuildContext context) =>
      fits(context) &&
      context.select<BenchCubit?, bool>((c) => c?.state.enabled ?? false);

  static bool fits(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= CntBreakpoint.desktop.min &&
      context.read<BenchCubit?>() != null;

  @override
  Widget build(BuildContext context) {
    if (!fits(context)) return const SizedBox.shrink();
    final open = openOf(context);
    return CntIconButton(
      icon: LucideIcons.table2,
      tooltip: open ? 'Fechar a tabela' : 'Abrir a tabela',
      selected: open,
      onPressed: () => context.read<BenchCubit>().setEnabled(!open),
    );
  }
}

enum _BenchKey { register, market, filter, columns, lens, help }

class _KeyIntent extends Intent {
  const _KeyIntent(this.key);
  final _BenchKey key;
}

class _LeaveIntent extends Intent {
  const _LeaveIntent();
}

const _shortcuts = <ShortcutActivator, Intent>{
  SingleActivator(LogicalKeyboardKey.keyR): _KeyIntent(_BenchKey.register),
  SingleActivator(LogicalKeyboardKey.keyG): _KeyIntent(_BenchKey.market),
  SingleActivator(LogicalKeyboardKey.keyC): _KeyIntent(_BenchKey.columns),
  SingleActivator(LogicalKeyboardKey.keyL): _KeyIntent(_BenchKey.lens),
  // Pelo caractere: a tecla muda de lugar entre os teclados.
  CharacterActivator('/', includeRepeats: false): _KeyIntent(_BenchKey.filter),
  CharacterActivator('?', includeRepeats: false): _KeyIntent(_BenchKey.help),
  SingleActivator(LogicalKeyboardKey.escape): _LeaveIntent(),
};

const _help = [
  (['↑', '↓', 'J', 'K'], 'Mudar de linha'),
  (['Enter'], 'Abrir o Raio-X'),
  (['R'], 'Registrar movimentação'),
  (['G'], 'Ver no Mercado'),
  (['/'], 'Filtrar'),
  (['C'], 'Escolher colunas'),
  (['L'], 'Trocar de visão'),
  (['Esc'], 'Fechar o painel ou limpar o filtro'),
];

/// O modo de trabalho de Meus ativos: tabela densa com as colunas da visão,
/// atalhos e, em telas largas, o Raio-X ao lado.
class AssetsBench extends StatefulWidget {
  const AssetsBench({
    super.key,
    required this.assets,
    required this.insights,
    required this.quotes,
    required this.report,
    required this.indicators,
    required this.onRetryIndicators,
    required this.masked,
    required this.hydrating,
    required this.loading,
    required this.filters,
    required this.searchFocus,
    required this.onClearFilter,
    required this.empty,
    required this.onOpen,
    required this.panel,
    required this.onClosePanel,
  });

  /// Largura da janela a partir da qual o Raio-X abre ao lado.
  static const panelMinWidth = 1440.0;

  /// Largura em que o filtro e os controles cabem na mesma linha.
  static const _toolbarRow = 800.0;

  /// Parte da altura da janela que os filtros abertos podem ocupar.
  static const _filtersShare = .4;

  /// Largura do balão de colunas, com duas caixas por linha.
  static const _pickerMax = 400.0;

  static bool panelFits(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= panelMinWidth;

  /// Já filtradas.
  final List<PortfolioAssetEntity> assets;
  final PositionInsights insights;
  final Map<String, LiveQuoteEntity> quotes;
  final ReturnReport? report;
  final PositionFundamentalsState indicators;
  final VoidCallback onRetryIndicators;
  final bool masked, loading;
  final Set<String> hydrating;
  final Widget filters, empty;
  final FocusNode searchFocus;

  /// Nulo sem busca nem filtro.
  final VoidCallback? onClearFilter;
  final ValueChanged<PortfolioAssetEntity> onOpen;

  /// O ativo aberto ao lado.
  final PortfolioAssetEntity? panel;
  final VoidCallback onClosePanel;

  @override
  State<AssetsBench> createState() => _AssetsBenchState();
}

class _AssetsBenchState extends State<AssetsBench> {
  final _active = ValueNotifier<String?>(null);
  final _grid = FocusNode(debugLabel: 'Bench');
  VoidCallback? _toggleColumns, _toggleHelp;
  bool _visible = true, _balloonByKey = false;

  BenchColumn? _order = BenchColumn.balance;
  bool _descending = true;
  late BenchReport _report = BenchReport(widget.report, widget.assets);
  late List<BenchRow> _rows = _read();
  late Map<BenchColumn, BenchTotal?> _totals = _sum();

  List<BenchRow> _read() => orderBench(
    [
      for (final asset in widget.assets)
        BenchRow(
          asset,
          widget.insights,
          _report,
          indicators: widget.indicators.byTicker[asset.ticker.toUpperCase()],
        ),
    ],
    _order,
    descending: _descending,
  );

  Map<BenchColumn, BenchTotal?> _sum() => {
    for (final column in BenchColumn.values) column: benchTotal(_rows, column),
  };

  @override
  void didUpdateWidget(AssetsBench old) {
    super.didUpdateWidget(old);
    if (!_report.covers(widget.report, widget.assets)) {
      _report = BenchReport(widget.report, widget.assets);
    } else if (identical(old.quotes, widget.quotes) &&
        identical(old.indicators.byTicker, widget.indicators.byTicker) &&
        listEquals(old.assets, widget.assets)) {
      return;
    }
    _rows = _read();
    _totals = _sum();
  }

  @override
  void dispose() {
    _active.dispose();
    _grid.dispose();
    super.dispose();
  }

  void _sort(String? id) => setState(() {
    final next = id == null ? null : BenchColumn.values.byName(id);
    _descending = next == _order ? !_descending : next != null;
    _order = next;
    _rows = _read();
  });

  PortfolioAssetEntity? get _target =>
      _rows.where((row) => row.asset.id == _active.value).firstOrNull?.asset;

  Future<void> _register(PortfolioAssetEntity asset) async {
    _active.value = asset.id;
    await QuickComposerSheet.show(
      context,
      initialTicker: asset.ticker,
      initialAssetClass: asset.assetClass,
    );
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      _grid.requestFocus();
    }
  }

  void _press(_KeyIntent intent) {
    switch (intent.key) {
      case _BenchKey.register:
        if (_target case final asset?) _register(asset);
      case _BenchKey.market:
        if (_target case final asset?
            when asset.effectiveDisplayProfile.hasLiveChart) {
          context.go(
            '${AppDestination.mercado.path}'
            '?symbol=${Uri.encodeComponent(asset.ticker)}',
          );
        }
      case _BenchKey.filter:
        widget.searchFocus.requestFocus();
      case _BenchKey.columns:
        _balloonByKey = true;
        _toggleColumns?.call();
      case _BenchKey.lens:
        final lens = context.read<LensCubit?>();
        lens?.setLens(
          lens.state == CntLens.price ? CntLens.business : CntLens.price,
        );
      case _BenchKey.help:
        _balloonByKey = true;
        _toggleHelp?.call();
    }
  }

  /// Aberto por uma tecla, o balão devolve o foco à tabela ao fechar. Se a
  /// pessoa já foi a outro lugar, o foco fica onde está.
  void _balloonChanged(bool open) {
    if (open || !_balloonByKey) return;
    _balloonByKey = false;
    final left = FocusManager.instance.primaryFocus;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && FocusManager.instance.primaryFocus == left) {
        _grid.requestFocus();
      }
    });
  }

  /// A Tabela ou o Raio-X ao lado está no modo Organizar. Vale o da montagem: a
  /// tecla que sai do modo não faz mais nada.
  bool _organizing = false;

  void _closePanel() {
    widget.onClosePanel();
    _grid.requestFocus();
  }

  void _leave() {
    if (widget.panel != null) return _closePanel();
    widget.onClearFilter?.call();
    _grid.requestFocus();
  }

  bool get _canLeave =>
      _visible &&
      !_organizing &&
      (widget.panel != null || widget.onClearFilter != null || cntTyping());

  /// As colunas que a leitura da carteira preenche.
  static const _fromReading = {
    BenchColumn.priceEarnings,
    BenchColumn.priceBook,
    BenchColumn.yield,
    BenchColumn.returnOnEquity,
  };

  /// Desligados os fundamentos, a leitura não é pedida e estas colunas somem. O
  /// DY fica: a posição também o traz.
  static Set<BenchColumn> _offered(BuildContext context) {
    final fundamentals = context.settings.fundamentalsEnabled;
    return {
      for (final column in BenchColumn.values)
        if (fundamentals ||
            column == BenchColumn.yield ||
            !_fromReading.contains(column))
          column,
    };
  }

  /// Um indicador da carteira, com o lugar dele enquanto a primeira leitura não
  /// chega.
  bool get _measuring =>
      widget.indicators.waiting && widget.indicators.byTicker.isEmpty;

  Widget _indicator(Widget child) => _measuring
      ? const SizedBox(width: CntSpace.x8, child: CntBone(1, CntSpace.x3))
      : child;

  static String _percent(double value, {int decimals = 2}) =>
      CntFormat.percent(value, decimals: decimals);

  CntGridColumn<BenchRow> _column(BenchColumn column) {
    final masked = widget.masked;
    final measuring = _measuring && _fromReading.contains(column);
    final total = measuring ? null : _totals[column];
    Widget text(String Function(double value) show, BenchRow row) =>
        switch (row.value(column)) {
          null => const CntGridMissing(),
          final value => Text(show(value)),
        };
    String said(String Function(double value) show, BenchRow row) =>
        switch (row.value(column)) {
          null => 'sem dado',
          final value => show(value),
        };
    CntGridColumn<BenchRow> build({
      required double width,
      required Widget Function(BuildContext, BenchRow) cell,
      required String Function(BenchRow) spoken,
      String help = '',
      bool bar = false,
      Widget? foot,
    }) => CntGridColumn(
      id: column.name,
      label: column.label,
      group: column.group.label,
      help: help,
      width: width,
      cell: cell,
      spoken: spoken,
      bar: bar && !measuring ? (row) => row.value(column) : null,
      total: foot,
    );
    CntGridColumn<BenchRow> money({
      String help = '',
      bool tone = false,
      double width = 124,
      CntCurrency Function(BenchRow row)? currency,
      bool public = false,
    }) {
      CntCurrency of(BenchRow row) => currency?.call(row) ?? CntCurrency.brl;
      return build(
        width: width,
        help: help,
        cell: (_, row) => CntGridMoney(
          row.value(column),
          currency: of(row),
          masked: masked && !public,
          tone: tone,
        ),
        spoken: (row) => CntGridMoney.spoken(
          row.value(column),
          currency: of(row),
          masked: masked && !public,
        ),
        foot: total == null
            ? null
            : CntGridMoney(total.value, masked: masked, tone: tone),
      );
    }

    CntGridColumn<BenchRow> delta({String help = '', double width = 104}) =>
        build(
          width: width,
          help: help,
          cell: (context, row) => CntDelta(
            row.value(column),
            variant: CntDeltaVariant.inline,
            style: DefaultTextStyle.of(context).style,
          ),
          spoken: (row) => said(
            (value) => CntFormat.percent(value, showPlusSign: true),
            row,
          ),
          foot: total == null
              ? null
              : _average(
                  total,
                  CntDelta(
                    total.value,
                    variant: CntDeltaVariant.inline,
                    style: context.cntText.bodyStrong,
                  ),
                  exact: column == BenchColumn.variation,
                ),
        );
    CntGridColumn<BenchRow> rate({
      String help = '',
      double width = 104,
      int decimals = 2,
      bool bar = false,
    }) => build(
      width: width,
      help: help,
      bar: bar,
      cell: (_, row) {
        final cell = text((value) => _percent(value, decimals: decimals), row);
        return _fromReading.contains(column) ? _indicator(cell) : cell;
      },
      spoken: (row) =>
          said((value) => _percent(value, decimals: decimals), row),
      foot: total == null
          ? null
          : _average(
              total,
              Text(_percent(total.value, decimals: decimals)),
              exact: column == BenchColumn.weight,
            ),
    );
    CntGridColumn<BenchRow> multiple(CntTerm term, double width, int decimals) {
      String show(double value) =>
          CntFormat.multiple(value, decimals: decimals);
      return build(
        width: width,
        help: term.help,
        cell: (_, row) => _indicator(text(show, row)),
        spoken: (row) => said(show, row),
      );
    }

    CntCurrency listed(String code) =>
        code == 'USD' ? CntCurrency.usd : CntCurrency.brl;
    String below(double value) {
      final text = _percent(value, decimals: 1);
      return value > -.05 ? 'No topo' : text;
    }

    return switch (column) {
      BenchColumn.quote => build(
        width: 108,
        help: 'Última cotação de mercado',
        cell: (_, row) =>
            row.quote == null &&
                widget.hydrating.contains(row.asset.ticker.toUpperCase())
            ? const SizedBox(
                width: CntSpace.x12,
                child: CntBone(1, CntSpace.x3),
              )
            : CntGridMoney(row.quote, currency: listed(row.quoteCurrency)),
        spoken: (row) =>
            CntGridMoney.spoken(row.quote, currency: listed(row.quoteCurrency)),
      ),
      BenchColumn.session => delta(
        width: 88,
        help: 'Variação sobre o fechamento anterior',
      ),
      BenchColumn.trend => build(
        width: 80,
        help: 'Últimos fechamentos, até cinco pregões',
        cell: (_, row) => CntSparkline.hasData(row.history)
            ? CntSparkline(values: row.history)
            : const CntGridMissing(),
        spoken: (row) =>
            said((value) => CntFormat.percent(value, showPlusSign: true), row),
      ),
      BenchColumn.average => money(
        help: 'Quanto você pagou em média por unidade',
        width: 116,
        currency: (row) => listed(row.asset.currency.code),
      ),
      BenchColumn.quantity => build(
        width: 104,
        cell: (_, row) => masked && row.value(column) != null
            ? Builder(
                builder: (context) => Text.rich(
                  maskedSpan('•', DefaultTextStyle.of(context).style),
                ),
              )
            : text(CntFormat.quantity, row),
        spoken: (row) => masked && row.value(column) != null
            ? maskedValueLabel
            : said(CntFormat.quantity, row),
      ),
      BenchColumn.cost => money(help: 'Quanto você pagou pela posição'),
      BenchColumn.result => money(
        tone: true,
        help: 'Resultado em aberto sobre o custo',
      ),
      BenchColumn.variation => delta(
        width: 116,
        help: CntTerm.resultadoSobreCusto.help,
      ),
      BenchColumn.profitability => delta(
        width: 116,
        help: CntTerm.rentabilidade.help,
      ),
      BenchColumn.summit => build(
        width: 88,
        help: 'Quanto o saldo está abaixo do maior fechamento mensal',
        cell: (_, row) => text(below, row),
        spoken: (row) => said(below, row),
      ),
      BenchColumn.volatility => build(
        width: 96,
        help: CntTerm.oscilacao.help,
        cell: (_, row) => text(
          (value) =>
              '${row.estimatedVolatility ? 'est. ' : ''}'
              '${_percent(value, decimals: 1)}',
          row,
        ),
        spoken: (row) => said(
          (value) =>
              '${_percent(value, decimals: 1)}'
              '${row.estimatedVolatility ? ', estimada' : ''}',
          row,
        ),
      ),
      BenchColumn.yield => rate(bar: true, help: CntTerm.rendimento12m.help),
      BenchColumn.priceEarnings => multiple(CntTerm.precoLucro, 64, 1),
      BenchColumn.priceBook => multiple(CntTerm.precoPatrimonio, 68, 2),
      BenchColumn.returnOnEquity => rate(
        width: 68,
        decimals: 1,
        help: CntTerm.retornoPatrimonio.help,
      ),
      BenchColumn.costYield => rate(
        bar: true,
        help: CntTerm.rendimentoSobreCusto.help,
      ),
      BenchColumn.income => money(
        help: 'Proventos recebidos até hoje',
        width: 116,
      ),
      BenchColumn.weight => rate(
        bar: true,
        width: 80,
        decimals: 1,
        help: 'Parte da carteira',
      ),
      BenchColumn.balance => build(
        width: 132,
        help: 'Valor atual da posição',
        cell: (context, row) => row.asset.lacksValuation
            ? Text(
                'Sem preço',
                style: TextStyle(color: context.cnt.textSecondary),
              )
            : CntGridMoney(row.value(column), masked: masked),
        spoken: (row) => row.asset.lacksValuation
            ? 'sem preço'
            : CntGridMoney.spoken(row.value(column), masked: masked),
        foot: total == null ? null : CntGridMoney(total.value, masked: masked),
      ),
    };
  }

  /// Média com a base dela no tooltip.
  Widget _average(BenchTotal total, Widget child, {bool exact = false}) =>
      CntTooltip(
        message:
            '${exact ? 'Sobre' : 'Média ponderada pelo saldo de'} '
            '${CntFormat.plural(total.counted, 'posição', 'posições')}',
        child: child,
      );

  Widget _identity(BuildContext context, BenchRow row) {
    final asset = row.asset;
    final c = context.cnt, base = DefaultTextStyle.of(context).style;
    final gap = asset.hasPricingGap;
    return Row(
      spacing: CntSpace.x2,
      children: [
        CntAssetLogo(
          ticker: asset.ticker,
          brandCode: asset.brandCode,
          accentColor: c.assetClassColor(asset.assetClass.label),
          size: CntSize.logoXs,
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: asset.ticker,
                  style: context.cntText.labelStrong,
                ),
                TextSpan(
                  text: '  ${_about(asset)}',
                  style: base.copyWith(
                    color: gap ? c.warning : c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// O aviso de preço vem antes do nome: é o que explica o travessão.
  String _about(PortfolioAssetEntity asset) {
    final note = asset.pricingNote(widget.insights.quotesDay);
    final name = asset.name.trim();
    final known =
        name.isNotEmpty && name.toUpperCase() != asset.ticker.toUpperCase();
    return [
      if (asset.hasPricingGap) ?note,
      known ? name : asset.assetClass.label,
      if (!asset.hasPricingGap) ?note,
    ].join(' · ');
  }

  Widget _toolbar(BuildContext context, CntLens lens) {
    final columns = CntPopover(
      builder: (context, node, toggle, open) {
        _toggleColumns = toggle;
        return CntButton.secondary(
          label: 'Colunas',
          icon: LucideIcons.columns3,
          trailingIcon: open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
          selected: open,
          focusNode: node,
          onPressed: toggle,
        );
      },
      maxWidth: AssetsBench._pickerMax,
      onOpenChanged: _balloonChanged,
      content: (_) => _ColumnPicker(lens),
    );
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CntSpace.x3,
      children: [columns, const CntLensSwitch(), const BenchToggle()],
    );
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth <
              MediaQuery.textScalerOf(context).scale(AssetsBench._toolbarRow)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x2,
              children: [
                widget.filters,
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: controls,
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x3,
              children: [
                Expanded(child: widget.filters),
                controls,
              ],
            ),
    );
  }

  /// No modo Organizar, os nomes das colunas com alça e menu, em cima da tabela.
  /// Ficam numa faixa própria: a coluna mais estreita não tem lugar para os
  /// dois, e as que não cabem na tela também mudam de ordem.
  Widget _headings(
    BuildContext context,
    CntLens lens,
    ScreenLayout order,
    List<BenchColumn> columns,
  ) => Flexible(
    flex: 0,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight:
            MediaQuery.sizeOf(context).height * AssetsBench._filtersShare,
      ),
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(
          CntSpace.x4,
          0,
          CntSpace.x4,
          CntSpace.x3,
        ),
        child: BenchColumnCells(
          lens: lens,
          layout: order,
          columns: columns,
          onChanged: (next) => context.arrange(
            BenchLayout.surface,
            BenchLayout.close(lens, next),
          ),
          builder: (cells) => Wrap(
            spacing: CntSpace.x2,
            runSpacing: CntSpace.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                label: 'Ativo, coluna fixa',
                excludeSemantics: true,
                child: const CntBadge('Ativo', icon: LucideIcons.pin),
              ),
              ...cells,
            ],
          ),
        ),
      ),
    ),
  );

  Widget _hints(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      CntSpace.x4,
      CntSpace.x1,
      CntSpace.x2,
      CntSpace.x1,
    ),
    child: Row(
      children: [
        const Expanded(
          // Sem largura, somem as últimas: todas estão no balão.
          child: SizedBox(
            height: CntSpace.x6,
            child: ClipRect(
              child: Wrap(
                spacing: CntSpace.x4,
                runSpacing: CntSpace.x6,
                children: [
                  CntKbdHint(['↑', '↓'], 'linha'),
                  CntKbdHint(['Enter'], 'Raio-X'),
                  CntKbdHint(['R'], 'registrar'),
                  CntKbdHint(['G'], 'mercado'),
                  CntKbdHint(['/'], 'filtrar'),
                  CntKbdHint(['C'], 'colunas'),
                  CntKbdHint(['L'], 'visão'),
                  CntKbdHint(['Esc'], 'fechar'),
                ],
              ),
            ),
          ),
        ),
        CntPopover(
          announce: true,
          builder: (context, node, toggle, open) {
            _toggleHelp = toggle;
            // Com texto, e não só o ícone: a dica do ícone, aberta pelo foco,
            // ficaria com o primeiro Esc.
            return CntButton.quiet(
              label: 'Atalhos',
              icon: LucideIcons.keyboard,
              size: CntControlSize.sm,
              selected: open,
              focusNode: node,
              onPressed: toggle,
            );
          },
          onOpenChanged: _balloonChanged,
          content: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x2,
            children: [
              Text('Atalhos da tabela', style: context.cntText.sectionTitle),
              for (final (keys, action) in _help)
                MergeSemantics(
                  child: Row(
                    spacing: CntSpace.x4,
                    children: [
                      Expanded(
                        child: Text(action, style: context.cntText.body),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: CntSpace.x1,
                        children: [for (final key in keys) CntKbd(key)],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _panel(BuildContext context, PortfolioAssetEntity asset) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: 'Raio-X de ${asset.ticker}',
    child: CntArrangeInert(
      child: FocusTraversalGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x2,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Raio-X', style: context.cntText.sectionTitle),
                  ),
                ),
                CntIconButton(
                  icon: CntIcons.close,
                  tooltip: 'Fechar painel',
                  size: CntControlSize.sm,
                  tight: true,
                  onPressed: _closePanel,
                ),
              ],
            ),
            Expanded(
              child: SecurityRaioXPane(
                key: ValueKey(asset.id),
                asset: asset,
                marketOnly: asset.ownerId == 'explore',
                embedInDrawer: true,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    _visible = TickerMode.valuesOf(context).enabled;
    final lens =
        context.select<LensCubit?, CntLens?>((cubit) => cubit?.state) ??
        CntLens.business;
    _organizing = context.select<ArrangeHub?, bool>(
      (hub) => hub?.state.active ?? false,
    );
    final arranging = context.arranging;
    final order = BenchChoice.of(context, lens);
    final columns = BenchLayout.columns(order, _offered(context));
    final panel = AssetsBench.panelFits(context) ? widget.panel : null;
    final table = AssetSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Os filtros abertos rolam, para a tabela não sumir.
          Flexible(
            flex: 0,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight:
                    MediaQuery.sizeOf(context).height *
                    AssetsBench._filtersShare,
              ),
              child: SingleChildScrollView(
                primary: false,
                padding: const EdgeInsets.symmetric(
                  horizontal: CntSpace.x4,
                  vertical: CntSpace.x3,
                ),
                child: CntArrangeInert(child: _toolbar(context, lens)),
              ),
            ),
          ),
          if (widget.indicators.failed && columns.any(_fromReading.contains))
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CntSpace.x4,
                0,
                CntSpace.x4,
                CntSpace.x3,
              ),
              child: CntLoadFailure(
                subject: 'os indicadores',
                size: CntStateSize.inline,
                onRetry: widget.onRetryIndicators,
              ),
            ),
          if (arranging) _headings(context, lens, order, columns),
          Expanded(
            child: CntArrangeInert(
              child: CntLensFade(
                lens: lens,
                child: CntDataGrid<BenchRow>(
                  label: 'Posições',
                  rows: _rows,
                  rowId: (row) => row.asset.id,
                  leadingLabel: 'Ativo',
                  leading: _identity,
                  leadingSpoken: (row) =>
                      '${row.asset.ticker}, ${_about(row.asset)}',
                  leadingTotal: Text(
                    CntFormat.plural(_rows.length, 'ativo', 'ativos'),
                  ),
                  columns: [for (final column in columns) _column(column)],
                  sortedBy: _order?.name,
                  descending: _descending,
                  onSort: _sort,
                  onOpen: (row) => widget.onOpen(row.asset),
                  active: _active,
                  focusNode: _grid,
                  autofocus: true,
                  selectedId: panel?.id,
                  loading: widget.loading,
                  empty: widget.empty,
                  onMore: () => _toggleColumns?.call(),
                  action: CntGridAction(
                    icon: LucideIcons.plus,
                    label: (row) =>
                        'Registrar movimentação · ${row.asset.ticker}',
                    onPressed: (row) => _register(row.asset),
                  ),
                ),
              ),
            ),
          ),
          const CntDivider(),
          CntArrangeInert(child: _hints(context)),
        ],
      ),
    );
    return Shortcuts(
      shortcuts: _shortcuts,
      child: Actions(
        actions: {
          _KeyIntent: CntKeyAction<_KeyIntent>(
            _press,
            when: () => _visible && !_organizing,
          ),
          _LeaveIntent: CntKeyAction<_LeaveIntent>(
            (_) => _leave(),
            letter: false,
            when: () => _canLeave,
          ),
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: table),
            _PanelSlot(child: panel == null ? null : _panel(context, panel)),
          ],
        ),
      ),
    );
  }
}

/// O lugar do Raio-X ao lado da tabela. A largura muda de uma vez, para a
/// tabela não se refazer a cada quadro: o painel desliza e esmaece dentro dela.
class _PanelSlot extends StatefulWidget {
  const _PanelSlot({required this.child});

  /// Nulo fecha. O último conteúdo fica até o fim da saída.
  final Widget? child;

  @override
  State<_PanelSlot> createState() => _PanelSlotState();
}

class _PanelSlotState extends State<_PanelSlot>
    with SingleTickerProviderStateMixin {
  Widget? _shown;
  late final AnimationController _open;
  late final _curve = CurvedAnimation(
    parent: _open,
    curve: CntMotion.enter,
    reverseCurve: CntMotion.exit.flipped,
  );
  late final _slide = Tween(
    begin: const Offset(CntSpace.x8 / CntSize.benchPanel, 0),
    end: Offset.zero,
  ).animate(_curve);

  @override
  void initState() {
    super.initState();
    _shown = widget.child;
    _open = AnimationController(vsync: this, value: _shown == null ? 0 : 1)
      ..addStatusListener((status) {
        if (status.isDismissed && widget.child == null && mounted) {
          setState(() => _shown = null);
        }
      });
  }

  @override
  void didUpdateWidget(_PanelSlot old) {
    super.didUpdateWidget(old);
    final child = widget.child;
    if (child != null) _shown = child;
    if ((child == null) == (old.child == null)) return;
    final motion = CntMotion.of(context);
    if (motion.base == Duration.zero) {
      _shown = child;
      _open.value = child == null ? 0 : 1;
    } else if (child == null) {
      _open
        ..reverseDuration = motion.base
        ..reverse();
    } else {
      _open
        ..duration = motion.slow
        ..forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown, leaving = widget.child == null;
    if (shown == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: CntSpace.x4),
      child: SizedBox(
        width: CntSize.benchPanel,
        // Quem sai só esmaece: não se toca, não se foca nem se lê.
        child: ExcludeFocus(
          excluding: leaving,
          child: ExcludeSemantics(
            excluding: leaving,
            child: IgnorePointer(
              ignoring: leaving,
              child: SlideTransition(
                position: _slide,
                child: FadeTransition(opacity: _curve, child: shown),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// As colunas da visão, com caixas de seleção e, com a conta, a ordem delas.
/// Cada mudança vale na hora.
class _ColumnPicker extends StatelessWidget {
  const _ColumnPicker(this.lens);
  final CntLens lens;

  @override
  Widget build(BuildContext context) {
    final order = BenchChoice.of(context, lens);
    final offered = _AssetsBenchState._offered(context);
    final ordered = BenchLayout.columns(order, offered);
    final shown = ordered.toSet();
    void save(ScreenLayout? next) => BenchChoice.save(context, lens, next);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Colunas da visão ${lens.label}',
          style: context.cntText.sectionTitle,
        ),
        for (final group in BenchGroup.values) ...[
          const SizedBox(height: CntSpace.x3),
          Text(group.label, style: context.cntText.overline),
          _pairs([
            for (final column in BenchColumn.values)
              if (column.group == group && offered.contains(column))
                CntCheckbox(
                  label: column.fullLabel,
                  value: shown.contains(column),
                  onChanged: (on) =>
                      save(BenchLayout.toggle(order, column, on: on)),
                ),
          ]),
        ],
        if (BenchChoice.ordered(context) && ordered.length > 1) ...[
          const SizedBox(height: CntSpace.x3),
          Text('Ordem na tabela', style: context.cntText.overline),
          const SizedBox(height: CntSpace.x2),
          BenchColumnList(layout: order, columns: ordered, onChanged: save),
        ],
        const SizedBox(height: CntSpace.x3),
        CntButton.quiet(
          label: 'Restaurar padrão',
          size: CntControlSize.sm,
          onPressed: order == BenchLayout.standard(lens)
              ? null
              : () => save(null),
        ),
      ],
    );
  }

  /// Duas por linha.
  Widget _pairs(List<Widget> items) => LayoutBuilder(
    builder: (context, box) => Wrap(
      children: [
        for (final item in items)
          SizedBox(width: box.maxWidth / 2, child: item),
      ],
    ),
  );
}

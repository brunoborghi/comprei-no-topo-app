import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_market_data.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

typedef Security = ScreenerSecurityEntity;

enum MarketColumn {
  ticker('Ativo', null),
  price('Preço', ScreenerMetric.price),
  pl('P/L', ScreenerMetric.pl, CntTerm.precoLucro),
  pvp('P/VP', ScreenerMetric.pvp, CntTerm.precoPatrimonio),
  dy('DY', ScreenerMetric.dy, CntTerm.rendimento12m),
  roe('ROE', ScreenerMetric.roe, CntTerm.retornoPatrimonio);

  const MarketColumn(this.label, this.metric, [this.term]);

  /// Explains the short name used in the table.
  final CntTerm? term;
  final String label;
  final ScreenerMetric? metric;

  int compare(Security a, Security b, bool ascending) {
    final key = metric;
    if (key == null) return (ascending ? 1 : -1) * a.ticker.compareTo(b.ticker);
    final x = a.metric(key), y = b.metric(key);
    if (x == null || y == null) {
      if (x == null && y == null) return a.ticker.compareTo(b.ticker);
      return x == null ? 1 : -1;
    }
    final order = x.compareTo(y);
    return order == 0
        ? a.ticker.compareTo(b.ticker)
        : (ascending ? order : -order);
  }

  /// O sentido de quando a coluna passa a ordenar.
  bool get startsAscending => this == ticker || this == pvp;

  Widget cell(Security asset, {bool mobile = false}) => ExploreValue(
    label: label,
    value: asset.metric(metric!),
    showLabel: mobile && this != price,
    unit: switch (this) {
      price =>
        asset.assetClass == AssetClass.stocksEua
            ? CntMarketUnit.usd
            : CntMarketUnit.brl,
      pl || pvp => CntMarketUnit.multiple,
      _ => CntMarketUnit.percent,
    },
    decimals: this == pvp || this == dy ? 2 : 1,
  );
}

/// Um dado de mercado. Sem valor, o travessão. [CntMarketValue] ainda escreve
/// "N/D": quando ele mudar, este sai.
class ExploreValue extends StatelessWidget {
  const ExploreValue({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    this.decimals = 2,
    this.showLabel = false,
  });

  final String label;
  final double? value;
  final CntMarketUnit unit;
  final int decimals;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    if (value?.isFinite ?? false) {
      return CntMarketValue(
        label: label,
        value: value,
        unit: unit,
        decimals: decimals,
        showLabel: showLabel,
      );
    }
    final t = context.cntText;
    return Semantics(
      label: '$label, indisponível',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: showLabel
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        spacing: CntSpace.x0_5,
        children: [
          if (showLabel) Text(label, style: t.caption),
          CntTooltip(
            message: 'Indicador indisponível',
            excludeFromSemantics: true,
            child: Text(
              CntFormat.missing,
              style: t.body.copyWith(color: context.cnt.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Coluna de número da lista. Sem [sort], ela não ordena.
class ExploreColumn {
  const ExploreColumn({
    required this.label,
    required this.cell,
    this.flex = 3,
    this.term,
    this.sort,
  });

  ExploreColumn.market(MarketColumn column, {this.flex = 3})
    : label = column.label,
      term = column.term,
      sort = column,
      cell = column.cell;

  final String label;
  final int flex;
  final CntTerm? term;
  final MarketColumn? sort;
  final Widget Function(Security asset, {bool mobile}) cell;
}

enum ExploreAction {
  details('Abrir Raio-X', LucideIcons.scanSearch),
  chart('Ver gráfico', LucideIcons.chartCandlestick),
  alert('Criar alerta', LucideIcons.bell),
  record('Registrar compra', LucideIcons.plus);

  const ExploreAction(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// One named action per asset. The others stay in a menu, also by name.
class ExploreAssetActions extends StatelessWidget {
  const ExploreAssetActions({
    super.key,
    required this.ticker,
    required this.compared,
    required this.onCompare,
    required this.others,
    this.alignment = WrapAlignment.end,
  });

  final String ticker;
  final bool compared;

  /// Null when the comparison is full.
  final VoidCallback? onCompare;
  final Map<ExploreAction, VoidCallback> others;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: alignment,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: CntSpace.x1,
    children: [
      CntTooltip(
        message: onCompare == null ? 'A comparação aceita até 4 ativos' : '',
        child: Semantics(
          selected: compared,
          child: CntButton.secondary(
            label: compared ? 'Remover' : 'Comparar',
            size: CntControlSize.sm,
            selected: compared,
            onPressed: onCompare,
          ),
        ),
      ),
      CntActionMenu<ExploreAction>(
        label: 'Mais ações de $ticker',
        actions: {for (final a in others.keys) a: a.label},
        icons: {for (final a in others.keys) a: a.icon},
        onSelected: (action) => others[action]!(),
      ),
    ],
  );
}

/// Logotipo, código e nome. Com [onOpen], leva ao Raio-X.
class ExploreAssetIdentity extends StatelessWidget {
  const ExploreAssetIdentity(this.asset, {super.key, this.about, this.onOpen});

  final Security asset;

  /// No lugar do nome e do setor.
  final String? about;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final cell = CntAssetCell(
      ticker: asset.ticker,
      name:
          about ??
          [
            if (asset.name != asset.ticker) asset.name,
            asset.sector,
          ].where((s) => s.isNotEmpty).join(' · '),
      accentColor: context.cnt.assetClassColor(asset.assetClass.label),
    );
    if (onOpen == null) return cell;
    return Semantics(
      button: true,
      hint: ExploreAction.details.label,
      child: CntPressable(
        onTap: onOpen,
        pressedScale: 1,
        borderRadius: CntRadius.controls,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: CntSize.touch),
          child: Align(alignment: Alignment.centerLeft, child: cell),
        ),
      ),
    );
  }
}

/// Ativos do catálogo: tabela a partir de [tableMinWidth] e registros abaixo
/// disso, com a mesma ordenação e as mesmas ações.
class ExploreAssetList extends StatelessWidget {
  const ExploreAssetList({
    super.key,
    required this.items,
    required this.columns,
    required this.sort,
    required this.ascending,
    required this.onSort,
    required this.filterKey,
    required this.compared,
    required this.onCompare,
    required this.actionsFor,
    required this.loadingLabel,
    this.tableMinWidth = 840,
    this.metricMinWidth = 67,
    this.loading = false,
    this.aboutFor,
    this.onOpen,
    this.onVisible,
  });

  final List<Security> items;

  /// Depois da coluna do ativo. No celular, a primeira vai à direita do nome.
  final List<ExploreColumn> columns;
  final MarketColumn sort;
  final bool ascending;
  final ValueChanged<MarketColumn> onSort;
  final String filterKey, loadingLabel;
  final List<String> compared;
  final ValueChanged<Security> onCompare;
  final Map<ExploreAction, VoidCallback> Function(Security asset) actionsFor;
  final double tableMinWidth, metricMinWidth;
  final bool loading;
  final String Function(Security asset)? aboutFor;
  final ValueChanged<Security>? onOpen;
  final ValueChanged<List<Security>>? onVisible;

  static const _actionsWidth = 188.0;
  static const _identityFlex = 5;

  /// A área de uma janela de 1440. Até aqui todas as colunas crescem. Depois, só
  /// a do nome: os números ficam juntos, à direita.
  static const _evenUpTo = 1440 - CntSize.sidebar - CntSpace.x8 * 2;

  /// Largura de uma parte das colunas de número, ou nulo para dividir a linha.
  double? _numberPart(double width, TextScaler scaler) {
    final even = scaler.scale(_evenUpTo);
    if (width <= even) return null;
    final parts = columns.fold(_identityFlex, (sum, c) => sum + c.flex);
    return (even - CntSpace.x3 - scaler.scale(_actionsWidth)) / parts;
  }

  static const _inset = EdgeInsets.symmetric(horizontal: CntSpace.x2);

  Widget _line(
    BuildContext context,
    double? part, {
    Security? asset,
    bool waiting = false,
  }) {
    Widget number(ExploreColumn column, Widget child) => part == null
        ? Expanded(flex: column.flex, child: child)
        : SizedBox(width: part * column.flex, child: child);
    return Row(
      children: [
        Expanded(
          flex: _identityFlex,
          child: waiting
              ? const Padding(padding: _inset, child: _WaitingIdentity())
              : asset == null
              ? _heading(context, null)
              : Padding(padding: _inset, child: _identity(asset)),
        ),
        for (final column in columns)
          number(
            column,
            waiting
                ? const Padding(
                    padding: _inset,
                    child: CntBone(.7, CntSpace.x4, end: true),
                  )
                : asset == null
                ? _heading(context, column)
                : Padding(padding: _inset, child: column.cell(asset)),
          ),
        const SizedBox(width: CntSpace.x3),
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(_actionsWidth),
          child: waiting
              ? const CntBone(.85, CntSize.controlSm)
              : asset == null
              ? Text(
                  'Ações',
                  textAlign: TextAlign.center,
                  style: CntTableHeader.style(context),
                )
              : _actions(asset, WrapAlignment.center),
        ),
      ],
    );
  }

  Widget _heading(BuildContext context, ExploreColumn? column) {
    final key = column == null ? MarketColumn.ticker : column.sort;
    final label = column?.label ?? MarketColumn.ticker.label;
    if (key == null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (column!.term case final term?) CntTermHelpButton(term),
          Flexible(
            child: Padding(
              padding: _inset,
              child: Text(
                label,
                textAlign: TextAlign.end,
                style: CntTableHeader.style(context),
              ),
            ),
          ),
        ],
      );
    }
    return CntSortHeading(
      inset: _inset.left,
      label: label,
      term: column?.term,
      active: key == sort,
      ascending: ascending,
      right: column != null,
      onPressed: () => onSort(key),
    );
  }

  Widget _identity(Security asset) => ExploreAssetIdentity(
    asset,
    about: aboutFor?.call(asset),
    onOpen: onOpen == null ? null : () => onOpen!(asset),
  );

  Widget _actions(Security asset, WrapAlignment alignment) {
    final added = compared.contains(asset.ticker);
    return ExploreAssetActions(
      ticker: asset.ticker,
      compared: added,
      alignment: alignment,
      onCompare: !added && compared.length >= 4 ? null : () => onCompare(asset),
      others: actionsFor(asset),
    );
  }

  Widget _record(Security asset) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x2,
    children: [
      CntRecord(title: _identity(asset), trailing: columns.first.cell(asset)),
      CntMetricGrid(
        minWidth: metricMinWidth,
        children: [
          for (final column in columns.skip(1))
            column.cell(asset, mobile: true),
        ],
      ),
      _actions(asset, WrapAlignment.end),
    ],
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = MediaQuery.textScalerOf(context);
      final wide =
          box.maxWidth >= tableMinWidth && scaler.scale(14) <= 16 ||
          box.maxWidth >= scaler.scale(tableMinWidth);
      final part = _numberPart(box.maxWidth, scaler);
      final terms = [for (final column in columns) ?column.term];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!wide)
            Wrap(
              spacing: CntSpace.x2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Ordenar por', style: context.cntText.label),
                CntFilterMenu<MarketColumn>(
                  tooltip: 'Ordenar ativos',
                  selected: sort,
                  options: {
                    MarketColumn.ticker: MarketColumn.ticker.label,
                    for (final column in columns) ?column.sort: column.label,
                  },
                  onSelected: (key) {
                    if (key != sort) onSort(key);
                  },
                ),
                CntIconButton(
                  tooltip: ascending
                      ? 'Crescente · inverter'
                      : 'Decrescente · inverter',
                  icon: ascending ? LucideIcons.arrowUp : LucideIcons.arrowDown,
                  onPressed: () => onSort(sort),
                ),
                CntIconButton(
                  tooltip: 'Entenda os indicadores',
                  icon: LucideIcons.circleQuestionMark,
                  onPressed: () =>
                      showCntTermsHelp(context, 'Indicadores', terms),
                ),
              ],
            ),
          CntPending(
            loading: loading && items.isEmpty,
            label: loadingLabel,
            area: SkeletonArea.explore,
            placeholder: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide) CntTableHeader(child: _line(context, part)),
                for (var i = 0; i < (wide ? 6 : 3); i++)
                  CntDataRow(
                    inset: wide ? 0 : CntSpace.x2,
                    child: wide
                        ? _line(context, part, waiting: true)
                        : _WaitingRecord(columns.length - 1),
                  ),
              ],
            ),
            child: CntPagedList<Security>(
              items: items,
              filterKey: '$filterKey|$sort|$ascending',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onVisibleItems: onVisible,
              header: wide ? CntTableHeader(child: _line(context, part)) : null,
              itemBuilder: (context, asset, _) => CntDataRow(
                key: ValueKey(asset.ticker),
                selected: compared.contains(asset.ticker),
                inset: wide ? 0 : CntSpace.x2,
                child: wide
                    ? _line(context, part, asset: asset)
                    : _record(asset),
              ),
            ),
          ),
          const SizedBox(height: CntSpace.x2),
          CntReadingWidth(
            child: Text(
              'Travessão: indicador indisponível. A ordenação considera só os ativos já carregados.',
              style: context.cntText.caption,
            ),
          ),
        ],
      );
    },
  );
}

class _WaitingIdentity extends StatelessWidget {
  const _WaitingIdentity();

  @override
  Widget build(BuildContext context) => const Row(
    spacing: CntSpace.x3,
    children: [
      SizedBox(width: CntSize.logoMd, child: CntBone(1, CntSize.logoMd)),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x1_5,
          children: [CntBone(.4, CntSpace.x3), CntBone(.8, CntSpace.x3)],
        ),
      ),
    ],
  );
}

class _WaitingRecord extends StatelessWidget {
  const _WaitingRecord(this.metrics);
  final int metrics;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x3,
    children: [
      const Row(
        spacing: CntSpace.x4,
        children: [
          Expanded(flex: 3, child: _WaitingIdentity()),
          Expanded(child: CntBone(1, CntSpace.x4)),
        ],
      ),
      Row(
        spacing: CntSpace.x3,
        children: [
          for (var i = 0; i < metrics.clamp(1, 4); i++)
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x1_5,
                children: [CntBone(.65, CntSpace.x3), CntBone(.8, CntSpace.x4)],
              ),
            ),
        ],
      ),
      const CntBone(1, CntSize.controlSm),
    ],
  );
}

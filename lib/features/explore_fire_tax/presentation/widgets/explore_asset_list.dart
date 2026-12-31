import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_columns.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

export 'explore_columns.dart';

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
  const ExploreAssetIdentity(
    this.asset, {
    super.key,
    this.about,
    this.onOpen,
    this.asRow = false,
  });

  final Security asset;

  /// No lugar do nome e do setor.
  final String? about;
  final VoidCallback? onOpen;

  /// É a linha de uma lista, e encolhe. Numa tabela ou num card, só muda de cor.
  final bool asRow;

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
        pressedScale: asRow ? CntPressable.pressScale : 1,
        borderRadius: CntRadius.controls,
        bleed: const EdgeInsets.symmetric(
          horizontal: CntSpace.x2,
          vertical: CntSpace.x1,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: CntSize.touch),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: CntSpace.x1),
            child: Align(alignment: Alignment.centerLeft, child: cell),
          ),
        ),
      ),
    );
  }
}

/// Ativos de um mercado: tabela a partir de [_tableMinWidth] e registros abaixo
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
    required this.note,
    this.pinned = const {},
    this.pageSize,
    this.loading = false,
    this.onOpen,
    this.onVisible,
  });

  final List<Security> items;

  /// Da mais à menos usada. A tabela mostra as que cabem, e a ordenação oferece
  /// todas. No celular, a primeira vai à direita do nome.
  final List<MarketColumn> columns;

  /// As que filtram: têm a vez antes das demais.
  final Set<MarketColumn> pinned;
  final MarketColumn sort;
  final bool ascending;
  final ValueChanged<MarketColumn> onSort;
  final String filterKey, note;

  /// Nulo, a lista se divide em páginas aqui.
  final int? pageSize;
  final List<String> compared;
  final ValueChanged<Security> onCompare;
  final Map<ExploreAction, VoidCallback> Function(Security asset) actionsFor;
  final bool loading;
  final ValueChanged<Security>? onOpen;
  final ValueChanged<List<Security>>? onVisible;

  static const _tableMinWidth = 840.0;

  /// O mínimo de cada parte da linha, na conta de [MarketColumn.share].
  static const _shareWidth = 30.4;

  /// No registro do celular, com o preço à direita do nome.
  static const _recordColumns = 7;
  static const _metricMinWidth = 67.0;

  static const _actionsWidth = 188.0;
  static const _identityFlex = 5;

  static const _inset = EdgeInsets.symmetric(horizontal: CntSpace.x2);

  /// As colunas dividem a linha na mesma proporção em qualquer largura, para o
  /// nome não se afastar do primeiro número.
  Widget _line(
    BuildContext context,
    List<MarketColumn> columns, {
    Security? asset,
    bool waiting = false,
  }) {
    return Row(
      children: [
        Expanded(
          flex: _identityFlex,
          child: waiting
              ? const Padding(padding: _inset, child: _WaitingIdentity())
              : asset == null
              ? _heading(context, MarketColumn.ticker)
              : Padding(padding: _inset, child: _identity(asset)),
        ),
        for (final column in columns)
          Expanded(
            flex: column.share(sort),
            child: waiting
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

  Widget _heading(BuildContext context, MarketColumn column) => CntSortHeading(
    inset: _inset.left,
    label: column.label,
    term: column.term,
    active: column == sort,
    ascending: ascending,
    right: column != MarketColumn.ticker,
    onPressed: () => onSort(column),
  );

  Widget _identity(Security asset, {bool asRow = false}) =>
      ExploreAssetIdentity(
        asset,
        asRow: asRow,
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

  Widget _record(Security asset, List<MarketColumn> columns) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x2,
    children: [
      CntRecord(
        title: _identity(asset, asRow: true),
        trailing: columns.first.cell(asset),
      ),
      CntMetricGrid(
        minWidth: _metricMinWidth,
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
          box.maxWidth >= _tableMinWidth && scaler.scale(14) <= 16 ||
          box.maxWidth >= scaler.scale(_tableMinWidth);
      final kept = {...pinned, sort};
      final useful = [
        for (final column in columns)
          // O que a fonte não informa para nenhum destes não ocupa lugar.
          if (items.isEmpty ||
              column == columns.first ||
              kept.contains(column) ||
              items.any((s) => column.read(s) != null))
            column,
      ];
      final shown = wide
          ? MarketColumn.fitting(
              useful,
              room:
                  (box.maxWidth - scaler.scale(_actionsWidth) - CntSpace.x3) /
                      _shareWidth -
                  _identityFlex,
              sort: sort,
              filtered: pinned,
            )
          : MarketColumn.forRecord(
              useful,
              most: _recordColumns,
              sort: sort,
              filtered: pinned,
            );
      final terms = [for (final column in columns) ?column.term];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Na tabela, o cabeçalho ordena. O menu alcança as que não couberam.
          if (!wide || shown.length < columns.length)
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
                    for (final column in columns)
                      column: column.term?.label ?? column.label,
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
                if (terms.isNotEmpty)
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
            label: 'Buscando ativos',
            area: SkeletonArea.explore,
            placeholder: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide) CntTableHeader(child: _line(context, shown)),
                for (var i = 0; i < (wide ? 6 : 3); i++)
                  CntDataRow(
                    inset: wide ? 0 : CntSpace.x2,
                    child: wide
                        ? _line(context, shown, waiting: true)
                        : _WaitingRecord(shown.length - 1),
                  ),
              ],
            ),
            child: CntPagedList<Security>(
              items: items,
              filterKey: filterKey,
              pageSize: pageSize,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onVisibleItems: onVisible,
              header: wide
                  ? CntTableHeader(child: _line(context, shown))
                  : null,
              itemBuilder: (context, asset, _) => CntDataRow(
                key: ValueKey(asset.ticker),
                selected: compared.contains(asset.ticker),
                inset: wide ? 0 : CntSpace.x2,
                child: wide
                    ? _line(context, shown, asset: asset)
                    : _record(asset, shown),
              ),
            ),
          ),
          const SizedBox(height: CntSpace.x2),
          CntReadingWidth(child: Text(note, style: context.cntText.caption)),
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

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_market_data.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

typedef Security = ScreenerSecurityEntity;

enum MarketColumn {
  ticker('Ativo', null),
  price('Preço', ScreenerMetric.price),
  pl('P/L', ScreenerMetric.pl),
  pvp('P/VP', ScreenerMetric.pvp),
  dy('DY 12M', ScreenerMetric.dy),
  roe('ROE', ScreenerMetric.roe);

  const MarketColumn(this.label, this.metric);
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

  Widget cell(Security asset, {bool mobile = false}) => CntMarketValue(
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
    decimals: this == pvp ? 2 : 1,
  );
}

class ExploreScreener extends StatefulWidget {
  const ExploreScreener({
    super.key,
    required this.items,
    required this.toolbar,
    this.query = "",
    this.hasMore = false,
    this.onLoadMore,
    required this.loading,
    required this.failed,
    required this.filterKey,
    required this.onRetry,
    required this.compared,
    required this.onCompare,
    required this.onChart,
    required this.onAlert,
    required this.onRecord,
    this.onClear,
    this.onVisible,
    this.onDetail,
  });
  final List<Security> items;
  final Widget toolbar;
  final String query;
  final bool hasMore;
  final VoidCallback? onLoadMore;
  final bool loading, failed;
  final String filterKey;
  final VoidCallback onRetry;
  final VoidCallback? onClear;
  final List<String> compared;
  final ValueChanged<Security> onCompare, onChart, onAlert, onRecord;
  final ValueChanged<List<Security>>? onVisible;
  final ValueChanged<Security>? onDetail;

  @override
  State<ExploreScreener> createState() => _ExploreScreenerState();
}

class _ExploreScreenerState extends State<ExploreScreener> {
  MarketColumn sort = MarketColumn.dy;
  bool asc = false;

  void order(MarketColumn column) => setState(() {
    asc = sort == column
        ? !asc
        : column == MarketColumn.ticker || column == MarketColumn.pvp;
    sort = column;
  });

  Widget heading(MarketColumn col) => ExploreSortHeading(
    label: col.label,
    active: col == sort,
    ascending: asc,
    right: col != MarketColumn.ticker,
    onPressed: () => order(col),
  );
  Widget tableLine({Security? asset, bool waiting = false}) => Row(
    children: [
      for (final col in MarketColumn.values)
        Expanded(
          flex: col == MarketColumn.ticker
              ? 5
              : col == MarketColumn.price
              ? 3
              : 2,
          child: waiting
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: col == MarketColumn.ticker
                      ? const Row(
                          children: [
                            SizedBox(width: 32, child: CntBone(1, 32)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CntBone(.55, 14),
                                  SizedBox(height: 6),
                                  CntBone(1, 12),
                                ],
                              ),
                            ),
                          ],
                        )
                      : const CntBone(1, 14),
                )
              : asset == null
              ? heading(col)
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: col == MarketColumn.ticker
                      ? identity(asset)
                      : col.cell(asset),
                ),
        ),
      const SizedBox(width: 12),
      SizedBox(
        width: 264,
        child: waiting
            ? const CntBone(.85, 32)
            : asset == null
            ? Text(
                'Ações',
                textAlign: TextAlign.center,
                style: context.cntText.labelSemiBold,
              )
            : actions(asset, table: true),
      ),
    ],
  );

  Widget identity(Security asset) {
    if (widget.onDetail == null) return _identity(asset);
    return Tooltip(
      message: 'Abrir Raio-X de ${asset.ticker}',
      child: CntPressable(
        onTap: () => widget.onDetail!(asset),
        borderRadius: CntRadius.controls,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: _identity(asset),
        ),
      ),
    );
  }

  Widget _identity(Security asset) {
    final description = [
      if (asset.name != asset.ticker) asset.name,
      asset.sector,
    ].where((s) => s.isNotEmpty).join(' · ');
    return Row(
      children: [
        CntAssetMonogram(
          ticker: asset.ticker,
          size: 32,
          accentColor:
              CntColors.assetClassColors[asset.assetClass.label] ??
              context.cnt.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                asset.ticker,
                style: context.cntText.bodySemiBold.copyWith(
                  color: widget.onDetail == null ? null : context.cnt.primary,
                ),
              ),
              if (description.isNotEmpty)
                Tooltip(
                  message: description,
                  child: Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.cntText.micro,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget actions(Security asset, {bool table = false}) {
    final selected = widget.compared.contains(asset.ticker);
    Widget action(
      String name,
      IconData icon,
      ValueChanged<Security> callback,
    ) => IconButton(
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      constraints: const BoxConstraints.tightFor(height: 44, width: 44),
      tooltip: name,
      icon: Icon(icon, size: 18, color: context.cnt.textSecondary),
      onPressed: () => callback(asset),
    );
    return Wrap(
      alignment: table ? WrapAlignment.center : WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Semantics(
          selected: selected,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(44, 44),
              textStyle: context.cntText.labelSemiBold,
              maximumSize: table ? const Size(132, double.infinity) : null,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              foregroundColor: context.cnt.primary,
            ),
            onPressed: !selected && widget.compared.length >= 4
                ? null
                : () => widget.onCompare(asset),
            child: Text(selected ? 'Remover' : 'Comparar'),
          ),
        ),
        action('Gráfico ao Vivo', LucideIcons.chartCandlestick, widget.onChart),
        action('Criar Alerta', LucideIcons.bell, widget.onAlert),
        action('Lançar na carteira', LucideIcons.plus, widget.onRecord),
      ],
    );
  }

  Widget card(Security asset) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: identity(asset)),
          const SizedBox(width: 8),
          Flexible(child: MarketColumn.price.cell(asset)),
        ],
      ),
      const SizedBox(height: 12),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        runSpacing: 8,
        children: [
          for (final col in MarketColumn.values.skip(2))
            col.cell(asset, mobile: true),
        ],
      ),
      const SizedBox(height: 8),
      actions(asset),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final items = [...widget.items]..sort((a, b) => sort.compare(a, b, asc));
    final count = items.length;
    final subtitle = widget.loading && items.isEmpty
        ? 'Buscando ativos…'
        : widget.failed
        ? 'Consulta indisponível'
        : widget.hasMore
        ? count == 1
              ? '1 ativo carregado'
              : '$count ativos carregados'
        : count == 1
        ? '1 ativo encontrado'
        : '$count ativos encontrados';
    return CntSectionCard(
      title: 'Buscador fundamentalista',
      subtitle: subtitle,
      child: CntSearchRegion(
        query: widget.query,
        children: [
          widget.toolbar,
          const SizedBox(height: 12),
          CntQueryPanel(
            loading: widget.loading,
            failed: widget.failed,
            hasData: items.isNotEmpty,
            onRetry: widget.onRetry,
            onClear: widget.onClear,
            child: LayoutBuilder(
              builder: (context, box) {
                final wide =
                    box.maxWidth >= 840 &&
                    MediaQuery.textScalerOf(context).scale(14) <= 16;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (wide)
                      ColoredBox(
                        color: context.cnt.elevated,
                        child: tableLine(),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('Ordenar por', style: context.cntText.label),
                          DropdownButton<MarketColumn>(
                            value: sort,
                            items: [
                              for (final col in MarketColumn.values)
                                DropdownMenuItem(
                                  value: col,
                                  child: Text(col.label),
                                ),
                            ],
                            onChanged: (col) {
                              if (col != null && col != sort) order(col);
                            },
                          ),
                          IconButton(
                            tooltip: asc
                                ? 'Crescente · inverter'
                                : 'Decrescente · inverter',
                            onPressed: () => order(sort),
                            icon: Icon(
                              asc ? LucideIcons.arrowUp : LucideIcons.arrowDown,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    Divider(height: 1, color: context.cnt.borderStrong),
                    if (widget.loading && items.isEmpty)
                      CntAreaSkeleton.custom(
                        area: SkeletonArea.explore,
                        label: 'Buscando ativos',
                        child: Column(
                          children: [
                            for (var i = 0; i < (wide ? 6 : 3); i++) ...[
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: wide ? 8 : 16,
                                ),
                                child: wide
                                    ? SizedBox(
                                        height: 44,
                                        child: tableLine(waiting: true),
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          const Row(
                                            children: [
                                              SizedBox(
                                                width: 34,
                                                child: CntBone(1, 34),
                                              ),
                                              SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    CntBone(.55, 14),
                                                    SizedBox(height: 6),
                                                    CntBone(1, 12),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(width: 16),
                                              Expanded(child: CntBone(.75, 16)),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              for (final _
                                                  in MarketColumn.values.skip(
                                                    2,
                                                  ))
                                                const Expanded(
                                                  child: Column(
                                                    children: [
                                                      CntBone(.65, 12),
                                                      SizedBox(height: 6),
                                                      CntBone(.8, 16),
                                                    ],
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          const CntBone(1, 44),
                                        ],
                                      ),
                              ),
                              Divider(
                                height: 1,
                                color: context.cnt.borderSubtle,
                              ),
                            ],
                          ],
                        ),
                      )
                    else
                      CntPagedList<Security>(
                        items: items,
                        filterKey: '${widget.filterKey}|$sort|$asc',
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        onVisibleItems: widget.onVisible,
                        itemBuilder: (context, asset, index) => Container(
                          key: ValueKey(asset.ticker),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: context.cnt.borderSubtle,
                              ),
                            ),
                          ),
                          padding: EdgeInsets.symmetric(
                            vertical: wide ? 8 : 16,
                          ),
                          child: wide ? tableLine(asset: asset) : card(asset),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      'N/D = indicador indisponível. A ordenação usa os dados carregados.',
                      style: context.cntText.micro,
                    ),
                  ],
                );
              },
            ),
          ),
          if (widget.hasMore)
            TextButton(
              onPressed: widget.loading ? null : widget.onLoadMore,
              child: const Text('Carregar mais ativos'),
            ),
        ],
      ),
    );
  }
}

class ExploreSortHeading extends StatelessWidget {
  const ExploreSortHeading({
    super.key,
    required this.label,
    required this.active,
    required this.ascending,
    required this.right,
    required this.onPressed,
  });
  final String label;
  final bool active, ascending, right;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final color = active ? context.cnt.primary : context.cnt.textSecondary;
    return SizedBox(
      width: double.infinity,
      child: Semantics(
        header: true,
        selected: active,
        value: active ? (ascending ? 'Crescente' : 'Decrescente') : null,
        child: TextButton(
          style: TextButton.styleFrom(
            foregroundColor: color,
            alignment: right ? Alignment.centerRight : Alignment.centerLeft,
            backgroundColor: active ? context.cnt.primarySoft : null,
            minimumSize: const Size(44, 48),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          ),
          onPressed: onPressed,
          child: Row(
            mainAxisAlignment: right
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: [
              if (active && right) ...[
                Icon(
                  ascending ? LucideIcons.arrowUp : LucideIcons.arrowDown,
                  size: 14,
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  style: context.cntText.labelSemiBold.copyWith(color: color),
                ),
              ),
              if (active && !right) ...[
                const SizedBox(width: 4),
                Icon(
                  ascending ? LucideIcons.arrowUp : LucideIcons.arrowDown,
                  size: 14,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

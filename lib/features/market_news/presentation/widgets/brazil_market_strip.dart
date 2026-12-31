import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_sparkline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_quote_tile.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_validity.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/brazil_reference.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_reference_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/quote_freshness.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class BrazilMarketStrip extends StatefulWidget {
  const BrazilMarketStrip({
    super.key,
    required this.selected,
    required this.createReference,
    required this.onSelect,
    required this.paused,
  });
  final String selected;
  final MarketReferenceBloc Function() createReference;
  final ValueChanged<String> onSelect;
  final bool paused;
  @override
  State<BrazilMarketStrip> createState() => _BrazilMarketStripState();
}

class _BrazilMarketStripState extends State<BrazilMarketStrip> {
  /// A escolhida pela pessoa. Sem escolha, ou se ela sair, vale a primeira.
  String? chosen;
  int page = 0;
  late Map<String, List<BrazilReference>> sections;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sections = BrazilReference.sectionsOf(context.settings.highlights);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = context.cntText;
      final scaler = MediaQuery.textScalerOf(context);
      final section = sections.containsKey(chosen)
          ? chosen!
          : sections.keys.first;
      final items = sections[section]!;
      // Tantas telhas quantas couberem. A paginação some quando cabem todas.
      final count = CntFlowGrid.columnsFor(
        box.maxWidth,
        minItemWidth: scaler.scale(CntQuoteTile.minWidth),
        gap: CntSpace.x2,
        maxColumns: items.length,
      );
      final tile = math.min(
        scaler.scale(CntStatStrip.itemMax),
        (box.maxWidth - CntSpace.x2 * (count - 1)) / count,
      );
      final pages = (items.length / count).ceil();
      final current = math.min(page, pages - 1);
      final visible = items.skip(current * count).take(count);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x1,
            children: [
              Wrap(
                spacing: CntSpace.x2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Brasil no exterior', style: t.sectionTitle),
                  Text(
                    'Últimos 5 dias',
                    style: t.caption.copyWith(color: context.cnt.textSecondary),
                  ),
                ],
              ),
              Wrap(
                spacing: CntSpace.x2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CntFilterMenu<String>(
                    tooltip: 'Filtrar referências internacionais',
                    options: {
                      for (final MapEntry(:key, :value) in sections.entries)
                        key: '$key · ${value.length}',
                    },
                    selected: section,
                    onSelected: (next) => setState(() {
                      chosen = next;
                      page = 0;
                    }),
                  ),
                  if (pages > 1)
                    CntPager.compact(
                      page: current + 1,
                      totalPages: pages,
                      onPageChanged: (next) => setState(() => page = next - 1),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: CntSpace.x2),
          Wrap(
            spacing: CntSpace.x2,
            runSpacing: CntSpace.x2,
            children: [
              for (final item in visible)
                SizedBox(
                  key: ValueKey(item.symbol),
                  width: tile,
                  child: BlocProvider(
                    create: (_) => widget.createReference(),
                    child: _ReferenceTile(item: item, strip: widget),
                  ),
                ),
            ],
          ),
        ],
      );
    },
  );
}

class _ReferenceTile extends StatefulWidget {
  const _ReferenceTile({required this.item, required this.strip});
  final BrazilReference item;
  final BrazilMarketStrip strip;
  @override
  State<_ReferenceTile> createState() => _ReferenceTileState();
}

class _ReferenceTileState extends VisibleRefreshState<_ReferenceTile> {
  @override
  Duration get refreshInterval => platform.settings.cardsRefresh;

  /// São referências para quem investe na B3: param com ela.
  @override
  MarketKind get market => MarketKind.b3;

  @override
  bool get refreshPaused => widget.strip.paused;

  @override
  bool get loadOnFirstAppearance => true;

  @override
  void requestRefresh() => context.read<MarketReferenceBloc>().add(
    ReferenceRequested(widget.item.symbol),
  );

  @override
  Widget build(BuildContext context) {
    final (:data, :failed) = context.select(
      (MarketReferenceBloc b) => (data: b.state.data, failed: b.state.failed),
    );
    final item = widget.item;
    final values = data?.bars.map((b) => b.close).toList() ?? const <double>[];
    final delta = values.length < 2
        ? null
        : (values.last / values.first - 1) * 100;
    final last = values.isEmpty
        ? null
        : DateTime.fromMillisecondsSinceEpoch(
            data!.bars.last.time * 1000,
            isUtc: true,
          );
    return CntTooltip(
      message: [
        '${item.name} · ${item.symbol}',
        if (last != null)
          'Última vela ${CntFormat.dateTimeBr(last)} · 5 dias · 15 min',
      ].join('\n'),
      child: CntQuoteTile(
        label: item.name,
        price: values.lastOrNull,
        format: item.format,
        change: delta,
        loading: values.isEmpty && !failed,
        previous: failed && data != null,
        sparkline: delta == null
            ? null
            : CntSparkline(values: values, width: 56, period: 'em 5 dias'),
        freshness: last == null
            ? null
            : QuoteFreshness(
                QuoteValidity.fromClock(data!.clock, received: last),
              ),
        selected: widget.strip.selected == item.symbol,
        onTap: () => widget.strip.onSelect(item.symbol),
      ),
    );
  }
}

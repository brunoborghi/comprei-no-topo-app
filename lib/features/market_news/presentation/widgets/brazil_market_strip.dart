import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/brazil_reference.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class BrazilMarketStrip extends StatefulWidget {
  const BrazilMarketStrip({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.paused,
    required this.seconds,
  });
  final String selected;
  final ValueChanged<String> onSelect;
  final bool paused;
  final int seconds;
  @override
  State<BrazilMarketStrip> createState() => _BrazilMarketStripState();
}

class _BrazilMarketStripState extends State<BrazilMarketStrip> {
  String section = BrazilReference.sections.keys.first;
  int page = 0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final c = context.cnt;
      final t = context.cntText;
      final count = box.maxWidth >= 720
          ? 4
          : box.maxWidth >= 540
          ? 3
          : box.maxWidth >= 276
          ? 2
          : 1;
      final items = BrazilReference.sections[section]!;
      final pages = (items.length / count).ceil();
      final current = math.min(page, pages - 1);
      final visible = items.skip(current * count).take(count);
      final picker = PopupMenuButton<String>(
        tooltip: 'Filtrar referências internacionais',
        initialValue: section,
        itemBuilder: (_) => [
          for (final e in BrazilReference.sections.entries)
            PopupMenuItem(
              value: e.key,
              child: Text('${e.key}  ·  ${e.value.length}'),
            ),
        ],
        onSelected: (s) => setState(() {
          section = s;
          page = 0;
        }),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(section, style: t.labelSemiBold.copyWith(color: c.primary)),
              Icon(LucideIcons.chevronDown, size: 15, color: c.primary),
            ],
          ),
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.globe, size: 16, color: c.primary),
                  const SizedBox(width: 7),
                  Text('Brasil no exterior', style: t.labelSemiBold),
                  const SizedBox(width: 8),
                  Text('5D', style: t.micro),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  picker,
                  if (pages > 1) ...[
                    IconButton(
                      tooltip: 'Referências anteriores',
                      onPressed: () =>
                          setState(() => page = (current + pages - 1) % pages),
                      icon: const Icon(LucideIcons.chevronLeft, size: 16),
                    ),
                    Text('${current + 1}/$pages', style: t.micro),
                    IconButton(
                      tooltip: 'Próximas referências',
                      onPressed: () =>
                          setState(() => page = (current + 1) % pages),
                      icon: const Icon(LucideIcons.chevronRight, size: 16),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in visible)
                SizedBox(
                  key: ValueKey(item.symbol),
                  width: (box.maxWidth - 8 * (count - 1)) / count,
                  child: _ReferenceTile(item: item, strip: widget),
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

class _ReferenceTileState extends State<_ReferenceTile> {
  CandleSeriesEntity? data;
  Timer? timer;
  bool failed = false;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(load());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(_ReferenceTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.strip.paused != widget.strip.paused ||
        oldWidget.strip.seconds != widget.strip.seconds) {
      schedule();
    }
  }

  void schedule() {
    timer?.cancel();
    if (widget.strip.paused) return;
    timer = Timer(Duration(seconds: widget.strip.seconds), () {
      if (!mounted) return;
      if (!TickerMode.valuesOf(context).enabled ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.paused) {
        schedule();
        return;
      }
      unawaited(load());
    });
  }

  Future<void> load() async {
    if (busy) return;
    busy = true;
    CandleSeriesEntity? next;
    try {
      next = await context.read<LiveMarketBloc>().brazilSeries(
        widget.item.symbol,
      );
    } on Exception {
      next = null;
    }
    if (!mounted) return;
    busy = false;
    final valid =
        next != null &&
        next.bars.isNotEmpty &&
        next.bars.every((b) => b.close.isFinite && b.close > 0);
    setState(() {
      failed = !valid;
      if (valid) data = next;
    });
    schedule();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final c = context.cnt;
    final t = context.cntText;
    final selected = widget.strip.selected == item.symbol;
    final values = data?.bars.map((b) => b.close).toList() ?? const <double>[];
    final delta = values.length < 2
        ? null
        : (values.last / values.first - 1) * 100;
    final pending = values.isEmpty && !failed;
    final price = values.isEmpty ? 'Indisponível' : item.format(values.last);
    final stamp = values.isEmpty
        ? ''
        : DateTime.fromMillisecondsSinceEpoch(data!.bars.last.time * 1000)
              .toLocal()
              .toString()
              .substring(0, 16);
    return Tooltip(
      message:
          '${item.name} · ${item.symbol}\nÚltima vela $stamp · 5 dias · 15 min',
      child: DecoratedBox(
        decoration: CntCardSurface.decoration(c, selected: selected),
        child: CntPressable(
          borderRadius: CntRadius.cards,
          haptic: CntHapticLevel.selection,
          onTap: () => widget.strip.onSelect(item.symbol),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: t.labelSemiBold.copyWith(
                    color: selected ? c.primary : c.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 5),
                if (pending)
                  Semantics(
                    label: 'Carregando ${item.name}',
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 3),
                      child: CntSkeleton(height: 14, width: 72),
                    ),
                  )
                else
                  Text(
                    price,
                    style: t.tableValue.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                const SizedBox(height: 5),
                if (pending)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 3),
                    child: CntSkeleton(height: 12, width: 44),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          failed && data != null
                              ? 'Anterior'
                              : delta == null
                              ? '—'
                              : AppFormatters.percent(delta),
                          style: t.labelSemiBold.copyWith(
                            color: failed || delta == null || delta == 0
                                ? c.textSecondary
                                : delta > 0
                                ? c.positive
                                : c.negative,
                          ),
                        ),
                      ),
                      if (delta != null)
                        CntMicroSparkline(
                          values: values,
                          positive: delta >= 0,
                          width: 44,
                          height: 18,
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

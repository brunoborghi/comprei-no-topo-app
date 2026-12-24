import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The inspector receives formatted strings so privacy applies equally to
/// the plot, its accessible alternative and the selected-period readout.
typedef CntReading = ({String label, Color color, String value});
typedef CntPlotBuilder = Widget Function(CntPlotLayout layout);

class CntPlotLayout {
  CntPlotLayout(
    this.width,
    this.scale,
    this.count,
    this.index,
    this.select,
    this.start,
  );
  final double width, scale;
  final int count, index, start;
  List<T> window<T>(List<T> source) =>
      count == source.length ? source : source.sublist(start, start + count);
  final ValueChanged<int> select;

  double get axis => math.min(width * .38, 76 * scale);
  double get bottom => 12 + 16 * scale;
  double get plot => math.max(1, width - axis - 28);
  double rod(double maximum, {int groups = 1}) =>
      math.min(maximum, plot / count * .68 / groups);
  double get gap => math.min(4, plot / count * .12);
  bool showLabel(int i, {double labelWidth = 58}) {
    if (count <= 1) return true;
    final slots = math.max(2, (plot / (labelWidth * scale)).floor());
    if (count <= slots) return true;
    final step = (count - 1) / (slots - 1);
    return ((i / step).round() * step).round() == i;
  }
}

class CntChartFrame extends StatefulWidget {
  const CntChartFrame({
    super.key,
    required this.height,
    required this.labels,
    required this.read,
    required this.plot,
    this.selected,
  });
  final double height;
  final List<String> labels;
  final List<CntReading> Function(int index) read;
  final CntPlotBuilder plot;
  final int? selected;
  @override
  State<CntChartFrame> createState() => _CntChartFrameState();
}

class _CntChartFrameState extends State<CntChartFrame> {
  int? current;
  bool table = false;
  bool zoom = false;
  @override
  void didUpdateWidget(CntChartFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected ||
        oldWidget.labels.length != widget.labels.length ||
        oldWidget.labels.first != widget.labels.first ||
        oldWidget.labels.last != widget.labels.last) {
      current = null;
      if (widget.labels.length <= 6) zoom = false;
    }
  }

  void select(int index) {
    if (index >= 0 && index < widget.labels.length && current != index) {
      setState(() => current = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final last = widget.labels.length - 1;
    final index = (current ?? widget.selected ?? last).clamp(0, last);
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.hasBoundedWidth
            ? box.maxWidth
            : MediaQuery.sizeOf(context).width;
        // Zoom keeps the full series scale on Y and a sliding window on X.
        final count = zoom ? math.min(last + 1, 6) : last + 1;
        final start = (index - count ~/ 2).clamp(0, last + 1 - count);
        final layout = CntPlotLayout(
          width,
          scale,
          count,
          index - start,
          (local) => select(local + start),
          start,
        );
        Widget readings(int i) {
          final entries = widget.read(i);
          final columns = math.max(
            1,
            math.min(
              entries.length,
              ((width + 12) / (148 * scale + 12)).floor(),
            ),
          );
          return Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final entry in entries)
                SizedBox(
                  width: (width - 12 * (columns - 1)) / columns,
                  child: Semantics(
                    label: '${entry.label}, ${entry.value}',
                    excludeSemantics: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              color: entry.color,
                            ),
                            const SizedBox(width: 6),
                            Expanded(child: Text(entry.label, style: t.label)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          entry.value,
                          style: t.bodySemiBold.copyWith(
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }

        Widget graph() => RepaintBoundary(child: widget.plot(layout));
        // Embedded thumbnails with a fixed height keep their original footprint.
        if (box.hasBoundedHeight &&
            box.maxHeight < widget.height + 160 * scale) {
          return graph();
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.card,
                border: Border(bottom: BorderSide(color: c.borderSubtle)),
              ),
              child: Row(
                children: [
                  if (!table)
                    IconButton(
                      tooltip: 'Ponto anterior',
                      onPressed: index > 0 ? () => select(index - 1) : null,
                      icon: const Icon(LucideIcons.chevronLeft, size: 18),
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          table
                              ? 'Dados · ${last + 1} registros'
                              : widget.labels[index],
                          textAlign: table ? TextAlign.start : TextAlign.center,
                          style: t.bodySemiBold,
                        ),
                      ),
                    ),
                  ),
                  if (!table)
                    IconButton(
                      tooltip: 'Próximo ponto',
                      onPressed: index < last ? () => select(index + 1) : null,
                      icon: const Icon(LucideIcons.chevronRight, size: 18),
                    ),
                  if (!table && last >= 6)
                    IconButton(
                      tooltip: zoom
                          ? 'Restaurar escala'
                          : 'Ampliar seis pontos',
                      onPressed: () => setState(() => zoom = !zoom),
                      icon: Icon(
                        zoom ? LucideIcons.zoomOut : LucideIcons.zoomIn,
                        size: 18,
                        color: zoom ? c.primary : null,
                      ),
                    ),
                  IconButton(
                    tooltip: table
                        ? 'Voltar ao gráfico'
                        : 'Ver dados do gráfico',
                    onPressed: () => setState(() => table = !table),
                    icon: Icon(
                      table ? LucideIcons.chartLine : LucideIcons.table,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
            if (table)
              SizedBox(
                height: math.max(widget.height, 260),
                child: ListView.builder(
                  primary: false,
                  itemCount: last + 1,
                  itemBuilder: (context, i) => Material(
                    color: i == index ? c.primarySoft : c.card,
                    child: InkWell(
                      onTap: () {
                        select(i);
                        setState(() => table = false);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: c.borderSubtle),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.labels[i],
                              style: t.labelSemiBold.copyWith(color: c.primary),
                            ),
                            const SizedBox(height: 8),
                            readings(i),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else ...[
              const SizedBox(height: 12),
              if (zoom)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Janela de 6 pontos · ${widget.labels[start]} – ${widget.labels[start + count - 1]}',
                    style: t.label,
                  ),
                ),
              readings(index),
              const SizedBox(height: 12),
              graph(),
            ],
          ],
        );
      },
    );
  }
}

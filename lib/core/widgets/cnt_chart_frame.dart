import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'cnt_chart_plot.dart';

enum CntPlotKind { line, columns, stacked }

/// All readers use the original row index, even while zoomed or over a gap.
class CntSeries {
  const CntSeries(
    this.label,
    this.color,
    this._value, {
    this.dash,
    this.reference = false,
    this.showPoints = false,
    this.legendLabel,
  });

  final String label;
  final Color color;
  final double? Function(int index) _value;
  final List<int>? dash;
  final bool reference;
  final bool showPoints;
  final String? legendLabel;

  double? at(int index) {
    final value = _value(index);
    return value != null && value.isFinite ? value : null;
  }
}

class CntChartFrame extends StatefulWidget {
  const CntChartFrame({
    super.key,
    required this.height,
    required this.labels,
    required this.series,
    required this.format,
    this.kind = CntPlotKind.line,
    this.primaryIndex = 0,
    this.zeroBaseline = false,
    this.axisPrefix = '',
    this.axisSuffix = '',
    this.masked = false,
    this.missing = 'N/D',
    this.selected,
    this.onBarTap,
    this.onSelectionChanged,
    this.readOnExplore = false,
    this.totalLabel,
  }) : assert(series.length > 0),
       assert(primaryIndex >= 0 && primaryIndex < series.length);

  final double height;
  final List<String> labels;
  final List<CntSeries> series;
  final String Function(double) format;
  final CntPlotKind kind;
  final int primaryIndex;
  final bool zeroBaseline, masked;
  final String axisPrefix, axisSuffix, missing;
  final int? selected;
  final ValueChanged<int>? onBarTap;

  /// Names the series at rest and shows amounts only for a chosen point. Use
  /// it when the latest value already leads the page.
  final bool readOnExplore;

  /// Names the whole range. At rest the readings show each series' total under
  /// this name, until a point is chosen.
  final String? totalLabel;

  String total(CntSeries line) {
    if (masked) return 'R\$ •••';
    var sum = 0.0;
    for (var i = 0; i < labels.length; i++) {
      sum += line.at(i) ?? 0;
    }
    return format(sum);
  }

  /// Committed selections from the plot, keyboard, controls or data table.
  final ValueChanged<int>? onSelectionChanged;

  String reading(CntSeries line, int index) {
    if (masked) return 'R\$ •••';
    final value = line.at(index);
    return value == null ? missing : format(value);
  }

  @override
  State<CntChartFrame> createState() => _CntChartFrameState();
}

class _CntChartFrameState extends State<CntChartFrame> {
  static const _window = 6;
  // The pointer previews a column. Leaving the plot restores the pinned row.
  final _preview = ValueNotifier<int?>(null);
  final _focus = FocusNode(debugLabel: 'Inspecionar gráfico');
  int? _pinned;
  int? _highlight;
  int? _start;
  bool _table = false;

  int get last => widget.labels.length - 1;
  int get index => (_pinned ?? widget.selected ?? last).clamp(0, last);
  bool get zoom => _start != null;
  bool _unchosen(int? hover) =>
      hover == null && _pinned == null && widget.selected == null;

  @override
  void didUpdateWidget(CntChartFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    final highlighted = _highlight;
    if (highlighted != null &&
        (highlighted >= widget.series.length ||
            widget.series[highlighted].label !=
                oldWidget.series[highlighted].label)) {
      _highlight = null;
    }
    if (!listEquals(widget.labels, oldWidget.labels)) {
      _pinned = _start = _preview.value = null;
      _table = false;
    } else if (oldWidget.selected != widget.selected) {
      _preview.value = _pinned = null;
      _reveal(index);
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _preview.dispose();
    super.dispose();
  }

  // Keep the window still while inspecting it. Only move past an edge.
  void _reveal(int i) {
    if (!zoom) return;
    _start = _start!.clamp(i - _window + 1, i);
  }

  void select(int i) {
    _preview.value = null;
    setState(() {
      _pinned = i.clamp(0, last);
      _reveal(index);
      _table = false;
    });
    widget.onSelectionChanged?.call(index);
  }

  void preview(int? i) {
    if (i == _preview.value) return;
    if (i != null && i != (_preview.value ?? index)) CntHaptics.selection();
    _preview.value = i;
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      select(index - 1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      select(index + 1);
    } else if (key == LogicalKeyboardKey.home) {
      select(0);
    } else if (key == LogicalKeyboardKey.end) {
      select(last);
    } else if (key == LogicalKeyboardKey.enter && widget.onBarTap != null) {
      widget.onBarTap!(index);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.labels.isEmpty) return _empty(context, widget.height);
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final c = context.cnt, t = context.cntText;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.hasBoundedWidth
            ? box.maxWidth
            : MediaQuery.sizeOf(context).width;
        // A hidden panel can briefly measure the chart at zero width on resize.
        if (width < 1) return const SizedBox.shrink();
        final compact =
            box.hasBoundedHeight && box.maxHeight < widget.height + 160 * scale;
        final start = _start ?? 0;
        final count = zoom ? _window : last + 1;

        Widget graph() {
          final height = compact
              ? math.min(box.maxHeight, widget.height)
              : widget.height;
          final layout = CntPlotLayout(
            width,
            scale,
            count,
            start,
            widget.kind,
            highlight: _highlight,
            currency: widget.axisPrefix.isNotEmpty,
          );
          return _interactivePlot(context, layout, height, compact);
        }

        if (compact) return graph();
        final controls = ValueListenableBuilder(
          valueListenable: _preview,
          builder: (context, highlight, _) {
            final i = highlight ?? index;
            final title = Text(
              _table
                  ? 'Dados · ${last + 1} registros'
                  : _unchosen(highlight)
                  ? widget.totalLabel ?? widget.labels[i]
                  : widget.labels[i],
              style: t.labelSemiBold.copyWith(
                color: c.textPrimary,
                fontFeatures: CntTheme.tabular,
              ),
              textAlign: _table ? TextAlign.start : TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            );
            final narrow = !_table && width < 176 + 92 * scale;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (narrow) title,
                Row(
                  children: [
                    if (_table)
                      Expanded(child: title)
                    else
                      Expanded(
                        child: Row(
                          children: [
                            _button(
                              'Ponto anterior',
                              LucideIcons.chevronLeft,
                              index > 0 ? () => select(index - 1) : null,
                            ),
                            if (!narrow)
                              Flexible(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minWidth: 82,
                                  ),
                                  child: title,
                                ),
                              ),
                            _button(
                              'Próximo ponto',
                              LucideIcons.chevronRight,
                              index < last ? () => select(index + 1) : null,
                            ),
                          ],
                        ),
                      ),
                    if (!_table && last >= _window)
                      _button(
                        zoom ? 'Restaurar escala' : 'Ampliar seis pontos',
                        zoom ? LucideIcons.zoomOut : LucideIcons.zoomIn,
                        () => setState(() {
                          _preview.value = null;
                          _start = zoom
                              ? null
                              : (index - _window ~/ 2).clamp(
                                  0,
                                  last + 1 - _window,
                                );
                        }),
                        active: zoom,
                      ),
                    if (!_table && last >= _window)
                      Container(height: 16, width: 1, color: c.borderSubtle),
                    _button(
                      _table ? 'Voltar ao gráfico' : 'Ver dados do gráfico',
                      _table ? LucideIcons.chartLine : LucideIcons.table,
                      () => setState(() {
                        _preview.value = null;
                        _table = !_table;
                      }),
                      active: _table,
                    ),
                  ],
                ),
              ],
            );
          },
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_table) controls,
            if (_table)
              SizedBox(
                height: math.max(widget.height, 260),
                child: ListView.builder(
                  primary: false,
                  itemCount: last + 1,
                  itemBuilder: (context, i) => Material(
                    color: i == index ? c.primarySoft : c.card,
                    child: InkWell(
                      onTap: () => select(i),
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
                            _readings(i, width, scale, table: true),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else ...[
              ValueListenableBuilder(
                valueListenable: _preview,
                builder: (context, hover, _) {
                  final resting = widget.readOnExplore && _unchosen(hover);
                  final values = _readings(
                    hover ?? index,
                    width,
                    scale,
                    resting: resting,
                    total: widget.totalLabel != null && _unchosen(hover),
                  );
                  if (!resting) return values;
                  // The space is reserved so the plot stays under the pointer.
                  return Stack(
                    children: [
                      values,
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: IgnorePointer(
                          child: Text(
                            'Escolha um ponto do gráfico para ver os valores.',
                            style: t.label,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              graph(),
              const SizedBox(height: 12),
              Divider(height: 1, color: c.borderSubtle),
              controls,
              if (zoom)
                Text(
                  'Janela de 6 pontos · ${widget.labels[start]} – ${widget.labels[start + count - 1]}',
                  style: t.label,
                ),
            ],
          ],
        );
      },
    );
  }

  Widget _button(
    String tooltip,
    IconData icon,
    VoidCallback? action, {
    bool active = false,
  }) => IconButton(
    tooltip: tooltip,
    onPressed: action,
    isSelected: active,
    icon: Icon(icon, size: 18),
  );

  Widget _readings(
    int i,
    double width,
    double scale, {
    bool table = false,
    bool resting = false,
    bool total = false,
  }) {
    final lines = widget.series;
    final wide = lines.any((l) => l.label.length > 13);
    final minWidth = wide
        ? 139.0
        : widget.axisPrefix.isNotEmpty
        ? 94.0
        : 86.0;
    final gap = width > 560 * scale
        ? 24.0
        : lines.length == 2
        ? 14.0
        : 8.0;
    final columns = ((width + gap) / (minWidth * scale + gap)).floor().clamp(
      1,
      lines.length,
    );
    final cell = math.min(
      (widget.axisPrefix.isNotEmpty ? 265 : 172) * scale,
      (width - gap * (columns - 1)) / columns,
    );
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: gap,
      runSpacing: 14,
      children: [
        for (final (j, line) in lines.indexed)
          Container(
            width: cell,
            padding: EdgeInsets.only(
              left: j % columns == 0 || table ? 0 : gap * .8,
            ),
            decoration: BoxDecoration(
              border: j % columns == 0 || table || resting
                  ? null
                  : Border(left: BorderSide(color: context.cnt.borderSubtle)),
            ),
            child: _entry(
              line,
              j,
              i,
              table,
              cell / scale,
              resting: resting,
              total: total,
            ),
          ),
      ],
    );
  }

  Widget _entry(
    CntSeries line,
    int j,
    int row,
    bool table,
    double space, {
    bool resting = false,
    bool total = false,
  }) {
    final t = context.cntText, c = context.cnt;
    final text = resting
        ? ''
        : total
        ? widget.total(line)
        : widget.reading(line, row);
    final interactive = !table && widget.series.length > 1;
    final active = interactive && j == _highlight;
    final primary = _highlight == null ? j == widget.primaryIndex : active;
    final hint = active ? 'Mostrar todas as séries' : 'Destacar ${line.label}';
    void toggle() => setState(() => _highlight = active ? null : j);
    final small = space < 140;
    final leading = widget.readOnExplore ? 23.0 : 34.0;
    final secondarySize = switch (space) {
      < 140 => 17.0,
      < 200 when widget.axisPrefix.isNotEmpty => 16.0,
      _ => 23.0,
    };
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _swatch(line, widget.kind, compact: small),
            SizedBox(width: small ? 4 : 7),
            Expanded(
              child: Text(
                table ? line.label : line.legendLabel ?? line.label,
                style: t.label.copyWith(
                  color: active ? line.color : c.textSecondary,
                  fontWeight: FontWeight.w500,
                  fontSize: small ? 12 : 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: table
              ? null
              : MediaQuery.textScalerOf(context)
                    .scale(small || widget.readOnExplore ? 29 : 40),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              text,
              maxLines: 1,
              style: table
                  ? t.tableValue
                  : t.tableValue.copyWith(
                      height: 1.1,
                      color: active
                          ? line.color
                          : primary
                          ? c.textPrimary
                          : c.textSecondary,
                      fontWeight: primary ? FontWeight.w600 : FontWeight.w500,
                      fontSize: primary
                          ? (small ? 23 : leading)
                          : secondarySize,
                      letterSpacing: primary ? -.9 : -.45,
                      fontFeatures: CntTheme.tabular,
                    ),
            ),
          ),
        ),
      ],
    );
    return Semantics(
      label: resting ? line.label : '${line.label}, $text',
      excludeSemantics: true,
      button: interactive,
      selected: interactive ? active : null,
      onTap: interactive ? toggle : null,
      hint: interactive ? hint : null,
      child: interactive
          ? Tooltip(
              message: hint,
              child: InkWell(
                onTap: toggle,
                borderRadius: CntRadius.smallCorners,
                child: content,
              ),
            )
          : content,
    );
  }

  Widget _interactivePlot(
    BuildContext context,
    CntPlotLayout layout,
    double height,
    bool compact,
  ) {
    final scale = _Scale.forSeries(widget, height, layout.scale);
    if (scale == null) return _empty(context, height);
    final c = context.cnt;
    final area = layout.bounds(height);
    final canFloat = layout.width >= 500 * layout.scale || compact;
    int row(Offset point) => layout.start + layout.hit(point.dx);
    String describe(int i) => [
      widget.labels[i],
      for (final line in widget.series)
        '${line.label} ${widget.reading(line, i)}',
    ].join(', ');
    void commit() {
      final i = _preview.value;
      if (i != null) select(i);
    }

    return Focus(
      focusNode: _focus,
      onKeyEvent: _handleKey,
      child: Semantics(
        label: 'Gráfico',
        value: widget.totalLabel != null && _unchosen(null)
            ? [
                widget.totalLabel!,
                for (final line in widget.series)
                  '${line.label} ${widget.total(line)}',
              ].join(', ')
            : describe(index),
        increasedValue: index < last ? describe(index + 1) : null,
        decreasedValue: index > 0 ? describe(index - 1) : null,
        hint: 'Use as setas para consultar os períodos',
        onIncrease: index < last ? () => select(index + 1) : null,
        onDecrease: index > 0 ? () => select(index - 1) : null,
        onTap: widget.onBarTap == null ? null : () => widget.onBarTap!(index),
        child: MouseRegion(
          cursor: SystemMouseCursors.precise,
          onHover: (event) => preview(row(event.localPosition)),
          onExit: (_) => preview(null),
          child: GestureDetector(
            key: const ValueKey('cnt-plot'),
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: (event) {
              final point = event.localPosition;
              final i = row(point);
              _focus.requestFocus();
              if (i != index) CntHaptics.selection();
              select(i);
              if (widget.onBarTap != null && area.contains(point)) {
                final y = scale.valueAt(point.dy, area);
                final span = _extent(widget, i);
                if (y >= span.low &&
                    y <= span.high &&
                    (point.dx - layout.x(i - layout.start)).abs() <=
                        layout.rod(48) / 2) {
                  widget.onBarTap!(i);
                }
              }
            },
            onHorizontalDragStart: (event) => preview(row(event.localPosition)),
            onHorizontalDragUpdate: (event) =>
                preview(row(event.localPosition)),
            onHorizontalDragEnd: (_) => commit(),
            onHorizontalDragCancel: () => preview(null),
            child: SizedBox(
              height: height,
              width: layout.width,
              child: ExcludeSemantics(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: IgnorePointer(
                          child: _plot(context, widget, layout, scale, area),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: ValueListenableBuilder(
                        valueListenable: _preview,
                        builder: (context, hover, _) {
                          if (widget.totalLabel != null && _unchosen(hover)) {
                            return const SizedBox.shrink();
                          }
                          final i = hover ?? index;
                          final x = layout.x(i - layout.start);
                          return IgnorePointer(
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: _Cursor(
                                      widget,
                                      c,
                                      layout,
                                      scale,
                                      area,
                                      i,
                                      hover != null ||
                                          _pinned != null ||
                                          widget.selected != null,
                                    ),
                                  ),
                                ),
                                if (hover != null && canFloat)
                                  _tooltip(i, x, layout, height),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned.fill(
                      child: ListenableBuilder(
                        listenable: _focus,
                        builder: (_, _) => _focus.hasFocus
                            ? IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: CntRadius.controls,
                                    border: Border.all(
                                      color: c.focus,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tooltip(int i, double x, CntPlotLayout layout, double height) {
    final c = context.cnt, t = context.cntText;
    final width = math.min(
      layout.width - 8,
      (widget.axisPrefix.isEmpty ? 220 : 284) * layout.scale,
    );
    final left = x > layout.width / 2 ? x - width - 16 : x + 16;
    return Positioned(
      top: 6,
      bottom: math.min(6, height / 4),
      left: left.clamp(0, layout.width - width),
      width: width,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topLeft,
        child: Container(
          key: const ValueKey('cnt-chart-tooltip'),
          width: width,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: c.elevated,
            borderRadius: CntRadius.cards,
            border: Border.all(color: c.borderStrong),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.labels[i],
                style: t.labelSemiBold.copyWith(color: c.textPrimary),
              ),
              Divider(height: 18, color: c.borderSubtle),
              for (final line in widget.series)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      _swatch(line, widget.kind),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          line.label,
                          style: t.label.copyWith(fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.reading(line, i),
                        style: t.tableValue.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _swatch(CntSeries line, CntPlotKind kind, {bool compact = false}) {
  if (kind != CntPlotKind.line || compact) {
    return DecoratedBox(
      decoration: BoxDecoration(color: line.color, shape: BoxShape.circle),
      child: const SizedBox.square(dimension: 8),
    );
  }
  final dash = line.dash;
  final segments = dash == null
      ? 1
      : dash.first <= 3
      ? 4
      : 2;
  return SizedBox(
    width: 18,
    height: 12,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (int i = 0; i < segments; i++)
          Container(
            width: (18 - (segments - 1) * 3) / segments,
            height: 2.5,
            decoration: BoxDecoration(
              color: line.color,
              borderRadius: CntRadius.smallCorners,
            ),
          ),
      ],
    ),
  );
}

Widget _empty(BuildContext context, double height) => SizedBox(
  height: height,
  child: Center(
    child: Text('Sem dados para este período', style: context.cntText.body),
  ),
);

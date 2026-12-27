part of 'cnt_primitives.dart';

/// Shared interaction and indicator for content tabs and the mobile bar.
class CntTabButton extends StatelessWidget {
  const CntTabButton({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.chrome = false,
  });

  final bool selected, chrome;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final accent = chrome ? c.chromeActiveBar : c.primary;
    final divider = chrome ? c.chromeBorder : c.borderSubtle;
    // Straight lower corners keep the baseline continuous, including on press.
    return Semantics(
      button: true,
      child: CntPressable(
        onTap: onTap,
        selected: selected,
        haptic: CntHapticLevel.selection,
        focusColor: chrome ? c.focusOnChrome : c.focus,
        pressedScale: 1,
        // A lista de abas rola e recorta o que passa da borda.
        focusInset: true,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(CntRadius.control),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: selected
                  ? BorderSide(color: accent, width: 2)
                  : BorderSide(color: divider),
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Content navigation, with one rule for every screen. Tabs stay in one line
/// and scroll when they do not fit. From 768 px they align left, and [expand]
/// only fills the line below that. Enlarged text wraps, so no tab is hidden.
class CntUnderlineTabs<T> extends StatelessWidget {
  const CntUnderlineTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.expand = true,
    this.iconFor,
  });

  factory CntUnderlineTabs.labels({
    Key? key,
    required List<({T id, String label})> items,
    required T selected,
    required ValueChanged<T> onChanged,
    bool expand = false,
    IconData? Function(T)? iconFor,
  }) => CntUnderlineTabs<T>(
    key: key,
    items: [
      for (final item in items) (id: item.id, label: item.label, count: null),
    ],
    selected: selected,
    onChanged: onChanged,
    expand: expand,
    iconFor: iconFor,
  );

  final List<({T id, String label, int? count})> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expand;
  final IconData? Function(T)? iconFor;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final c = context.cnt, t = context.cntText;
    return LayoutBuilder(
      builder: (context, box) {
        final compact =
            box.maxWidth < 292 || (items.length > 2 && box.maxWidth < 420);
        final inset = compact ? 8.0 : 12.0;
        final labelStyle = compact ? t.labelStrong : t.bodyStrong;
        final countStyle = t.labelSemiBold.copyWith(
          fontSize: 11,
          fontFeatures: CntTheme.tabular,
        );
        final icons = [for (final item in items) iconFor?.call(item.id)];

        Widget button(int i) {
          final item = items[i];
          final active = item.id == selected;
          final color = active ? c.primary : c.textSecondary;
          return CntTabButton(
            selected: active,
            onTap: () => onChanged(item.id),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: inset, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icons[i] case final icon?) ...[
                    Icon(icon, size: 16, color: color),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      item.label,
                      textAlign: TextAlign.center,
                      style: labelStyle.copyWith(color: color),
                    ),
                  ),
                  if (item.count != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: active ? c.primarySoft : c.elevated,
                        borderRadius: CntRadius.controls,
                      ),
                      child: Text(
                        '${item.count}',
                        style: countStyle.copyWith(color: color),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        final buttons = List.generate(items.length, button);
        if (!box.hasBoundedWidth) {
          return Row(mainAxisSize: MainAxisSize.min, children: buttons);
        }
        final enlarged = MediaQuery.textScalerOf(context).scale(14) / 14 > 1.3;
        final fill = expand && MediaQuery.sizeOf(context).width < 768;
        Widget line() => _TabLine(
          selected: items.indexWhere((item) => item.id == selected),
          children: buttons,
        );
        if (!fill) return enlarged ? Wrap(children: buttons) : line();

        double measure(String text, TextStyle style) {
          final painter = TextPainter(
            text: TextSpan(
              text: text,
              style: DefaultTextStyle.of(context).style.merge(style),
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          final width = painter.width;
          painter.dispose();
          return width;
        }

        // Selection only changes ink, so tapping never moves a label or badge.
        final widths = [
          for (final (i, item) in items.indexed)
            (2 * inset +
                    measure(item.label, labelStyle) +
                    (icons[i] == null ? 0 : 22) +
                    (item.count == null
                        ? 0
                        : 18 + measure('${item.count}', countStyle)))
                .clamp(44.0, double.infinity)
                .toDouble(),
        ];
        final rows = <Widget>[];
        var start = 0;
        while (start < items.length) {
          var end = start + 1;
          var used = widths[start];
          while (end < items.length && used + widths[end] <= box.maxWidth) {
            used += widths[end++];
          }
          if (!enlarged && (end < items.length || used > box.maxWidth)) {
            return line();
          }
          // Prefer 2 + 2 or 3 + 2 when the last label would sit alone.
          if (end == items.length - 1 &&
              end - start >= 3 &&
              widths[end - 1] + widths[end] <= box.maxWidth) {
            end--;
            used -= widths[end];
          }
          final share = box.maxWidth / (end - start);
          final equal = widths.getRange(start, end).every((w) => w <= share);
          final extra = (box.maxWidth - used) / (end - start);
          rows.add(
            Row(
              children: [
                for (var i = start; i < end; i++)
                  SizedBox(
                    width: equal ? share : widths[i] + extra,
                    child: buttons[i],
                  ),
              ],
            ),
          );
          start = end;
        }
        return Column(mainAxisSize: MainAxisSize.min, children: rows);
      },
    );
  }
}

/// Keeps the selected tab in view without moving the page around it. A fading
/// edge shows that there are more tabs on that side.
class _TabLine extends StatefulWidget {
  const _TabLine({required this.selected, required this.children});
  final int selected;
  final List<Widget> children;

  @override
  State<_TabLine> createState() => _TabLineState();
}

class _TabLineState extends State<_TabLine> {
  final _scroll = ScrollController();
  final _active = GlobalKey();
  bool _before = false, _after = false;

  void _edges(ScrollMetrics metrics) {
    final before = metrics.extentBefore > 1, after = metrics.extentAfter > 1;
    if (before == _before && after == _after) return;
    setState(() {
      _before = before;
      _after = after;
    });
  }

  @override
  void initState() {
    super.initState();
    _reveal(animate: false);
  }

  @override
  void didUpdateWidget(_TabLine old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _reveal();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _reveal({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tab = _active.currentContext?.findRenderObject();
      if (!mounted || tab == null || !_scroll.hasClients) return;
      if (_scroll.position.maxScrollExtent <= 0) return;
      _scroll.position.ensureVisible(
        tab,
        alignment: .5,
        duration: animate && !MediaQuery.disableAnimationsOf(context)
            ? const Duration(milliseconds: 180)
            : Duration.zero,
      );
    });
  }

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    // A mouse has no sideways wheel, so dragging works for it too.
    behavior: ScrollConfiguration.of(context).copyWith(
      dragDevices: PointerDeviceKind.values.toSet(),
      scrollbars: false,
    ),
    child: NotificationListener<ScrollMetricsNotification>(
      onNotification: (note) {
        _edges(note.metrics);
        return false;
      },
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (note) {
          _edges(note.metrics);
          return false;
        },
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) {
            final edge = rect.width <= 0
                ? 0.0
                : (28 / rect.width).clamp(0.0, .5).toDouble();
            final ink = context.cnt.textPrimary,
                clear = ink.withValues(alpha: 0);
            return LinearGradient(
              colors: [_before ? clear : ink, ink, ink, _after ? clear : ink],
              stops: [0, edge, 1 - edge, 1],
            ).createShader(rect);
          },
          child: SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (i, tab) in widget.children.indexed)
                  i == widget.selected
                      ? KeyedSubtree(key: _active, child: tab)
                      : tab,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Compact choices for a period, scale or preference within the current tab.
class CntSegmentedTabs<T> extends StatelessWidget {
  const CntSegmentedTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.expand = false,
  });

  final List<({T id, String label})> items;
  final T? selected;
  final ValueChanged<T> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final c = context.cnt;
    final style = context.cntText.labelSemiBold.copyWith(
      fontSize: 13,
      letterSpacing: 0,
      fontFeatures: CntTheme.tabular,
    );
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);

    final inset = expand ? 4.0 : 10.0;
    Widget segment(({T id, String label}) item) {
      final active = item.id == selected;
      return CntPressable(
        borderRadius: CntRadius.panels,
        haptic: CntHapticLevel.selection,
        onTap: () => onChanged(item.id),
        selected: active,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          constraints: const BoxConstraints(minHeight: 36, minWidth: 40),
          padding: EdgeInsets.symmetric(horizontal: inset, vertical: 6),
          decoration: BoxDecoration(
            color: active ? c.primaryButtonBg : Colors.transparent,
            borderRadius: CntRadius.controls,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              item.label,
              textAlign: TextAlign.center,
              style: style.copyWith(
                color: active ? c.primaryButtonFg : c.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.fieldWell,
        borderRadius: CntRadius.panels,
        border: Border.all(
          color: c.highContrast ? c.borderStrong : c.borderSubtle,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: LayoutBuilder(
          builder: (context, box) {
            final buttons = items.map(segment).toList();
            if (!box.hasBoundedWidth) {
              return Row(mainAxisSize: MainAxisSize.min, children: buttons);
            }

            // Keep short rails compact. Balance rows when text is enlarged.
            var columns = items.length;
            var naturalWidth = 0.0;
            for (final item in items) {
              final painter = TextPainter(
                text: TextSpan(
                  text: item.label,
                  style: DefaultTextStyle.of(context).style.merge(style),
                ),
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )..layout();
              final width = (painter.width.ceil() + 2 * inset + 4).clamp(
                44,
                double.infinity,
              );
              painter.dispose();
              naturalWidth += width;
              columns = (box.maxWidth / width).floor().clamp(1, columns);
            }
            if (!expand && naturalWidth <= box.maxWidth) {
              return Wrap(alignment: WrapAlignment.center, children: buttons);
            }
            final rows = (items.length / columns).ceil();
            final perRow = (items.length / rows).ceil();
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i += perRow)
                  Row(
                    children: [
                      for (final button in buttons.skip(i).take(perRow))
                        Expanded(child: button),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

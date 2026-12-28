part of 'cnt_primitives.dart';

/// Uma aba, com alvo, foco e indicador próprio. Nas telas, use
/// [CntUnderlineTabs], em que o indicador desliza.
class CntTabButton extends StatelessWidget {
  const CntTabButton({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.chrome = false,
    this.enabled = true,
    this.indicator = true,
    this.focusNode,
  });

  final bool selected, chrome, enabled;

  /// Falso quando quem usa desenha o indicador. A linha de base continua.
  final bool indicator;
  final VoidCallback onTap;
  final FocusNode? focusNode;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final accent = chrome ? c.chromeActiveBar : c.primary;
    final divider = chrome ? c.chromeBorder : c.borderFaint;
    // Straight lower corners keep the baseline continuous, including on press.
    return Semantics(
      button: true,
      child: CntPressable(
        onTap: onTap,
        enabled: enabled,
        focusNode: focusNode,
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
              bottom: selected && indicator
                  ? BorderSide(color: accent, width: CntStroke.focus)
                  : BorderSide(color: divider),
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: CntSize.touch,
              minWidth: CntSize.touch,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Desenha a marca da opção escolhida em [mark], que desliza na troca. [cells]
/// são as áreas de todas as opções.
typedef _PaintMark = void Function(Canvas canvas, Rect? mark, List<Rect> cells);

/// O comum às abas e ao controle segmentado: a marca que desliza e as setas,
/// Home e End do teclado. Enter e espaço ativam a opção em foco.
class _TabStrip extends StatefulWidget {
  const _TabStrip({
    required this.selected,
    required this.enabled,
    required this.paint,
    required this.builder,
    this.behind = false,
    this.reveal = false,
  });

  /// Posição da escolhida, ou −1.
  final int selected;
  final List<bool> enabled;
  final _PaintMark paint;

  /// A marca fica atrás do texto.
  final bool behind;

  /// Rola até a escolhida, na abertura e na troca.
  final bool reveal;

  /// Cada opção usa o seu nó de foco e põe a sua chave na área da marca.
  final Widget Function(List<FocusNode> nodes, List<GlobalKey> keys) builder;

  @override
  State<_TabStrip> createState() => _TabStripState();
}

class _TabStripState extends State<_TabStrip>
    with SingleTickerProviderStateMixin {
  final _host = GlobalKey();
  final _nodes = <FocusNode>[];
  final _keys = <GlobalKey>[];
  late final _motion = AnimationController(vsync: this, value: 1);

  /// De onde a marca sai e onde foi desenhada por último.
  Rect? _from, _at;

  @override
  void initState() {
    super.initState();
    _motion.value = 1;
    _sync();
    if (widget.reveal) _reveal(animate: false);
  }

  @override
  void didUpdateWidget(_TabStrip old) {
    super.didUpdateWidget(old);
    _sync();
    if (old.selected == widget.selected) return;
    _from = _at;
    _motion.duration = CntMotion.of(context).base;
    _motion.forward(from: 0);
    if (widget.reveal) _reveal();
  }

  @override
  void dispose() {
    _motion.dispose();
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _sync() {
    final count = widget.enabled.length;
    while (_nodes.length < count) {
      _nodes.add(FocusNode());
      _keys.add(GlobalKey());
    }
    while (_nodes.length > count) {
      final node = _nodes.removeLast();
      _keys.removeLast();
      // O controle que o usa só sai da árvore no fim deste quadro.
      WidgetsBinding.instance.addPostFrameCallback((_) => node.dispose());
    }
  }

  /// Só a linha de abas rola. A página em volta não se move.
  void _reveal({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.selected < 0) return;
      final tab = _keys[widget.selected].currentContext?.findRenderObject();
      final row = Scrollable.maybeOf(context, axis: Axis.horizontal)?.position;
      if (tab == null || row == null || row.maxScrollExtent <= 0) return;
      row.ensureVisible(
        tab,
        alignment: .5,
        duration: animate ? CntMotion.of(context).base : Duration.zero,
        curve: CntMotion.standard,
      );
    });
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final at = _nodes.indexWhere((node) => node.hasFocus);
    if (at < 0) return KeyEventResult.ignored;
    final forward = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final (from, step) = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => (at, forward),
      LogicalKeyboardKey.arrowLeft => (at, -forward),
      LogicalKeyboardKey.home => (-1, 1),
      LogicalKeyboardKey.end => (0, -1),
      _ => (0, 0),
    };
    if (step == 0) return KeyEventResult.ignored;
    final count = _nodes.length;
    for (var i = 1; i <= count; i++) {
      final next = (from + step * i) % count;
      if (!widget.enabled[next]) continue;
      FocusTraversalPolicy.defaultTraversalRequestFocusCallback(_nodes[next]);
      break;
    }
    return KeyEventResult.handled;
  }

  void _paint(Canvas canvas) {
    final host = _host.currentContext?.findRenderObject();
    Rect? area(GlobalKey key) {
      final box = key.currentContext?.findRenderObject();
      return box is RenderBox && box.attached && box.hasSize && host != null
          ? MatrixUtils.transformRect(
              box.getTransformTo(host),
              Offset.zero & box.size,
            )
          : null;
    }

    final to = widget.selected < 0 ? null : area(_keys[widget.selected]);
    final from = _from;
    // Entre duas linhas, a marca troca de lugar sem atravessar o texto.
    _at = to == null || from == null || (from.top - to.top).abs() > 1
        ? to
        : Rect.lerp(from, to, CntMotion.standard.transform(_motion.value));
    widget.paint(canvas, _at, [for (final key in _keys) ?area(key)]);
  }

  @override
  Widget build(BuildContext context) {
    final painter = _MarkPainter(_paint, _motion);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: CustomPaint(
        key: _host,
        painter: widget.behind ? painter : null,
        foregroundPainter: widget.behind ? null : painter,
        child: widget.builder(_nodes, _keys),
      ),
    );
  }
}

/// Lê as áreas na hora de pintar, com o leiaute já pronto: a marca nunca fica
/// um quadro atrás do texto.
class _MarkPainter extends CustomPainter {
  _MarkPainter(this.draw, Listenable motion) : super(repaint: motion);

  final void Function(Canvas canvas) draw;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas);

  @override
  bool shouldRepaint(_MarkPainter old) => true;

  @override
  bool? hitTest(Offset position) => false;
}

double _textWidth(BuildContext context, String text, TextStyle style) {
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
    this.disabled = const {},
  });

  factory CntUnderlineTabs.labels({
    Key? key,
    required List<({T id, String label})> items,
    required T selected,
    required ValueChanged<T> onChanged,
    bool expand = false,
    IconData? Function(T)? iconFor,
    Set<T> disabled = const {},
  }) => CntUnderlineTabs<T>(
    key: key,
    items: [
      for (final item in items) (id: item.id, label: item.label, count: null),
    ],
    selected: selected,
    onChanged: onChanged,
    expand: expand,
    iconFor: iconFor,
    disabled: disabled,
  );

  final List<({T id, String label, int? count})> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expand;
  final IconData? Function(T)? iconFor;

  /// Abas que existem e não podem ser abertas agora.
  final Set<T> disabled;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final c = context.cnt, t = context.cntText;
    return LayoutBuilder(
      builder: (context, box) {
        final compact =
            box.maxWidth < 292 || (items.length > 2 && box.maxWidth < 420);
        final inset = compact ? CntSpace.x2 : CntSpace.x3;
        final strong = compact ? t.labelStrong : t.bodyStrong;
        final regular = (compact ? t.label : t.body).copyWith(
          color: c.textSecondary,
        );
        final icons = [for (final item in items) iconFor?.call(item.id)];
        // A largura é sempre a do rótulo escolhido, para a troca não mover nada.
        final labels = [
          for (final item in items)
            math
                .max(
                  _textWidth(context, item.label, strong),
                  _textWidth(context, item.label, regular),
                )
                .ceilToDouble(),
        ];

        Widget button(int i, FocusNode node, Key key) {
          final item = items[i];
          final active = item.id == selected;
          final style = active ? strong : regular;
          return KeyedSubtree(
            key: key,
            child: CntTabButton(
              selected: active,
              indicator: false,
              enabled: !disabled.contains(item.id),
              focusNode: node,
              onTap: () => onChanged(item.id),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: inset,
                  vertical: CntSpace.x2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: CntSpace.x1_5,
                  children: [
                    if (icons[i] case final icon?)
                      Icon(icon, size: CntSize.iconSm, color: style.color),
                    Flexible(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: labels[i]),
                        child: Text(
                          item.label,
                          textAlign: TextAlign.center,
                          style: style,
                        ),
                      ),
                    ),
                    if (item.count case final count?) CntCount(count),
                  ],
                ),
              ),
            ),
          );
        }

        Widget strip(
          Widget Function(List<Widget> buttons) layout, {
          bool reveal = false,
        }) => _TabStrip(
          selected: items.indexWhere((item) => item.id == selected),
          enabled: [for (final item in items) !disabled.contains(item.id)],
          reveal: reveal,
          paint: (canvas, mark, _) {
            if (mark == null) return;
            canvas.drawRect(
              Rect.fromLTRB(
                mark.left,
                mark.bottom - CntStroke.focus,
                mark.right,
                mark.bottom,
              ),
              Paint()..color = c.primary,
            );
          },
          builder: (nodes, keys) => layout([
            for (var i = 0; i < items.length; i++) button(i, nodes[i], keys[i]),
          ]),
        );

        if (!box.hasBoundedWidth) {
          return strip(
            (buttons) => Row(mainAxisSize: MainAxisSize.min, children: buttons),
          );
        }
        final enlarged = MediaQuery.textScalerOf(context).scale(14) / 14 > 1.3;
        final fill = expand && MediaQuery.sizeOf(context).width < 768;
        Widget line() => _TabLine(
          child: strip(reveal: true, (buttons) => Row(children: buttons)),
        );
        if (!fill) {
          return enlarged
              ? strip((buttons) => Wrap(children: buttons))
              : line();
        }

        final widths = [
          for (final (i, item) in items.indexed)
            (2 * inset +
                    labels[i] +
                    (icons[i] == null ? 0 : CntSize.iconSm + CntSpace.x1_5) +
                    (item.count == null
                        ? 0
                        : CntSpace.x1_5 +
                              CntCount.widthOf(context, item.count!)))
                .clamp(CntSize.touch, double.infinity)
                .toDouble(),
        ];
        final rows = <List<(int, double)>>[];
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
          rows.add([
            for (var i = start; i < end; i++)
              (i, equal ? share : widths[i] + extra),
          ]);
          start = end;
        }
        return strip(
          (buttons) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final row in rows)
                Row(
                  children: [
                    for (final (i, width) in row)
                      SizedBox(width: width, child: buttons[i]),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Rolagem da linha de abas. A borda esmaecida mostra que há mais daquele lado.
class _TabLine extends StatefulWidget {
  const _TabLine({required this.child});
  final Widget child;

  @override
  State<_TabLine> createState() => _TabLineState();
}

class _TabLineState extends State<_TabLine> {
  bool _before = false, _after = false;

  bool _edges(ScrollMetrics metrics) {
    final before = metrics.extentBefore > 1, after = metrics.extentAfter > 1;
    if (before != _before || after != _after) {
      setState(() {
        _before = before;
        _after = after;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    // A mouse has no sideways wheel, so dragging works for it too.
    behavior: ScrollConfiguration.of(context).copyWith(
      dragDevices: PointerDeviceKind.values.toSet(),
      scrollbars: false,
    ),
    child: NotificationListener<ScrollMetricsNotification>(
      onNotification: (note) => _edges(note.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (note) => _edges(note.metrics),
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
            scrollDirection: Axis.horizontal,
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}

/// Troca a visão do mesmo dado: período, escala ou forma. Com mais de cinco
/// opções, ou sem largura, a tela usa `CntFilterMenu`.
class CntSegmentedTabs<T> extends StatelessWidget {
  const CntSegmentedTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.expand = false,
    this.disabled = const {},
  });

  final List<({T id, String label})> items;
  final T? selected;
  final ValueChanged<T> onChanged;
  final bool expand;

  /// Opções que existem e não podem ser escolhidas agora.
  final Set<T> disabled;

  /// Do trilho ao polegar.
  static const _gap = CntSpace.x0_5;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final c = context.cnt, t = context.cntText;
    final strong = t.labelStrong.copyWith(fontFeatures: CntTheme.tabular);
    final regular = t.label.copyWith(fontFeatures: CntTheme.tabular);
    final inset = expand ? CntSpace.x1 : CntSpace.x3;
    final height = (context.cntDensity.compact ? 32 : 36) - 2 * _gap;
    // Sobre card o tom do trilho basta. Sobre a página e sobre `inset` ele some.
    final edged =
        c.highContrast || CntGround.of(context) != CntGroundTone.surface;

    Widget segment(int i, FocusNode node, Key key, {required bool fill}) {
      final item = items[i];
      final active = item.id == selected;
      final enabled = !disabled.contains(item.id);
      return MergeSemantics(
        child: Semantics(
          button: true,
          enabled: enabled,
          selected: active,
          child: CntTapTarget(
            focusNode: node,
            onTap: enabled ? () => onChanged(item.id) : null,
            builder: (context, states) {
              final veil = states.contains(WidgetState.pressed)
                  ? c.pressed
                  : states.contains(WidgetState.hovered) && !active
                  ? c.hover
                  : null;
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: _gap / 2,
                  vertical: _gap,
                ),
                child: CntFocusRing(
                  focused: states.contains(WidgetState.focused),
                  child: Container(
                    key: key,
                    width: fill ? double.infinity : null,
                    constraints: BoxConstraints(
                      minHeight: height,
                      minWidth: CntSize.touch - _gap,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: inset,
                      vertical: CntSpace.x1,
                    ),
                    decoration: BoxDecoration(
                      color: veil,
                      borderRadius: CntRadius.controls,
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        item.label,
                        textAlign: TextAlign.center,
                        style: active ? strong : regular,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    void paint(Canvas canvas, Rect? mark, List<Rect> cells) {
      if (cells.isEmpty) return;
      final track = CntRadius.panels.toRRect(
        cells.reduce((a, b) => a.expandToInclude(b)).inflate(_gap),
      );
      final edge = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = CntStroke.hairline;
      canvas.drawRRect(track, Paint()..color = c.elevated);
      if (edged) {
        canvas.drawRRect(
          track.deflate(CntStroke.hairline / 2),
          edge..color = c.highContrast ? c.borderStrong : c.borderSubtle,
        );
      }
      if (mark == null) return;
      final thumb = CntRadius.controls.toRRect(mark);
      canvas
        ..drawRRect(thumb, Paint()..color = c.card)
        ..drawRRect(
          thumb.deflate(CntStroke.hairline / 2),
          edge..color = c.highContrast ? c.primary : c.borderSubtle,
        );
    }

    Widget strip(
      Widget Function(List<Widget> buttons) layout, {
      required bool fill,
    }) => _TabStrip(
      selected: items.indexWhere((item) => item.id == selected),
      enabled: [for (final item in items) !disabled.contains(item.id)],
      behind: true,
      paint: paint,
      builder: (nodes, keys) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: _gap / 2),
        child: layout([
          for (var i = 0; i < items.length; i++)
            segment(i, nodes[i], keys[i], fill: fill),
        ]),
      ),
    );

    return LayoutBuilder(
      builder: (context, box) {
        if (!box.hasBoundedWidth) {
          return strip(
            fill: false,
            (buttons) => Row(mainAxisSize: MainAxisSize.min, children: buttons),
          );
        }

        // Keep short rails compact. Balance rows when text is enlarged.
        final room = box.maxWidth - _gap;
        var columns = items.length;
        var naturalWidth = 0.0;
        for (final item in items) {
          final width =
              (_textWidth(context, item.label, strong).ceil() +
                      2 * inset +
                      _gap)
                  .clamp(CntSize.touch, double.infinity);
          naturalWidth += width;
          columns = (room / width).floor().clamp(1, columns);
        }
        if (!expand && naturalWidth <= room) {
          return strip(
            fill: false,
            (buttons) =>
                Wrap(alignment: WrapAlignment.center, children: buttons),
          );
        }
        final rows = (items.length / columns).ceil();
        final perRow = (items.length / rows).ceil();
        return strip(
          fill: true,
          (buttons) => Column(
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
          ),
        );
      },
    );
  }
}

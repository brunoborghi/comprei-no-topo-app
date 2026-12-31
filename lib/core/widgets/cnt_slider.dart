part of 'cnt_primitives.dart';

/// Trilho de 4 px e polegar de 16. Setas movem um passo; Page Up e Page Down,
/// dez. O cálculo fica em [onChangeEnd], que o teclado também chama.
class CntSlider extends StatefulWidget {
  const CntSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.divisions,
    this.activeColor,
    this.padding,
    this.semanticFormatterCallback,
    this.reference,
  });

  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final int? divisions;
  final Color? activeColor;
  final EdgeInsetsGeometry? padding;
  final SemanticFormatterCallback? semanticFormatterCallback;

  /// Valor marcado no trilho, como a média ou a meta.
  final double? reference;

  @override
  State<CntSlider> createState() => _CntSliderState();
}

class _CntSliderState extends State<CntSlider> {
  bool _hovered = false, _focused = false, _dragging = false;

  void _page(int direction) {
    final span = widget.max - widget.min;
    final step = widget.divisions == null
        ? span * .05
        : span / widget.divisions!;
    final next = (widget.value + step * 10 * direction).clamp(
      widget.min,
      widget.max,
    );
    if (next == widget.value) return;
    widget.onChangeStart?.call(widget.value);
    widget.onChanged!(next);
    widget.onChangeEnd?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final accent = widget.activeColor ?? c.primary;
    final enabled = widget.onChanged != null;
    final reference = widget.reference;

    final slider = SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: _SliderTrack.height,
        trackShape: _SliderTrack(
          active: accent,
          // Em alto contraste, o trecho livre cheio ficaria perto da cor do outro.
          rest: c.highContrast ? c.elevated : c.borderControl,
          edge: c.highContrast ? c.borderControl : null,
          mark: c.textSecondary,
          reference: reference == null || widget.max <= widget.min
              ? null
              : (reference - widget.min) / (widget.max - widget.min),
        ),
        thumbShape: _SliderThumb(
          color: accent,
          edge: c.card,
          grown: enabled && (_hovered || _dragging),
        ),
        overlayShape: _SliderHalo(
          drag: enabled && _dragging ? c.primarySoft : null,
          ring: enabled && _focused ? c.focus : null,
        ),
        overlayColor: Colors.transparent,
      ),
      child: Slider(
        value: widget.value.clamp(widget.min, widget.max),
        min: widget.min,
        max: widget.max,
        divisions: widget.divisions,
        padding: widget.padding,
        semanticFormatterCallback: widget.semanticFormatterCallback,
        onChanged: !enabled
            ? null
            : (next) {
                if ((next - widget.value).abs() > 1e-6) {
                  CntHaptics.selection();
                }
                widget.onChanged!(next);
              },
        onChangeStart: (value) {
          setState(() => _dragging = true);
          widget.onChangeStart?.call(value);
        },
        onChangeEnd: (value) {
          setState(() => _dragging = false);
          widget.onChangeEnd?.call(value);
        },
      ),
    );
    if (!enabled) return Opacity(opacity: CntOpacity.disabled, child: slider);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.pageUp): () => _page(1),
        const SingleActivator(LogicalKeyboardKey.pageDown): () => _page(-1),
      },
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: slider,
        ),
      ),
    );
  }
}

/// As cores vêm prontas do tema do app; as do `SliderTheme` não são lidas.
class _SliderTrack extends SliderTrackShape with BaseSliderTrackShape {
  const _SliderTrack({
    required this.active,
    required this.rest,
    required this.edge,
    required this.mark,
    required this.reference,
  });

  static const height = CntSpace.x1;
  static const _markSize = Size(CntStroke.focus, 10);

  final Color active, rest, mark;

  /// Contorno do trecho livre.
  final Color? edge;

  /// Posição da marca, de 0 a 1.
  final double? reference;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final canvas = context.canvas;
    final track = CntRadius.pills.toRRect(rect);
    final rtl = textDirection == TextDirection.rtl;
    canvas.drawRRect(track, Paint()..color = rest);
    if (edge case final color?) {
      canvas.drawRRect(
        track.deflate(CntStroke.hairline / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntStroke.hairline
          ..color = color,
      );
    }
    canvas.drawRRect(
      CntRadius.pills.toRRect(
        rtl
            ? Rect.fromLTRB(thumbCenter.dx, rect.top, rect.right, rect.bottom)
            : Rect.fromLTRB(rect.left, rect.top, thumbCenter.dx, rect.bottom),
      ),
      Paint()..color = active,
    );
    if (reference case final at? when at >= 0 && at <= 1) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(
            rect.left + rect.width * (rtl ? 1 - at : at),
            rect.center.dy,
          ),
          width: _markSize.width,
          height: _markSize.height,
        ),
        Paint()..color = mark,
      );
    }
  }
}

class _SliderThumb extends SliderComponentShape {
  const _SliderThumb({
    required this.color,
    required this.edge,
    required this.grown,
  });

  static const radius = CntSize.iconSm / 2;
  final Color color, edge;
  final bool grown;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final size = grown ? CntSize.iconMd / 2 : radius;
    context.canvas
      ..drawCircle(center, size + CntStroke.focus, Paint()..color = edge)
      ..drawCircle(center, size, Paint()..color = color);
  }
}

/// Halo do arraste e anel de foco, em volta do polegar.
class _SliderHalo extends SliderComponentShape {
  const _SliderHalo({this.drag, this.ring});

  static const _reach = _SliderThumb.radius + CntSpace.x2;
  final Color? drag, ring;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(_reach);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    if (drag case final color?) {
      context.canvas.drawCircle(center, _reach, Paint()..color = color);
    }
    if (ring case final color?
        when FocusManager.instance.highlightMode ==
            FocusHighlightMode.traditional) {
      context.canvas.drawCircle(
        center,
        // Por fora do contorno do polegar crescido.
        CntSize.iconMd / 2 + CntStroke.focusOffset + CntStroke.focus / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntStroke.focus
          ..color = color,
      );
    }
  }
}

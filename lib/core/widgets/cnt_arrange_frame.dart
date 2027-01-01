part of 'cnt_arrange_board.dart';

/// Linha de controles do bloco no modo: alça, nome, largura e menu.
class _BlockHeader extends StatelessWidget {
  const _BlockHeader({
    required this.spec,
    required this.label,
    required this.live,
    required this.span,
    required this.lifted,
    required this.menu,
    required this.onChoose,
    required this.onLift,
    required this.onMove,
    required this.onDrop,
    required this.onCancel,
    required this.onKey,
    required this.onFocus,
  });

  final BlockSpec spec;

  /// Nome, posição e largura, para o leitor de tela.
  final String label;
  final bool live;

  /// Nula no celular e na coluna lateral.
  final CntSpan? span;
  final bool lifted;
  final List<CntMenuEntry<_Choice>> menu;
  final ValueChanged<_Choice> onChoose;
  final ValueChanged<Offset> onLift, onMove;
  final VoidCallback onDrop, onCancel;
  final KeyEventResult Function(KeyEvent event) onKey;
  final ValueChanged<bool> onFocus;

  @override
  Widget build(BuildContext context) {
    final actions = {
      for (final entry in menu)
        if (entry case CntMenuItem(
          value: (_Do.up || _Do.down || _Do.hide, _),
          enabled: true,
        ))
          CustomSemanticsAction(label: entry.label): () =>
              onChoose(entry.value),
    };
    return Row(
      children: [
        CntArrangeHandle(
          label: spec.title,
          lifted: lifted,
          onStart: onLift,
          onMove: onMove,
          onEnd: onDrop,
          onCancel: onCancel,
          onKey: onKey,
          onFocus: onFocus,
        ),
        const SizedBox(width: CntSpace.x1),
        Expanded(
          child: Semantics(
            container: true,
            liveRegion: live,
            label: label,
            customSemanticsActions: actions,
            excludeSemantics: true,
            child: Text(
              spec.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.cntText.labelStrong.copyWith(
                color: context.cnt.textPrimary,
              ),
            ),
          ),
        ),
        if (span case final span?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CntSpace.x2),
            child: ExcludeSemantics(child: CntBadge(span.label)),
          ),
        CntActionMenu<_Choice>(
          label: 'Opções de ${spec.title}',
          size: CntControlSize.lg,
          entries: menu,
          onSelected: onChoose,
        ),
      ],
    );
  }
}

/// Alça de largura, na borda direita do bloco.
class _WidthGrip extends StatefulWidget {
  const _WidthGrip({
    required this.label,
    required this.value,
    required this.active,
    required this.onStart,
    required this.onMove,
    required this.onEnd,
    required this.onCancel,
    required this.onKey,
  });

  final String label, value;
  final bool active;
  final ValueChanged<Offset> onStart, onMove;
  final VoidCallback onEnd, onCancel;
  final KeyEventResult Function(KeyEvent event) onKey;

  @override
  State<_WidthGrip> createState() => _WidthGripState();
}

class _WidthGripState extends State<_WidthGrip> {
  final _node = FocusNode(debugLabel: 'Alça de largura');
  bool _focused = false, _hovered = false;

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Semantics(
      slider: true,
      focusable: true,
      focused: _focused,
      onFocus: _node.requestFocus,
      label: widget.label,
      value: widget.value,
      child: Focus(
        focusNode: _node,
        includeSemantics: false,
        onKeyEvent: (_, event) => widget.onKey(event),
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: MouseRegion(
          cursor: SystemMouseCursors.resizeLeftRight,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: CntGrab(
            onStart: widget.onStart,
            onMove: widget.onMove,
            onEnd: widget.onEnd,
            onCancel: widget.onCancel,
            child: Align(
              alignment: Alignment.centerRight,
              child: CntFocusRing(
                focused: _focused,
                borderRadius: CntRadius.pills,
                child: SizedBox(
                  width: CntArrange.gripWidth,
                  height: CntArrange.gripLength,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.active || _hovered || _focused
                          ? c.primary
                          : c.borderControl,
                      borderRadius: CntRadius.pills,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Toque longo na faixa do título, só com o dedo.
class _HoldZone extends StatelessWidget {
  const _HoldZone({
    required this.onHold,
    required this.onMove,
    required this.onEnd,
    required this.onCancel,
    required this.child,
  });

  final ValueChanged<Offset>? onHold;
  final ValueChanged<Offset> onMove;
  final VoidCallback onEnd, onCancel;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    excludeFromSemantics: true,
    gestures: {
      if (onHold case final onHold?)
        _HoldRecognizer: GestureRecognizerFactoryWithHandlers<_HoldRecognizer>(
          _HoldRecognizer.new,
          (hold) => hold
            ..title = () {
              final box = context.findRenderObject();
              if (box is! RenderBox || !box.hasSize) return Rect.zero;
              return box.localToGlobal(Offset.zero) &
                  Size(box.size.width, CntSize.touch);
            }
            ..onLongPressStart = ((at) => onHold(at.globalPosition))
            ..onLongPressMoveUpdate = ((at) => onMove(at.globalPosition))
            ..onLongPressEnd = ((_) => onEnd())
            ..onLongPressCancel = onCancel,
        ),
    },
    child: child,
  );
}

class _HoldRecognizer extends LongPressGestureRecognizer {
  _HoldRecognizer()
    : super(
        duration: CntMotion.hold,
        supportedDevices: const {PointerDeviceKind.touch},
      );

  ValueGetter<Rect>? title;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      (title?.call().contains(event.position) ?? false) &&
      super.isPointerAllowed(event);
}

enum _Part { header, body, grip }

/// Junta os controles e o conteúdo. Fora do modo, tem o tamanho do conteúdo.
/// Dentro dele, recorta o conteúdo em [preview] e esmaece a base.
class _Frame extends SlottedMultiChildRenderObjectWidget<_Part, RenderBox> {
  const _Frame({
    required this.preview,
    required this.fade,
    required this.body,
    this.header,
    this.grip,
  });

  final double? preview;
  final Color fade;
  final Widget body;
  final Widget? header, grip;

  @override
  Iterable<_Part> get slots => _Part.values;

  @override
  Widget? childForSlot(_Part slot) => switch (slot) {
    _Part.header => header,
    _Part.body => body,
    _Part.grip => grip,
  };

  @override
  _RenderFrame createRenderObject(BuildContext context) =>
      _RenderFrame(preview, fade);

  @override
  void updateRenderObject(BuildContext context, _RenderFrame renderObject) =>
      renderObject
        ..preview = preview
        ..fade = fade;
}

class _RenderFrame extends RenderBox
    with SlottedContainerRenderObjectMixin<_Part, RenderBox> {
  _RenderFrame(this._preview, this._fade);

  double? _preview;
  set preview(double? value) {
    if (_preview == value) return;
    _preview = value;
    markNeedsLayout();
  }

  Color _fade;
  set fade(Color value) {
    if (_fade == value) return;
    _fade = value;
    markNeedsPaint();
  }

  final _clip = LayerHandle<ClipRectLayer>();
  double _bodyTop = 0, _bodyHeight = 0;

  RenderBox? get _header => childForSlot(_Part.header);
  RenderBox get _body => childForSlot(_Part.body)!;
  RenderBox? get _grip => childForSlot(_Part.grip);
  bool get _cut => _preview != null && _body.size.height > _bodyHeight;

  static void _place(RenderBox child, Offset at) =>
      (child.parentData! as BoxParentData).offset = at;

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! BoxParentData) child.parentData = BoxParentData();
  }

  @override
  void performLayout() {
    final preview = _preview;
    if (preview == null) {
      _body.layout(constraints, parentUsesSize: true);
      _bodyTop = 0;
      _bodyHeight = _body.size.height;
      _place(_body, Offset.zero);
      size = constraints.constrain(_body.size);
      return;
    }
    final width = constraints.maxWidth;
    final wide = BoxConstraints.tightFor(width: width);
    _bodyTop = 0;
    if (_header case final header?) {
      header.layout(
        wide.copyWith(minHeight: CntSize.touch),
        parentUsesSize: true,
      );
      _place(header, Offset.zero);
      _bodyTop = header.size.height + CntSpace.x1;
    }
    _body.layout(wide, parentUsesSize: true);
    _place(_body, Offset(0, _bodyTop));
    _bodyHeight = math.min(_body.size.height, preview);
    size = constraints.constrain(Size(width, _bodyTop + _bodyHeight));
    if (_grip case final grip?) {
      grip.layout(
        BoxConstraints.tight(
          Size(CntSize.touch, math.max(CntSize.touch, _bodyHeight)),
        ),
      );
      _place(grip, Offset(width - CntSize.touch, _bodyTop));
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    void child(RenderBox? box) {
      if (box == null) return;
      context.paintChild(
        box,
        offset + (box.parentData! as BoxParentData).offset,
      );
    }

    child(_header);
    // O recorte existe também fora do modo, folgado. Se ele entrasse e saísse, o
    // navegador recriaria o quadro embutido e o gráfico de velas recarregaria.
    final area = Rect.fromLTWH(0, _bodyTop, size.width, _bodyHeight);
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      _preview == null ? area.inflate(_loose) : area,
      (context, offset) => context.paintChild(
        _body,
        offset + (_body.parentData! as BoxParentData).offset,
      ),
      oldLayer: _clip.layer,
    );
    if (_cut) {
      final band = Rect.fromLTWH(
        offset.dx,
        offset.dy + _bodyTop + _bodyHeight - CntArrange.fade,
        size.width,
        CntArrange.fade,
      );
      context.canvas.drawRect(
        band,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [fadedInk(_fade, 0), _fade],
          ).createShader(band),
      );
    }
    child(_grip);
  }

  static const _loose = 10000.0;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [?_grip, ?_header, _body]) {
      if (child == _body &&
          _preview != null &&
          position.dy > _bodyTop + _bodyHeight) {
        continue;
      }
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    final Offset(:dx, :dy) = (child.parentData! as BoxParentData).offset;
    transform.translateByDouble(dx, dy, 0, 1);
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      child == _body && _preview != null
      ? Rect.fromLTWH(0, _bodyTop, size.width, _bodyHeight)
      : null;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _body.getMinIntrinsicWidth(height);
  @override
  double computeMaxIntrinsicWidth(double height) =>
      _body.getMaxIntrinsicWidth(height);
  @override
  double computeMinIntrinsicHeight(double width) =>
      _body.getMinIntrinsicHeight(width);
  @override
  double computeMaxIntrinsicHeight(double width) =>
      _body.getMaxIntrinsicHeight(width);

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}

part of 'cnt_arrange_board.dart';

/// Tudo o que decide onde cada bloco fica.
@immutable
class _Plan {
  const _Plan({
    required this.main,
    required this.side,
    required this.exact,
    required this.openSide,
    required this.beside,
    required this.columns,
    required this.gap,
    required this.rowGap,
    required this.sideWidth,
    required this.scale,
  });

  final List<PackItem> main, side;

  /// Os de largura escolhida pela pessoa.
  final Set<String> exact;
  final bool openSide;
  final int? beside;
  final int columns;
  final double gap, rowGap, scale;

  /// Nula, a do andaime.
  final double? sideWidth;

  bool get hasSide => side.isNotEmpty || openSide;

  @override
  bool operator ==(Object other) =>
      other is _Plan &&
      listEquals(other.main, main) &&
      listEquals(other.side, side) &&
      setEquals(other.exact, exact) &&
      other.openSide == openSide &&
      other.beside == beside &&
      other.columns == columns &&
      other.gap == gap &&
      other.rowGap == rowGap &&
      other.sideWidth == sideWidth &&
      other.scale == scale;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(main),
    Object.hashAll(side),
    Object.hashAllUnordered(exact),
    openSide,
    beside,
    columns,
    gap,
    rowGap,
    sideWidth,
    scale,
  );
}

class _SlotData extends ContainerBoxParentData<RenderBox> {
  String? id;

  /// Lugar do bloco no arranjo.
  Rect slot = Rect.zero;

  /// De onde ele vem, enquanto os vizinhos se acomodam.
  Offset? from;

  /// Blocos na mesma linha, contando este.
  int peers = 1;
}

class _Slot extends ParentDataWidget<_SlotData> {
  const _Slot({super.key, required this.id, required super.child});
  final String id;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as _SlotData;
    if (data.id == id) return;
    data.id = id;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _Board;
}

/// A camada de um bloco, que lembra a altura dele sem esticar. O conteúdo só é
/// montado quando o quadro mede a célula, e fica montado daí em diante.
class _Cell extends RenderObjectWidget {
  const _Cell({required this.child});
  final Widget child;

  @override
  _CellElement createElement() => _CellElement(this);

  @override
  _RenderCell createRenderObject(BuildContext context) => _RenderCell();
}

class _CellElement extends RenderObjectElement {
  _CellElement(_Cell super.widget);

  Element? _child;

  @override
  _RenderCell get renderObject => super.renderObject as _RenderCell;

  @override
  void mount(Element? parent, Object? newSlot) {
    super.mount(parent, newSlot);
    renderObject._wake = _wake;
  }

  /// Durante a medida, como nas listas do Flutter.
  void _wake() => owner!.buildScope(this, () {
    _child = updateChild(null, (widget as _Cell).child, null);
  });

  @override
  void update(_Cell newWidget) {
    super.update(newWidget);
    if (!renderObject.asleep) {
      _child = updateChild(_child, newWidget.child, null);
    }
  }

  @override
  void unmount() {
    renderObject._wake = null;
    super.unmount();
  }

  @override
  void visitChildren(ElementVisitor visitor) {
    if (_child case final child?) visitor(child);
  }

  @override
  void forgetChild(Element child) {
    _child = null;
    super.forgetChild(child);
  }

  @override
  void insertRenderObjectChild(RenderBox child, Object? slot) =>
      renderObject.child = child;

  @override
  void moveRenderObjectChild(RenderBox child, Object? from, Object? to) {}

  @override
  void removeRenderObjectChild(RenderBox child, Object? slot) =>
      renderObject.child = null;
}

class _RenderCell extends RenderProxyBox {
  double? _width, _natural;

  /// Monta o conteúdo. Nula depois de montado.
  VoidCallback? _wake;
  bool get asleep => _wake != null;

  @override
  void performLayout() {
    if (_wake case final wake?) {
      _wake = null;
      invokeLayoutCallback<BoxConstraints>((_) => wake());
    }
    super.performLayout();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  void markNeedsLayout() {
    _natural = null;
    super.markNeedsLayout();
  }

  double naturalHeight(double width) {
    if (_natural case final known? when _width == width) return known;
    layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
    _width = width;
    return _natural = size.height;
  }
}

class _Board extends MultiChildRenderObjectWidget {
  const _Board({
    super.key,
    required this.plan,
    required this.held,
    required this.sizing,
    required this.sizingSpan,
    required this.float,
    required this.settle,
    required this.colors,
    required this.view,
    required super.children,
  });

  final _Plan plan;
  final String? held, sizing;
  final CntSpan? sizingSpan;
  final ValueNotifier<Offset?> float;
  final Animation<double> settle;
  final CntColors colors;

  /// A rolagem em volta e a altura da janela. Nula, monta tudo.
  final ({ScrollPosition scroll, double height})? view;

  @override
  _RenderBoard createRenderObject(BuildContext context) =>
      _RenderBoard(float, settle)..configure(this);

  @override
  void updateRenderObject(BuildContext context, _RenderBoard renderObject) =>
      renderObject.configure(this);
}

class _RenderBoard extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SlotData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SlotData> {
  _RenderBoard(this._float, this._settle);

  final ValueNotifier<Offset?> _float;
  final Animation<double> _settle;
  late _Plan _plan;
  late CntColors _colors;
  String? _held, _sizing;
  CntSpan? _sizingSpan;

  /// Faixa da coluna lateral, com a calha à esquerda dela. Nula sem coluna.
  Rect? sideArea;
  double _mainWidth = 0;

  ({ScrollPosition scroll, double height})? _view;

  /// Até onde os blocos já precisaram estar montados, a partir do topo do
  /// quadro. Nunca diminui.
  double _reach = 0;

  void configure(_Board widget) {
    if (!_ready || _plan != widget.plan) {
      _plan = widget.plan;
      markNeedsLayout();
    }
    if (!_ready || _view != widget.view) {
      if (attached) _view?.scroll.removeListener(_scrolled);
      _view = widget.view;
      if (attached) _view?.scroll.addListener(_scrolled);
      markNeedsLayout();
    }
    if (_ready &&
        _held == widget.held &&
        _sizing == widget.sizing &&
        _sizingSpan == widget.sizingSpan &&
        _colors == widget.colors) {
      return;
    }
    _held = widget.held;
    _sizing = widget.sizing;
    _sizingSpan = widget.sizingSpan;
    _colors = widget.colors;
    _ready = true;
    markNeedsPaint();
  }

  bool _ready = false;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _float.addListener(_moved);
    _settle.addListener(_moved);
    _view?.scroll.addListener(_scrolled);
  }

  @override
  void detach() {
    _float.removeListener(_moved);
    _settle.removeListener(_moved);
    _view?.scroll.removeListener(_scrolled);
    super.detach();
  }

  void _moved() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SlotData) child.parentData = _SlotData();
  }

  static _SlotData _of(RenderBox child) => child.parentData! as _SlotData;
  static bool _asleep(RenderBox child) => (child as _RenderCell).asleep;

  bool _waiting = false;

  /// A rolagem avisa antes da medida do mesmo quadro: o bloco que chega à tela
  /// já aparece montado.
  void _scrolled() => _look(RenderAbstractViewport.defaultCacheExtent);

  /// Monta o que está à vista e até [beyond] depois dela.
  void _look(double beyond) {
    final scroll = _view?.scroll;
    if (!_waiting || scroll == null || !hasSize || !scroll.hasPixels) return;
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (attached) _look(beyond);
      });
      return;
    }
    final top = RenderAbstractViewport.maybeOf(this)
        ?.getOffsetToReveal(this, 0)
        .offset;
    if (top == null) return;
    final reach = scroll.pixels + scroll.viewportDimension + beyond - top;
    if (reach <= _reach) return;
    _reach = reach;
    markNeedsLayout();
  }

  /// A altura do que a página já mediu acima do quadro. É o mínimo: o que não dá
  /// para saber daqui só faz montar um pouco a mais.
  double _above() {
    var height = 0.0;
    RenderObject child = this;
    for (
      var at = parent;
      at != null && at is! RenderAbstractViewport;
      child = at, at = at.parent
    ) {
      if (at is RenderSliver) {
        final before = at.constraints.precedingScrollExtent;
        return before.isFinite ? height + before : height;
      }
      if (at is! RenderFlex || at.direction != Axis.vertical) continue;
      var before = at.childBefore(child as RenderBox);
      for (; before != null; before = at.childBefore(before)) {
        if (before.hasSize) height += before.size.height + at.spacing;
      }
    }
    return height;
  }

  Map<String, RenderBox> get _byId => {
    for (var child = firstChild; child != null; child = childAfter(child))
      _of(child).id!: child,
  };

  Rect slotOf(String id) => _of(_byId[id]!).slot;

  bool sharesRow(String id) => _of(_byId[id]!).peers > 1;

  /// O bloco mais perto de [point]. Dentro dele, a distância é zero.
  String? nearest(Offset point, {required Set<String> among}) {
    String? best;
    var least = double.infinity;
    for (final MapEntry(key: id, value: child) in _byId.entries) {
      if (!among.contains(id)) continue;
      final Rect(:left, :top, :right, :bottom) = _of(child).slot;
      final dx = math.max(0, math.max(left - point.dx, point.dx - right));
      final dy = math.max(0, math.max(top - point.dy, point.dy - bottom));
      final distance = (dx * dx + dy * dy).toDouble();
      if (distance < least) (best, least) = (id, distance);
    }
    return best;
  }

  /// A área em que o bloco está: a principal, ao lado da coluna, ou a tela toda.
  double _areaOf(String id) {
    final side = sideArea;
    return side != null && slotOf(id).top < side.bottom
        ? _mainWidth
        : size.width;
  }

  double spanWidth(String id, CntSpan span) =>
      columnWidth(span.columns, width: _areaOf(id), gap: _plan.gap);

  /// Guarda onde cada bloco está à vista, antes de mudar o arranjo.
  void hold() {
    for (final child in _byId.values) {
      _of(child).from = _visual(child);
    }
  }

  Offset _visual(RenderBox child) {
    final data = _of(child);
    if (data.id == _held) {
      if (_float.value case final at?) return at;
    }
    final from = data.from;
    if (from == null || _settle.isCompleted) return data.slot.topLeft;
    return Offset.lerp(
      from,
      data.slot.topLeft,
      CntMotion.standard.transform(_settle.value),
    )!;
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final _Plan(:gap, :rowGap) = _plan;
    final byId = _byId;
    if (_view case (:final scroll, :final height)) {
      // O Flutter só deixa ler a medida dos outros dentro deste aviso.
      invokeLayoutCallback<BoxConstraints>((_) {
        final pixels = scroll.hasPixels ? scroll.pixels : 0.0;
        _reach = math.max(_reach, pixels + height - _above());
      });
    } else {
      _reach = double.infinity;
    }
    _waiting = false;
    var known = 0.0, rows = 0;

    /// Monta a linha que chega à tela. As outras ocupam a altura média.
    double measure(List<PackCell> row, Offset at, double width) {
      final far =
          rows > 0 &&
          at.dy > _reach &&
          row.every((cell) => _asleep(byId[cell.id]!));
      if (far) _waiting = true;
      final height = _layoutRow(
        row,
        byId,
        at,
        width,
        assumed: far ? known / rows : null,
      );
      if (!far) (known, rows) = (known + height, rows + 1);
      return height;
    }

    double stack(
      List<List<PackCell>> lines,
      double left,
      double top,
      double width,
    ) {
      var y = top;
      for (final row in lines) {
        if (y > top) y += rowGap;
        y += measure(row, Offset(left, y), width);
      }
      return y;
    }

    List<List<PackCell>> pack(Iterable<PackItem> items, double width) =>
        packRows(
          items.toList(),
          width: width,
          gap: gap,
          columns: _plan.columns,
          scale: _plan.scale,
          exact: _plan.exact,
        );

    var y = 0.0;
    var rest = _plan.main;
    sideArea = null;
    _mainWidth = width;
    if (_plan.hasSide) {
      final side = _plan.sideWidth ?? CntPageScaffold.asideFor(width);
      final beside = _plan.beside ?? _plan.main.length;
      _mainWidth = width - side - gap;
      rest = _plan.main.skip(beside).toList();
      final main = stack(
        pack(_plan.main.take(beside), _mainWidth),
        0,
        0,
        _mainWidth,
      );
      final column = stack(
        [
          for (final item in _plan.side)
            [(id: item.id, columns: CntSpan.full.columns)],
        ],
        _mainWidth + gap,
        0,
        side,
      );
      y = math.max(main, column);
      sideArea = Rect.fromLTRB(_mainWidth + gap / 2, 0, width, y);
    }
    if (rest.isNotEmpty) {
      y = stack(pack(rest, width), 0, y > 0 ? y + rowGap : 0, width);
    }
    size = constraints.constrain(Size(width, y));
  }

  /// Devolve a altura da linha. Blocos lado a lado têm a mesma altura. Com
  /// [assumed], a linha só reserva essa altura, e os blocos seguem por montar.
  double _layoutRow(
    List<PackCell> row,
    Map<String, RenderBox> byId,
    Offset at,
    double width, {
    double? assumed,
  }) {
    final gap = _plan.gap;
    final peers = rowPeers(row);
    final widths = [
      for (final cell in row)
        peers == 1
            ? width
            : cellWidth(cell.columns, width: width, gap: gap, peers: peers),
    ];
    // Só o bloco que mudou é medido de novo. Os outros mantêm a medida, e uma
    // mudança num deles não repinta a linha de outro.
    final natural = [
      if (assumed == null)
        for (final (i, cell) in row.indexed)
          (byId[cell.id]! as _RenderCell).naturalHeight(widths[i]),
    ];
    final height = assumed ?? natural.reduce(math.max);
    var x = at.dx;
    for (final (i, cell) in row.indexed) {
      final child = byId[cell.id]!;
      if (assumed == null) {
        child.layout(
          height - natural[i] > .5
              // A folga deixa o filho crescer depois sem estourar a linha.
              ? BoxConstraints(
                  minWidth: widths[i],
                  maxWidth: widths[i],
                  minHeight: height,
                  maxHeight: height + precisionErrorTolerance,
                )
              : BoxConstraints.tightFor(width: widths[i]),
          parentUsesSize: true,
        );
      }
      _of(child)
        ..slot = Rect.fromLTWH(x, at.dy, widths[i], height)
        ..offset = Offset(x, at.dy)
        ..peers = row.length;
      x += widths[i] + gap;
    }
    return height;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // O que está acima pode encolher sem rolar nem medir o quadro de novo.
    if (_waiting) _look(0);
    RenderBox? top;
    if (_sizing case final id?) _paintGuides(context.canvas, offset, id);
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_asleep(child)) continue;
      if (_of(child).id == _held) {
        top = child;
      } else {
        context.paintChild(child, offset + _visual(child));
      }
    }
    if (top != null) {
      final at = offset + _visual(top);
      _paintDashes(context.canvas, _of(top).slot.shift(offset));
      final plate = (at & top.size).inflate(CntSpace.x2);
      CntElevation.floating
          .shape(_colors, CntRadius.cards)
          .paint(context.canvas, plate);
      context.canvas.drawRRect(
        CntRadius.cards.toRRect(plate),
        Paint()..color = CntElevation.floating.surface(_colors),
      );
      context.paintChild(top, at);
    }
    if (_sizing case final id?) {
      final slot = slotOf(id).shift(offset);
      _paintDashes(
        context.canvas,
        Rect.fromLTWH(
          slot.left,
          slot.top,
          math.min(
            spanWidth(id, _sizingSpan!),
            offset.dx + size.width - slot.left,
          ),
          slot.height,
        ),
      );
    }
  }

  /// O mesmo traço do nível do topo, em volta do lugar em que o bloco cai.
  void _paintDashes(Canvas canvas, Rect rect) {
    final paint = Paint()
      ..color = _colors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntStroke.emphasis;
    final outline = Path()
      ..addRRect(CntRadius.cards.toRRect(rect.deflate(CntStroke.hairline)));
    for (final side in outline.computeMetrics()) {
      for (final (start, end) in dashSpans(side.length, CntArrange.dash)) {
        canvas.drawPath(side.extractPath(start, end), paint);
      }
    }
  }

  void _paintGuides(Canvas canvas, Offset offset, String id) {
    final slot = slotOf(id).shift(offset), width = _areaOf(id);
    final paint = Paint()..color = _colors.primarySoft;
    final column = columnWidth(1, width: width, gap: _plan.gap);
    for (var i = 0; i < CntSpan.full.columns; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          offset.dx + i * (column + _plan.gap),
          slot.top,
          column,
          slot.height,
        ),
        paint,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final children = _byId;
    final held = children.remove(_held);
    for (final child in [?held, ...children.values]) {
      if (_asleep(child)) continue;
      final hit = result.addWithPaintOffset(
        offset: _visual(child),
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    for (final child in _byId.values) {
      if (!_asleep(child)) visitor(child);
    }
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final Offset(:dx, :dy) = _visual(child);
    transform.translateByDouble(dx, dy, 0, 1);
  }
}

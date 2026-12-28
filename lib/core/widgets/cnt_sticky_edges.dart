import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Conteúdo com cabeçalho e rodapé que ficam à vista enquanto a rolagem em
/// volta passa por ele. A posição é resolvida na pintura, sem novo layout.
class CntStickyEdges extends MultiChildRenderObjectWidget {
  CntStickyEdges({
    super.key,
    Widget? header,
    required Widget body,
    Widget? footer,
    this.pinned = true,
    required this.background,
  }) : super(
         children: [
           header ?? const SizedBox.shrink(),
           body,
           footer ?? const SizedBox.shrink(),
         ],
       );

  final bool pinned;

  /// Atrás do cabeçalho e do rodapé enquanto cobrem o conteúdo.
  final Color background;

  ScrollableState? _scrollable(BuildContext context) =>
      pinned ? Scrollable.maybeOf(context, axis: Axis.vertical) : null;

  @override
  RenderCntStickyEdges createRenderObject(BuildContext context) =>
      RenderCntStickyEdges(_scrollable(context), background);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderCntStickyEdges renderObject,
  ) => renderObject
    ..scrollable = _scrollable(context)
    ..background = background;
}

class _EdgeParentData extends ContainerBoxParentData<RenderBox> {}

class RenderCntStickyEdges extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EdgeParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EdgeParentData> {
  RenderCntStickyEdges(this._scrollable, this._background);

  ScrollableState? _scrollable;
  ScrollPosition? _position;
  set scrollable(ScrollableState? value) {
    _scrollable = value;
    if (attached) _listen();
    markNeedsPaint();
  }

  Color _background;
  set background(Color value) {
    if (value == _background) return;
    _background = value;
    markNeedsPaint();
  }

  void _listen() {
    final next = _scrollable?.position;
    if (identical(next, _position)) return;
    _position?.removeListener(_scrolled);
    _position = next?..addListener(_scrolled);
  }

  void _scrolled() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _listen();
  }

  @override
  void detach() {
    _position?.removeListener(_scrolled);
    _position = null;
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EdgeParentData) {
      child.parentData = _EdgeParentData();
    }
  }

  RenderBox get _header => firstChild!;
  RenderBox get _body => childAfter(_header)!;
  RenderBox get _footer => lastChild!;

  @override
  void performLayout() {
    var height = 0.0;
    final width = constraints.maxWidth;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      (child.parentData! as _EdgeParentData).offset = Offset(0, height);
      height += child.size.height;
    }
    size = constraints.constrain(Size(width, height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    var height = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      height += child
          .getDryLayout(BoxConstraints.tightFor(width: width))
          .height;
    }
    return constraints.constrain(Size(width, height));
  }

  /// Quanto cada borda se afasta do próprio lugar.
  (double, double) get _shift {
    final view = _position == null || !(_scrollable?.mounted ?? false)
        ? null
        : _scrollable!.context.findRenderObject();
    if (view is! RenderBox || !view.hasSize || !hasSize) return (0, 0);
    final top = localToGlobal(Offset.zero, ancestor: view).dy;
    final room = _body.size.height;
    return (
      (-top).clamp(0.0, room),
      (view.size.height - top - size.height).clamp(-room, 0.0),
    );
  }

  Offset _offsetOf(RenderBox child) {
    final (down, up) = _shift;
    return (child.parentData! as _EdgeParentData).offset +
        Offset(
          0,
          child == _header
              ? down
              : child == _footer
              ? up
              : 0,
        );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.paintChild(_body, offset + _offsetOf(_body));
    final (down, up) = _shift;
    for (final (child, shift) in [(_header, down), (_footer, up)]) {
      if (child.size.isEmpty) continue;
      final at = offset + _offsetOf(child);
      if (shift != 0) {
        context.canvas.drawRect(at & child.size, Paint()..color = _background);
      }
      context.paintChild(child, at);
    }
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final offset = _offsetOf(child);
    transform.translateByDouble(offset.dx, offset.dy, 0, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_header, _footer, _body]) {
      final hit = result.addWithPaintOffset(
        offset: _offsetOf(child),
        position: position,
        hitTest: (result, position) =>
            child.hitTest(result, position: position),
      );
      if (hit) return true;
      // A faixa presa cobre as linhas de baixo mesmo onde não tem controle.
      if (child != _body &&
          (_offsetOf(child) & child.size).contains(position)) {
        return true;
      }
    }
    return false;
  }
}

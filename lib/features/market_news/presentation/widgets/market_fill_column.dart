import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Um bloco e, abaixo dele, outro que recebe como altura mínima o que falta para
/// a altura mínima de quem está em volta. É como as velas ocupam a altura que
/// sobra da janela sem que a tela precise saber a altura do que vem antes.
class MarketFillColumn extends MultiChildRenderObjectWidget {
  MarketFillColumn({super.key, required Widget above, required Widget fill})
    : super(children: [above, fill]);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFillColumn();
}

class _FillParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderFillColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FillParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FillParentData> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FillParentData) {
      child.parentData = _FillParentData();
    }
  }

  @override
  void performLayout() {
    final above = firstChild!, fill = lastChild!;
    final width = constraints.maxWidth;
    above.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
    final top = above.size.height;
    fill.layout(
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        minHeight: math.max(0, constraints.minHeight - top),
      ),
      parentUsesSize: true,
    );
    (fill.parentData! as _FillParentData).offset = Offset(0, top);
    size = constraints.constrain(Size(width, top + fill.size.height));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

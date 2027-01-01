import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A primeira dobra de uma tela organizável. O [MarketFoldEnd] dentro dela
/// recebe como altura mínima o que falta, do lugar em que está, até [height]. A
/// ordem dos blocos é da pessoa, e por isso a posição só se sabe depois de
/// acomodar todos.
class MarketFold extends SingleChildRenderObjectWidget {
  const MarketFold({super.key, required this.height, required super.child});

  /// Nula, vale a última altura: no modo Organizar os blocos ficam recortados.
  final double? height;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFold(height);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderFold).height = height;
}

/// O bloco que vai até o fim da dobra. Sem [fills], tem a altura do conteúdo.
class MarketFoldEnd extends SingleChildRenderObjectWidget {
  const MarketFoldEnd({super.key, required this.fills, required super.child});

  final bool fills;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFoldEnd(fills);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderFoldEnd).fills = fills;
}

class _RenderFold extends RenderProxyBox {
  _RenderFold(this._height);

  double? _height;
  set height(double? value) {
    if (_height == value) return;
    _height = value;
    markNeedsLayout();
  }

  _RenderFoldEnd? _end;

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints, parentUsesSize: true);
    final height = _height, end = _end;
    if (height != null && end != null && end.fills) {
      final rest = math.max(0.0, height - end.topIn(this));
      if (rest != end.rest) {
        invokeLayoutCallback<BoxConstraints>((_) => end.rest = rest);
        child.layout(constraints, parentUsesSize: true);
      }
    }
    size = child.size;
  }
}

class _RenderFoldEnd extends RenderProxyBox {
  _RenderFoldEnd(this._fills);

  bool _fills;
  bool get fills => _fills;
  set fills(bool value) {
    if (_fills == value) return;
    _fills = value;
    markNeedsLayout();
  }

  /// O que falta para o fim da dobra.
  double get rest => _rest;
  double _rest = 0;
  set rest(double value) {
    _rest = value;
    markNeedsLayout();
  }

  _RenderFold? _fold;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    RenderObject? above = parent;
    while (above != null && above is! _RenderFold) {
      above = above.parent;
    }
    _fold = above as _RenderFold?;
    _fold?._end = this;
  }

  @override
  void detach() {
    if (_fold?._end == this) _fold!._end = null;
    _fold = null;
    super.detach();
  }

  /// Onde o bloco ficou, e não onde aparece: ele pode estar a caminho do lugar
  /// novo.
  double topIn(RenderObject fold) {
    var top = 0.0;
    RenderObject at = this;
    while (at != fold) {
      if (at.parentData case final BoxParentData data) top += data.offset.dy;
      at = at.parent!;
    }
    return top;
  }

  @override
  void performLayout() {
    child!.layout(
      fills
          ? constraints.copyWith(
              minHeight: constraints.constrainHeight(
                math.max(constraints.minHeight, rest),
              ),
            )
          : constraints,
      parentUsesSize: true,
    );
    size = child!.size;
  }
}

/// Com [divided], a linha que separa este bloco do anterior ocupa o intervalo
/// entre os dois, em vez de somar ao intervalo.
class MarketDivided extends StatelessWidget {
  const MarketDivided({super.key, required this.divided, required this.child});

  final bool divided;
  final Widget child;

  @override
  Widget build(BuildContext context) => _PullUp(
    by: divided ? context.cntDensity.sectionGap : 0,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // O lugar na coluna é fixo: o bloco não perde o estado.
        if (divided)
          const CntDivider(gap: CntSpace.x6)
        else
          const SizedBox.shrink(),
        child,
      ],
    ),
  );
}

/// Sobe o conteúdo em [by] e encolhe o bloco na mesma medida.
class _PullUp extends SingleChildRenderObjectWidget {
  const _PullUp({required this.by, required super.child});
  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPullUp(by);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderPullUp).by = by;
}

class _RenderPullUp extends RenderShiftedBox {
  _RenderPullUp(this._by) : super(null);

  double _by;
  set by(double value) {
    if (_by == value) return;
    _by = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!
      ..layout(
        constraints.copyWith(
          minHeight: constraints.minHeight + _by,
          maxHeight: constraints.maxHeight + _by,
        ),
        parentUsesSize: true,
      );
    (child.parentData! as BoxParentData).offset = Offset(0, -_by);
    size = constraints.constrain(
      Size(child.size.width, math.max(0, child.size.height - _by)),
    );
  }
}

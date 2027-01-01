import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// O que o realce de um alvo mede com o ponteiro em cima, em pixels do próprio
/// alvo. Nulo é "não se aplica".
class Breath {
  Breath(
    this.name,
    this.veil,
    this.content,
    this.arrows,
    this.covered,
    this.beside,
  );

  /// Os primeiros textos do alvo, para achá-lo na tela.
  final String name;
  final Rect veil, content;

  /// Setas à vista, com a distância até o texto vizinho e até a borda.
  final List<({double? text, double edge})> arrows;

  /// Texto de fora do alvo que o realce encobre.
  final List<String> covered;

  /// Do realce ao texto de fora mais próximo, na mesma linha.
  final double? beside;

  double get left => content.left - veil.left;
  double get right => veil.right - content.right;
  double get top => content.top - veil.top;
  double get bottom => veil.bottom - content.bottom;
}

final _arrows = {
  LucideIcons.chevronRight,
  LucideIcons.arrowRight,
  LucideIcons.externalLink,
};

/// Põe o ponteiro no meio de [target] e mede. Nulo quando nada realça.
Future<Breath?> breathOf(
  WidgetTester tester,
  TestGesture mouse,
  Element target,
) async {
  final box = target.renderObject! as RenderBox;
  // Numa faixa que rola de lado, o alvo vai para o meio, longe do recorte.
  if (Scrollable.maybeOf(target, axis: Axis.horizontal) case final row?) {
    // Duas vezes: a primeira tira o realce do alvo anterior, que pode mudar a
    // largura da faixa.
    for (var i = 0; i < 2; i++) {
      await row.position.ensureVisible(box, alignment: .5);
      await tester.pump();
    }
  }
  await mouse.moveTo(box.localToGlobal(box.size.center(Offset.zero)));
  await tester.pump();
  await tester.pump(CntMotion.regular.fast);
  if (!target.mounted) return null;
  final under = tester.hitTestOnBinding(
    box.localToGlobal(box.size.center(Offset.zero)),
  );
  // Outra camada está por cima, ou o alvo está fora da tela.
  if (!under.path.any((entry) => entry.target == box)) return null;
  final veil = _veilOf(target);
  if (veil == null) {
    if (target.widget is CntTapTarget) return null;
    fail('Sem realce: $target');
  }

  final toBox = Matrix4.tryInvert(box.getTransformTo(null))!;
  Rect local(Rect global) => MatrixUtils.transformRect(toBox, global);
  Rect? content;
  void add(Rect rect) => content = content?.expandToInclude(rect) ?? rect;
  final texts = <(Rect, String)>[], arrows = <Rect>[];

  void visit(Element element) {
    final object = element.renderObject;
    final widget = element.widget;
    if (widget is Opacity && widget.opacity == 0) return;
    if (widget is AnimatedOpacity && widget.opacity == 0) return;
    if (widget is Offstage && widget.offstage) return;
    if (widget is Icon && object is RenderBox) {
      // O desenho, e não o espaço que o ícone ocupa.
      element.visitChildren((child) {
        for (final glyph in _paragraphs(child)) {
          if (_ink(glyph) case final ink?) {
            add(local(ink));
            if (_arrows.contains(widget.icon)) arrows.add(local(ink));
          }
        }
      });
      return;
    }
    if (element is RenderObjectElement) {
      if (object is RenderParagraph && object.hasSize) {
        if (_ink(object) case final rect?) {
          add(local(rect));
          texts.add((local(rect), object.text.toPlainText()));
        }
      } else if (object is RenderImage) {
        add(local(_global(object)));
      } else if (object is RenderCustomPaint &&
          object.painter != null &&
          !object.size.isEmpty &&
          object.size.width < veil.width - 1 &&
          widget is CustomPaint &&
          widget.child == null) {
        add(local(_global(object)));
      } else if (object is RenderDecoratedBox &&
          object.size.width < box.size.width - 1 &&
          _visible(object.decoration)) {
        final rect = local(_global(object));
        // A superfície que recebe o véu não é conteúdo dele.
        if ((rect.width - veil.width).abs() > 1) add(rect);
      }
    }
    element.visitChildren(visit);
  }

  visit(target);
  if (content == null) return null;

  final onScreen = MatrixUtils.transformRect(box.getTransformTo(null), veil);
  final covered = <String>[];
  double? beside;
  for (final other in find.byType(RichText).evaluate()) {
    final object = other.renderObject;
    if (object is! RenderParagraph || !object.hasSize || !object.attached) {
      continue;
    }
    var mine = false;
    other.visitAncestorElements((up) => !(mine = up == target));
    if (mine) continue;
    final ink = _ink(object);
    if (ink == null) continue;
    if (ink.top < onScreen.bottom - .5 &&
        ink.bottom > onScreen.top + .5 &&
        _shown(tester, object, ink.center)) {
      final gap = math.max(
        ink.left - onScreen.right,
        onScreen.left - ink.right,
      );
      // Num palco reduzido, a tela mede menos do que o alvo.
      final own = gap * veil.width / onScreen.width;
      if (gap >= -.5) beside = math.min(beside ?? own, own);
    }
    if (!ink.overlaps(onScreen.deflate(.5))) continue;
    if (!_shown(tester, object, ink.intersect(onScreen).center)) continue;
    covered.add(object.text.toPlainText());
  }

  return Breath(
    texts.take(3).map((text) => text.$2).join(' | '),
    veil,
    content!,
    [
      // Só com ícone, a seta é o próprio alvo.
      for (final arrow in texts.isEmpty ? const <Rect>[] : arrows)
        (
          text: [
            for (final (rect, _) in texts)
              if (rect.top < arrow.bottom && rect.bottom > arrow.top)
                rect.right <= arrow.center.dx
                    ? arrow.left - rect.right
                    : rect.left - arrow.right,
          ].fold<double?>(null, (a, b) => a == null || b < a ? b : a),
          edge: arrow.center.dx < veil.center.dx
              ? arrow.left - veil.left
              : veil.right - arrow.right,
        ),
    ],
    covered,
    beside,
  );
}

Rect _global(RenderBox box) =>
    MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);

List<RenderParagraph> _paragraphs(Element root) {
  final found = <RenderParagraph>[];
  void visit(Element element) {
    if (element case RenderObjectElement(:final RenderParagraph renderObject)) {
      found.add(renderObject);
    }
    element.visitChildren(visit);
  }

  visit(root);
  return found;
}

/// O texto aparece mesmo ali: nada opaco passa por cima.
bool _shown(WidgetTester tester, RenderParagraph text, Offset at) =>
    tester.hitTestOnBinding(at).path.any((entry) => entry.target == text);

bool _visible(Decoration decoration) => switch (decoration) {
  BoxDecoration(:final color, :final gradient, :final border) =>
    (color?.a ?? 0) > 0 ||
        gradient != null ||
        (border is Border &&
            border.left.style != BorderStyle.none &&
            border.left.width > 0),
  ShapeDecoration(:final color, :final shape) =>
    (color?.a ?? 0) > 0 ||
        (shape is OutlinedBorder && shape.side.style != BorderStyle.none),
  _ => false,
};

/// A área das letras, e não a da caixa do parágrafo.
Rect? _ink(RenderParagraph object) {
  final length = object.text.toPlainText().length;
  if (length == 0) return null;
  final boxes = object.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: length),
    boxHeightStyle: ui.BoxHeightStyle.tight,
  );
  Rect? ink;
  for (final box in boxes) {
    final rect = box.toRect();
    if (rect.width <= 0) continue;
    ink = ink?.expandToInclude(rect) ?? rect;
  }
  if (ink == null) return null;
  final limit = Offset.zero & object.size;
  return MatrixUtils.transformRect(
    object.getTransformTo(null),
    // O texto cortado termina na caixa.
    ink.intersect(limit),
  );
}

/// A caixa pintada pelo véu de hover inteiro, na tela.
Rect? veilBox(Element target) {
  final box = _veilOf(target);
  return box == null
      ? null
      : MatrixUtils.transformRect(
          (target.renderObject! as RenderBox).getTransformTo(null),
          box,
        );
}

/// A caixa pintada pelo véu, nas medidas do alvo.
Rect? _veilOf(Element target) {
  // O botão troca a cor da própria superfície.
  if (target.widget is ButtonStyleButton) {
    final surface = find.descendant(
      of: find.byElementPredicate((element) => element == target),
      matching: find.byType(Material),
    );
    final box = surface.evaluate().first.renderObject! as RenderBox;
    return MatrixUtils.transformRect(
      box.getTransformTo(target.renderObject),
      Offset.zero & box.size,
    );
  }
  final hover = target.cnt.hover;
  Rect? veil;
  final root = target.renderObject! as RenderBox;
  void visit(Element element) {
    if (veil != null) return;
    final object = element.renderObject;
    if (element is RenderObjectElement) {
      if (object is RenderCustomPaint && object.foregroundPainter != null) {
        final canvas = _VeilCanvas(hover);
        object.foregroundPainter!.paint(canvas, object.size);
        if (canvas.box case final box?) {
          veil = MatrixUtils.transformRect(object.getTransformTo(root), box);
          return;
        }
      }
      if (object is RenderDecoratedBox) {
        final color = switch (object.decoration) {
          ShapeDecoration(:final color) => color,
          BoxDecoration(:final color) => color,
          _ => null,
        };
        if (color == hover) {
          veil = MatrixUtils.transformRect(
            object.getTransformTo(root),
            Offset.zero & object.size,
          );
          return;
        }
      }
    }
    element.visitChildren(visit);
  }

  visit(target);
  return veil;
}

/// Guarda a forma pintada com a cor do hover, e ignora o resto.
class _VeilCanvas implements Canvas {
  _VeilCanvas(this.color);
  final Color color;
  Rect? box;

  void _keep(Rect rect, Paint paint) {
    if (paint.color.toARGB32() == color.toARGB32()) box = rect;
  }

  @override
  void drawPath(Path path, Paint paint) => _keep(path.getBounds(), paint);
  @override
  void drawRect(Rect rect, Paint paint) => _keep(rect, paint);
  @override
  void drawRRect(RRect rrect, Paint paint) => _keep(rrect.outerRect, paint);
  @override
  void drawRSuperellipse(RSuperellipse shape, Paint paint) =>
      _keep(shape.outerRect, paint);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Os alvos que o ponteiro realça, na ordem da tela.
List<Element> breathTargets() => [
  for (final element in find.byWidgetPredicate((widget) {
    return widget is CntPressable && widget.onTap != null && widget.enabled ||
        widget is CntTapTarget && widget.onTap != null ||
        widget is ButtonStyleButton && widget.enabled;
  }).evaluate())
    if (element.renderObject case final RenderBox box
        when box.hasSize && box.attached && !box.size.isEmpty)
      element,
];

Future<TestGesture> breathMouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

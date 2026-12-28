import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Texto curto sobre um controle, ao passar o mouse, ao focar pelo teclado e no
/// toque longo. Só texto: para o resto, use [CntPopover].
class CntTooltip extends StatelessWidget {
  const CntTooltip({
    super.key,
    required this.message,
    required this.child,
    this.excludeFromSemantics = false,
  });

  /// Vazio, não há tooltip.
  final String message;
  final Widget child;

  /// Quando [child] já diz a mesma coisa ao leitor de tela.
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) => message.isEmpty
      ? child
      : Tooltip(
          message: message,
          excludeFromSemantics: excludeFromSemantics,
          child: child,
        );
}

/// O que o gatilho de um [CntPopover] recebe.
typedef CntPopoverTrigger = Widget Function(
  BuildContext context,
  FocusNode node,
  VoidCallback toggle,
  bool open,
);

/// Balão com conteúdo livre, ancorado num gatilho. Não prende o foco: o Tab
/// passa do gatilho para o conteúdo e, ao sair dele, o balão fecha. Fecha também
/// com Esc, com um clique fora e com novo toque no gatilho.
///
/// Uma lista de escolha usa `openCntMenu`, que prende o foco. Sobre o gráfico do
/// TradingView na Web, avise a página por [onOpenChanged]: o balão não é uma
/// rota, e o iframe continuaria a receber o ponteiro.
class CntPopover extends StatefulWidget {
  const CntPopover({
    super.key,
    required this.builder,
    required this.content,
    this.anchorOf,
    this.arrow = false,
    this.announce = false,
    this.maxWidth = 320,
    this.onOpenChanged,
  });

  /// O gatilho usa o nó de foco recebido.
  final CntPopoverTrigger builder;
  final WidgetBuilder content;

  /// Parte do gatilho para onde o balão aponta. Sem ela, o gatilho inteiro.
  final BuildContext? Function(BuildContext trigger)? anchorOf;
  final bool arrow;

  /// Lê o conteúdo ao abrir. Para texto, onde o foco não entra.
  final bool announce;
  final double maxWidth;
  final ValueChanged<bool>? onOpenChanged;

  @override
  State<CntPopover> createState() => _CntPopoverState();
}

class _CntPopoverState extends State<CntPopover>
    with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  final _node = FocusNode();
  final _target = GlobalKey();
  late final AnimationController _motion;
  late final CurvedAnimation _curved;
  BuildContext? _anchor;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this);
    _curved = CurvedAnimation(
      parent: _motion,
      curve: CntMotion.enter,
      reverseCurve: CntMotion.exit.flipped,
    );
  }

  @override
  void dispose() {
    _curved.dispose();
    _motion.dispose();
    _node.dispose();
    super.dispose();
  }

  void _toggle() => _open ? _close() : _show();

  void _show() {
    final target = _target.currentContext;
    _anchor = target == null ? null : widget.anchorOf?.call(target);
    _node.requestFocus();
    final CntMotion(:base, :fast) = CntMotion.of(context);
    _motion
      ..duration = base
      ..reverseDuration = fast
      ..forward();
    setState(() {
      _open = true;
      _portal.show();
    });
    widget.onOpenChanged?.call(true);
  }

  /// [refocus] devolve o foco ao gatilho quando ele estava no conteúdo.
  void _close({bool refocus = false}) {
    if (!_open) return;
    if (refocus) _node.requestFocus();
    setState(() => _open = false);
    _motion.reverse().then((_) {
      if (mounted && !_open) setState(_portal.hide);
    });
    widget.onOpenChanged?.call(false);
  }

  Rect _rect(OverlayChildLayoutInfo info) {
    final target = _target.currentContext?.findRenderObject();
    final part = _anchor?.mounted ?? false ? _anchor!.findRenderObject() : null;
    return MatrixUtils.transformRect(
      info.childPaintTransform,
      part is RenderBox && part.hasSize && target != null
          ? MatrixUtils.transformRect(
              part.getTransformTo(target),
              Offset.zero & part.size,
            )
          : Offset.zero & info.childSize,
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_open,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _close(refocus: true);
    },
    child: TapRegion(
      groupId: this,
      onTapOutside: _open ? (_) => _close() : null,
      child: CallbackShortcuts(
        bindings: {
          // Fechado, a tecla segue para o painel em volta.
          if (_open)
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                _close(refocus: true),
        },
        child: FocusTraversalGroup(
          // O conteúdo vem logo depois do gatilho, esteja onde estiver.
          policy: WidgetOrderTraversalPolicy(),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (inside) {
              if (!inside) _close();
            },
            child: OverlayPortal.overlayChildLayoutBuilder(
              controller: _portal,
              overlayChildBuilder: _balloon,
              child: KeyedSubtree(
                key: _target,
                child: Builder(
                  builder: (context) =>
                      widget.builder(context, _node, _toggle, _open),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _balloon(BuildContext context, OverlayChildLayoutInfo info) {
    final c = context.cnt;
    final insets =
        MediaQuery.paddingOf(context) + const EdgeInsets.all(CntSpace.x2);
    final rect = _rect(info);
    final gap = widget.arrow ? _Arrow.height : CntSpace.x1;
    final below = info.overlaySize.height - insets.bottom - rect.bottom - gap;
    final above = rect.top - insets.top - gap;
    final up = below < _PopoverLayout.comfortable && above > below;
    return CustomMultiChildLayout(
      delegate: _PopoverLayout(
        rect: rect,
        insets: insets,
        up: up,
        gap: gap,
        room: math.max(up ? above : below, CntSize.touch),
        maxWidth: widget.maxWidth,
      ),
      children: [
        LayoutId(
          id: _Part.panel,
          child: _grow(
            up ? Alignment.bottomLeft : Alignment.topLeft,
            TapRegion(
              groupId: this,
              child: DecoratedBox(
                decoration: CntElevation.raised.decoration(c, CntRadius.panels),
                child: Material(
                  type: MaterialType.transparency,
                  child: CntGround(
                    CntGroundTone.surface,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(CntSpace.x4),
                      child: Semantics(
                        liveRegion: widget.announce,
                        container: true,
                        child: Builder(builder: widget.content),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.arrow)
          LayoutId(
            id: _Part.arrow,
            child: _grow(
              Alignment.center,
              CustomPaint(
                size: const Size(_Arrow.width, _Arrow.height),
                painter: _Arrow(
                  up: up,
                  fill: CntElevation.raised.surface(c),
                  edge: CntElevation.raised.side(c),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Esmaece e cresce a partir do gatilho.
  Widget _grow(Alignment origin, Widget child) => FadeTransition(
    opacity: _curved,
    child: ScaleTransition(
      scale: Tween(begin: .96, end: 1.0).animate(_curved),
      alignment: origin,
      child: child,
    ),
  );
}

enum _Part { panel, arrow }

class _PopoverLayout extends MultiChildLayoutDelegate {
  _PopoverLayout({
    required this.rect,
    required this.insets,
    required this.up,
    required this.gap,
    required this.room,
    required this.maxWidth,
  });

  /// Altura livre que basta para abrir embaixo, o lado preferido.
  static const comfortable = 240.0;

  final Rect rect;
  final EdgeInsets insets;
  final bool up;
  final double gap, room, maxWidth;

  @override
  void performLayout(Size size) {
    final panel = layoutChild(
      _Part.panel,
      BoxConstraints(
        maxWidth: math.min(maxWidth, size.width - insets.horizontal),
        maxHeight: room,
      ),
    );
    final left = rect.left
        .clamp(
          insets.left,
          math.max(insets.left, size.width - insets.right - panel.width),
        )
        .toDouble();
    final top = up ? rect.top - gap - panel.height : rect.bottom + gap;
    positionChild(_Part.panel, Offset(left, top));
    if (!hasChild(_Part.arrow)) return;
    layoutChild(_Part.arrow, const BoxConstraints());
    // A seta não chega ao canto arredondado.
    const edge = CntRadius.panel + _Arrow.width / 2;
    final tip = panel.width < edge * 2
        ? left + panel.width / 2
        : rect.center.dx.clamp(left + edge, left + panel.width - edge);
    positionChild(
      _Part.arrow,
      Offset(
        tip - _Arrow.width / 2,
        // Cobre a borda do balão, para o contorno ser um só.
        up
            ? top + panel.height - CntStroke.hairline
            : top - _Arrow.height + CntStroke.hairline,
      ),
    );
  }

  @override
  bool shouldRelayout(_PopoverLayout old) =>
      old.rect != rect ||
      old.insets != insets ||
      old.up != up ||
      old.gap != gap ||
      old.room != room ||
      old.maxWidth != maxWidth;
}

class _Arrow extends CustomPainter {
  const _Arrow({required this.up, required this.fill, required this.edge});

  static const width = CntSpace.x4, height = CntSpace.x2;

  /// O balão está acima do gatilho, e a seta aponta para baixo.
  final bool up;
  final Color fill;
  final BorderSide edge;

  @override
  void paint(Canvas canvas, Size size) {
    final base = up ? 0.0 : size.height, tip = up ? size.height : 0.0;
    final path = Path()
      ..moveTo(0, base)
      ..lineTo(size.width / 2, tip)
      ..lineTo(size.width, base);
    canvas
      ..drawPath(path, Paint()..color = fill)
      ..drawPath(
        path,
        edge.toPaint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_Arrow old) =>
      old.up != up || old.fill != fill || old.edge != edge;
}

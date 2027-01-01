import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter/gestures.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Arraste que começa ao pressionar, sem esperar movimento. Fica com o ponteiro
/// até soltar, e a tela em volta não rola.
class CntGrab extends StatelessWidget {
  const CntGrab({
    super.key,
    required this.onStart,
    required this.onMove,
    required this.onEnd,
    required this.onCancel,
    required this.child,
  });

  /// Posições na janela.
  final ValueChanged<Offset> onStart, onMove;
  final VoidCallback onEnd, onCancel;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    gestures: {
      _GrabRecognizer: GestureRecognizerFactoryWithHandlers<_GrabRecognizer>(
        _GrabRecognizer.new,
        (grab) => grab
          ..onStart = onStart
          ..onMove = onMove
          ..onEnd = onEnd
          ..onCancel = onCancel,
      ),
    },
    child: child,
  );
}

class _GrabRecognizer extends OneSequenceGestureRecognizer {
  ValueChanged<Offset>? onStart, onMove;
  VoidCallback? onEnd, onCancel;
  int? _pointer;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      _pointer == null &&
      event.buttons == kPrimaryButton &&
      super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _pointer = event.pointer;
    resolve(GestureDisposition.accepted);
    onStart?.call(event.position);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event.pointer != _pointer) return;
    if (event is PointerMoveEvent) onMove?.call(event.position);
    if (event is PointerUpEvent) onEnd?.call();
    if (event is PointerCancelEvent) onCancel?.call();
    stopTrackingIfPointerNoLongerDown(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) => _pointer = null;

  @override
  String get debugDescription => 'grab';
}

/// Alça de 44×44 que ergue e leva um item do modo Organizar. Com o foco nela, o
/// teclado faz o mesmo: quem a usa trata as teclas em [onKey].
class CntArrangeHandle extends StatefulWidget {
  const CntArrangeHandle({
    super.key,
    required this.label,
    required this.onStart,
    required this.onMove,
    required this.onEnd,
    required this.onCancel,
    required this.onKey,
    this.onFocus,
    this.lifted = false,
  });

  /// Nome do item que ela move.
  final String label;
  final ValueChanged<Offset> onStart, onMove;
  final VoidCallback onEnd, onCancel;
  final KeyEventResult Function(KeyEvent event) onKey;
  final ValueChanged<bool>? onFocus;
  final bool lifted;

  @override
  State<CntArrangeHandle> createState() => _CntArrangeHandleState();
}

class _CntArrangeHandleState extends State<CntArrangeHandle> {
  bool _focused = false, _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Semantics(
      button: true,
      focusable: true,
      focused: _focused,
      label: 'Mover ${widget.label}',
      child: Focus(
        onKeyEvent: (_, event) => widget.onKey(event),
        onFocusChange: (focused) {
          setState(() => _focused = focused);
          widget.onFocus?.call(focused);
        },
        child: Builder(
          builder: (context) => MouseRegion(
            cursor: widget.lifted
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: CntGrab(
              onStart: widget.onStart,
              onMove: widget.onMove,
              onEnd: widget.onEnd,
              onCancel: widget.onCancel,
              child: CntFocusRing(
                focused: _focused,
                child: DecoratedBox(
                  decoration: CntShape.box(
                    color: _hovered || widget.lifted ? c.hover : null,
                    radius: CntRadius.controls,
                  ),
                  child: SizedBox.square(
                    dimension: CntSize.touch,
                    child: Icon(
                      LucideIcons.gripVertical,
                      size: CntSize.iconMd,
                      color: _hovered || widget.lifted
                          ? c.textPrimary
                          : c.textSecondary,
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

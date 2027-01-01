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
  final _node = FocusNode(debugLabel: 'Alça');
  bool _focused = false, _hovered = false;

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  /// O item acabou de ser solto ou devolvido.
  bool _settling = false;

  @override
  void didUpdateWidget(CntArrangeHandle old) {
    super.didUpdateWidget(old);
    if (old.lifted && !widget.lifted) _settling = _node.hasFocus;
  }

  /// Com o leitor de tela na Web, mover o item tira o foco dele sem o dar a
  /// ninguém. Nesse caso o foco volta, e o item erguido continua erguido.
  void _onFocus(bool focused) {
    if (!focused &&
        (widget.lifted || _settling) &&
        FocusManager.instance.primaryFocus is FocusScopeNode &&
        ModalRoute.isCurrentOf(context) != false) {
      _settling = false;
      // O navegador só devolve o foco se vir que ele saiu e voltou.
      setState(() => _focused = false);
      WidgetsBinding.instance
        ..addPostFrameCallback((_) {
          if (mounted) _node.requestFocus();
        })
        ..scheduleFrame();
      return;
    }
    setState(() => _focused = focused);
    widget.onFocus?.call(focused);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Semantics(
      // Um nó só, com nome e foco. Com o do Focus, o leitor pararia num
      // elemento sem nome.
      button: true,
      focusable: true,
      focused: _focused,
      onFocus: _node.requestFocus,
      label: 'Mover ${widget.label}',
      child: Focus(
        onKeyEvent: (_, event) {
          _settling = false;
          return widget.onKey(event);
        },
        focusNode: _node,
        includeSemantics: false,
        onFocusChange: _onFocus,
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

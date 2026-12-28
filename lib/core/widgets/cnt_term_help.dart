import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Explica um termo num painel, sem sair da tela. Junto de um rótulo, use
/// [CntTermHelp], que abre um balão no computador.
Future<void> showCntTermHelp(
  BuildContext context,
  CntTerm term, {
  String? detail,
}) => showCntRightDrawer<void>(
  context: context,
  title: term.label,
  closeLabel: 'Fechar explicação',
  body: _TermText(term, detail),
);

class _TermText extends StatelessWidget {
  const _TermText(this.term, this.detail, {this.title = false});
  final CntTerm term;
  final String? detail;
  final bool title;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x2,
      children: [
        if (title)
          Semantics(header: true, child: Text(term.label, style: t.bodyStrong)),
        if (detail != null) Text(detail!, style: t.bodyStrong),
        Text(term.help, style: t.body),
        if (term.calculation case final calculation?) ...[
          Semantics(
            header: true,
            child: Text('Como calculamos', style: t.bodyStrong),
          ),
          Text(calculation, style: t.body),
        ],
        Text(
          'Também chamado de: ${term.technical}',
          style: t.caption.copyWith(color: context.cnt.textSecondary),
        ),
      ],
    );
  }
}

/// Gatilho da explicação: folha no celular e balão ancorado nas outras telas. O
/// foco fica no gatilho. Fecha com Esc, com um clique fora, com novo toque ou
/// quando o foco sai. O balão de uso geral nasce na tarefa 3.27, a partir deste.
class _TermTrigger extends StatefulWidget {
  const _TermTrigger({required this.term, this.detail, required this.builder});

  final CntTerm term;
  final String? detail;
  final Widget Function(FocusNode node, VoidCallback onTap) builder;

  @override
  State<_TermTrigger> createState() => _TermTriggerState();
}

class _TermTriggerState extends State<_TermTrigger> {
  final _portal = OverlayPortalController();
  final _node = FocusNode();
  final _target = GlobalKey();
  BuildContext? _label;

  @override
  void initState() {
    super.initState();
    _node.addListener(() {
      if (!_node.hasFocus && _portal.isShowing) _close();
    });
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  void _close() => setState(_portal.hide);

  void _toggle() {
    if (MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min) {
      showCntTermHelp(context, widget.term, detail: widget.detail);
      return;
    }
    if (_portal.isShowing) return _close();
    _label = _findLabel();
    _node.requestFocus();
    setState(_portal.show);
  }

  /// O balão aponta para o termo, mesmo quando o alvo é o indicador inteiro.
  BuildContext? _findLabel() {
    BuildContext? found;
    void visit(Element element) {
      if (found != null) return;
      element.widget is CntTermLabel
          ? found = element
          : element.visitChildren(visit);
    }

    _target.currentContext?.visitChildElements(visit);
    return found;
  }

  Rect _anchor(OverlayChildLayoutInfo info) {
    final target = _target.currentContext?.findRenderObject();
    final label = _label?.mounted ?? false ? _label!.findRenderObject() : null;
    return MatrixUtils.transformRect(
      info.childPaintTransform,
      label is RenderBox && label.hasSize && target != null
          ? MatrixUtils.transformRect(
              label.getTransformTo(target),
              Offset.zero & label.size,
            )
          : Offset.zero & info.childSize,
    );
  }

  @override
  Widget build(BuildContext context) {
    final open = _portal.isShowing;
    return PopScope(
      canPop: !open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _portal.isShowing) _close();
      },
      child: TapRegion(
        groupId: this,
        onTapOutside: open ? (_) => _close() : null,
        child: CallbackShortcuts(
          bindings: {
            // Fechado, a tecla segue para o painel em volta.
            if (open) const SingleActivator(LogicalKeyboardKey.escape): _close,
          },
          child: OverlayPortal.overlayChildLayoutBuilder(
            controller: _portal,
            overlayChildBuilder: _balloon,
            child: KeyedSubtree(
              key: _target,
              child: widget.builder(_node, _toggle),
            ),
          ),
        ),
      ),
    );
  }

  Widget _balloon(BuildContext context, OverlayChildLayoutInfo info) =>
      CustomSingleChildLayout(
        delegate: _PopoverLayout(
          _anchor(info),
          MediaQuery.paddingOf(context) + const EdgeInsets.all(CntSpace.x2),
        ),
        child: TapRegion(
          groupId: this,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: CntMotion.of(context).base,
            curve: CntMotion.enter,
            builder: (_, opacity, child) =>
                Opacity(opacity: opacity, child: child),
            child: DecoratedBox(
              decoration: CntElevation.raised.decoration(
                context.cnt,
                CntRadius.panels,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(CntSpace.x4),
                  // O foco não entra no balão, então ele é anunciado.
                  child: Semantics(
                    liveRegion: true,
                    container: true,
                    child: _TermText(widget.term, widget.detail, title: true),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _PopoverLayout extends SingleChildLayoutDelegate {
  const _PopoverLayout(this.rect, this.insets);

  static const maxWidth = 320.0;
  final Rect rect;
  final EdgeInsets insets;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints
          .loosen()
          .deflate(insets)
          .enforce(const BoxConstraints(maxWidth: maxWidth));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final right = size.width - insets.right - child.width;
    final bottom = size.height - insets.bottom - child.height;
    final below = rect.bottom + CntSpace.x1;
    final above = rect.top - CntSpace.x1 - child.height;
    return Offset(
      rect.left.clamp(insets.left, math.max(insets.left, right)),
      below <= bottom || above < insets.top
          ? below.clamp(insets.top, math.max(insets.top, bottom))
          : above,
    );
  }

  @override
  bool shouldRelayout(_PopoverLayout old) =>
      old.rect != rect || old.insets != insets;
}

/// Explains the indicators of a list together, where a help icon on each value
/// would repeat on every row.
Future<void> showCntTermsHelp(
  BuildContext context,
  String title,
  List<CntTerm> terms,
) => showCntRightDrawer<void>(
  context: context,
  title: title,
  closeLabel: 'Fechar explicação',
  body: Builder(
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, term) in terms.indexed) ...[
          if (i > 0) const SizedBox(height: CntSpace.x5),
          Text(
            term.shortLabel == term.technical
                ? '${term.label} (${term.technical})'
                : term.label,
            style: context.cntText.bodySemiBold,
          ),
          const SizedBox(height: CntSpace.x1),
          Text(term.help, style: context.cntText.body),
        ],
      ],
    ),
  ),
);

/// Help target for a table header. The label beside it keeps its own action.
class CntTermHelpButton extends StatelessWidget {
  const CntTermHelpButton(this.term, {super.key});

  final CntTerm term;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Entenda ${term.label}',
    child: _TermTrigger(
      term: term,
      builder: (node, onTap) => Semantics(
        button: true,
        child: CntPressable(
          focusNode: node,
          borderRadius: CntRadius.controls,
          onTap: onTap,
          child: SizedBox(
            width: CntSpace.x6,
            height: MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min
                ? CntSize.touch
                : CntSize.controlSm,
            child: Icon(
              LucideIcons.circleQuestionMark,
              size: CntSize.iconXs,
              color: context.cnt.textSecondary,
            ),
          ),
        ),
      ),
    ),
  );
}

/// The whole metric opens the help, so the target stays large without making
/// the label row taller.
class CntTermHelp extends StatelessWidget {
  const CntTermHelp({
    super.key,
    required this.term,
    required this.child,
    this.detail,
  });

  final CntTerm term;

  /// The number behind a reading in words.
  final String? detail;
  final Widget child;

  @override
  Widget build(BuildContext context) => _TermTrigger(
    term: term,
    detail: detail,
    builder: (node, onTap) => MergeSemantics(
      child: Semantics(
        button: true,
        hint: 'Abre a explicação',
        child: CntPressable(focusNode: node, onTap: onTap, child: child),
      ),
    ),
  );
}

/// O sublinhado pontilhado diz que há explicação. Quem abre é o alvo em volta,
/// o [CntTermHelp].
class CntTermLabel extends StatelessWidget {
  const CntTermLabel(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: style.copyWith(
      decoration: TextDecoration.underline,
      decorationStyle: TextDecorationStyle.dotted,
      decorationColor: context.cnt.borderControl,
      decorationThickness: CntStroke.focus,
    ),
  );
}

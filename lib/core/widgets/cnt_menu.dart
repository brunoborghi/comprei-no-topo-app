import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Linha de um menu: ação, rótulo de grupo ou divisor.
sealed class CntMenuEntry<T> {
  const CntMenuEntry();
}

class CntMenuItem<T> extends CntMenuEntry<T> {
  const CntMenuItem({
    required this.value,
    required this.label,
    this.child,
    this.icon,
    this.shortcut,
    this.checked,
    this.destructive = false,
    this.enabled = true,
  });

  final T value;

  /// Texto da linha. Também serve à busca pela letra inicial.
  final String label;

  /// Conteúdo próprio, no lugar de [label].
  final Widget? child;
  final IconData? icon;

  /// Tecla mostrada à direita. O atalho em si é de quem monta o menu.
  final String? shortcut;

  /// Nulo quando a linha não se marca.
  final bool? checked;
  final bool destructive, enabled;
}

class CntMenuGroup<T> extends CntMenuEntry<T> {
  const CntMenuGroup(this.label);
  final String label;
}

class CntMenuDivider<T> extends CntMenuEntry<T> {
  const CntMenuDivider();
}

/// Abre o menu junto de [context], que é o gatilho. Devolve nulo ao fechar sem
/// escolher; o valor vem dentro de um registro porque ele mesmo pode ser nulo.
///
/// Com [choice], as linhas são opções de uma escolha: a marcada fica sobre
/// `primarySoft` e a largura acompanha a do gatilho.
Future<(T,)?> openCntMenu<T>(
  BuildContext context, {
  required List<CntMenuEntry<T>> entries,
  required String label,
  bool choice = false,
  bool matchWidth = false,
}) {
  final navigator = Navigator.of(context);
  final motion = CntMotion.of(context);
  return navigator.push(
    _MenuRoute<T>(
      anchor: context,
      entries: entries,
      label: label,
      choice: choice,
      matchWidth: matchWidth,
      open: motion.base,
      close: motion.fast,
      textScaler: MediaQuery.textScalerOf(context),
      themes: InheritedTheme.capture(from: context, to: navigator.context),
    ),
  );
}

class _MenuRoute<T> extends PopupRoute<(T,)> {
  _MenuRoute({
    required this.anchor,
    required this.entries,
    required this.label,
    required this.choice,
    required this.matchWidth,
    required this.open,
    required this.close,
    required this.textScaler,
    required this.themes,
  });

  final BuildContext anchor;
  final List<CntMenuEntry<T>> entries;
  final String label;
  final bool choice, matchWidth;
  final Duration open, close;
  final TextScaler textScaler;
  final CapturedThemes themes;
  Rect _rect = Rect.zero;

  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => true;
  @override
  String get barrierLabel => 'Fechar';
  @override
  Duration get transitionDuration => open;
  @override
  Duration get reverseTransitionDuration => close;

  /// Posição do gatilho, relida se a janela mudar de tamanho.
  Rect _anchorRect() {
    if (!anchor.mounted) return _rect;
    final box = anchor.findRenderObject();
    final host = navigator?.overlay?.context.findRenderObject();
    if (box is RenderBox && box.attached && box.hasSize && host != null) {
      _rect = MatrixUtils.transformRect(
        box.getTransformTo(host),
        Offset.zero & box.size,
      );
    }
    return _rect;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondary,
  ) => LayoutBuilder(
    builder: (context, box) {
      final media = MediaQuery.of(context);
      final rect = _anchorRect();
      final insets =
          media.padding + media.viewInsets + const EdgeInsets.all(CntSpace.x2);
      final below = box.maxHeight - insets.bottom - rect.bottom - CntSpace.x1;
      final above = rect.top - insets.top - CntSpace.x1;
      final wanted = math.min(
        _MenuPanel.maxHeight,
        entries.length * CntSize.touch,
      );
      final up = below < wanted && above > below;
      final side = up ? above : below;
      // Sem altura para duas linhas de um lado, o menu cobre o gatilho.
      final room = side < CntSize.touch * 2
          ? box.maxHeight - insets.vertical
          : side;
      return MediaQuery(
        data: media.copyWith(textScaler: textScaler),
        child: CustomSingleChildLayout(
          delegate: _MenuLayout(
            rect: rect,
            insets: insets,
            up: up,
            height: math.min(_MenuPanel.maxHeight, room),
            matchWidth: matchWidth,
          ),
          child: themes.wrap(
            _MenuPanel<T>(
              entries: entries,
              label: label,
              choice: choice,
              intrinsic: !matchWidth,
              onSelected: (value) => Navigator.of(context).pop((value,)),
              animation: animation,
              origin: Alignment(
                rect.center.dx > box.maxWidth / 2 ? 1 : -1,
                up ? 1 : -1,
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout({
    required this.rect,
    required this.insets,
    required this.up,
    required this.height,
    required this.matchWidth,
  });

  static const minWidth = 200.0, maxWidth = 320.0;

  final Rect rect;
  final EdgeInsets insets;
  final bool up, matchWidth;
  final double height;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final room = constraints.maxWidth - insets.horizontal;
    final least = math.min(
      matchWidth ? math.max(minWidth, rect.width) : minWidth,
      room,
    );
    return BoxConstraints(
      minWidth: least,
      maxWidth: matchWidth ? least : math.min(maxWidth, room),
      maxHeight: math.max(CntSize.touch, height),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    final left = rect.left + child.width <= size.width - insets.right
        ? rect.left
        : rect.right - child.width;
    return Offset(
      left.clamp(
        insets.left,
        math.max(insets.left, size.width - insets.right - child.width),
      ),
      (up ? rect.top - CntSpace.x1 - child.height : rect.bottom + CntSpace.x1)
          .clamp(
            insets.top,
            math.max(insets.top, size.height - insets.bottom - child.height),
          ),
    );
  }

  @override
  bool shouldRelayout(_MenuLayout old) =>
      old.rect != rect ||
      old.insets != insets ||
      old.up != up ||
      old.height != height ||
      old.matchWidth != matchWidth;
}

class _MenuPanel<T> extends StatefulWidget {
  const _MenuPanel({
    required this.entries,
    required this.label,
    required this.choice,
    required this.intrinsic,
    required this.onSelected,
    required this.animation,
    required this.origin,
  });

  static const maxHeight = 360.0;

  final List<CntMenuEntry<T>> entries;
  final String label;
  final bool choice, intrinsic;

  /// Canto junto do gatilho, de onde a lista cresce.
  final Alignment origin;
  final ValueChanged<T> onSelected;
  final Animation<double> animation;

  @override
  State<_MenuPanel<T>> createState() => _MenuPanelState<T>();
}

class _MenuPanelState<T> extends State<_MenuPanel<T>> {
  late final _items = widget.entries.whereType<CntMenuItem<T>>().toList();
  late final _nodes = [for (final _ in _items) FocusNode()];
  late final _grow = CurvedAnimation(
    parent: widget.animation,
    curve: CntMotion.enter,
    reverseCurve: CntMotion.exit.flipped,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final marked = _items.indexWhere((e) => e.checked == true && e.enabled);
      _focus(marked < 0 ? _next(-1, 1) : marked);
    });
  }

  @override
  void dispose() {
    _grow.dispose();
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _focus(int index) {
    if (index < 0) return;
    _nodes[index].requestFocus();
    final row = _nodes[index].context;
    if (row != null) {
      Scrollable.ensureVisible(
        row,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
      Scrollable.ensureVisible(
        row,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    }
  }

  /// Próxima linha disponível a partir de [from], dando a volta.
  int _next(int from, int step, [bool Function(CntMenuItem<T>)? test]) {
    final count = _items.length;
    for (var i = 1; i <= count; i++) {
      final at = (from + step * i) % count;
      if (_items[at].enabled && (test == null || test(_items[at]))) return at;
    }
    return -1;
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final at = _nodes.indexWhere((node) => node.hasFocus);
    final typed = event.character?.toLowerCase().trim() ?? '';
    final target = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => _next(at, 1),
      LogicalKeyboardKey.arrowUp => _next(at < 0 ? 0 : at, -1),
      LogicalKeyboardKey.home => _next(-1, 1),
      LogicalKeyboardKey.end => _next(0, -1),
      _ when typed.isNotEmpty => _next(
        at,
        1,
        (item) => item.label.toLowerCase().startsWith(typed),
      ),
      _ => null,
    };
    if (target == null) return KeyEventResult.ignored;
    _focus(target);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    Widget list = Padding(
      padding: const EdgeInsets.all(CntSpace.x1),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final entry in widget.entries)
            switch (entry) {
              CntMenuDivider<T>() => Padding(
                padding: const EdgeInsets.symmetric(vertical: CntSpace.x1),
                child: Divider(color: c.borderFaint),
              ),
              CntMenuGroup<T>(:final label) => Padding(
                padding: const EdgeInsets.fromLTRB(
                  CntSpace.x3,
                  CntSpace.x2,
                  CntSpace.x3,
                  CntSpace.x1,
                ),
                child: Semantics(
                  header: true,
                  child: Text(label, style: context.cntText.overline),
                ),
              ),
              final CntMenuItem<T> item => _MenuRow<T>(
                item: item,
                choice: widget.choice,
                focusNode: _nodes[_items.indexOf(item)],
                onTap: () => widget.onSelected(item.value),
              ),
            },
        ],
      ),
    );
    if (widget.intrinsic) list = IntrinsicWidth(child: list);
    return FadeTransition(
      opacity: _grow,
      child: ScaleTransition(
        scale: Tween(begin: .96, end: 1.0).animate(_grow),
        alignment: widget.origin,
        child: DecoratedBox(
          decoration: CntElevation.raised.decoration(c, CntRadius.panels),
          child: ClipRRect(
            borderRadius: CntRadius.panels,
            child: Material(
              type: MaterialType.transparency,
              child: Semantics(
                role: SemanticsRole.menu,
                explicitChildNodes: true,
                scopesRoute: true,
                namesRoute: true,
                label: widget.label,
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  onKeyEvent: _onKey,
                  child: SingleChildScrollView(child: list),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Celular e tablet, também no navegador deles.
bool _touch(BuildContext context) => switch (Theme.of(context).platform) {
  TargetPlatform.android || TargetPlatform.iOS => true,
  _ => false,
};

class _MenuRow<T> extends StatelessWidget {
  const _MenuRow({
    required this.item,
    required this.choice,
    required this.focusNode,
    required this.onTap,
  });

  final CntMenuItem<T> item;
  final bool choice;
  final FocusNode focusNode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final checked = item.checked;
    final marked = checked ?? false;
    final ink = item.destructive ? c.negative : c.textPrimary;
    final row = Container(
      constraints: BoxConstraints(
        minHeight: _touch(context) ? CntSize.touch : CntSize.controlMd,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: CntSpace.x3,
        vertical: CntSpace.x1_5,
      ),
      decoration: BoxDecoration(
        color: marked && choice ? c.primarySoft : null,
        borderRadius: CntRadius.controls,
      ),
      child: Row(
        spacing: CntSpace.x2,
        children: [
          if (item.icon != null)
            Icon(
              item.icon,
              size: CntSize.iconSm,
              color: item.destructive ? c.negative : c.textSecondary,
            ),
          Expanded(
            child: DefaultTextStyle(
              style: context.cntText.body.copyWith(color: ink),
              child: item.child ?? Text(item.label),
            ),
          ),
          if (item.shortcut case final keys?)
            ExcludeSemantics(child: CntKbd(keys)),
          if (marked)
            Icon(LucideIcons.check, size: CntSize.iconSm, color: c.primary),
        ],
      ),
    );
    return MergeSemantics(
      child: Semantics(
        role: checked == null
            ? SemanticsRole.menuItem
            : choice
            ? SemanticsRole.menuItemRadio
            : SemanticsRole.menuItemCheckbox,
        checked: checked,
        inMutuallyExclusiveGroup: checked != null && choice ? true : null,
        button: true,
        child: CntPressable(
          borderRadius: CntRadius.controls,
          focusInset: true,
          pressedScale: 1,
          haptic: CntHapticLevel.selection,
          enabled: item.enabled,
          focusNode: focusNode,
          onTap: onTap,
          child: item.enabled
              ? row
              : Opacity(opacity: CntOpacity.disabled, child: row),
        ),
      ),
    );
  }
}

/// Ações pouco usadas de um item. A mais frequente fica fora do menu.
class CntActionMenu<T extends Object> extends StatefulWidget {
  const CntActionMenu({
    super.key,
    required this.label,
    this.actions = const {},
    this.icons = const {},
    this.entries,
    this.buttonLabel,
    this.icon = LucideIcons.ellipsis,
    this.size = CntControlSize.md,
    required this.onSelected,
  });

  /// Nome do menu, no tooltip e no leitor de tela.
  final String label;
  final Map<T, String> actions;
  final Map<T, IconData> icons;

  /// Linhas completas, com grupo, divisor, marca e ação destrutiva. No lugar de
  /// [actions].
  final List<CntMenuEntry<T>>? entries;

  /// Com texto, o gatilho é um [CntButton]. Sem ele, um [CntIconButton].
  final String? buttonLabel;
  final IconData icon;
  final CntControlSize size;
  final ValueChanged<T>? onSelected;

  @override
  State<CntActionMenu<T>> createState() => _CntActionMenuState<T>();
}

class _CntActionMenuState<T extends Object> extends State<CntActionMenu<T>> {
  final _trigger = FocusNode();

  List<CntMenuEntry<T>> get _entries =>
      widget.entries ??
      [
        for (final MapEntry(:key, :value) in widget.actions.entries)
          CntMenuItem(value: key, label: value, icon: widget.icons[key]),
      ];

  @override
  void dispose() {
    _trigger.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    // A camada devolve o foco a quem o tinha: o gatilho.
    _trigger.requestFocus();
    final choice = await openCntMenu<T>(
      context,
      entries: _entries,
      label: widget.label,
    );
    if (choice != null && mounted) widget.onSelected?.call(choice.$1);
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = widget.onSelected == null || _entries.isEmpty
        ? null
        : _open;
    final text = widget.buttonLabel;
    if (text == null) {
      return CntIconButton(
        icon: widget.icon,
        tooltip: widget.label,
        size: widget.size,
        focusNode: _trigger,
        onPressed: onPressed,
      );
    }
    return CntTooltip(
      message: widget.label,
      child: CntButton.secondary(
        label: text,
        size: widget.size,
        trailingIcon: LucideIcons.chevronDown,
        focusNode: _trigger,
        onPressed: onPressed,
      ),
    );
  }
}

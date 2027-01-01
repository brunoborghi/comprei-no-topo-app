import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/nav_arrangement.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_handle.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "Organizar menu": a ordem dos destinos em cada grupo e as telas da barra
/// inferior do celular. Nada é gravado antes de "Concluir".
class CntNavArrange extends StatefulWidget {
  const CntNavArrange({
    super.key,
    required this.nav,
    required this.draft,
    this.unsaved,
  });

  /// Como estava ao abrir.
  final NavArrangement nav;

  /// O rascunho, já no modo.
  final ArrangeCubit draft;

  /// Há mudança a descartar. Fica falso com um item erguido: ali, fechar só
  /// devolve o item.
  final ValueNotifier<bool>? unsaved;

  static Future<void> show(BuildContext context) async {
    final layouts = context.read<LayoutCubit>();
    final nav = NavArrangement(layouts.state.document.nav);
    final draft = ArrangeCubit()..start(CntLayoutForm.phone);
    final unsaved = ValueNotifier(false);
    await showCntRightDrawer<void>(
      context: context,
      title: 'Organizar menu',
      subtitle: 'Vale no celular e na tela larga',
      unsaved: unsaved,
      body: CntNavArrange(nav: nav, draft: draft, unsaved: unsaved),
      footer: Builder(
        builder: (panel) => CntActionBar(
          primary: CntButton(
            label: 'Concluir',
            onPressed: () {
              final next = _result(nav, draft);
              if (next != nav.stored) unawaited(layouts.saveNav(next));
              Navigator.of(panel).pop();
            },
          ),
          secondary: CntButton.secondary(
            label: 'Cancelar',
            onPressed: () => Navigator.of(panel).maybePop(),
          ),
        ),
      ),
    );
    await draft.close();
  }

  static const _bar = 'barra';

  static NavLayout _result(NavArrangement nav, ArrangeCubit draft) {
    if (!draft.changed) return nav.stored;
    final drafts = draft.state.drafts;
    return nav.toLayout(
      orders: {
        for (final group in NavArrangement.groups)
          group: drafts[group.name]?.order ?? nav.order(group),
      },
      bar: switch (drafts[_bar]) {
        final bar? => [NavArrangement.home.id, ...bar.order],
        null => null,
      },
    );
  }

  @override
  State<CntNavArrange> createState() => _CntNavArrangeState();
}

class _CntNavArrangeState extends State<CntNavArrange> {
  bool _holding = false;

  void _tell() => widget.unsaved?.value = widget.draft.changed && !_holding;

  void _edit(VoidCallback act) {
    act();
    _tell();
  }

  Map<String, ArrangeOrigin> _origins(BuildContext context) {
    final nav = widget.nav;
    List<String> tail(Iterable<AppDestination> bar) => [
      for (final item in bar.skip(1)) item.id,
    ];
    return {
      for (final group in NavArrangement.groups)
        group.name: (
          base: ScreenLayout(order: nav.order(group)),
          standard: ScreenLayout(order: NavArrangement.standard(group)),
        ),
      CntNavArrange._bar: (
        base: ScreenLayout(order: tail(nav.bar(settings: context.settingsNow))),
        standard: ScreenLayout(order: tail(AppDestination.mobilePrimary)),
      ),
    };
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ArrangeCubit, ArrangeState>(
    bloc: widget.draft,
    builder: (context, state) {
      final settings = context.settings;
      final origins = _origins(context);
      ScreenLayout now(String key) => state.drafts[key] ?? origins[key]!.base;
      final bar = now(CntNavArrange._bar);
      final shown = [
        for (final group in NavArrangement.groups)
          for (final id in now(group.name).order)
            if (NavArrangement.of(id).enabledIn(settings))
              NavArrangement.of(id),
      ];

      Widget list(
        String key,
        String title,
        Iterable<AppDestination> items, {
        bool inBar = false,
      }) => _NavList(
        key: ValueKey(key),
        title: title,
        items: {for (final item in items) item.id: item},
        layout: now(key),
        bar: inBar
            ? [
                for (final item in shown)
                  if (item != NavArrangement.home &&
                      !bar.order.contains(item.id))
                    item,
              ]
            : null,
        onHolding: (holding) => _edit(() => _holding = holding),
        onChanged: (next) =>
            _edit(() => widget.draft.change(key, next, origins[key]!)),
      );

      final standard = origins.entries.every(
        (origin) => now(origin.key) == origin.value.standard,
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: CntSpace.x2,
            runSpacing: CntSpace.x2,
            children: [
              CntButton.ghost(
                label: 'Desfazer',
                icon: LucideIcons.undo2,
                onPressed: state.canUndo
                    ? () => _edit(widget.draft.undo)
                    : null,
              ),
              CntButton.ghost(
                label: 'Restaurar padrão',
                icon: LucideIcons.rotateCcw,
                onPressed: standard
                    ? null
                    : () => _edit(() => widget.draft.restore(origins)),
              ),
            ],
          ),
          for (final group in NavArrangement.groups)
            list(
              group.name,
              group.label,
              shown.where((item) => item.group == group),
            ),
          list(
            CntNavArrange._bar,
            'Barra inferior do celular',
            bar.order.map(NavArrangement.of),
            inBar: true,
          ),
        ],
      );
    },
  );
}

enum _Go { up, down, first }

/// Os destinos de um grupo ou da barra inferior, um por linha. Mudam de ordem
/// pela alça, pelo menu e pelo teclado, como os blocos de uma tela.
class _NavList extends StatefulWidget {
  const _NavList({
    super.key,
    required this.title,
    required this.items,
    required this.layout,
    required this.bar,
    required this.onHolding,
    required this.onChanged,
  });

  final String title;

  /// Os que aparecem agora, por id.
  final Map<String, AppDestination> items;
  final ScreenLayout layout;

  /// Na barra inferior, as telas que podem entrar no lugar de outra. Nula nos
  /// grupos.
  final List<AppDestination>? bar;
  final ValueChanged<bool> onHolding;
  final ValueChanged<ScreenLayout> onChanged;

  @override
  State<_NavList> createState() => _NavListState();
}

class _NavListState extends State<_NavList> {
  final _keys = <String, GlobalKey>{};

  /// O arranjo enquanto um item está erguido.
  ScreenLayout? _draft;
  String? _held;
  bool _byKeyboard = false;
  Offset _pointer = Offset.zero;
  EdgeDraggingAutoScroller? _edges;

  /// O último item movido. Onde o sistema não aceita anúncio, o leitor lê a
  /// posição nova por ele.
  String? _moved;

  bool get _inBar => widget.bar != null;
  Set<String> get _present => widget.items.keys.toSet();

  String _name(AppDestination item) => _inBar ? item.mobileLabel : item.label;

  /// Nos controles e no leitor de tela. Um destino aparece no grupo e na barra,
  /// e o nome diz em qual.
  String _title(String id) {
    final name = _name(NavArrangement.of(id));
    return _inBar ? '$name na barra inferior' : name;
  }

  @override
  void dispose() {
    _edges?.stopAutoScroll();
    super.dispose();
  }

  void _lift(String id, {bool byKeyboard = false}) {
    if (_held != null) return;
    CntHaptics.medium();
    final scroll = Scrollable.maybeOf(context);
    _edges = scroll == null || byKeyboard
        ? null
        : EdgeDraggingAutoScroller(
            scroll,
            onScrollViewScrolled: _aim,
            velocityScalar: CntArrange.edgeSpeed / CntSpace.x5,
          );
    setState(() {
      _held = id;
      _draft = widget.layout;
      _byKeyboard = byKeyboard;
    });
    widget.onHolding(true);
  }

  void _release() {
    _edges?.stopAutoScroll();
    setState(() {
      _held = _draft = null;
      _byKeyboard = false;
    });
    widget.onHolding(false);
  }

  void _drag(Offset pointer) {
    if (_held == null || _byKeyboard) return;
    _pointer = pointer;
    _aim();
    final view = Scrollable.maybeOf(context)?.context.size?.height ?? 0;
    _edges?.startAutoScrollIfNecessary(
      Rect.fromCenter(
        center: pointer,
        width: 1,
        height: math.min(CntArrange.edge * 2, view / 2),
      ),
    );
  }

  Rect? _slot(String id) {
    final box = _keys[id]?.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
  }

  void _aim() {
    final id = _held, draft = _draft;
    if (!mounted || id == null || draft == null) return;
    final y = _pointer.dy, own = _slot(id);
    if (own == null || (y >= own.top && y <= own.bottom)) return;
    (String, Rect)? nearest;
    for (final other in draft.visible(_present)) {
      final slot = other == id ? null : _slot(other);
      if (slot == null) continue;
      if (nearest == null ||
          (slot.center.dy - y).abs() < (nearest.$2.center.dy - y).abs()) {
        nearest = (other, slot);
      }
    }
    if (nearest case (final other, final slot)) {
      _show(
        y < slot.center.dy
            ? draft.moveBefore(id, other, _present)
            : draft.moveAfter(id, other),
      );
    }
  }

  void _show(ScreenLayout next) {
    if (next == _draft) return;
    CntHaptics.selection();
    setState(() => _draft = next);
  }

  void _drop() {
    final id = _held, draft = _draft;
    if (id == null || draft == null) return;
    CntHaptics.light();
    _release();
    _finish(id, draft);
  }

  void _finish(String id, ScreenLayout next) {
    setState(() => _moved = id);
    if (next != widget.layout) widget.onChanged(next);
    _say(_place(id, next));
  }

  KeyEventResult _key(String id, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final lifted = _held == id && _byKeyboard;
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowUp => -1,
      LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.arrowDown => 1,
      _ => 0,
    };
    if (step != 0 && lifted) {
      final next = _draft!.moveBy(id, step, _present);
      _moved = id;
      _show(next);
      _say(_place(id, next));
      _reveal(id);
      return KeyEventResult.handled;
    }
    if (event.logicalKey != LogicalKeyboardKey.space &&
        event.logicalKey != LogicalKeyboardKey.enter) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      if (lifted) {
        _drop();
      } else if (_held == null) {
        _lift(id, byKeyboard: true);
        _say('${_title(id)}, erguido. Use as setas para mover.');
      }
    }
    return KeyEventResult.handled;
  }

  void _reveal(String id) => WidgetsBinding.instance.addPostFrameCallback((_) {
    final row = _keys[id]?.currentContext;
    if (!mounted || row == null || !row.mounted) return;
    row.findRenderObject()?.showOnScreen(duration: CntMotion.of(context).fast);
  });

  void _choose(String id, Object choice) {
    CntHaptics.light();
    final layout = widget.layout;
    if (choice is AppDestination) {
      _finish(
        choice.id,
        ScreenLayout(
          order: [
            for (final other in layout.order) other == id ? choice.id : other,
          ],
        ),
      );
      return;
    }
    _finish(id, switch (choice as _Go) {
      _Go.up => layout.moveBy(id, -1, _present),
      _Go.down => layout.moveBy(id, 1, _present),
      _Go.first => layout.moveBefore(
        id,
        layout.visible(_present).first,
        _present,
      ),
    });
  }

  String _place(String id, ScreenLayout layout) {
    // Na barra, "Início" ocupa a primeira posição.
    final fixed = _inBar ? 1 : 0;
    final order = layout.order
        .where((other) => _inBar || _present.contains(other))
        .toList();
    return '${_title(id)}, posição ${order.indexOf(id) + 1 + fixed} '
        'de ${order.length + fixed}';
  }

  void _say(String message) {
    if (!MediaQuery.supportsAnnounceOf(context)) return;
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final layout = _draft ?? widget.layout;
    final order = layout.visible(_present);
    final text = context.cntText, c = context.cnt;
    return PopScope<Object?>(
      // Com um item erguido, Esc e o voltar devolvem o item.
      canPop: _held == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && _held != null) _release();
      },
      child: Padding(
        padding: const EdgeInsets.only(top: CntSpace.x4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x2,
          children: [
            Semantics(
              header: true,
              child: Text(widget.title, style: text.overline),
            ),
            if (_inBar)
              _row(
                context,
                NavArrangement.home,
                trailing: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: CntSpace.x3),
                  child: Text(
                    'Fixo',
                    style: text.caption.copyWith(color: c.textSecondary),
                  ),
                ),
              ),
            for (final (i, id) in order.indexed)
              KeyedSubtree(
                key: _keys.putIfAbsent(id, GlobalKey.new),
                child: _item(
                  context,
                  id,
                  layout,
                  first: i == 0,
                  last: i == order.length - 1,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    String id,
    ScreenLayout layout, {
    required bool first,
    required bool last,
  }) {
    final title = _title(id);
    final moves = [
      CntMenuItem<Object>(
        value: _Go.up,
        label: 'Mover para cima',
        icon: LucideIcons.arrowUp,
        enabled: !first,
      ),
      CntMenuItem<Object>(
        value: _Go.down,
        label: 'Mover para baixo',
        icon: LucideIcons.arrowDown,
        enabled: !last,
      ),
    ];
    return _row(
      context,
      NavArrangement.of(id),
      lifted: _held == id,
      label: _place(id, layout),
      live: _moved == id && !MediaQuery.supportsAnnounceOf(context),
      actions: {
        for (final move in moves)
          if (move.enabled)
            CustomSemanticsAction(label: move.label): () =>
                _choose(id, move.value),
      },
      handle: CntArrangeHandle(
        label: title,
        lifted: _held == id,
        onStart: (_) => _lift(id),
        onMove: _drag,
        onEnd: _drop,
        onCancel: () {
          if (_held == id) _release();
        },
        onKey: (event) => _key(id, event),
        // Quem perde o foco com o item erguido solta onde ele está.
        onFocus: (focused) {
          if (!focused && _held == id && _byKeyboard) _drop();
        },
      ),
      trailing: CntActionMenu<Object>(
        label: 'Opções de $title',
        size: CntControlSize.lg,
        onSelected: (choice) => _choose(id, choice),
        entries: [
          ...moves,
          // Na barra, o início é de "Início".
          if (!_inBar)
            CntMenuItem(
              value: _Go.first,
              label: 'Mover para o início',
              icon: LucideIcons.arrowUpToLine,
              enabled: !first,
            ),
          if (widget.bar case final others? when others.isNotEmpty) ...[
            const CntMenuGroup('Trocar por'),
            for (final other in others)
              CntMenuItem(value: other, label: other.label, icon: other.icon),
          ],
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppDestination item, {
    Widget? handle,
    required Widget trailing,
    String? label,
    bool live = false,
    bool lifted = false,
    Map<CustomSemanticsAction, VoidCallback> actions = const {},
  }) {
    final c = context.cnt;
    return DecoratedBox(
      decoration: CntShape.box(
        color: lifted ? c.primarySoft : null,
        radius: CntRadius.controls,
        side: BorderSide(color: lifted ? c.primaryBorder : c.borderSubtle),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: CntSize.touch),
        child: Row(
          children: [
            handle ?? const SizedBox(width: CntSize.touch),
            Icon(item.icon, size: CntSize.iconMd, color: c.textSecondary),
            const SizedBox(width: CntSpace.x3),
            Expanded(
              child: Semantics(
                container: true,
                liveRegion: live,
                label: label ?? _name(item),
                customSemanticsActions: actions,
                excludeSemantics: true,
                child: Text(
                  _name(item),
                  style: context.cntText.label.copyWith(color: c.textPrimary),
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

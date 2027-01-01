import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_handle.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Abas ou indicadores na ordem da pessoa. Eles só mudam de ordem: não são
/// ocultados. No modo Organizar cada um ganha alça e menu, e troca de lugar
/// enquanto é levado.
class CntArrangeCells extends StatefulWidget {
  const CntArrangeCells({
    super.key,
    required this.surface,
    required this.cells,
    required this.resting,
    required this.arranging,
    this.inline = false,
  });

  final CntArrangeSurface surface;

  /// O conteúdo de cada um no modo, por id. Só os que a tela tem agora.
  final Map<String, Widget> cells;

  /// Fora do modo, o controle de sempre, com os ids na ordem da pessoa.
  final Widget Function(List<String> order) resting;

  /// No modo, onde ficam os itens já com alça e menu.
  final Widget Function(List<Widget> cells) arranging;

  /// Alça, conteúdo e menu numa linha só, para abas.
  final bool inline;

  @override
  State<CntArrangeCells> createState() => _CntArrangeCellsState();
}

enum _Go { back, ahead, first }

class _CntArrangeCellsState extends State<CntArrangeCells> {
  /// A alça continua na árvore ao trocar de linha, e o arraste não se perde.
  final _keys = <String, GlobalKey>{};

  /// O arranjo enquanto um item está erguido.
  ScreenLayout? _draft;
  String? _held;
  bool _byKeyboard = false;

  Set<String> get _present => widget.cells.keys.toSet();

  String _title(String id) =>
      widget.surface.specs.firstWhere((spec) => spec.id == id).title;

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onEscape);
    super.dispose();
  }

  void _lift(String id, ScreenLayout from, {bool byKeyboard = false}) {
    if (_held != null) return;
    CntHaptics.medium();
    HardwareKeyboard.instance.addHandler(_onEscape);
    context.read<ArrangeCubit>().holding = true;
    setState(() {
      _held = id;
      _draft = from;
      _byKeyboard = byKeyboard;
    });
  }

  void _release() {
    HardwareKeyboard.instance.removeHandler(_onEscape);
    final cubit = context.read<ArrangeCubit>();
    // A tela em volta também ouve Esc, e pode ouvir depois.
    WidgetsBinding.instance.addPostFrameCallback((_) => cubit.holding = false);
    setState(() {
      _held = _draft = null;
      _byKeyboard = false;
    });
  }

  bool _onEscape(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return false;
    }
    _release();
    return true;
  }

  void _drag(Offset pointer) {
    final id = _held, draft = _draft;
    if (id == null || draft == null || _byKeyboard) return;
    for (final other in draft.visible(_present)) {
      final box = _keys[other]?.currentContext?.findRenderObject();
      if (other == id || box is! RenderBox) continue;
      final at = box.globalToLocal(pointer);
      if (!(Offset.zero & box.size).contains(at)) continue;
      final own = _keys[id]!.currentContext!.findRenderObject()! as RenderBox;
      final level = box.globalToLocal(own.localToGlobal(Offset.zero)).dy;
      final before = level.abs() < box.size.height / 2
          ? at.dx < box.size.width / 2
          : at.dy < box.size.height / 2;
      _show(
        before
            ? draft.moveBefore(id, other, _present)
            : draft.moveAfter(id, other),
      );
      return;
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
    _moved = id;
    context.arrange(widget.surface, next);
    _say(_place(id, next));
  }

  KeyEventResult _key(String id, ScreenLayout layout, KeyEvent event) {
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
        _lift(id, layout, byKeyboard: true);
        _say('${_title(id)}, erguido. Use as setas para mover.');
      }
    }
    return KeyEventResult.handled;
  }

  /// O último item movido. Onde o sistema não aceita anúncio, o leitor lê a
  /// posição nova por ele.
  String? _moved;

  String _place(String id, ScreenLayout layout) {
    final visible = layout.visible(_present);
    return '${_title(id)}, '
        'posição ${visible.indexOf(id) + 1} de ${visible.length}';
  }

  void _say(String message) {
    if (!MediaQuery.supportsAnnounceOf(context)) return;
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
  }

  void _choose(String id, ScreenLayout layout, _Go go) {
    CntHaptics.light();
    _finish(id, switch (go) {
      _Go.back => layout.moveBy(id, -1, _present),
      _Go.ahead => layout.moveBy(id, 1, _present),
      _Go.first => layout.moveBefore(
        id,
        layout.visible(_present).first,
        _present,
      ),
    });
  }

  @override
  Widget build(BuildContext context) {
    final layout = context.arranged(widget.surface);
    if (!context.arranging) return widget.resting(layout.visible(_present));
    final shown = _draft ?? layout;
    final order = shown.visible(_present);
    final stacked =
        !widget.inline && context.arrangeForm == CntLayoutForm.phone;
    return widget.arranging([
      for (final (i, id) in order.indexed)
        KeyedSubtree(
          key: _keys.putIfAbsent(id, GlobalKey.new),
          child: _cell(
            context,
            id,
            shown,
            first: i == 0,
            last: i == order.length - 1,
            stacked: stacked,
          ),
        ),
    ]);
  }

  Widget _cell(
    BuildContext context,
    String id,
    ScreenLayout layout, {
    required bool first,
    required bool last,
    required bool stacked,
  }) {
    final c = context.cnt, lifted = _held == id;
    final handle = CntArrangeHandle(
      label: _title(id),
      lifted: lifted,
      onStart: (_) => _lift(id, layout),
      onMove: _drag,
      onEnd: _drop,
      onCancel: () {
        if (_held == id) _release();
      },
      onKey: (event) => _key(id, layout, event),
      // Quem perde o foco com o item erguido solta onde ele está.
      onFocus: (focused) {
        if (!focused && _held == id && _byKeyboard) _drop();
      },
    );
    final menu = CntActionMenu<_Go>(
      label: 'Opções de ${_title(id)}',
      onSelected: (go) => _choose(id, layout, go),
      entries: [
        CntMenuItem(
          value: _Go.back,
          label: stacked ? 'Mover para cima' : 'Mover para a esquerda',
          icon: stacked ? LucideIcons.arrowUp : LucideIcons.arrowLeft,
          enabled: !first,
        ),
        CntMenuItem(
          value: _Go.ahead,
          label: stacked ? 'Mover para baixo' : 'Mover para a direita',
          icon: stacked ? LucideIcons.arrowDown : LucideIcons.arrowRight,
          enabled: !last,
        ),
        CntMenuItem(
          value: _Go.first,
          label: 'Mover para o início',
          icon: stacked
              ? LucideIcons.arrowUpToLine
              : LucideIcons.arrowLeftToLine,
          enabled: !first,
        ),
      ],
    );
    final content = CntArrangeInert(child: widget.cells[id]!);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: _moved == id && !MediaQuery.supportsAnnounceOf(context),
      label: _place(id, layout),
      child: DecoratedBox(
        decoration: CntShape.box(
          color: lifted ? c.primarySoft : null,
          radius: CntRadius.controls,
          side: BorderSide(color: lifted ? c.primaryBorder : c.borderSubtle),
        ),
        child: widget.inline
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  handle,
                  Flexible(child: content),
                  menu,
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [handle, menu],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      CntSpace.x3,
                      0,
                      CntSpace.x3,
                      CntSpace.x3,
                    ),
                    child: content,
                  ),
                ],
              ),
      ),
    );
  }
}

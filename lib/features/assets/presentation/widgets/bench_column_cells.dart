import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_handle.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/bench_positions.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/assets_surfaces.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// As colunas à vista com alça e menu, na faixa do modo Organizar. Mostra só as
/// que estão na Tabela, e quem a usa põe no rascunho o que voltar.
class BenchColumnCells extends StatefulWidget {
  const BenchColumnCells({
    super.key,
    required this.lens,
    required this.layout,
    required this.columns,
    required this.onChanged,
    required this.builder,
  });

  final CntLens lens;

  /// Na forma aberta de [BenchLayout].
  final ScreenLayout layout;
  final List<BenchColumn> columns;
  final ValueChanged<ScreenLayout> onChanged;
  final Widget Function(List<Widget> cells) builder;

  @override
  State<BenchColumnCells> createState() => _BenchColumnCellsState();
}

class _BenchColumnCellsState extends State<BenchColumnCells> {
  late final _cubit = _Columns(
    (next) => widget.onChanged(next),
    context.read<ArrangeCubit?>(),
  );

  void _show() =>
      _cubit.show(BenchLayout.surface.keyFor(widget.lens), widget.layout);

  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void didUpdateWidget(BenchColumnCells old) {
    super.didUpdateWidget(old);
    _show();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<ArrangeCubit>.value(
    value: _cubit,
    child: CntArrangeCells(
      surface: BenchLayout.surface,
      inline: true,
      cells: {
        for (final column in widget.columns)
          column.id: Text(
            column.fullLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      },
      resting: (_) => const SizedBox.shrink(),
      // Em mais de uma linha, as alças quase se tocam, e a ordem de leitura
      // misturaria as linhas: Tab segue a ordem das colunas.
      arranging: (cells) => FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: widget.builder([
          for (final (i, cell) in cells.indexed)
            FocusTraversalOrder(
              order: NumericFocusOrder(i.toDouble()),
              child: FocusTraversalGroup(child: cell),
            ),
        ]),
      ),
    ),
  );
}

/// O arranjo que [CntArrangeCells] lê aqui está na forma aberta, e a mudança
/// volta para quem mostra as colunas.
class _Columns extends ArrangeCubit {
  _Columns(this._onChanged, this._screen);

  final ValueChanged<ScreenLayout> _onChanged;

  /// O modo da tela, para Esc largar a coluna antes de sair dele.
  final ArrangeCubit? _screen;

  void show(String key, ScreenLayout layout) =>
      emit(ArrangeState(active: true, drafts: {key: layout}));

  @override
  void change(String key, ScreenLayout next, ArrangeOrigin origin) =>
      _onChanged(next);

  @override
  bool get holding => _holding;
  bool _holding = false;

  @override
  set holding(bool value) {
    _holding = value;
    _screen?.holding = value;
  }
}

/// As colunas à vista em lista, para o seletor: alça para arrastar ou mover pelo
/// teclado e dois botões por linha. Não tem menu, que tiraria o foco do balão e
/// o fecharia.
class BenchColumnList extends StatefulWidget {
  const BenchColumnList({
    super.key,
    required this.layout,
    required this.columns,
    required this.onChanged,
  });

  /// Na forma aberta de [BenchLayout].
  final ScreenLayout layout;
  final List<BenchColumn> columns;
  final ValueChanged<ScreenLayout> onChanged;

  @override
  State<BenchColumnList> createState() => _BenchColumnListState();
}

class _BenchColumnListState extends State<BenchColumnList> {
  final _rows = <BenchColumn, _Row>{};

  /// A ordem enquanto uma coluna está erguida.
  List<BenchColumn>? _draft;
  BenchColumn? _held, _moved;

  List<BenchColumn> get _order => _draft ?? widget.columns;

  @override
  void dispose() {
    for (final row in _rows.values) {
      row.dispose();
    }
    super.dispose();
  }

  void _lift(BenchColumn column) {
    if (_held != null) return;
    CntHaptics.medium();
    setState(() {
      _held = column;
      _draft = [...widget.columns];
    });
  }

  void _release() => setState(() => _held = _draft = null);

  void _drop() {
    final order = _draft, held = _held;
    if (order == null || held == null) return;
    CntHaptics.light();
    _release();
    if (!listEquals(order, widget.columns)) _save(held, order);
  }

  void _save(BenchColumn column, List<BenchColumn> order) {
    setState(() => _moved = column);
    final at = order.indexOf(column);
    widget.onChanged(
      at == 0
          ? widget.layout.moveBefore(column.id, order[1].id, {
              for (final other in order) other.id,
            })
          : widget.layout.moveAfter(column.id, order[at - 1].id),
    );
  }

  /// [order] com [column] em [to].
  static List<BenchColumn> _placed(
    List<BenchColumn> order,
    BenchColumn column,
    int to,
  ) => [...order]
    ..remove(column)
    ..insert(to, column);

  void _carry(int to) {
    final order = _draft, held = _held;
    if (order == null || held == null) return;
    if (to < 0 || to >= order.length || order.indexOf(held) == to) return;
    CntHaptics.selection();
    setState(() => _draft = _placed(order, held, to));
  }

  void _drag(Offset pointer) {
    for (final (i, column) in _order.indexed) {
      final box = _rows[column]?.key.currentContext?.findRenderObject();
      if (box is! RenderBox) continue;
      final y = box.globalToLocal(pointer).dy;
      if (y >= 0 && y < box.size.height) return _carry(i);
    }
  }

  void _step(BenchColumn column, int by) {
    final order = widget.columns, to = order.indexOf(column) + by;
    final row = _rows[column]!;
    // O botão da ponta se desliga. O foco passa ao outro, e o balão fica aberto.
    if (to == 0) row.down.requestFocus();
    if (to == order.length - 1) row.up.requestFocus();
    _save(column, _placed(order, column, to));
  }

  KeyEventResult _key(BenchColumn column, KeyEvent event) {
    final held = _held == column, down = event is! KeyUpEvent;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.space || LogicalKeyboardKey.enter:
        if (event is KeyDownEvent) held ? _drop() : _lift(column);
      case LogicalKeyboardKey.escape when held:
        if (down) _release();
      case LogicalKeyboardKey.arrowUp when held:
        if (down) _carry(_order.indexOf(column) - 1);
      case LogicalKeyboardKey.arrowDown when held:
        if (down) _carry(_order.indexOf(column) + 1);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, column) in order.indexed)
          _row(context, column, i, order.length),
      ],
    );
  }

  Widget _row(BuildContext context, BenchColumn column, int at, int of) {
    final row = _rows.putIfAbsent(column, _Row.new);
    final name = column.fullLabel, held = _held == column;
    return Semantics(
      key: row.key,
      container: true,
      explicitChildNodes: true,
      liveRegion: _moved == column || held,
      label: '$name, posição ${at + 1} de $of',
      child: DecoratedBox(
        decoration: CntShape.box(
          color: held ? context.cnt.primarySoft : null,
          radius: CntRadius.controls,
        ),
        child: Row(
          children: [
            CntArrangeHandle(
              label: name,
              lifted: held,
              onStart: (_) => _lift(column),
              onMove: _drag,
              onEnd: _drop,
              onCancel: () {
                if (_held == column) _release();
              },
              onKey: (event) => _key(column, event),
              onFocus: (focused) {
                if (!focused && _held == column) _drop();
              },
            ),
            Expanded(
              child: ExcludeSemantics(
                child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
            CntIconButton(
              icon: LucideIcons.arrowUp,
              tooltip: 'Mover $name para cima',
              size: CntControlSize.sm,
              focusNode: row.up,
              onPressed: at == 0 ? null : () => _step(column, -1),
            ),
            CntIconButton(
              icon: LucideIcons.arrowDown,
              tooltip: 'Mover $name para baixo',
              size: CntControlSize.sm,
              focusNode: row.down,
              onPressed: at == of - 1 ? null : () => _step(column, 1),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row {
  final key = GlobalKey();
  final up = FocusNode(), down = FocusNode();

  void dispose() {
    up.dispose();
    down.dispose();
  }
}

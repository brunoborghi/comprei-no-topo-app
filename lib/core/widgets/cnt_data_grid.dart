import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Um campo de texto tem o foco: nenhuma tecla de uma letra age.
bool cntTyping() {
  final context = FocusManager.instance.primaryFocus?.context;
  return context != null &&
      (context.widget is EditableText ||
          context.findAncestorWidgetOfExactType<EditableText>() != null);
}

/// Ação de um atalho da tela. Desligada, a tecla segue adiante, para o campo ou
/// para a moldura.
class CntKeyAction<T extends Intent> extends Action<T> {
  CntKeyAction(this.run, {this.letter = true, this.when});

  final void Function(T intent) run;

  /// A tecla também escreve: com um campo em foco, é dele.
  final bool letter;

  /// Condição a mais, como a tela estar à vista.
  final bool Function()? when;

  @override
  bool isEnabled(T intent) =>
      !(letter && cntTyping()) && (when?.call() ?? true);

  @override
  Object? invoke(T intent) {
    run(intent);
    return null;
  }
}

/// Coluna de [CntDataGrid]. A primeira, do ativo, é à parte.
class CntGridColumn<T> {
  const CntGridColumn({
    required this.id,
    required this.label,
    required this.width,
    required this.cell,
    required this.spoken,
    this.group = '',
    this.help = '',
    this.bar,
    this.total,
  });

  final String id, label;

  /// Nome sobre as colunas vizinhas do mesmo grupo.
  final String group;

  /// No tooltip do cabeçalho.
  final String help;

  /// A 100% do texto. A sobra se divide entre as colunas.
  final double width;

  /// Uma linha de texto. A grade dá o estilo e o alinhamento.
  final Widget Function(BuildContext context, T row) cell;

  /// O valor para o leitor de tela.
  final String Function(T row) spoken;

  /// Barra de 2 px sob o número, relativa ao maior da coluna.
  final double? Function(T row)? bar;
  final Widget? total;
}

/// Ação de uma linha de [CntDataGrid].
class CntGridAction<T> {
  const CntGridAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String Function(T row) label;
  final ValueChanged<T> onPressed;
}

class _MoveIntent extends Intent {
  const _MoveIntent(this.by);
  final int by;
}

/// Setas e páginas valem sempre. As letras são outra intenção, que um campo em
/// foco desliga.
class _LetterMoveIntent extends Intent {
  const _LetterMoveIntent(this.by);
  final int by;
}

class _OpenRowIntent extends Intent {
  const _OpenRowIntent();
}

/// Tabela densa do computador: linhas de altura fixa, cabeçalho e rodapé presos
/// e rolagem só na vertical. Mostra as colunas que cabem, com a última sempre
/// presente, e diz quantas ficaram de fora.
///
/// O corpo é uma parada de Tab. Por dentro, as setas, J e K mudam de linha e
/// Enter abre. O realce do ponteiro e o da linha são pintados à parte: mover um
/// deles não reconstrói nada.
class CntDataGrid<T> extends StatefulWidget {
  const CntDataGrid({
    super.key,
    required this.label,
    required this.rows,
    required this.rowId,
    required this.leadingLabel,
    required this.leading,
    required this.leadingSpoken,
    required this.columns,
    required this.onSort,
    required this.onOpen,
    this.sortedBy,
    this.descending = true,
    this.active,
    this.focusNode,
    this.autofocus = false,
    this.selectedId,
    this.action,
    this.leadingTotal,
    this.onMore,
    this.loading = false,
    this.empty,
  });

  /// Nome da tabela no leitor de tela.
  final String label;
  final List<T> rows;
  final String Function(T row) rowId;
  final String leadingLabel;
  final Widget Function(BuildContext context, T row) leading;
  final String Function(T row) leadingSpoken;
  final List<CntGridColumn<T>> columns;

  /// Coluna em ordem. Nula é a do ativo.
  final String? sortedBy;
  final bool descending;
  final ValueChanged<String?> onSort;
  final ValueChanged<T> onOpen;

  /// Linha das setas, para quem está fora agir sobre ela.
  final ValueNotifier<String?>? active;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Linha aberta ao lado.
  final String? selectedId;

  /// Botão no fim da linha. Fica fora da ordem de foco: quem monta a grade dá
  /// uma tecla a ele.
  final CntGridAction<T>? action;
  final Widget? leadingTotal;

  /// Abre o seletor, pelo aviso de colunas fora da tela.
  final VoidCallback? onMore;
  final bool loading;

  /// No lugar das linhas, quando não há nenhuma.
  final Widget? empty;

  static const _inset = CntSpace.x4;
  static const _leadingMin = 168.0, _leadingMax = 360.0;

  /// O texto das células: 13 px nas duas densidades.
  static TextStyle style(BuildContext context) {
    final c = context.cnt;
    return CntTheme.textStylesFor(
      c,
      isMobile: false,
      compact: false,
    ).label.copyWith(color: c.textPrimary);
  }

  /// Altura da linha: o texto ou o logo, com `x2` acima e abaixo.
  static double rowExtent(BuildContext context) {
    final text = style(context);
    return math.max(
          MediaQuery.textScalerOf(context).scale(text.fontSize!) * text.height!,
          CntSize.logoXs,
        ) +
        2 * CntSpace.x2;
  }

  @override
  State<CntDataGrid<T>> createState() => _CntDataGridState<T>();
}

/// Larguras de uma medida da área.
class _Fit<T> {
  const _Fit(this.leading, this.columns, this.widths, this.hidden);
  final double leading;
  final List<CntGridColumn<T>> columns;
  final List<double> widths;
  final List<CntGridColumn<T>> hidden;
}

class _CntDataGridState<T> extends State<CntDataGrid<T>>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  final _pointer = ValueNotifier<Offset?>(null);
  final _focused = ValueNotifier(false);

  /// O anel de foco aparece com o teclado, e não com o clique nem ao abrir.
  final _ring = ValueNotifier(false);
  late bool _byPointer = widget.autofocus;

  /// Linha sob o ponteiro.
  final _hovered = ValueNotifier<int?>(null);

  /// Entrada do véu na linha sob o ponteiro e saída dele na anterior.
  late final _veil = AnimationController(vsync: this, value: 1);
  int? _left, _entered;

  /// Há um leitor de tela. Sem ele, a frase de cada linha não é montada: numa
  /// rolagem rápida, formatar tudo duas vezes pesa.
  bool _reading = SemanticsBinding.instance.semanticsEnabled;
  ValueNotifier<String?>? _ownActive;
  FocusNode? _ownFocus;
  late Map<String, int> _index = _indexed();
  late List<double> _peaks = _measurePeaks();
  _Fit<T>? _fit;
  (double, double)? _fitFor;

  ValueNotifier<String?> get _active =>
      widget.active ?? (_ownActive ??= ValueNotifier(null));
  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'Data grid'));

  double get _extent => CntDataGrid.rowExtent(context);

  /// Cabeçalho das colunas. O rodapé tem `x1` a mais.
  double get _head =>
      math.max(1, MediaQuery.textScalerOf(context).scale(1)) * CntSize.benchRow;

  Map<String, int> _indexed() => {
    for (final (i, row) in widget.rows.indexed) widget.rowId(row): i,
  };

  /// O maior de cada coluna com barra.
  List<double> _measurePeaks() => [
    for (final column in widget.columns)
      column.bar == null
          ? 0
          : widget.rows.fold(
              0,
              (peak, row) => math.max(peak, column.bar!(row) ?? 0),
            ),
  ];

  @override
  void initState() {
    super.initState();
    SemanticsBinding.instance.addSemanticsEnabledListener(_readingChanged);
    _pointer.addListener(_hover);
    _scroll.addListener(_hover);
  }

  void _readingChanged() =>
      setState(() => _reading = SemanticsBinding.instance.semanticsEnabled);

  void _hover() {
    final at = _pointer.value;
    _hovered.value = at == null || !_scroll.hasClients
        ? null
        : (at.dy + _scroll.offset) ~/ _extent;
    if (_hovered.value == _entered) return;
    _left = _entered;
    _entered = _hovered.value;
    final duration = CntMotion.of(context).instant;
    if (duration == Duration.zero) {
      _veil.value = 1;
    } else {
      _veil
        ..duration = duration
        ..forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(CntDataGrid<T> old) {
    super.didUpdateWidget(old);
    final rows = !identical(old.rows, widget.rows);
    final columns = !listEquals(old.columns, widget.columns);
    if (rows) _index = _indexed();
    if (columns) _fitFor = null;
    if (rows || columns) _peaks = _measurePeaks();
    if (old.sortedBy != widget.sortedBy ||
        old.descending != widget.descending) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    }
  }

  @override
  void dispose() {
    SemanticsBinding.instance.removeSemanticsEnabledListener(_readingChanged);
    _hovered.dispose();
    _veil.dispose();
    _scroll.dispose();
    _pointer.dispose();
    _focused.dispose();
    _ring.dispose();
    _ownActive?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  double get _trailingWidth =>
      widget.action == null ? 0 : CntSize.controlSm + CntSpace.x2;

  _Fit<T> _measure(double width, double scale) {
    if (_fitFor == (width, scale)) return _fit!;
    _fitFor = (width, scale);
    final columns = widget.columns;
    final room = width - CntDataGrid._inset * 2 - _trailingWidth;
    var left = room - CntDataGrid._leadingMin * scale;
    final kept = <CntGridColumn<T>>{};
    // A última é o total da linha: entra antes das outras.
    for (final column in [
      ?columns.lastOrNull,
      ...columns.take(math.max(0, columns.length - 1)),
    ]) {
      if (column.width * scale > left) break;
      left -= column.width * scale;
      kept.add(column);
    }
    final shown = [
      for (final column in columns)
        if (kept.contains(column)) column,
    ];
    left = math.max(0, left);
    final grow = math.min(
      left,
      (CntDataGrid._leadingMax - CntDataGrid._leadingMin) * scale,
    );
    final extra = shown.isEmpty ? 0.0 : (left - grow) / shown.length;
    return _fit = _Fit(
      math.min(room, CntDataGrid._leadingMin * scale + grow),
      shown,
      [for (final column in shown) column.width * scale + extra],
      [
        for (final column in columns)
          if (!kept.contains(column)) column,
      ],
    );
  }

  void _move(int by) {
    _byPointer = false;
    _ring.value = _focus.hasFocus;
    if (widget.rows.isEmpty) return;
    final at = _index[_active.value];
    final next = at == null
        ? (by >= widget.rows.length ? widget.rows.length - 1 : 0)
        : at + by;
    final index = next.clamp(0, widget.rows.length - 1);
    _active.value = widget.rowId(widget.rows[index]);
    if (!_scroll.hasClients) return;
    final position = _scroll.position, extent = _extent;
    final top = index * extent;
    // Direto: com a tecla presa, uma animação correria atrás da linha.
    if (top < position.pixels) {
      position.jumpTo(top);
    } else if (top + extent > position.pixels + position.viewportDimension) {
      position.jumpTo(top + extent - position.viewportDimension);
    }
  }

  int get _page => !_scroll.hasClients
      ? 1
      : math.max(1, _scroll.position.viewportDimension ~/ _extent - 1);

  void _open() {
    final at = _index[_active.value];
    if (at != null) widget.onOpen(widget.rows[at]);
  }

  void _tap(T row) {
    _byPointer = true;
    _ring.value = false;
    _active.value = widget.rowId(row);
    _focus.requestFocus();
    widget.onOpen(row);
  }

  String _spoken(T row, _Fit<T> fit) => [
    widget.leadingSpoken(row),
    for (final column in fit.columns) '${column.label}: ${column.spoken(row)}',
  ].join(', ');

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final fit = _measure(box.maxWidth, scale);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(context, fit),
          Expanded(
            child: widget.loading
                ? _skeleton(context, fit)
                : widget.rows.isEmpty
                ? SingleChildScrollView(child: widget.empty)
                : _body(context, fit),
          ),
          if (!widget.loading && widget.rows.isNotEmpty) _footer(context, fit),
        ],
      );
    },
  );

  /// Um conteúdo por coluna, com o recuo e as larguras de todas as faixas.
  Widget _line(
    _Fit<T> fit,
    Widget leading,
    Widget Function(int column) cell, {
    Widget? trailing,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: CntDataGrid._inset),
    child: Row(
      children: [
        SizedBox(width: fit.leading, child: leading),
        for (var i = 0; i < fit.columns.length; i++)
          SizedBox(width: fit.widths[i], child: cell(i)),
        ?trailing,
      ],
    ),
  );

  Widget _header(BuildContext context, _Fit<T> fit) {
    final t = context.cntText, c = context.cnt;
    final groups = <(String, double)>[];
    for (final (i, column) in fit.columns.indexed) {
      if (groups.lastOrNull?.$1 == column.group) {
        groups.last = (column.group, groups.last.$2 + fit.widths[i]);
      } else {
        groups.add((column.group, fit.widths[i]));
      }
    }
    final hidden = fit.hidden.length;
    final more = hidden == 0
        ? const SizedBox.shrink()
        : Align(
            alignment: Alignment.centerLeft,
            child: CntTooltip(
              message: fit.hidden.map((column) => column.label).join(', '),
              child: Semantics(
                button: widget.onMore != null,
                child: CntPressable(
                  onTap: widget.onMore,
                  borderRadius: CntRadius.tags,
                  bleed: const EdgeInsets.all(CntSpace.x2),
                  child: Text(
                    'Mais ${CntFormat.plural(hidden, 'coluna', 'colunas')}',
                    maxLines: 1,
                    style: t.caption.copyWith(color: c.textSecondary),
                  ),
                ),
              ),
            ),
          );
    Widget sort(String? id, String label, String help, {bool right = true}) =>
        CntTooltip(
          message: help,
          excludeFromSemantics: true,
          child: CntSortHeading(
            label: label,
            right: right,
            active: widget.sortedBy == id,
            ascending: !widget.descending,
            onPressed: () => widget.onSort(id),
          ),
        );
    return DecoratedBox(
      decoration: CntTableHeader.surface(context),
      child: Column(
        children: [
          const SizedBox(height: CntSpace.x2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CntDataGrid._inset),
            child: Row(
              children: [
                SizedBox(width: fit.leading, child: more),
                for (final (label, width) in groups)
                  Container(
                    width: width,
                    padding: const EdgeInsets.only(left: CntSpace.x4),
                    alignment: Alignment.centerRight,
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                      style: t.overline,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: _head,
            child: _line(
              fit,
              sort(null, widget.leadingLabel, '', right: false),
              (i) => Padding(
                padding: const EdgeInsets.only(left: CntSpace.x2),
                child: sort(
                  fit.columns[i].id,
                  fit.columns[i].label,
                  fit.columns[i].help,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, _Fit<T> fit) {
    final c = context.cnt;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: c.highContrast ? c.borderStrong : c.borderSubtle,
          ),
        ),
      ),
      child: SizedBox(
        height: _head + CntSpace.x1,
        child: DefaultTextStyle(
          style: context.cntText.bodyStrong,
          maxLines: 1,
          softWrap: false,
          child: _line(
            fit,
            widget.leadingTotal ?? const SizedBox.shrink(),
            (i) => Padding(
              padding: const EdgeInsets.only(left: CntSpace.x2),
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: fit.columns[i].total,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _skeleton(BuildContext context, _Fit<T> fit) => ClipRect(
    child: OverflowBox(
      alignment: Alignment.topCenter,
      maxHeight: double.infinity,
      child: CntAreaSkeleton.custom(
        label: 'Carregando ${widget.label.toLowerCase()}',
        child: Column(
          children: [
            for (var row = 0; row < 8; row++)
              SizedBox(
                height: _extent,
                child: _line(
                  fit,
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: CntBone(.6, CntSpace.x4),
                  ),
                  (_) => const Align(
                    alignment: Alignment.centerRight,
                    child: CntBone(.6, CntSpace.x4),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _body(BuildContext context, _Fit<T> fit) {
    final c = context.cnt;
    final extent = _extent;
    final list = DefaultTextStyle(
      style: CntDataGrid.style(context),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      child: ListView.builder(
        controller: _scroll,
        primary: false,
        padding: EdgeInsets.zero,
        itemExtent: extent,
        itemCount: widget.rows.length,
        addAutomaticKeepAlives: false,
        itemBuilder: (context, i) => _row(context, i, fit),
      ),
    );
    CustomPaint marks({required bool above}) => CustomPaint(
      size: Size.infinite,
      painter: _GridMarks(
        above: above,
        scroll: _scroll,
        pointer: _pointer,
        veil: _veil,
        left: () => _left,
        active: _active,
        focused: _ring,
        index: _index,
        selected: widget.selectedId,
        count: widget.rows.length,
        extent: extent,
        leading: CntDataGrid._inset + fit.leading,
        widths: fit.widths,
        colors: c,
      ),
    );
    return Shortcuts(
      shortcuts: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): const _MoveIntent(
          1,
        ),
        const SingleActivator(LogicalKeyboardKey.arrowUp): const _MoveIntent(
          -1,
        ),
        const SingleActivator(LogicalKeyboardKey.keyJ): const _LetterMoveIntent(
          1,
        ),
        const SingleActivator(LogicalKeyboardKey.keyK): const _LetterMoveIntent(
          -1,
        ),
        const SingleActivator(LogicalKeyboardKey.pageDown): _MoveIntent(_page),
        const SingleActivator(LogicalKeyboardKey.pageUp): _MoveIntent(-_page),
        const SingleActivator(LogicalKeyboardKey.home): _MoveIntent(
          -widget.rows.length,
        ),
        const SingleActivator(LogicalKeyboardKey.end): _MoveIntent(
          widget.rows.length,
        ),
        const SingleActivator(LogicalKeyboardKey.enter): const _OpenRowIntent(),
        const SingleActivator(LogicalKeyboardKey.numpadEnter):
            const _OpenRowIntent(),
      },
      child: Actions(
        actions: {
          _MoveIntent: CntKeyAction<_MoveIntent>(
            (intent) => _move(intent.by),
            letter: false,
          ),
          _LetterMoveIntent: CntKeyAction<_LetterMoveIntent>(
            (intent) => _move(intent.by),
          ),
          _OpenRowIntent: CntKeyAction<_OpenRowIntent>(
            (_) => _open(),
            letter: false,
          ),
        },
        child: Focus(
          focusNode: _focus,
          autofocus: widget.autofocus,
          includeSemantics: false,
          onFocusChange: (focused) {
            _focused.value = focused;
            _ring.value = focused && !_byPointer;
            _byPointer = false;
            if (focused && _index[_active.value] == null) {
              _active.value = widget.rows.isEmpty
                  ? null
                  : widget.rowId(widget.rows.first);
            }
          },
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onHover: (event) => _pointer.value = event.localPosition,
            onExit: (_) => _pointer.value = null,
            child: GestureDetector(
              excludeFromSemantics: true,
              behavior: HitTestBehavior.opaque,
              onTapUp: (tap) {
                final at = (tap.localPosition.dy + _scroll.offset) ~/ extent;
                if (at < widget.rows.length) _tap(widget.rows[at]);
              },
              child: ListenableBuilder(
                listenable: Listenable.merge([_active, _focused]),
                // A linha das setas é lida como o valor da tabela.
                builder: (context, child) {
                  final at = _index[_active.value];
                  return Semantics(
                    container: true,
                    explicitChildNodes: true,
                    focusable: true,
                    focused: _focused.value,
                    label: widget.label,
                    value: at == null || !_reading
                        ? null
                        : _spoken(widget.rows[at], fit),
                    child: child,
                  );
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RepaintBoundary(child: marks(above: false)),
                    list,
                    IgnorePointer(
                      child: RepaintBoundary(child: marks(above: true)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, int i, _Fit<T> fit) {
    final row = widget.rows[i];
    final action = widget.action;
    return Row(
      key: ValueKey(widget.rowId(row)),
      children: [
        Expanded(
          child: Semantics(
            container: true,
            button: true,
            selected: widget.selectedId == widget.rowId(row),
            label: _reading ? _spoken(row, fit) : null,
            onTap: () => _tap(row),
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.only(left: CntDataGrid._inset),
              child: Row(
                children: [
                  SizedBox(
                    width: fit.leading,
                    child: widget.leading(context, row),
                  ),
                  for (final (i, column) in fit.columns.indexed)
                    SizedBox(
                      width: fit.widths[i],
                      child: _cell(context, row, column),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (action != null)
          _RowAction(
            hovered: _hovered,
            index: i,
            icon: action.icon,
            label: action.label(row),
            onPressed: () => action.onPressed(row),
          ),
        const SizedBox(width: CntDataGrid._inset),
      ],
    );
  }

  Widget _cell(BuildContext context, T row, CntGridColumn<T> column) {
    final text = Padding(
      padding: const EdgeInsets.only(left: CntSpace.x2),
      child: Align(
        alignment: Alignment.centerRight,
        child: column.cell(context, row),
      ),
    );
    final value = column.bar?.call(row);
    if (value == null || value <= 0) return text;
    final peak = _peaks[widget.columns.indexOf(column)];
    return CustomPaint(
      painter: _BarPainter(
        peak <= 0 ? 0 : value / peak,
        fadedInk(context.cnt.primary, CntOpacity.disabled),
      ),
      child: text,
    );
  }
}

/// O botão da linha. Só a que está sob o ponteiro monta o botão completo, com
/// realce e dica: nas outras, o ícone basta e a rolagem fica leve.
class _RowAction extends StatefulWidget {
  const _RowAction({
    required this.hovered,
    required this.index,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final ValueNotifier<int?> hovered;
  final int index;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  State<_RowAction> createState() => _RowActionState();
}

class _RowActionState extends State<_RowAction> {
  late bool _on = widget.hovered.value == widget.index;

  @override
  void initState() {
    super.initState();
    widget.hovered.addListener(_update);
  }

  @override
  void didUpdateWidget(_RowAction old) {
    super.didUpdateWidget(old);
    _on = widget.hovered.value == widget.index;
  }

  @override
  void dispose() {
    widget.hovered.removeListener(_update);
    super.dispose();
  }

  void _update() {
    final on = widget.hovered.value == widget.index;
    if (on != _on) setState(() => _on = on);
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: CntSize.controlSm,
    child: _on
        ? ExcludeFocus(
            child: CntIconButton(
              icon: widget.icon,
              tooltip: widget.label,
              size: CntControlSize.sm,
              tight: true,
              onPressed: widget.onPressed,
            ),
          )
        : Semantics(
            container: true,
            button: true,
            label: widget.label,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onPressed,
              child: Icon(
                widget.icon,
                size: CntSize.iconSm,
                color: context.cnt.textSecondary,
              ),
            ),
          ),
  );
}

/// A barra cresce da direita, de onde o número é lido.
class _BarPainter extends CustomPainter {
  const _BarPainter(this.share, this.color);
  final double share;
  final Color color;

  static const _thickness = CntSpace.x0_5;

  @override
  void paint(Canvas canvas, Size size) {
    final width = (size.width - CntSpace.x4) * share.clamp(0, 1);
    canvas.drawRect(
      Rect.fromLTWH(
        size.width - width,
        size.height - CntSpace.x1 - _thickness / 2,
        width,
        _thickness,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.share != share || old.color != color;
}

/// Abaixo das linhas: divisores, fundo da linha aberta, da ativa e da que está
/// sob o ponteiro. Acima: a régua da coluna e o anel de foco.
class _GridMarks extends CustomPainter {
  _GridMarks({
    required this.above,
    required this.scroll,
    required this.pointer,
    required this.veil,
    required this.left,
    required this.active,
    required this.focused,
    required this.index,
    required this.selected,
    required this.count,
    required this.extent,
    required this.leading,
    required this.widths,
    required this.colors,
  }) : super(
         repaint: Listenable.merge([scroll, pointer, veil, active, focused]),
       );

  final bool above;
  final ScrollController scroll;
  final ValueNotifier<Offset?> pointer;
  final Animation<double> veil;

  /// A linha de onde o ponteiro saiu.
  final int? Function() left;
  final ValueNotifier<String?> active;
  final ValueNotifier<bool> focused;
  final Map<String, int> index;
  final String? selected;
  final int count;
  final double extent, leading;
  final List<double> widths;
  final CntColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    // No primeiro quadro a lista ainda não se prendeu ao controle.
    final offset = scroll.hasClients ? scroll.offset : 0.0;
    final c = colors, at = pointer.value;
    canvas.clipRect(Offset.zero & size);
    Rect? row(int? i) => i == null
        ? null
        : Rect.fromLTWH(0, i * extent - offset, size.width, extent);

    if (above) {
      if (at != null && at.dy + offset < count * extent) {
        var x = leading;
        for (final width in widths) {
          if (at.dx >= x && at.dx < x + width) {
            canvas.drawRect(
              Rect.fromLTWH(x, 0, CntStroke.hairline, size.height),
              Paint()..color = c.highContrast ? c.borderStrong : c.borderSubtle,
            );
            break;
          }
          x += width;
        }
      }
      if (row(index[active.value]) case final box? when focused.value) {
        canvas.drawRect(
          box.deflate(CntStroke.focus / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = CntStroke.focus
            ..color = c.focus,
        );
      }
      return;
    }

    final fill = Paint();
    if (row(index[selected]) case final box?) {
      canvas
        ..drawRect(box, fill..color = c.primarySoft)
        ..drawRect(
          Rect.fromLTWH(0, box.top, CntStroke.focus, extent),
          fill..color = c.primary,
        );
    }
    final hovered = at == null ? null : (at.dy + offset) ~/ extent;
    final current = index[active.value];
    for (final (i, shown) in [
      (current, 1.0),
      if (hovered != current) (hovered, veil.value),
      if (left() case final last when last != current && last != hovered)
        (last, 1 - veil.value),
    ]) {
      if (row(i) case final box? when i! < count && shown > 0) {
        canvas.drawRect(box, fill..color = fadedInk(c.hover, shown));
      }
    }
    fill.color = c.highContrast ? c.borderStrong : c.borderFaint;
    final last = math.min(count, ((offset + size.height) / extent).ceil());
    for (var i = math.max(0, offset ~/ extent); i < last; i++) {
      final y = (i + 1) * extent - offset - CntStroke.hairline;
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, CntStroke.hairline),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_GridMarks old) =>
      old.scroll != scroll ||
      old.pointer != pointer ||
      old.active != active ||
      old.focused != focused ||
      old.index != index ||
      old.selected != selected ||
      old.count != count ||
      old.extent != extent ||
      old.leading != leading ||
      !listEquals(old.widths, widths) ||
      old.colors != colors;
}

/// Dinheiro numa célula densa: símbolo e centavos em segundo plano. A partir de
/// um milhão, na forma curta. Não mede o texto, ao contrário de `CntAmount`.
class CntGridMoney extends StatelessWidget {
  const CntGridMoney(
    this.value, {
    super.key,
    this.currency = CntCurrency.brl,
    this.masked = false,
    this.tone = false,
  });

  final double? value;
  final CntCurrency currency;

  /// Quem monta a grade lê a preferência uma vez. Cotação é pública.
  final bool masked;

  /// Sinal e cor de ganho ou perda.
  final bool tone;

  static String spoken(
    double? value, {
    CntCurrency currency = CntCurrency.brl,
    bool masked = false,
  }) => value == null
      ? 'sem dado'
      : masked
      ? maskedValueLabel
      : CntFormat.moneySpoken(value, currency: currency);

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final base = DefaultTextStyle.of(context).style;
    final quiet = base.copyWith(color: c.textSecondary);
    final amount = value;
    if (amount == null) return const CntGridMissing();
    if (masked) {
      return Text.rich(
        maskedSpan('${currency.symbol}${CntFormat.thinSpace}•', quiet),
      );
    }
    final parts = CntFormat.moneyParts(
      amount,
      compact: amount.abs() >= 1e6,
      signed: tone,
    );
    final ink = tone && parts.sign.isNotEmpty
        ? base.copyWith(color: amount < 0 ? c.negative : c.positive)
        : base;
    return Text.rich(
      TextSpan(
        style: ink,
        children: [
          if (parts.sign.isNotEmpty) TextSpan(text: parts.sign),
          TextSpan(
            text: '${currency.symbol}${CntFormat.thinSpace}',
            style: quiet,
          ),
          TextSpan(text: parts.whole),
          if (parts.unit.isEmpty)
            TextSpan(text: parts.cents, style: quiet)
          else
            TextSpan(text: '${parts.cents}\u00A0${parts.unit}'),
        ],
      ),
    );
  }
}

/// Célula sem dado.
class CntGridMissing extends StatelessWidget {
  const CntGridMissing({super.key});

  @override
  Widget build(BuildContext context) => Text(
    CntFormat.missing,
    style: TextStyle(color: context.cnt.textTertiary),
  );
}

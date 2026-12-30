import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A célula sob o ponteiro e a fixada. Mudar o ponteiro só repinta a camada de
/// cima e a leitura.
class ChartCellFocus extends ChangeNotifier {
  int? _pinned, _hovered;

  int? get pinned => _pinned;
  int? get hovered => _hovered;
  int? get current => _hovered ?? _pinned;

  void pin(int? cell) => _set(cell, null);
  void hover(int? cell) => _set(_pinned, cell);

  void _set(int? pinned, int? hovered) {
    if (pinned == _pinned && hovered == _hovered) return;
    _pinned = pinned;
    _hovered = hovered;
    notifyListeners();
  }
}

/// Os dados do gráfico em linhas e colunas. O texto com pontos vira a máscara.
typedef ChartTable = ({List<String> columns, List<List<String>> rows});

/// Coluna que fica presa enquanto as células rolam para o lado.
typedef ChartLead = ({
  double width,
  CustomPainter painter,
  void Function(Canvas canvas, int cell) mark,
});

/// Base dos gráficos feitos de células: leitura, desenho, foco, teclado,
/// rolagem lateral, tabela e leitura de tela. Cada gráfico traz os retângulos e
/// a pintura.
class ChartCellBoard extends StatefulWidget {
  const ChartCellBoard({
    super.key,
    required this.summary,
    required this.cells,
    required this.idOf,
    required this.canvas,
    required this.painter,
    required this.describe,
    required this.reading,
    required this.table,
    this.outlines,
    this.lead,
    this.mark,
    this.tooltip,
    this.tooltipOnPin = false,
    this.controls,
    this.legend,
    this.freshness,
    this.first = 0,
    this.reveal,
    this.entry,
    this.rowOf,
    this.onTap,
    this.tapHint,
  });

  /// O gráfico em uma frase.
  final String summary;
  final List<Rect> cells;

  /// O que recebe o contorno, quando o alvo é maior que a marca.
  final List<Rect>? outlines;

  /// O que a célula representa. Mantém a escolha quando os dados se atualizam.
  final Object Function(int cell) idOf;
  final Size canvas;
  final CustomPainter painter;

  /// Uma célula por extenso, para o leitor de tela.
  final String Function(int cell) describe;

  /// Nulo é o repouso. Sem leitura, não ocupa espaço.
  final Widget? Function(BuildContext context, int? cell) reading;
  final ChartTable Function() table;
  final ChartLead? lead;

  /// O que muda fora da célula em foco, como o cabeçalho da coluna.
  final void Function(Canvas canvas, int cell)? mark;
  final Widget Function(BuildContext context, int cell)? tooltip;

  /// O tooltip aparece também na célula escolhida por toque ou teclado. Para o
  /// gráfico sem leitura em cima: nada se move com o foco.
  final bool tooltipOnPin;
  final Widget? controls, legend, freshness;

  /// Onde o teclado começa.
  final int first;

  /// Célula à vista na abertura, quando o desenho rola.
  final int? reveal;

  /// Entrada de um `CntEntrance`: revela as células da esquerda para a direita.
  /// Sem ela, aparecem prontas.
  final Animation<double>? entry;

  /// Linha de cada célula. Com ela, Home e End vão às pontas da linha, e não do
  /// gráfico.
  final int Function(int cell)? rowOf;
  final ValueChanged<int>? onTap;

  /// O que o toque faz: "Abrir o Raio-X".
  final String? tapHint;

  @override
  State<ChartCellBoard> createState() => _ChartCellBoardState();
}

class _ChartCellBoardState extends State<ChartCellBoard> {
  final _cell = ChartCellFocus();
  final _node = FocusNode(debugLabel: 'Inspecionar gráfico');
  ScrollController? _scroll;
  bool _table = false;

  @override
  void didUpdateWidget(ChartCellBoard old) {
    super.didUpdateWidget(old);
    if (identical(old.cells, widget.cells)) return;
    final pinned = _cell.pinned;
    int? next;
    if (pinned != null && pinned < old.cells.length) {
      final id = old.idOf(pinned);
      for (var i = 0; i < widget.cells.length && next == null; i++) {
        if (widget.idOf(i) == id) next = i;
      }
    }
    // Quem escuta se reconstrói neste mesmo quadro.
    _cell
      .._pinned = next
      .._hovered = null;
  }

  @override
  void dispose() {
    _cell.dispose();
    _node.dispose();
    _scroll?.dispose();
    super.dispose();
  }

  void _pin(int? cell) {
    if (cell != null && cell != _cell.pinned) CntHaptics.selection();
    setState(() => _cell.pin(cell));
  }

  void _step(int? to) {
    if (to == null) return;
    _pin(to);
    final scroll = _scroll;
    if (scroll == null || !scroll.hasClients) return;
    final target = _offsetFor(
      widget.cells[to],
      scroll.offset,
      scroll.position.viewportDimension,
    );
    if (target != scroll.offset) scroll.jumpTo(target);
  }

  /// A menor rolagem que mostra [cell] inteira, com uma folga.
  double _offsetFor(Rect cell, double offset, double viewport) {
    final max = math.max(0.0, widget.canvas.width - viewport);
    if (cell.left - CntSpace.x2 < offset) {
      return (cell.left - CntSpace.x2).clamp(0.0, max);
    }
    if (cell.right + CntSpace.x2 > offset + viewport) {
      return (cell.right + CntSpace.x2 - viewport).clamp(0.0, max);
    }
    return offset;
  }

  int? _hit(Offset point) {
    for (final (i, cell) in widget.cells.indexed) {
      // O vão entre células pertence às duas.
      if (cell.inflate(CntChartTheme.stackGap / 2).contains(point)) return i;
    }
    return null;
  }

  /// A primeira célula para o lado de [step], na linha de [at] ou no gráfico.
  int _edge(int? at, int step) {
    final row = widget.rowOf, last = widget.cells.length - 1;
    if (row == null) return step < 0 ? 0 : last;
    var edge = at ?? widget.first;
    final own = row(edge);
    while (edge + step >= 0 && edge + step <= last && row(edge + step) == own) {
      edge += step;
    }
    return edge;
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final at = _cell.pinned;
    final move = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => CellMove.left,
      LogicalKeyboardKey.arrowRight => CellMove.right,
      LogicalKeyboardKey.arrowUp => CellMove.up,
      LogicalKeyboardKey.arrowDown => CellMove.down,
      _ => null,
    };
    if (move != null) {
      final next = at == null
          ? widget.first
          : neighborCell(widget.cells, at, move);
      _step(next);
      // Na borda de cima e na de baixo, a seta volta a rolar a página.
      return next == null && (move == CellMove.up || move == CellMove.down)
          ? KeyEventResult.ignored
          : KeyEventResult.handled;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.home:
        _step(_edge(at, -1));
      case LogicalKeyboardKey.end:
        _step(_edge(at, 1));
      case LogicalKeyboardKey.enter when at != null && widget.onTap != null:
        widget.onTap!(at);
      case LogicalKeyboardKey.escape when at != null:
        _pin(null);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => TapRegion(
    onTapOutside: (_) {
      if (_cell.pinned != null) _pin(null);
    },
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_table)
          Text(
            'Dados · ${widget.table().rows.length} registros',
            style: context.cntText.labelStrong,
          )
        else ...[
          ListenableBuilder(
            listenable: _cell,
            builder: (context, _) =>
                switch (widget.reading(context, _cell.current)) {
                  final reading? => Padding(
                    padding: const EdgeInsets.only(bottom: CntSpace.x3),
                    child: reading,
                  ),
                  null => const SizedBox.shrink(),
                },
          ),
          if (widget.controls case final controls?)
            Padding(
              padding: const EdgeInsets.only(bottom: CntSpace.x3),
              child: Align(alignment: Alignment.centerLeft, child: controls),
            ),
        ],
        if (_table) const SizedBox(height: CntSpace.x3),
        if (_table)
          _ChartTableView(widget.table(), height: widget.canvas.height)
        else ...[
          _plot(context),
          if (widget.legend case final legend?)
            Padding(
              padding: const EdgeInsets.only(top: CntSpace.x3),
              child: legend,
            ),
        ],
        const SizedBox(height: CntSpace.x1),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (widget.freshness case final freshness?)
              Expanded(
                child: Align(alignment: Alignment.centerLeft, child: freshness),
              ),
            CntIconButton(
              tooltip: _table ? 'Voltar ao gráfico' : 'Ver dados do gráfico',
              icon: _table ? LucideIcons.grid3x3 : LucideIcons.table,
              selected: _table,
              onPressed: () => setState(() {
                _cell.hover(null);
                _table = !_table;
              }),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _plot(BuildContext context) {
    final count = widget.cells.length;
    final at = _cell.pinned ?? widget.first;
    final last = count - 1;
    return Focus(
      focusNode: _node,
      onKeyEvent: _key,
      child: Semantics(
        label: widget.summary,
        value: widget.describe(at),
        increasedValue: at < last ? widget.describe(at + 1) : null,
        decreasedValue: at > 0 ? widget.describe(at - 1) : null,
        hint: 'Use as setas para consultar cada valor',
        onIncrease: at < last ? () => _step(at + 1) : null,
        onDecrease: at > 0 ? () => _step(at - 1) : null,
        onTap: widget.onTap == null ? null : () => widget.onTap!(at),
        onTapHint: widget.tapHint,
        excludeSemantics: true,
        child: ListenableBuilder(
          listenable: _node,
          builder: (context, child) =>
              CntFocusRing(focused: _node.hasFocus, child: child!),
          child: SizedBox(
            height: widget.canvas.height,
            child: LayoutBuilder(builder: _area),
          ),
        ),
      ),
    );
  }

  Widget _area(BuildContext context, BoxConstraints box) {
    final c = context.cnt;
    final lead = widget.lead;
    final viewport = math.max(0.0, box.maxWidth - (lead?.width ?? 0));
    final scrolls = widget.canvas.width > viewport + .5;
    final cells = MouseRegion(
      cursor: widget.onTap == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onHover: (event) => _cell.hover(_hit(event.localPosition)),
      onExit: (_) => _cell.hover(null),
      child: GestureDetector(
        key: const ValueKey('chart-cells'),
        behavior: HitTestBehavior.opaque,
        onTapUp: (event) {
          _node.requestFocus();
          final hit = _hit(event.localPosition);
          _pin(hit);
          if (hit != null) widget.onTap?.call(hit);
        },
        child: _layers(
          widget.canvas,
          widget.painter,
          _MarkPainter(
            _cell,
            cells: widget.outlines ?? widget.cells,
            color: c.primary,
            surface: context.cntChart.surface,
            extra: widget.mark,
          ),
          entry: widget.entry,
        ),
      ),
    );
    if (scrolls) {
      _scroll ??= ScrollController(
        initialScrollOffset: widget.reveal == null
            ? 0
            : _offsetFor(widget.cells[widget.reveal!], 0, viewport),
      );
    }
    final body = scrolls
        ? SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            child: cells,
          )
        : Align(alignment: Alignment.topLeft, child: cells);
    final row = lead == null
        ? body
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _layers(
                Size(lead.width, widget.canvas.height),
                lead.painter,
                _MarkPainter(_cell, extra: lead.mark),
              ),
              Expanded(child: body),
            ],
          );
    final tooltip = widget.tooltip;
    if (tooltip == null) return row;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        row,
        Positioned.fill(
          child: IgnorePointer(
            child: ListenableBuilder(
              listenable: Listenable.merge([_cell, if (scrolls) _scroll]),
              builder: (context, _) => switch (widget.tooltipOnPin
                  ? _cell.current
                  : _cell.hovered) {
                final cell? => CustomSingleChildLayout(
                  delegate: _BesideCell(
                    widget.cells[cell].translate(
                      (lead?.width ?? 0) - (scrolls ? _scroll!.offset : 0),
                      0,
                    ),
                  ),
                  child: Container(
                    key: const ValueKey('cnt-chart-tooltip'),
                    padding: const EdgeInsets.all(CntChartTheme.tooltipPadding),
                    decoration: CntElevation.raised.decoration(
                      c,
                      CntRadius.controls,
                    ),
                    child: tooltip(context, cell),
                  ),
                ),
                null => const SizedBox.shrink(),
              },
            ),
          ),
        ),
      ],
    );
  }

  /// O desenho parado e, em outra camada, o que segue o foco.
  Widget _layers(
    Size size,
    CustomPainter still,
    CustomPainter moving, {
    Animation<double>? entry,
  }) {
    final drawing = RepaintBoundary(child: CustomPaint(painter: still));
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (entry == null)
            drawing
          else
            // O recorte anda por fora: as células não são pintadas de novo.
            RepaintBoundary(
              child: ClipRect(clipper: RevealClipper(entry), child: drawing),
            ),
          RepaintBoundary(child: CustomPaint(painter: moving)),
        ],
      ),
    );
  }
}

/// Contorno da célula em foco e os cabeçalhos dela.
class _MarkPainter extends CustomPainter {
  _MarkPainter(
    this.focus, {
    this.cells = const [],
    this.color,
    this.surface,
    this.extra,
  }) : super(repaint: focus);

  final ChartCellFocus focus;
  final List<Rect> cells;
  final Color? color, surface;
  final void Function(Canvas canvas, int cell)? extra;

  @override
  void paint(Canvas canvas, Size size) {
    final at = focus.current;
    if (at == null) return;
    extra?.call(canvas, at);
    if (color == null) return;
    final cell = cells[at];
    if (cell.isEmpty) return;
    final line = Paint()..style = PaintingStyle.stroke;
    // O fio na cor do fundo separa o contorno de uma célula violeta.
    canvas
      ..drawRRect(
        CntRadius.tags.toRRect(cell).deflate(CntStroke.hairline / 2),
        line
          ..strokeWidth = CntStroke.hairline
          ..color = surface!,
      )
      ..drawRRect(
        CntRadius.tags.toRRect(cell).inflate(CntStroke.focus / 2),
        line
          ..strokeWidth = CntStroke.focus
          ..color = color!,
      );
  }

  // As funções de pintura mudam a cada reconstrução.
  @override
  bool shouldRepaint(_MarkPainter old) => true;
}

/// Ao lado da célula, no lado com mais espaço, sem cobri-la quando couber.
class _BesideCell extends SingleChildLayoutDelegate {
  const _BesideCell(this.cell);
  final Rect cell;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints box) => BoxConstraints(
    minWidth: math.min(CntChartTheme.tooltipMin, box.maxWidth),
    maxWidth: math.min(CntChartTheme.tooltipMax, box.maxWidth),
  );

  @override
  Offset getPositionForChild(Size size, Size child) {
    const gap = CntSpace.x2;
    final right = size.width - cell.right, left = cell.left;
    final double x, y;
    if (math.max(left, right) >= child.width + gap) {
      x = right >= left ? cell.right + gap : cell.left - gap - child.width;
      y = cell.center.dy - child.height / 2;
    } else {
      // Célula larga: acima ou abaixo dela, mesmo saindo do desenho.
      x = cell.center.dx - child.width / 2;
      final above = cell.top - gap - child.height;
      return Offset(
        x.clamp(0, math.max(0, size.width - child.width)),
        above >= 0 ? above : cell.bottom + gap,
      );
    }
    return Offset(
      x,
      y.clamp(0, math.max(0, size.height - child.height)).toDouble(),
    );
  }

  @override
  bool shouldRelayout(_BesideCell old) => old.cell != cell;
}

class _ChartTableView extends StatelessWidget {
  const _ChartTableView(this.table, {required this.height});
  final ChartTable table;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    Widget cells(List<String> texts, {required bool header}) => Row(
      children: [
        for (final (i, text) in texts.indexed)
          Expanded(
            flex: i == 0 ? 3 : 2,
            child: Text.rich(
              maskedSpan(
                text,
                header
                    ? CntTableHeader.style(context)
                    : i == 0
                    ? t.label
                    : t.bodyStrong,
              ),
              textAlign: i == 0 ? TextAlign.start : TextAlign.end,
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final needed = (table.columns.length * 2 + 1) * 52 * scale;
        return SizedBox(
          height: math.max(height, _tableMinHeight),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: math.max(box.maxWidth, needed),
              child: Column(
                children: [
                  CntTableHeader(
                    inset: CntSpace.x1,
                    child: cells(table.columns, header: true),
                  ),
                  Expanded(
                    child: ListView.builder(
                      primary: false,
                      padding: EdgeInsets.zero,
                      itemCount: table.rows.length,
                      itemBuilder: (context, i) {
                        final row = table.rows[i];
                        return Semantics(
                          label: [
                            row.first,
                            for (var j = 1; j < row.length; j++)
                              '${table.columns[j]} '
                                  '${row[j].contains('•') ? maskedValueLabel : row[j]}',
                          ].join(', '),
                          excludeSemantics: true,
                          child: CntDataRow(
                            dense: true,
                            inset: CntSpace.x1,
                            child: cells(row, header: false),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Leitura em duas linhas: de que é o valor e o valor. A altura não muda entre
/// o repouso e o foco.
class ChartCellReading extends StatelessWidget {
  const ChartCellReading({
    super.key,
    required this.name,
    required this.value,
    this.detail,
  });

  final String name;
  final List<Widget> value;

  /// Ao lado do valor. Com texto grande, desce para uma linha própria, que fica
  /// reservada mesmo vazia.
  final List<Widget>? detail;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final line =
        MediaQuery.textScalerOf(context).scale(t.kpiSm.fontSize!) *
        t.kpiSm.height!;
    final below =
        detail != null && MediaQuery.textScalerOf(context).scale(12) > 15;
    // Encolhe por inteiro: as partes mantêm a proporção.
    Widget row(List<Widget> parts) => SizedBox(
      height: line,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(spacing: CntSpace.x2, children: parts),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.caption.copyWith(color: context.cnt.textSecondary),
        ),
        const SizedBox(height: CntSpace.x1),
        row([...value, if (!below) ...?detail]),
        if (below) row(detail!),
      ],
    );
  }
}

/// Escreve no canvas com a escala de texto da tela.
class ChartInk {
  ChartInk(BuildContext context)
    : scaler = MediaQuery.textScalerOf(context),
      _direction = Directionality.of(context);

  final TextScaler scaler;
  final TextDirection _direction;

  TextPainter _layout(
    InlineSpan text,
    double width,
    int maxLines,
    TextAlign align,
  ) => TextPainter(
    text: text,
    textDirection: _direction,
    textScaler: scaler,
    textAlign: align,
    maxLines: maxLines,
    ellipsis: '…',
  )..layout(maxWidth: math.max(0, width));

  Size measure(InlineSpan text) {
    final painter = _layout(text, double.infinity, 1, TextAlign.start);
    final size = painter.size;
    painter.dispose();
    return size;
  }

  /// Nome, cortado com reticências quando não cabe.
  void label(
    Canvas canvas,
    InlineSpan text,
    Rect box, {
    Alignment at = Alignment.centerLeft,
    int maxLines = 1,
  }) {
    final painter = _layout(text, box.width, maxLines, switch (at.x) {
      < 0 => TextAlign.left,
      > 0 => TextAlign.right,
      _ => TextAlign.center,
    });
    painter
      ..paint(canvas, at.inscribe(painter.size, box).topLeft)
      ..dispose();
  }

  /// Número, que encolhe quando não cabe: cortado, enganaria.
  void number(
    Canvas canvas,
    InlineSpan text,
    Rect box, {
    Alignment at = Alignment.center,
  }) {
    final painter = _layout(text, double.infinity, 1, TextAlign.left);
    final fit = math.min(
      1.0,
      math.min(box.width / painter.width, box.height / painter.height),
    );
    if (fit > 0) {
      final place = at.inscribe(painter.size * fit, box);
      canvas
        ..save()
        ..translate(place.left, place.top)
        ..scale(fit);
      painter.paint(canvas, Offset.zero);
      canvas.restore();
    }
    painter.dispose();
  }

  @override
  bool operator ==(Object other) =>
      other is ChartInk &&
      other.scaler == scaler &&
      other._direction == _direction;

  @override
  int get hashCode => Object.hash(scaler, _direction);
}

/// Pintura que só se repete quando muda um dos dados de que depende.
class ChartCellPainter extends CustomPainter {
  const ChartCellPainter(this.draw, this.inputs);
  final void Function(Canvas canvas) draw;
  final List<Object?> inputs;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas);

  @override
  bool shouldRepaint(ChartCellPainter old) => !listEquals(old.inputs, inputs);
}

/// Altura mínima da tabela de dados dos gráficos em célula.
const _tableMinHeight = 260.0;

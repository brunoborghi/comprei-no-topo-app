import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_treemap_layout.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

@immutable
class CntTreemapItem {
  const CntTreemapItem({
    required this.label,
    required this.assetClass,
    required this.value,
    this.change,
  });

  /// Código ou nome curto. Não se repete dentro da classe.
  final String label;

  /// Nome da classe, que também dá a cor.
  final String assetClass;

  /// Saldo em reais. Zero ou menos fica fora do mapa.
  final double value;

  /// Variação do período, em porcento.
  final double? change;

  @override
  bool operator ==(Object other) =>
      other is CntTreemapItem &&
      other.label == label &&
      other.assetClass == assetClass &&
      other.value == value &&
      other.change == change;

  @override
  int get hashCode => Object.hash(label, assetClass, value, change);
}

enum CntTreemapMode { change, assetClass }

/// O que pesa na carteira e como cada posição foi no período. A área é o peso.
///
/// Com [masked], as áreas e os percentuais continuam e os saldos somem.
///
/// Ao montar, o mapa se revela da esquerda para a direita, uma vez. Crescer
/// mudaria a área, que é o dado.
class CntTreemap extends StatefulWidget {
  const CntTreemap({
    super.key,
    required this.items,
    this.title = 'Mapa de posições',
    this.period = 'hoje',
    this.changeRange = 3,
    this.initialMode = CntTreemapMode.change,
    this.height,
    this.masked = false,
    this.loading = false,
    this.freshness,
    this.onOpen,
    this.openLabel = 'Abrir Raio-X',
  });

  final List<CntTreemapItem> items;
  final String title;

  /// De quando é a variação: "hoje", "no mês", "em 12 meses".
  final String period;

  /// Variação, em porcento, em que a cor chega à ponta da escala. Um dia pede
  /// menos que doze meses.
  final double changeRange;
  final CntTreemapMode initialMode;

  /// Padrão: 280 no celular e a da largura no resto.
  final double? height;
  final bool masked, loading;

  /// Um `CntFreshness`, no rodapé.
  final Widget? freshness;

  /// No celular, o toque abre antes uma folha com o detalhe.
  final ValueChanged<CntTreemapItem>? onOpen;
  final String openLabel;

  /// Cor da célula de uma classe e a tinta sobre ela. Quando nenhuma das duas
  /// tintas alcança 4,5:1, a cor recebe a menor parte do texto que resolve.
  @visibleForTesting
  static ({Color fill, Color ink}) classFill(CntChartTheme theme, Color color) {
    for (var part = 0.0; ; part += .02) {
      final fill = Color.lerp(color, theme.ink, part)!;
      final ink = theme.inkOn(fill);
      final a = ink.computeLuminance() + .05;
      final b = fill.computeLuminance() + .05;
      if (part > .5 || (a > b ? a / b : b / a) >= 4.5) {
        return (fill: fill, ink: ink);
      }
    }
  }

  @override
  State<CntTreemap> createState() => _CntTreemapState();
}

class _CntTreemapState extends State<CntTreemap> {
  static const _phoneHeight = 280.0;
  static const _minTile = 24.0;
  static const _textWidth = 56.0, _textHeight = 36.0;
  static const _others = 'Outros';

  late CntTreemapMode _mode = widget.initialMode;

  // A disposição só é refeita quando mudam as posições ou o tamanho.
  TreemapLayout? _layout;
  Size? _size;
  double? _label;
  List<Rect> _cells = const [];
  double _total = 0;

  @override
  void didUpdateWidget(CntTreemap old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.items, widget.items)) _layout = null;
  }

  TreemapLayout _place(Size size, double label) {
    if (_layout case final known? when size == _size && label == _label) {
      return known;
    }
    final layout = treemapLayout(
      [
        for (final item in widget.items)
          (id: item.label, group: item.assetClass, value: item.value),
      ],
      size,
      tileGap: CntChartTheme.stackGap,
      groupGap: CntSpace.x1_5,
      minTile: _minTile,
      labelHeight: label,
      labelWidth: _textWidth,
    );
    _size = size;
    _label = label;
    _cells = [for (final tile in layout.tiles) tile.rect];
    _total = layout.groups.fold(0, (sum, group) => sum + group.value);
    return _layout = layout;
  }

  String _name(TreemapTile tile) => tile.members.length == 1
      ? widget.items[tile.members.first].label
      : _others;

  /// "Outros" não tem variação própria: somar porcentagens enganaria.
  double? _change(TreemapTile tile) {
    if (tile.members.length > 1) return null;
    final change = widget.items[tile.members.first].change;
    return change != null && change.isFinite ? change : null;
  }

  String _weight(double value) =>
      CntFormat.percent(value / _total * 100, decimals: 1);

  static String _percent(double value) =>
      CntFormat.percent(value, decimals: 1, showPlusSign: true);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
      final width = box.maxWidth;
      if (width < 1) return const SizedBox.shrink();
      final phone = MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;
      final height =
          widget.height ??
          (phone ? _phoneHeight : CntChartTheme.heightFor(width, scale));
      if (widget.loading) {
        return CntAreaSkeleton.custom(
          label: 'Carregando ${widget.title}',
          child: CntShapedSkeleton.grid(columns: 4, rows: 3, height: height),
        );
      }
      final style = context.cntText.overline;
      final layout = _place(
        Size(width, height),
        scale * style.fontSize! * style.height! + CntSpace.x1,
      );
      if (layout.tiles.isEmpty) return cntChartEmpty(context, height);
      return CntEntrance(
        builder: (context, progress) => _board(
          context,
          layout,
          Size(width, height),
          scale,
          phone,
          progress,
        ),
      );
    },
  );

  Widget _board(
    BuildContext context,
    TreemapLayout layout,
    Size size,
    double scale,
    bool phone,
    Animation<double> progress,
  ) {
    final c = context.cnt, t = context.cntText;
    final theme = context.cntChart, ink = ChartInk(context);
    final tiles = layout.tiles;
    final byChange = _mode == CntTreemapMode.change;
    final strong = scale * t.bodyStrong.fontSize! * t.bodyStrong.height!;
    final small = scale * t.caption.fontSize! * t.caption.height!;

    // Nulo, a célula não tem texto.
    final texts = [
      for (final tile in tiles) _text(tile, ink, t, strong, small, scale),
    ];
    // Sem texto, a queda não pode ficar só na cor.
    bool silentFall(int i) =>
        byChange && texts[i] == null && (_change(tiles[i]) ?? 0) < 0;
    final falls = [for (var i = 0; i < tiles.length; i++) silentFall(i)]
        .contains(true);
    final top =
        [
          for (var i = 0; i < tiles.length; i++)
            if (tiles[i].members.length == 1) i,
        ].fold<int?>(
          null,
          (best, i) =>
              best == null || tiles[i].value > tiles[best].value ? i : best,
        );

    return ChartCellBoard(
      summary: _summary(layout, top),
      cells: _cells,
      idOf: (i) => (tiles[i].group, _name(tiles[i])),
      canvas: size,
      entry: progress,
      first: top ?? 0,
      describe: (i) => _describe(tiles[i]),
      onTap: phone || widget.onOpen != null || _folds(tiles)
          ? (i) => _open(context, tiles[i], phone)
          : null,
      tapHint: phone ? 'Ver detalhe' : widget.openLabel,
      reading: (context, i) =>
          _reading(context, tiles[i ?? top ?? 0], resting: i == null),
      tooltip: (context, i) => _tooltip(context, tiles[i]),
      controls: CntSegmentedTabs<CntTreemapMode>(
        items: const [
          (id: CntTreemapMode.change, label: 'Variação'),
          (id: CntTreemapMode.assetClass, label: 'Classe'),
        ],
        selected: _mode,
        onChanged: (mode) => setState(() => _mode = mode),
      ),
      legend: byChange
          ? Wrap(
              spacing: CntSpace.x4,
              runSpacing: CntSpace.x1,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CntLegendScale(
                  colors: c.gainLoss,
                  low:
                      '${CntFormat.percent(-widget.changeRange, decimals: 0)} '
                      'ou menos',
                  high:
                      '+${CntFormat.percent(widget.changeRange, decimals: 0)} '
                      'ou mais',
                ),
                if (falls)
                  CntLegend(
                    items: [
                      CntLegendItem(
                        label: 'Queda, sem número',
                        color: c.negative,
                        mark: CntLegendMark.square,
                        hatched: true,
                      ),
                    ],
                  ),
              ],
            )
          : CntLegend(
              items: [
                for (final group in layout.groups)
                  CntLegendItem(
                    label: group.name,
                    color: c.assetClassColor(group.name),
                    percent: _weight(group.value),
                  ),
              ],
            ),
      table: () => (
        columns: ['Posição', 'Classe', 'Saldo', 'Peso', 'Variação'],
        rows: [
          for (final tile in tiles)
            for (final i in tile.members)
              [
                widget.items[i].label,
                tile.group,
                widget.masked
                    ? CntChartFrame.maskedAmount
                    : CntFormat.brl(widget.items[i].value),
                _weight(widget.items[i].value),
                switch (widget.items[i].change) {
                  final change? when change.isFinite => _percent(change),
                  _ => CntFormat.missing,
                },
              ],
        ],
      ),
      freshness: widget.freshness,
      painter: ChartCellPainter((canvas) {
        final inks = [for (final step in c.gainLoss) theme.inkOn(step)];
        final classes = {
          for (final group in layout.groups)
            group.name: CntTreemap.classFill(
              theme,
              c.assetClassColor(group.name),
            ),
        };
        for (final group in layout.groups) {
          if (!group.labeled) continue;
          ink.label(
            canvas,
            TextSpan(
              text: group.name,
              style: t.overline.copyWith(color: c.textSecondary),
            ),
            Rect.fromLTWH(
              group.rect.left,
              group.rect.top,
              group.rect.width,
              small,
            ),
          );
        }
        for (final (i, tile) in tiles.indexed) {
          final change = _change(tile);
          Color fill, tint;
          if (!byChange) {
            (:fill, ink: tint) = classes[tile.group]!;
          } else if (change == null) {
            fill = c.elevated;
            tint = c.textSecondary;
          } else {
            final step = divergingStep(
              change,
              widget.changeRange,
              c.gainLoss.length,
            );
            fill = c.gainLoss[step];
            tint = inks[step];
          }
          final shape = CntRadius.tags.toRRect(tile.rect);
          canvas.drawRRect(shape, Paint()..color = fill);
          final text = texts[i];
          if (text == null) {
            if (silentFall(i)) {
              paintAreaPattern(canvas, shape, CntAreaPattern.diagonal, tint);
            } else if (!byChange && c.highContrast) {
              paintAreaPattern(
                canvas,
                shape,
                CntChartTheme.classPattern[tile.group] ?? CntAreaPattern.solid,
                tint,
              );
            }
            continue;
          }
          final inner = tile.rect.deflate(CntSpace.x1_5);
          ink.label(
            canvas,
            TextSpan(
              text: _name(tile),
              style: t.bodyStrong.copyWith(color: tint),
            ),
            Rect.fromLTWH(inner.left, inner.top, inner.width, strong),
          );
          ink.number(
            canvas,
            TextSpan(
              text: text.detail,
              style: t.caption.copyWith(color: tint),
            ),
            text.stacked
                ? Rect.fromLTWH(
                    inner.left,
                    inner.top + strong,
                    inner.width,
                    small,
                  )
                : Rect.fromLTWH(inner.left, inner.top, inner.width, strong),
            at: text.stacked ? Alignment.centerLeft : Alignment.centerRight,
          );
        }
      }, [layout, widget.items, _mode, widget.changeRange, ink, c]),
    );
  }

  static bool _folds(List<TreemapTile> tiles) =>
      tiles.any((tile) => tile.members.length > 1);

  /// O segundo texto da célula, embaixo do código ou ao lado dele. Nulo quando
  /// os dois não cabem: o código sozinho esconderia a variação.
  ({String detail, bool stacked})? _text(
    TreemapTile tile,
    ChartInk ink,
    CntTextStyles t,
    double strong,
    double small,
    double scale,
  ) {
    final rect = tile.rect;
    if (rect.width < _textWidth * scale || rect.height < _textHeight) {
      return null;
    }
    const margin = CntSpace.x1_5 * 2;
    final change = _change(tile);
    final detail = tile.members.length > 1
        ? CntFormat.plural(tile.members.length, 'posição', 'posições')
        : change == null
        ? CntFormat.missing
        : _percent(change);
    if (rect.height >= strong + small + margin) {
      return (detail: detail, stacked: true);
    }
    if (rect.height < strong + margin) return null;
    final needed =
        ink.measure(TextSpan(text: _name(tile), style: t.bodyStrong)).width +
        ink.measure(TextSpan(text: detail, style: t.caption)).width +
        CntSpace.x2;
    return needed <= rect.width - margin
        ? (detail: detail, stacked: false)
        : null;
  }

  Widget _reading(
    BuildContext context,
    TreemapTile tile, {
    required bool resting,
  }) {
    final t = context.cntText;
    final change = _change(tile);
    final share = '${_weight(tile.value)} da carteira';
    return ChartCellReading(
      name: resting
          ? 'Maior posição · ${_name(tile)}'
          : '${_name(tile)} · ${tile.group}',
      value: [
        if (widget.masked)
          Text(share, style: t.kpiSm)
        else
          CntAmount(tile.value, size: CntAmountSize.kpiSm, masked: false),
      ],
      detail: [
        if (!widget.masked) Text(share, style: t.label),
        if (change != null)
          CntDelta(change, decimals: 1, period: widget.period),
      ],
    );
  }

  Widget _tooltip(BuildContext context, TreemapTile tile) {
    final t = context.cntText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x1_5,
      children: [
        Text(
          '${_name(tile)} · ${tile.group}',
          style: t.caption.copyWith(color: context.cnt.textSecondary),
        ),
        ..._lines(context, tile),
        // As maiores de "Outros". A lista toda está no detalhe e na tabela.
        if (tile.members.length > 1)
          for (final i in tile.members.take(3))
            _line(
              context,
              widget.items[i].label,
              Text(_weight(widget.items[i].value), style: t.bodyStrong),
            ),
      ],
    );
  }

  List<Widget> _lines(BuildContext context, TreemapTile tile) {
    final t = context.cntText;
    final change = _change(tile);
    return [
      if (!widget.masked)
        _line(
          context,
          'Saldo',
          Text(CntFormat.brl(tile.value), style: t.bodyStrong),
        ),
      _line(context, 'Peso', Text(_weight(tile.value), style: t.bodyStrong)),
      if (tile.members.length == 1)
        _line(
          context,
          'Variação ${widget.period}',
          change == null
              ? Text(
                  CntFormat.missing,
                  semanticsLabel: 'sem dado',
                  style: t.bodyStrong,
                )
              : CntDelta(change, decimals: 1),
        ),
    ];
  }

  Widget _line(BuildContext context, String name, Widget value) => Row(
    spacing: CntSpace.x3,
    children: [
      Expanded(
        child: Text(
          name,
          style: context.cntText.caption.copyWith(
            color: context.cnt.textSecondary,
          ),
        ),
      ),
      value,
    ],
  );

  /// "Outros" sempre abre a lista. Uma posição vai direto para o Raio-X, menos
  /// no celular, onde não há tooltip antes do toque.
  void _open(BuildContext context, TreemapTile tile, bool phone) {
    final single = tile.members.length == 1;
    final open = widget.onOpen;
    if (single && !phone) {
      open?.call(widget.items[tile.members.first]);
      return;
    }
    final t = context.cntText;
    showCntRightDrawer<void>(
      context: context,
      title: single ? _name(tile) : '$_others em ${tile.group}',
      subtitle: single
          ? tile.group
          : CntFormat.plural(tile.members.length, 'posição', 'posições'),
      body: Builder(
        builder: (sheet) {
          void go(int i) {
            Navigator.of(sheet).pop();
            open!(widget.items[i]);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x3,
            children: [
              ..._lines(sheet, tile),
              if (single && open != null)
                CntButton(
                  label: widget.openLabel,
                  onPressed: () => go(tile.members.first),
                )
              else if (!single)
                for (final i in tile.members)
                  CntDataRow(
                    dense: true,
                    onTap: open == null ? null : () => go(i),
                    child: _line(
                      sheet,
                      widget.items[i].label,
                      Text(
                        [
                          _weight(widget.items[i].value),
                          if (widget.items[i].change case final change?
                              when change.isFinite)
                            _percent(change),
                        ].join(' · '),
                        style: t.bodyStrong,
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  String _describe(TreemapTile tile) {
    final change = _change(tile);
    return [
      _name(tile),
      tile.group,
      widget.masked ? maskedValueLabel : CntFormat.brl(tile.value),
      '${_weight(tile.value)} da carteira',
      if (tile.members.length > 1)
        CntFormat.plural(tile.members.length, 'posição', 'posições')
      else if (change != null)
        '${_percent(change)} ${widget.period}',
    ].join(', ');
  }

  String _summary(TreemapLayout layout, int? top) {
    final count = layout.tiles.fold(0, (sum, t) => sum + t.members.length);
    final first = layout.groups.first;
    return [
      '${widget.title}: ${CntFormat.plural(count, 'posição', 'posições')} em '
          '${CntFormat.plural(layout.groups.length, 'classe', 'classes')}',
      '${first.name} pesa ${_weight(first.value)}',
      if (top != null)
        'Maior posição: ${_name(layout.tiles[top])}, '
            '${_weight(layout.tiles[top].value)}',
    ].map((part) => '$part.').join(' ');
  }
}

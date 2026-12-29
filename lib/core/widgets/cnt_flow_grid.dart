import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:material_ui/material_ui.dart';

/// Blocos em tantas colunas quantas couberem na área, na ordem de leitura e com
/// a mesma altura em cada linha. Mede a área, e não a janela: acerta com a barra
/// recolhida ou um painel aberto.
///
/// Mudar de coluna não remonta os filhos. Se a lista pode mudar de ordem ou de
/// tamanho, dê uma chave a cada um.
class CntFlowGrid extends StatefulWidget {
  const CntFlowGrid({
    super.key,
    required this.children,
    required this.minItemWidth,
    this.maxColumns,
    this.gap = CntSpace.x6,
    this.rowGap,
    this.fillLastRow = false,
  }) : assert(minItemWidth > 0),
       assert(maxColumns == null || maxColumns > 0);

  final List<Widget> children;

  /// Largura em que o item ainda se lê bem. Cresce com o tamanho do texto.
  final double minItemWidth;
  final int? maxColumns;

  /// Calha entre colunas, de `CntSpace`.
  final double gap;

  /// Entre linhas. Padrão: o espaço entre seções.
  final double? rowGap;

  /// O que sobra na última linha divide a largura toda, em vez de manter a
  /// coluna. Para gráficos, que não devem parar no meio da área.
  final bool fillLastRow;

  /// Quantas colunas de [minItemWidth] cabem em [width]. Ao menos uma.
  static int columnsFor(
    double width, {
    required double minItemWidth,
    double gap = CntSpace.x6,
    int? maxColumns,
  }) {
    final fit = math.max(1, ((width + gap) / (minItemWidth + gap)).floor());
    return maxColumns == null ? fit : math.min(fit, maxColumns);
  }

  @override
  State<CntFlowGrid> createState() => _CntFlowGridState();
}

class _CntFlowGridState extends State<CntFlowGrid> {
  /// Uma chave global por filho: ele muda de linha sem perder o estado.
  final _slots = <Object, GlobalKey>{};
  var _ids = const <Object>[];

  void _sync() {
    _ids = [for (final (i, child) in widget.children.indexed) child.key ?? i];
    assert(_ids.toSet().length == _ids.length, 'Chave repetida na grade');
    final live = _ids.toSet();
    _slots.removeWhere((id, _) => !live.contains(id));
    for (final id in live) {
      _slots.putIfAbsent(id, GlobalKey.new);
    }
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(CntFlowGrid old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  Widget build(BuildContext context) {
    final children = widget.children, count = children.length;
    if (count == 0) return const SizedBox.shrink();
    final least = MediaQuery.textScalerOf(context).scale(widget.minItemWidth);
    final rowGap = widget.rowGap ?? context.cntDensity.sectionGap;
    return LayoutBuilder(
      builder: (context, box) {
        final columns = math.min(
          count,
          CntFlowGrid.columnsFor(
            box.maxWidth,
            minItemWidth: least,
            gap: widget.gap,
            maxColumns: widget.maxColumns,
          ),
        );
        Widget cell(int i) => i < count
            ? KeyedSubtree(key: _slots[_ids[i]], child: children[i])
            : const SizedBox.shrink();
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: rowGap,
          children: [
            for (var start = 0; start < count; start += columns)
              CntEqualHeightRow(
                gap: widget.gap,
                children: [
                  for (
                    var i = start;
                    i <
                        (widget.fillLastRow
                            ? math.min(start + columns, count)
                            : start + columns);
                    i++
                  )
                    cell(i),
                ],
              ),
          ],
        );
      },
    );
  }
}

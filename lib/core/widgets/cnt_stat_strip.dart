import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:material_ui/material_ui.dart';

/// Faixa de indicadores na ordem da pessoa. O valor principal da tela não entra
/// em [items].
class CntArrangedStrip extends StatelessWidget {
  const CntArrangedStrip({
    super.key,
    required this.surface,
    required this.items,
    this.maxItemWidth,
  });

  final CntArrangeSurface surface;

  /// `CntMetric` no tom padrão, por id.
  final Map<String, Widget> items;
  final double? maxItemWidth;

  @override
  Widget build(BuildContext context) => CntArrangeCells(
    surface: surface,
    cells: items,
    resting: (order) => CntStatStrip(
      maxItemWidth: maxItemWidth,
      children: [for (final id in order) items[id]!],
    ),
    arranging: (cells) =>
        CntLayoutForm.forWidth(MediaQuery.sizeOf(context).width) ==
            CntLayoutForm.phone
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x2,
            children: cells,
          )
        : CntFlowGrid(
            minItemWidth: CntStatStrip.itemMin,
            gap: CntSpace.x2,
            rowGap: CntSpace.x2,
            children: cells,
          ),
  );
}

/// Faixa de indicadores separados por divisores, sem card próprio. Quando não
/// cabe numa linha, vira duas colunas e depois uma.
class CntStatStrip extends StatelessWidget {
  const CntStatStrip({
    super.key,
    required this.children,
    this.minItemWidth = itemMin,
    this.maxItemWidth,
  });

  static const itemMin = 160.0;

  /// O limite por item que as telas usam. É o mesmo da coluna lateral.
  static const itemMax = CntPageScaffold.asideMax;

  /// `CntMetric` no tom padrão.
  final List<Widget> children;

  /// Cresce com o tamanho do texto.
  final double minItemWidth;

  /// Limite por item em área larga: os itens param nele e ficam à esquerda, em
  /// vez de se espalhar. Cresce com o tamanho do texto. Com o limite, a faixa
  /// também usa três ou mais colunas antes de cair para duas.
  final double? maxItemWidth;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final c = context.cnt;
    final scaler = MediaQuery.textScalerOf(context);
    final least = scaler.scale(minItemWidth);
    final most = maxItemWidth == null ? null : scaler.scale(maxItemWidth!);
    final line = BorderSide(color: c.borderFaint);
    return LayoutBuilder(
      builder: (context, box) {
        final count = children.length;
        final columns = box.maxWidth >= least * count
            ? count
            : most != null
            ? cntEvenColumns(count, box.maxWidth ~/ least)
            : box.maxWidth >= least * 2
            ? 2
            : 1;
        Widget item(int index) {
          final first = index % columns == 0;
          final last = (index + 1) % columns == 0;
          final lastRow = index ~/ columns == (count - 1) ~/ columns;
          // Em uma coluna, o texto acompanha a margem de quem está em volta.
          final edge = columns == 1 ? 0.0 : CntSpace.x5;
          // Com três ou mais, todas têm a mesma área útil. Senão, só as do meio
          // reservam duas linhas de rótulo e o valor delas desce.
          final slack = columns > 2 ? edge : 0.0;
          final stacked = columns < count;
          return Container(
            padding: c.highContrast
                ? const EdgeInsets.all(CntSpace.x3)
                : EdgeInsets.fromLTRB(
                    first ? 0 : edge,
                    stacked && index >= columns ? CntSpace.x3 : 0,
                    last
                        ? slack
                        : first
                        ? edge + slack
                        : edge,
                    stacked && !lastRow ? CntSpace.x3 : 0,
                  ),
            decoration: BoxDecoration(
              border: c.highContrast
                  ? Border.all(color: c.borderStrong)
                  : Border(
                      left: first ? BorderSide.none : line,
                      top: index < columns ? BorderSide.none : line,
                    ),
            ),
            child: children[index],
          );
        }

        final strip = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var start = 0; start < count; start += columns)
              CntEqualHeightRow(
                gap: 0,
                children: [
                  for (var i = start; i < start + columns; i++)
                    i < count ? item(i) : const SizedBox.shrink(),
                ],
              ),
          ],
        );
        if (most == null) return strip;
        return Align(
          alignment: Alignment.topLeft,
          heightFactor: 1,
          child: SizedBox(
            width: math.min(box.maxWidth, most * columns),
            child: strip,
          ),
        );
      },
    );
  }
}

/// Colunas para [count] itens quando cabem [fit]: o menor número que mantém a
/// mesma quantidade de linhas, para a última não ficar quase vazia.
int cntEvenColumns(int count, int fit) =>
    (count / (count / fit.clamp(1, count)).ceil()).ceil();

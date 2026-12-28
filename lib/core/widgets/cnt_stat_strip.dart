import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:material_ui/material_ui.dart';

/// Faixa de indicadores separados por divisores, sem card próprio. Quando não
/// cabe numa linha, vira duas colunas e depois uma.
class CntStatStrip extends StatelessWidget {
  const CntStatStrip({
    super.key,
    required this.children,
    this.minItemWidth = 160,
  });

  /// `CntMetric` no tom padrão.
  final List<Widget> children;

  /// Cresce com o tamanho do texto.
  final double minItemWidth;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final c = context.cnt;
    final least = MediaQuery.textScalerOf(context).scale(minItemWidth);
    final line = BorderSide(color: c.borderFaint);
    return LayoutBuilder(
      builder: (context, box) {
        final count = children.length;
        final columns = box.maxWidth >= least * count
            ? count
            : box.maxWidth >= least * 2
            ? 2
            : 1;
        Widget item(int index) {
          final first = index % columns == 0;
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
                    index % columns == columns - 1
                        ? slack
                        : first
                        ? edge + slack
                        : edge,
                    stacked && index ~/ columns < (count - 1) ~/ columns
                        ? CntSpace.x3
                        : 0,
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

        return Column(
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
      },
    );
  }
}

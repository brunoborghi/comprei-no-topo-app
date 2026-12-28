import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:material_ui/material_ui.dart';

/// Indicadores de mercado em telhas da mesma altura. Valor nulo ainda está
/// carregando.
class AssetMetricTiles extends StatelessWidget {
  const AssetMetricTiles(this.metrics, {super.key});

  final Map<String, String?> metrics;

  static const _minWidth = 136.0, _gap = CntSpace.x3;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      for (final MapEntry(:key, :value) in metrics.entries)
        CntKpiCard(
          tone: CntCardTone.inset,
          label: key,
          value: value == null ? null : Text(value),
        ),
    ];
    final least = MediaQuery.textScalerOf(context).scale(_minWidth);
    return LayoutBuilder(
      builder: (context, box) {
        final fit = ((box.maxWidth + _gap) / (least + _gap)).floor().clamp(
          1,
          tiles.length,
        );
        final columns = (tiles.length / (tiles.length / fit).ceil()).ceil();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: [
            for (var start = 0; start < tiles.length; start += columns)
              CntEqualHeightRow(
                gap: _gap,
                children: [
                  for (var i = start; i < start + columns; i++)
                    i < tiles.length ? tiles[i] : const SizedBox.shrink(),
                ],
              ),
          ],
        );
      },
    );
  }
}

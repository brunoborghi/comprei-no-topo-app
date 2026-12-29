import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_month_dots.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:material_ui/material_ui.dart';

/// Doze barras mensais, com a maior no acento, ou a última quando há [endsAt].
/// Mostra a forma do ano, sem eixo nem valor: os valores vão em [label], que não
/// os traz quando estão ocultos.
class CntMiniBars extends StatelessWidget {
  const CntMiniBars({
    super.key,
    required this.values,
    required this.label,
    this.endsAt,
  });

  /// De janeiro a dezembro, ou até [endsAt]. Nulo é mês sem dado.
  final List<double?> values;
  final String label;

  /// O mês da última barra, de 1 a 12, que leva o acento no lugar da maior. Para
  /// os últimos doze meses.
  final int? endsAt;

  static const height = 96.0;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    // Opaca, para a marca d'água do palco não aparecer através da barra.
    final quiet = Color.alphaBlend(c.borderControl, c.card);
    final top = values.fold(0.0, (most, v) => math.max(most, v ?? 0));
    bool strong(int i) =>
        endsAt == null ? top > 0 && values[i] == top : i == values.length - 1;
    final first = endsAt == null ? 0 : endsAt! - values.length;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: CntEntrance(
          builder: (_, progress) => ClipRect(
            clipper: RevealClipper(progress),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, value) in values.indexed)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CntSpace.x0_5,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: CntSpace.x2,
                        children: [
                          SizedBox(
                            height: value == null || top <= 0
                                ? 0
                                : math.max(CntSpace.x1, height * value / top),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: CntRadius.tags,
                                color: strong(i) ? c.primary : quiet,
                              ),
                            ),
                          ),
                          MonthInitial((first + i) % 12 + 1, strong: strong(i)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:material_ui/material_ui.dart';

/// The shaded rail groups time horizons. The larger, unboxed variant
/// switches the subject of the chart.
class CntChartTabs<T> extends StatelessWidget {
  const CntChartTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.heading = false,
  });

  final List<({T id, String label})> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool heading;

  @override
  Widget build(BuildContext context) => heading
      ? CntUnderlineTabs<T>.labels(
          items: items,
          selected: selected,
          onChanged: onChanged,
        )
      : CntSegmentedTabs<T>(
          items: items,
          selected: selected,
          onChanged: onChanged,
        );
}

/// Liga ou desliga uma série de comparação e mostra a marca que ela tem no
/// gráfico.
class CntChartReference extends StatelessWidget {
  const CntChartReference({
    super.key,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.value,
    this.dash,
  });

  final String label;
  final String? value;
  final Color color;

  /// O tracejado da série. Distingue as que têm a mesma cor.
  final List<int>? dash;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return CntPressable(
      selected: selected,
      haptic: CntHapticLevel.selection,
      bleed: const EdgeInsets.symmetric(horizontal: CntSpace.x0_5),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: CntSize.touch,
          minWidth: CntSize.touch,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: CntSpace.x1_5,
          vertical: CntSpace.x2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              size: CntLegendMarkPainter.sizeOf(CntLegendMark.line),
              painter: CntLegendMarkPainter(
                CntLegendItem(
                  label: label,
                  color: selected ? color : c.textSecondary,
                  mark: CntLegendMark.line,
                  dash: dash,
                ),
                hollow: !selected,
              ),
            ),
            const SizedBox(width: CntSpace.x1_5),
            Flexible(
              child: Text(
                label,
                style: t.labelStrong.copyWith(
                  color: selected ? c.textPrimary : c.textSecondary,
                ),
              ),
            ),
            if (selected && value != null) ...[
              const SizedBox(width: CntSpace.x1_5),
              Flexible(
                child: Text(
                  value!,
                  style: t.label.copyWith(fontFeatures: CntTheme.tabular),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

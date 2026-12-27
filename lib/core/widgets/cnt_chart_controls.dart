import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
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

class CntChartReference extends StatelessWidget {
  const CntChartReference({
    super.key,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.value,
  });

  final String label;
  final String? value;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return CntPressable(
      selected: selected,
      haptic: CntHapticLevel.selection,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? color : null,
                border: selected ? null : Border.all(color: c.textSecondary),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: t.labelSemiBold.copyWith(
                  color: selected ? c.textPrimary : c.textSecondary,
                ),
              ),
            ),
            if (selected && value != null) ...[
              const SizedBox(width: 5),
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

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// O único divisor: 1 px. [gap] é o espaço total que ele ocupa, com a linha no
/// meio.
class CntDivider extends StatelessWidget {
  const CntDivider({super.key, this.gap = 0, this.label})
    : _vertical = false,
      assert(
        gap == 0 ||
            gap == CntSpace.x4 ||
            gap == CntSpace.x6 ||
            gap == CntSpace.x8,
      );

  /// Entre colunas. Precisa de altura definida por quem usa.
  const CntDivider.vertical({super.key, this.gap = 0})
    : _vertical = true,
      label = null,
      assert(
        gap == 0 ||
            gap == CntSpace.x4 ||
            gap == CntSpace.x6 ||
            gap == CntSpace.x8,
      );

  final double gap;

  /// Nome do grupo que começa, no meio da linha.
  final String? label;
  final bool _vertical;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final color = c.highContrast ? c.borderStrong : c.borderFaint;
    if (_vertical) {
      return SizedBox(
        width: gap < CntStroke.hairline ? CntStroke.hairline : gap,
        child: Center(
          child: Container(width: CntStroke.hairline, color: color),
        ),
      );
    }
    final line = Container(height: CntStroke.hairline, color: color);
    if (label == null) {
      return Padding(
        padding: EdgeInsets.symmetric(
          vertical: gap == 0 ? 0 : (gap - CntStroke.hairline) / 2,
        ),
        child: line,
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: gap / 2),
      child: Row(
        spacing: CntSpace.x3,
        children: [
          Expanded(child: line),
          Flexible(
            flex: 4,
            child: Text(
              label!,
              style: context.cntText.overline,
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(child: line),
        ],
      ),
    );
  }
}

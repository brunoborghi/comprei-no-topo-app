import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder block used while the first response of a surface is pending.
class CntSkeleton extends StatelessWidget {
  const CntSkeleton({
    super.key,
    this.height = 16,
    this.width,
    this.radius = 8,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: c.elevated.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: c.borderSubtle),
      ),
    );
  }
}

/// First-load skeleton for lists and cards. Refresh keeps prior content.
class CntListSkeleton extends StatelessWidget {
  const CntListSkeleton({
    super.key,
    this.rows = 6,
    this.label = 'Carregando',
  });

  final int rows;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Column(
        key: const Key('cnt-list-skeleton'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            const CntSkeleton(height: 52),
          ],
        ],
      ),
    );
  }
}

/// Compact loading mark for an in-place refresh that already has data.
class CntRefreshMark extends StatelessWidget {
  const CntRefreshMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Atualizando',
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 4),
        child: CntSkeleton(height: 4, radius: 99),
      ),
    );
  }
}

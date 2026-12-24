import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder block used while the first response of a surface is pending.
class CntSkeleton extends StatelessWidget {
  const CntSkeleton({super.key, this.height = 16, this.width, this.radius = 0});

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

class CntLoadFailure extends StatelessWidget {
  const CntLoadFailure({
    super.key,
    required this.subject,
    required this.onRetry,
    this.stale = false,
  });
  final String subject;
  final VoidCallback onRetry;
  final bool stale;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          stale
              ? 'Falha ao atualizar $subject. Exibindo os últimos dados disponíveis.'
              : 'Não foi possível carregar $subject.',
          style: context.cntText.body,
        ),
        OutlinedButton(
          onPressed: onRetry,
          child: const Text('Tentar novamente'),
        ),
      ],
    ),
  );
}

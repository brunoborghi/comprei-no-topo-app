import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Acknowledgement of preference writes, independent of session and portfolio.
class AccountPreferenceStatus extends StatelessWidget {
  const AccountPreferenceStatus({super.key, required this.preferenceStatus});

  final String preferenceStatus;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final (icon, color, message) = switch (preferenceStatus) {
      'confirmed' => (
        LucideIcons.circleCheck,
        c.positive,
        'Preferências salvas na conta.',
      ),
      'saving' => (
        LucideIcons.cloudUpload,
        c.primary,
        'Salvando preferências na conta…',
      ),
      'failed' => (
        LucideIcons.triangleAlert,
        c.warning,
        'Não foi possível salvar as preferências na conta. Confira a conexão e tente novamente.',
      ),
      'local' => (
        LucideIcons.circleCheck,
        c.textSecondary,
        'Preferências salvas neste dispositivo.',
      ),
      _ => (
        LucideIcons.cloud,
        c.textSecondary,
        'Nenhuma gravação de preferências confirmada nesta sessão.',
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Icon(icon, size: 16, color: color),
          Expanded(
            child: Text(
              message,
              style: preferenceStatus == 'failed' ? t.body : t.label,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Acknowledgement of preference writes, independent of session and portfolio.
class AccountPreferenceStatus extends StatelessWidget {
  const AccountPreferenceStatus({super.key, required this.preferenceStatus});

  final String preferenceStatus;

  @override
  Widget build(BuildContext context) {
    final message = switch (preferenceStatus) {
      'confirmed' => 'Preferências salvas na conta.',
      'saving' => 'Salvando preferências na conta…',
      'failed' => 'Não foi possível salvar as preferências na conta. Confira a conexão e tente novamente.',
      'local' => 'Preferências salvas neste dispositivo.',
      _ => 'Nenhuma gravação de preferências confirmada nesta sessão.',
    };
    final text = Text(
      message,
      style: context.cntText.body.copyWith(color: context.cnt.textPrimary),
    );
    return Semantics(
      liveRegion: true,
      child: preferenceStatus == 'failed'
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  LucideIcons.triangleAlert,
                  size: 16,
                  color: context.cnt.warning,
                ),
                const SizedBox(width: 8),
                Expanded(child: text),
              ],
            )
          : text,
    );
  }
}

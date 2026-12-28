import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Acknowledgement of preference writes, independent of session and portfolio.
class AccountPreferenceStatus extends StatelessWidget {
  const AccountPreferenceStatus({super.key, required this.preferenceStatus});

  final String preferenceStatus;

  @override
  Widget build(BuildContext context) {
    if (preferenceStatus == 'failed') {
      return const CntNotice(
        type: CntNoticeType.warning,
        size: CntNoticeSize.sm,
        message: 'Não foi possível salvar as preferências na conta. Confira a conexão e tente de novo.',
      );
    }
    final (icon, tone, message) = switch (preferenceStatus) {
      'confirmed' => (
        CntIcons.success,
        CntTone.positive,
        'Preferências salvas na conta.',
      ),
      'saving' => (
        LucideIcons.cloudUpload,
        CntTone.brand,
        'Salvando preferências na conta…',
      ),
      'local' => (
        CntIcons.success,
        CntTone.neutral,
        'Preferências salvas neste dispositivo.',
      ),
      _ => (
        LucideIcons.cloud,
        CntTone.neutral,
        'Nenhuma gravação de preferências confirmada nesta sessão.',
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Row(
        spacing: CntSpace.x2,
        children: [
          CntIcon(icon, size: CntIconSize.sm, tone: tone),
          Expanded(child: Text(message, style: context.cntText.label)),
        ],
      ),
    );
  }
}

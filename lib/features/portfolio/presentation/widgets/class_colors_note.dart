import 'dart:async';

import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:material_ui/material_ui.dart';

/// Nota de versão: sete das oito cores de classe mudaram. Aparece uma vez por
/// aparelho e fica até fechar ou até a próxima abertura.
class ClassColorsNote extends StatelessWidget {
  const ClassColorsNote({super.key, required this.onClose});

  static const event = 'nota/cores-de-classe';

  /// Verdadeiro na primeira vez neste aparelho. Quem ainda não tem carteira
  /// também chama, e não vê a nota depois: não conheceu as cores antigas.
  static bool claim() {
    final preferences = ScreenFactory.devicePreferences();
    if (preferences == null || preferences.momentSeen(event)) return false;
    unawaited(preferences.markMomentSeen(event));
    return true;
  }

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => CntNotice(
    type: CntNoticeType.info,
    title: CntVoice.of(context).classColors,
    message:
        'Agora elas são mais fáceis de distinguir, também para quem tem '
        'daltonismo. A legenda de cada gráfico diz qual é a de cada classe.',
    onClose: onClose,
  );
}

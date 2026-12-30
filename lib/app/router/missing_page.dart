import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Shown when a saved or typed address matches no screen.
class MissingPage extends StatelessWidget {
  const MissingPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(CntSpace.x6),
          child: CntEmptyState(
            kind: CntEmptyKind.unavailable,
            size: CntStateSize.page,
            title: CntVoiceCopy.missingPage,
            message: 'O endereço pode ter mudado ou estar incompleto.',
            actionLabel: 'Ir para a Visão geral',
            onAction: () => context.go(AppDestination.visaoGeral.path),
          ),
        ),
      ),
    ),
  );
}

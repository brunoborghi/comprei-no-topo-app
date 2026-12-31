import 'package:comprei_no_topo_app/core/copy/platform_copy.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A tela de [destination] ou, se o administrador a desligou, o motivo. Quem
/// chega pelo endereço não vê uma falha, e a tela nem começa a carregar.
class DestinationGate extends StatelessWidget {
  const DestinationGate(this.destination, {super.key, required this.child});

  final AppDestination destination;
  final Widget child;

  @override
  Widget build(BuildContext context) => destination.enabledIn(context.settings)
      ? child
      : CntPageScaffold(
          status: CntPageStatus.empty,
          empty: CntEmptyState(
            kind: CntEmptyKind.unavailable,
            size: CntStateSize.page,
            title: PlatformCopy.sectionOff,
            message:
                '${destination.label} não está disponível agora. '
                'Seus dados continuam salvos.',
            actionLabel: 'Ir para a Visão geral',
            onAction: () => context.go(AppDestination.visaoGeral.path),
          ),
          body: const [],
        );
}

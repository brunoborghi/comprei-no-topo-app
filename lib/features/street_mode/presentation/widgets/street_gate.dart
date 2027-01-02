import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_startup_loader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_state_view.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/pages/street_lock_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum _Gate { open, waiting, locked }

/// O segundo portão, depois do de entrada. Fechado, [child] não é montado: não
/// há Navigator nem rota por baixo. A troca é na hora, sem transição.
class StreetGate extends StatelessWidget {
  const StreetGate({
    super.key,
    required this.onAllowLocation,
    required this.onSignOut,
    required this.onCreatePasskey,
    this.onOpenSettings,
    required this.child,
  });

  /// Abre a permissão de localização do sistema.
  final Future<void> Function() onAllowLocation;
  final VoidCallback onSignOut;

  /// Ver [StreetLockPage.onCreatePasskey] e [StreetLockPage.onOpenSettings].
  final Future<Result<void>> Function() onCreatePasskey;
  final Future<void> Function(StreetReason reason)? onOpenSettings;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<StreetCubit, StreetStateView, _Gate>(
        selector: (state) => switch (state.status) {
          final status when status.isOpen => _Gate.open,
          StreetStatus.unknown when !state.loadFailed => _Gate.waiting,
          _ => _Gate.locked,
        },
        builder: (_, gate) => switch (gate) {
          _Gate.open => child,
          _Gate.waiting => const CntStartupLoader(),
          _Gate.locked => StreetLockPage(
            onAllowLocation: onAllowLocation,
            onSignOut: onSignOut,
            onCreatePasskey: onCreatePasskey,
            onOpenSettings: onOpenSettings,
          ),
        },
      );
}

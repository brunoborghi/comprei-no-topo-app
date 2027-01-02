import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/custom_products_overlay.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_account_button.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/widgets/street_biometrics_notice.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/widgets/street_settings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Open a follow-up from the live caller, never from the dismissed account route.
///
/// Com [security], a conta abre na aba Segurança.
Future<void> showAccountTools(
  BuildContext context, {
  bool security = false,
}) async {
  final origin = context.read<AuthBloc>().state;
  final next = await AuthControlSheet.show(
    context,
    onSecurity: security,
    // Montado só quando a aba abre.
    security: Builder(
      builder: (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const StreetBiometricsNotice(),
          StreetSettingsPanel(
            reader: getIt<NetworkReader>(),
            gate: getIt<UnlockGate>(),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted || next == null) return;
  final current = context.read<AuthBloc>().state;
  if (current.isForbidden ||
      current.isBusy ||
      origin.isAuthenticated != current.isAuthenticated ||
      origin.session.profile.ownerId != current.session.profile.ownerId ||
      origin.session.backendAuth?.uid != current.session.backendAuth?.uid) {
    return;
  }
  switch (next) {
    case AccountPanel.files:
      await SmartImportExportSheet.show(context);
    case AccountPanel.products:
      await CustomProductsOverlay.show(context);
  }
}

import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Compose destinations here, keeping shared controls independent of features.
class AppPortfolioEntry extends StatelessWidget {
  const AppPortfolioEntry({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => PortfolioEntryActions(
    compose: QuickComposerSheet.show,
    importData: SmartImportExportSheet.show,
    child: child,
  );
}

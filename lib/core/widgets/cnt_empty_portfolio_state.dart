import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Empty wallet or empty asset filter: next step is import, launch, or explore.
class CntEmptyPortfolioState extends StatelessWidget {
  const CntEmptyPortfolioState({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight.isFinite
                  ? math.max(0, constraints.maxHeight - 48)
                  : 0,
              maxWidth: 420,
            ),
            child: Center(
              child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: t.sectionTitle),
              const SizedBox(height: 8),
              Text(
                message,
                style: t.body.copyWith(color: c.textSecondary, height: 1.45),
              ),
              const SizedBox(height: 20),
              _EmptyAction(
                icon: LucideIcons.upload,
                label: 'Importar',
                onTap: () => SmartImportExportSheet.show(context),
              ),
              const SizedBox(height: 8),
              _EmptyAction(
                icon: LucideIcons.plus,
                label: 'Lançar',
                onTap: () => QuickComposerSheet.show(context),
              ),
              const SizedBox(height: 8),
              _EmptyAction(
                icon: LucideIcons.compass,
                label: 'Explorar',
                onTap: () {
                  final router = GoRouter.maybeOf(context);
                  if (router != null) {
                    router.go(AppDestination.explorar.path);
                  }
                },
              ),
            ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyAction extends StatelessWidget {
  const _EmptyAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return CntPressable(
      onTap: onTap,
      haptic: CntHapticLevel.light,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.borderSubtle),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: c.primary),
            const SizedBox(width: 10),
            Text(label, style: t.labelSemiBold.copyWith(color: c.textPrimary)),
          ],
        ),
      ),
    );
  }
}

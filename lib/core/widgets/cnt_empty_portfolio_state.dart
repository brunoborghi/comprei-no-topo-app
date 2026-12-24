import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_summit_panel.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';

import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// First access and contextual guide for an existing account.
class CntEmptyPortfolioState extends StatelessWidget {
  const CntEmptyPortfolioState({
    super.key,
    required this.title,
    required this.message,
    this.origin,
  });

  const CntEmptyPortfolioState.start({
    super.key,
    this.origin,
    this.title = 'Como começar sua carteira',
  }) : message =
           'Escolha uma opção para acompanhar seus investimentos. Você pode explorar o mercado antes de registrar uma operação.';

  final BuildContext? origin;

  static void showGuide(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialog) => Dialog(
        constraints: const BoxConstraints(maxWidth: 688),
        backgroundColor: context.cnt.card,
        shape: const RoundedRectangleBorder(borderRadius: CntRadius.cards),
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
        child: CntEmptyPortfolioState.start(origin: context),
      ),
    );
  }

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    void open(void Function(BuildContext) action) {
      if (origin != null) Navigator.of(context).pop();
      action(origin ?? context);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final standalone = origin == null;
        final wide =
            standalone &&
            constraints.maxWidth >= MediaQuery.textScalerOf(context).scale(920);
        final intro = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: standalone ? t.pageTitle : t.sectionTitle,
                    ),
                  ),
                ),
                if (!standalone)
                  IconButton(
                    tooltip: 'Fechar guia',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: t.body.copyWith(color: c.textSecondary, height: 1.45),
            ),
          ],
        );
        final options = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _EmptyAction(
              icon: LucideIcons.plus,
              label: 'Lançar',
              description: 'Registre uma operação por vez. Confira o ativo, a data e os valores antes de salvar.',
              onTap: () => open((ctx) => QuickComposerSheet.show(ctx)),
            ),
            Divider(height: 1, color: c.borderSubtle),
            _EmptyAction(
              icon: LucideIcons.upload,
              label: 'Importar',
              description: 'Use Excel, CSV ou backup JSON. Revise os registros e as duplicatas antes de confirmar.',
              onTap: () => open((ctx) => SmartImportExportSheet.show(ctx)),
            ),
            Divider(height: 1, color: c.borderSubtle),
            _EmptyAction(
              icon: LucideIcons.compass,
              label: 'Explorar',
              description:
                  'Pesquise e compare ativos sem alterar sua carteira.',
              onTap: () => open(
                (ctx) =>
                    GoRouter.maybeOf(ctx)?.go(AppDestination.explorar.path),
              ),
            ),
          ],
        );
        return SingleChildScrollView(
          padding: EdgeInsets.all(constraints.maxWidth < 480 ? 16 : 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight.isFinite && origin == null
                  ? math.max(0, constraints.maxHeight - 48)
                  : 0,
            ),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: wide ? 1040 : 600),
                child: wide
                    ? Row(
                        children: [
                          Expanded(
                            child: CntSummitPanel(
                              sceneHeight: 172,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  32,
                                  32,
                                  32,
                                  0,
                                ),
                                child: intro,
                              ),
                            ),
                          ),
                          const SizedBox(width: 44),
                          Expanded(child: options),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [intro, const SizedBox(height: 20), options],
                      ),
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
    required this.description,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String description;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return CntPressable(
      onTap: onTap,
      haptic: CntHapticLevel.light,
      borderRadius: CntRadius.cards,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: CntRadius.cards,
          border: c.highContrast ? Border.all(color: c.borderStrong) : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: c.primarySoft,
                borderRadius: CntRadius.smallCorners,
              ),
              child: Icon(icon, size: 18, color: c.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: t.bodySemiBold),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: t.label.copyWith(
                      color: c.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(LucideIcons.arrowRight, size: 16, color: c.primary),
          ],
        ),
      ),
    );
  }
}

class CntClosedPortfolioState extends StatelessWidget {
  const CntClosedPortfolioState({super.key});
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Carteira sem posições abertas',
            style: context.cntText.sectionTitle,
          ),
          const Text('Seu histórico de movimentações permanece disponível.'),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => context.go(AppDestination.extrato.path),
            child: const Text('Consultar extrato'),
          ),
        ],
      ),
    );
  }
}

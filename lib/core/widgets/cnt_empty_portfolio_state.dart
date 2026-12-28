import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';

import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The app supplies destinations inside the authenticated subtree.
class PortfolioEntryActions extends InheritedWidget {
  const PortfolioEntryActions({
    super.key,
    required this.compose,
    required this.importData,
    required super.child,
  });

  final ValueChanged<BuildContext> compose;
  final ValueChanged<BuildContext> importData;

  static PortfolioEntryActions of(BuildContext context) {
    final actions = context
        .getInheritedWidgetOfExactType<PortfolioEntryActions>();
    if (actions == null) {
      throw FlutterError('PortfolioEntryActions ausente na composição.');
    }
    return actions;
  }

  @override
  bool updateShouldNotify(PortfolioEntryActions oldWidget) =>
      compose != oldWidget.compose || importData != oldWidget.importData;
}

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
        backgroundColor: dialog.cnt.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: CntRadius.dialogs,
          side: BorderSide(
            color: dialog.cnt.highContrast
                ? dialog.cnt.borderStrong
                : dialog.cnt.borderSubtle,
          ),
        ),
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
      final target = origin ?? context;
      if (origin != null) Navigator.of(context).pop();
      if (target.mounted) action(target);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final inset = constraints.maxWidth < 480 ? 16.0 : 24.0;
        final standalone = origin == null;
        final wide =
            standalone &&
            constraints.maxWidth >= MediaQuery.textScalerOf(context).scale(920);
        final intro = standalone
            ? CntEmptyState(
                size: CntStateSize.page,
                title: title,
                message: message,
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x2,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          namesRoute: true,
                          child: Text(title, style: t.sectionTitle),
                        ),
                      ),
                      CntIconButton(
                        icon: CntIcons.close,
                        tooltip: 'Fechar guia',
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  Text(message, style: t.body.copyWith(color: c.textSecondary)),
                ],
              );
        final options = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x2,
          children: [
            _EmptyAction(
              primary: true,
              icon: LucideIcons.plus,
              label: 'Registrar',
              description: 'Registre uma operação por vez. Confira o ativo, a data e os valores antes de salvar.',
              onTap: () =>
                  open((ctx) => PortfolioEntryActions.of(ctx).compose(ctx)),
            ),
            _EmptyAction(
              icon: LucideIcons.upload,
              label: 'Importar',
              description: 'Use Excel, CSV ou backup JSON. Revise os registros e as duplicatas antes de confirmar.',
              onTap: () =>
                  open((ctx) => PortfolioEntryActions.of(ctx).importData(ctx)),
            ),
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
          padding: EdgeInsets.all(inset),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight.isFinite && origin == null
                  ? math.max(0, constraints.maxHeight - 2 * inset)
                  : 0,
            ),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: wide ? 1040 : 600),
                child: wide
                    ? Row(
                        children: [
                          Expanded(child: intro),
                          const SizedBox(width: CntSpace.x10),
                          Expanded(child: options),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        spacing: CntSpace.x4,
                        children: [intro, options],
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
    this.primary = false,
  });

  final IconData icon;
  final String description;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final marker = DecoratedBox(
      decoration: BoxDecoration(
        color: primary ? c.primaryButtonBg : c.primarySoft,
        borderRadius: CntRadius.panels,
      ),
      child: SizedBox.square(
        dimension: 36,
        child: Icon(
          icon,
          size: 19,
          color: primary ? c.primaryButtonFg : c.primary,
        ),
      ),
    );
    final heading = Text(label, style: t.bodySemiBold);
    final details = Text(description, style: t.label.copyWith(height: 1.45));
    final arrow = Icon(
      LucideIcons.arrowRight,
      size: 17,
      color: primary ? c.primary : c.textSecondary,
    );
    return CntPressable(
      onTap: onTap,
      haptic: CntHapticLevel.light,
      borderRadius: CntRadius.cards,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: primary
              ? Color.alphaBlend(c.primary.withValues(alpha: .045), c.card)
              : c.card,
          borderRadius: CntRadius.cards,
          border: Border.all(
            color: c.highContrast
                ? c.borderStrong
                : primary
                ? c.primary.withValues(alpha: .42)
                : c.borderSubtle,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                constraints.maxWidth <
                310 * MediaQuery.textScalerOf(context).scale(14) / 14;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    marker,
                    Expanded(
                      child: compact
                          ? heading
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [heading, details],
                            ),
                    ),
                    arrow,
                  ],
                ),
                if (compact) details,
              ],
            );
          },
        ),
      ),
    );
  }
}

class CntClosedPortfolioState extends StatelessWidget {
  const CntClosedPortfolioState({super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: CntEmptyState(
        size: CntStateSize.page,
        kind: CntEmptyKind.unavailable,
        title: 'Carteira sem posições abertas',
        message: 'Seu histórico de movimentações permanece disponível.',
        actionLabel: 'Consultar extrato',
        onAction: () => context.go(AppDestination.extrato.path),
      ),
    ),
  );
}

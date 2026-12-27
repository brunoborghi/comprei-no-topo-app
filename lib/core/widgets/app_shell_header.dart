part of 'app_shell.dart';

/// The current route and global actions share the page's own surface.
class CntTopHeader extends StatelessWidget {
  const CntTopHeader({
    super.key,
    required this.destination,
    required this.isMobile,
    required this.liveQuotesCount,
    required this.quotesLoading,
    this.onRefreshQuotes,
    this.onOpenComposer,
    this.onOpenCommandSearch,
    this.onToggleTheme,
  });

  final AppDestination destination;
  final bool isMobile;
  final int liveQuotesCount;
  final bool quotesLoading;
  final VoidCallback? onRefreshQuotes;
  final VoidCallback? onOpenComposer;
  final VoidCallback? onOpenCommandSearch;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final height = isMobile
        ? AppLayoutTokens.headerHeightMobile
        : AppLayoutTokens.headerHeightDesktop;
    final title = Semantics(
      header: true,
      child: Text(
        destination.titleFor(compact: isMobile),
        maxLines: isMobile || textScale > 1.3 ? null : 1,
        overflow: isMobile || textScale > 1.3
            ? TextOverflow.clip
            : TextOverflow.ellipsis,
        style: context.cntText.headerTitle.copyWith(
          height: 1.15,
          letterSpacing: -0.45,
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, box) {
        // Use the actual space after the rail, including its animation.
        final space = box.maxWidth / textScale.clamp(1, 3);
        final showSearchText = !isMobile && space >= 820;
        final showQuotesText = !isMobile && space >= 1080;
        final stacked = isMobile && (textScale > 1.3 || space < 300);

        final controls = Row(
          children: [
            if (isMobile) ...[const _ShellBrand(24), const SizedBox(width: 8)],
            if (stacked)
              const Spacer()
            else
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    if (!isMobile && textScale <= 1.3) ...[
                      const SizedBox(height: 2),
                      Text(
                        destination.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.cntText.label.copyWith(height: 1.25),
                      ),
                    ],
                  ],
                ),
              ),
            SizedBox(width: isMobile ? 4 : 16),
            _HeaderControlButton(
              onTap: onOpenCommandSearch,
              tooltip: 'Buscar ativo ou seção',
              filled: showSearchText,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.search, size: 18, color: c.textSecondary),
                  if (showSearchText) ...[
                    const SizedBox(width: 10),
                    ExcludeSemantics(
                      child: Text(
                        'Buscar ativo ou seção',
                        style: context.cntText.label,
                      ),
                    ),
                    SizedBox(width: space >= 1150 ? 56 : 16),
                    ExcludeSemantics(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: c.canvas,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          Theme.of(context).platform == TargetPlatform.macOS
                              ? '⌘K'
                              : 'Ctrl+K',
                          style: context.cntText.kbdShortcut.copyWith(
                            color: c.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!isMobile) ...[
              SizedBox(width: showSearchText ? 10 : 2),
              _HeaderControlButton(
                onTap: quotesLoading ? null : onRefreshQuotes,
                tooltip: quotesLoading
                    ? 'Atualizando cotações'
                    : liveQuotesCount > 0
                    ? '$liveQuotesCount cotações disponíveis. Atualizar cotações.'
                    : 'Atualizar cotações de mercado',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.refreshCw,
                      size: 17,
                      color: quotesLoading ? c.primary : c.textSecondary,
                    ),
                    if (showQuotesText) ...[
                      const SizedBox(width: 7),
                      Text(
                        quotesLoading
                            ? 'Atualizando...'
                            : liveQuotesCount > 0
                            ? 'Cotações ($liveQuotesCount)'
                            : 'Cotações',
                        style: context.cntText.label.copyWith(
                          fontFeatures: CntTheme.tabular,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(width: 2),
            _HeaderControlButton(
              onTap: () => context.read<PrivacyCubit>().toggle(),
              tooltip: isMasked
                  ? 'Mostrar valores'
                  : 'Ocultar valores pessoais',
              active: isMasked,
              child: Icon(
                isMasked ? LucideIcons.eyeOff : LucideIcons.eye,
                size: 19,
                color: isMasked ? c.primary : c.textSecondary,
              ),
            ),
            if (!isMobile && onToggleTheme != null) ...[
              const SizedBox(width: 2),
              _HeaderControlButton(
                onTap: onToggleTheme,
                tooltip: c.isDarkPalette ? 'Tema claro' : 'Tema escuro',
                child: Icon(
                  c.isDarkPalette ? LucideIcons.sun : LucideIcons.moon,
                  size: 18,
                  color: c.textSecondary,
                ),
              ),
            ],
            SizedBox(width: isMobile ? 6 : 12),
            Tooltip(
              message: 'Registrar movimentação',
              excludeFromSemantics: true,
              child: FilledButton(
                style: ButtonStyle(
                  minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: isMobile ? 10 : 14),
                  ),
                ),
                onPressed: onOpenComposer == null
                    ? null
                    : () {
                        CntHaptics.medium();
                        onOpenComposer?.call();
                      },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.plus,
                      semanticLabel: isMobile ? 'Registrar' : null,
                      size: 19,
                    ),
                    if (!isMobile) ...[
                      const SizedBox(width: 6),
                      const Text('Registrar'),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
        return Container(
          constraints: BoxConstraints(minHeight: height),
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 14 : (box.maxWidth >= 1024 ? 32 : 24),
            vertical: isMobile ? 4 : 6,
          ),
          decoration: BoxDecoration(color: c.canvas),
          child: stacked
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [controls, const SizedBox(height: 6), title],
                )
              : controls,
        );
      },
    );
  }
}

/// Mobile navigation wraps into two rows for large text.
class CntMobileBottomBar extends StatelessWidget {
  const CntMobileBottomBar({
    super.key,
    required this.activeDestination,
    required this.triggeredAlertsCount,
    required this.onSelectDestination,
    required this.onOpenMoreSheet,
  });

  final AppDestination activeDestination;
  final int triggeredAlertsCount;
  final ValueChanged<int> onSelectDestination;
  final VoidCallback onOpenMoreSheet;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final mq = MediaQuery.of(context);
    final bottomInset = mq.viewPadding.bottom > mq.padding.bottom
        ? mq.viewPadding.bottom
        : mq.padding.bottom;
    final isMoreActive = !AppDestination.mobilePrimary.contains(
      activeDestination,
    );

    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final barHeight =
        AppLayoutTokens.mobileBottomBarHeight *
        (textScale > 1.15 ? textScale.clamp(1.0, 1.4) : 1.0);

    final tabs = <Widget>[
      for (final tab in AppDestination.mobilePrimary)
        Expanded(
          child: _MobileBarTab(
            icon: tab.icon,
            label: tab.mobileLabel,
            active: tab == activeDestination,
            onTap: () => onSelectDestination(tab.index),
          ),
        ),
      Expanded(
        child: _MobileBarTab(
          icon: LucideIcons.menu,
          label: 'Mais',
          alertCount: triggeredAlertsCount,
          active: isMoreActive,
          onTap: onOpenMoreSheet,
        ),
      ),
    ];
    final split = mq.size.width < 310 * textScale;
    return Container(
      padding: EdgeInsets.only(left: 4, right: 4, bottom: bottomInset),
      decoration: BoxDecoration(gradient: _menuGradient(c, horizontal: true)),
      child: split
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: tabs.take(3).toList()),
                Row(children: tabs.skip(3).toList()),
              ],
            )
          : SizedBox(
              height: barHeight,
              child: Row(children: tabs),
            ),
    );
  }
}

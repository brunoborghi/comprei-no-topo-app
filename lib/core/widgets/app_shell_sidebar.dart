part of 'app_shell.dart';

/// Desktop / tablet sidebar (`252px` expanded / `76px` collapsed rail).
class CntDesktopSidebar extends StatelessWidget {
  const CntDesktopSidebar({
    super.key,
    required this.activeDestination,
    required this.showRailOnly,
    required this.isTablet,
    required this.profileName,
    required this.profileInitials,
    this.profilePhotoUrl,
    required this.isAccountConnected,
    this.isAdmin = false,
    required this.triggeredAlertsCount,
    required this.onToggleCollapsed,
    required this.onSelectDestination,
    this.onOpenAccountSheet,
  });

  final AppDestination activeDestination;
  final bool showRailOnly;
  final bool isTablet;
  final String profileName;
  final String profileInitials;
  final String? profilePhotoUrl;
  final bool isAccountConnected;
  final bool isAdmin;
  final int triggeredAlertsCount;
  final VoidCallback onToggleCollapsed;
  final ValueChanged<int> onSelectDestination;
  final VoidCallback? onOpenAccountSheet;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final targetWidth = showRailOnly
        ? AppLayoutTokens.sidebarCollapsedWidth
        : AppLayoutTokens.sidebarWidth;

    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: targetWidth,
      decoration: BoxDecoration(gradient: _menuGradient(c)),
      child: LayoutBuilder(
        builder: (context, box) => _sidebarContents(
          context,
          // Wait for the animated sidebar to fit the brand and profile rows.
          showRailOnly: showRailOnly || box.maxWidth < 200,
        ),
      ),
    );
  }

  Widget _sidebarContents(BuildContext context, {required bool showRailOnly}) {
    final c = context.cnt;
    final groups = [
      for (final group in AppNavGroup.values)
        AppDestination.byGroup(group, includeAdmin: isAdmin),
    ]..removeWhere((items) => items.isEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Brand Row (64px)
        Container(
          height: AppLayoutTokens.headerHeightDesktop,
          padding: EdgeInsets.symmetric(horizontal: showRailOnly ? 12 : 16),
          child: Row(
            mainAxisAlignment: showRailOnly
                ? MainAxisAlignment.center
                : MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: CntPressable(
                  focusColor: context.cnt.chromeAccent,
                  borderRadius: BorderRadius.circular(8),
                  haptic: CntHapticLevel.light,
                  onTap: () =>
                      onSelectDestination(AppDestination.visaoGeral.index),
                  child: Semantics(
                    label: 'Comprei no Topo, ir à Visão geral',
                    excludeSemantics: true,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 44,
                        minHeight: 44,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _ShellBrand(28),
                          if (!showRailOnly &&
                              MediaQuery.textScalerOf(context).scale(15) <=
                                  19) ...[
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                'Comprei no Topo',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                  color: c.chromeText,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (!isTablet && !showRailOnly)
                _FlatSquareButton(
                  size: 44,
                  radius: 8,
                  tooltip: 'Recolher menu lateral',
                  onTap: onToggleCollapsed,
                  child: Icon(
                    LucideIcons.panelLeftClose,
                    size: 18,
                    color: c.chromeMuted,
                  ),
                ),
            ],
          ),
        ),

        if (!isTablet && showRailOnly)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Center(
              child: _FlatSquareButton(
                size: 44,
                radius: 9,
                tooltip: 'Expandir menu lateral',
                onTap: onToggleCollapsed,
                child: Icon(
                  LucideIcons.panelLeftOpen,
                  size: 18,
                  color: c.chromeMuted,
                ),
              ),
            ),
          ),

        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: showRailOnly ? 12 : 10,
              vertical: 12,
            ),
            children: [
              for (final group in groups) ...[
                if (group != groups.first)
                  if (showRailOnly)
                    Divider(
                      indent: 12,
                      endIndent: 12,
                      height: 20,
                      color: c.chromeBorder,
                    )
                  else
                    const SizedBox(height: 18),
                if (!showRailOnly &&
                    (group.length > 1 ||
                        group.first.label != group.first.group.label))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 10, 6),
                    child: Semantics(
                      header: true,
                      child: Text(
                        group.first.group.label,
                        style: context.cntText.micro.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.45,
                          color: c.chromeAccent,
                        ),
                      ),
                    ),
                  ),
                for (final item in group)
                  _SidebarNavItem(
                    destination: item,
                    active: item == activeDestination,
                    railOnly: showRailOnly,
                    badgeCount: item == AppDestination.explorar
                        ? triggeredAlertsCount
                        : 0,
                    onTap: () => onSelectDestination(item.index),
                  ),
              ],
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(10),
          child: Tooltip(
            message: 'Conta e preferências',
            child: CntPressable(
              focusColor: context.cnt.chromeAccent,
              borderRadius: CntRadius.panels,
              haptic: CntHapticLevel.light,
              onTap: onOpenAccountSheet,
              child: Container(
                constraints: const BoxConstraints(minHeight: 60),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: c.chromeElevated,
                  border: Border.all(color: c.chromeBorder),
                  borderRadius: CntRadius.panels,
                ),
                child: Row(
                  mainAxisAlignment: showRailOnly
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.card,
                      ),
                      child: CntUserAvatar(
                        initials: profileInitials,
                        photoUrl: profilePhotoUrl,
                        size: 34,
                      ),
                    ),
                    if (!showRailOnly) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.cntText.labelSemiBold.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.chromeText,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Row(
                              children: [
                                Icon(
                                  isAccountConnected
                                      ? LucideIcons.userCheck
                                      : LucideIcons.user,
                                  size: 12,
                                  color: c.chromeMuted,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    isAccountConnected
                                        ? 'Conta conectada'
                                        : 'Entrar com Google',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.cntText.micro.copyWith(
                                      fontSize: 12,
                                      color: c.chromeMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        LucideIcons.settings,
                        size: 16,
                        color: c.chromeMuted,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One loader for the whole visible page, even with multiple pending cards.
class _ShellBrand extends StatelessWidget {
  const _ShellBrand(this.size);
  final double size;

  @override
  Widget build(BuildContext context) => CntBrandMark(
    size: size,
    loop:
        CntLoadingHost.isLoadingOf(context) &&
        (ModalRoute.isCurrentOf(context) ?? true),
  );
}

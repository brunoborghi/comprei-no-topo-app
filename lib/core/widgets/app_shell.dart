import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// 1:1 Flutter implementation of `openspec/_web_ref/src/components/Shell.tsx`:
/// - Desktop (`>= 1200px`): `CntDesktopSidebar` (`252px`, collapsible to `76px`) + `CntTopHeader` (`64px`)
/// - Tablet (`768px – 1199px`): `CntDesktopSidebar` collapsed rail (`76px`) + `CntTopHeader` (`64px`)
/// - Mobile (`< 768px`): `CntTopHeader` (`56px`) + `CntMobileBottomBar` (`64px` flat 5 tabs, NO Material pill)
///   + `Mais` BottomSheet with grouped secondary sections and quick actions.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.currentIndex,
    required this.onSelectDestination,
    required this.body,
    this.profileName = 'Conta',
    this.profileInitials = 'MV',
    this.profilePhotoUrl,
    this.isAccountConnected = false,
    this.isAdmin = false,
    this.liveQuotesCount = 0,
    this.quotesLoading = false,
    this.loading = false,
    this.triggeredAlertsCount = 0,
    this.onRefreshQuotes,
    this.onOpenComposer,
    this.onOpenAccountSheet,
    this.onToggleTheme,
    this.onOpenCommandSearch,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectDestination;
  final Widget body;
  final String profileName;
  final String profileInitials;
  final String? profilePhotoUrl;
  final bool isAccountConnected;
  final bool isAdmin;
  final int liveQuotesCount;
  final bool quotesLoading;
  final bool loading;
  final int triggeredAlertsCount;
  final VoidCallback? onRefreshQuotes;
  final VoidCallback? onOpenComposer;
  final VoidCallback? onOpenAccountSheet;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onOpenCommandSearch;

  @override
  State<AppShell> createState() => _AppShellState();
}

/// Exposes root overlays to embedded web views inside nested branch navigators.
class ShellOverlayScope extends InheritedWidget {
  const ShellOverlayScope({
    super.key,
    required super.child,
    required this.covered,
  });
  final bool covered;
  static bool coveredOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ShellOverlayScope>()
          ?.covered ??
      false;
  @override
  bool updateShouldNotify(ShellOverlayScope oldWidget) =>
      covered != oldWidget.covered;
}

class _AppShellState extends State<AppShell> {
  bool _sidebarCollapsed = false;

  AppDestination get _activeDestination =>
      AppDestination.values[widget.currentIndex.clamp(
        0,
        AppDestination.values.length - 1,
      )];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < AppLayoutTokens.tabletMinWidth;
    final isTablet =
        width >= AppLayoutTokens.tabletMinWidth &&
        width < AppLayoutTokens.desktopMinWidth;
    final showRailOnly = isTablet || _sidebarCollapsed;
    final c = context.cnt;

    final branch = ShellOverlayScope(
      covered: ModalRoute.isCurrentOf(context) == false,
      child: widget.body,
    );
    final openSearch =
        widget.onOpenCommandSearch ?? () => _openQuickJump(context);

    Widget withSearch(Widget child) => CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            openSearch,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): openSearch,
      },
      child: Focus(autofocus: true, skipTraversal: true, child: child),
    );
    final protectAccount =
        !isMobile && context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final surface = CntLoadingHost(
      loading: widget.loading || widget.quotesLoading,
      sidebar: isMobile
          ? null
          : CntDesktopSidebar(
              activeDestination: _activeDestination,
              showRailOnly: showRailOnly,
              isTablet: isTablet,
              profileName: protectAccount
                  ? "Conta protegida"
                  : widget.profileName,
              profileInitials: protectAccount ? "•" : widget.profileInitials,
              profilePhotoUrl: protectAccount ? null : widget.profilePhotoUrl,
              isAccountConnected: widget.isAccountConnected,
              isAdmin: widget.isAdmin,
              triggeredAlertsCount: widget.triggeredAlertsCount,
              onToggleCollapsed: () =>
                  setState(() => _sidebarCollapsed = !_sidebarCollapsed),
              onSelectDestination: widget.onSelectDestination,
              onOpenAccountSheet: widget.onOpenAccountSheet,
            ),
      child: Column(
        children: [
          CntTopHeader(
            destination: _activeDestination,
            isMobile: isMobile,
            liveQuotesCount: widget.liveQuotesCount,
            quotesLoading: widget.quotesLoading,
            onRefreshQuotes: widget.onRefreshQuotes,
            onOpenComposer: widget.onOpenComposer,
            onOpenCommandSearch: openSearch,
          ),
          Expanded(child: branch),
        ],
      ),
    );
    return withSearch(
      Scaffold(
        backgroundColor: c.canvas,
        body: isMobile ? SafeArea(bottom: false, child: surface) : surface,
        bottomNavigationBar: isMobile
            ? CntMobileBottomBar(
                activeDestination: _activeDestination,
                triggeredAlertsCount: widget.triggeredAlertsCount,
                onSelectDestination: widget.onSelectDestination,
                onOpenMoreSheet: () => _showMoreSheet(context),
              )
            : null,
      ),
    );
  }

  Future<void> _openQuickJump(BuildContext context) async {
    final c = context.cnt;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final destinations = AppDestination.values
            .where((dest) => !dest.adminOnly || widget.isAdmin)
            .toList(growable: false);
        return Dialog(
          insetPadding: const EdgeInsets.all(12),
          backgroundColor: c.card,
          shape: RoundedRectangleBorder(
            borderRadius: CntRadius.dialogs,
            side: BorderSide(color: c.borderStrong),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460, maxHeight: 540),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.search,
                        size: 16,
                        color: c.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Ir para seção',
                          style: context.cntText.sectionTitle,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Fechar',
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: Icon(
                          LucideIcons.x,
                          size: 16,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(color: c.borderSubtle, height: 1),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(10),
                    itemCount: destinations.length,
                    itemBuilder: (_, index) {
                      final dest = destinations[index];
                      return _DestinationRow(
                        destination: dest,
                        active: dest == _activeDestination,
                        alertCount: widget.triggeredAlertsCount,
                        onTap: () {
                          Navigator.of(dialogContext).pop();
                          widget.onSelectDestination(dest.index);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showMoreSheet(BuildContext context) async {
    final c = context.cnt;
    final isDark = context.read<ThemeCubit>().isDark;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      backgroundColor: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppLayoutTokens.radiusBottomSheet),
        ),
        side: BorderSide(color: c.borderStrong, width: 1),
      ),
      builder: (sheetContext) {
        final sections = AppDestination.mobileOverflowFor(
          isAdmin: widget.isAdmin,
        );
        VoidCallback? afterClosing(VoidCallback? action) => action == null
            ? null
            : () {
                Navigator.of(sheetContext).pop();
                action();
              };
        final stackActions =
            MediaQuery.sizeOf(sheetContext).width <
            MediaQuery.textScalerOf(sheetContext).scale(375);
        return CntBottomSheetContainer(
          minBottomPadding: 12,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Mais seções',
                          style: context.cntText.sectionTitle,
                        ),
                      ),
                    ),
                    _FlatSquareButton(
                      size: 44,
                      radius: 10,
                      backgroundColor: c.surface,
                      borderColor: c.borderSubtle,
                      tooltip: 'Fechar',
                      onTap: () => Navigator.of(sheetContext).pop(),
                      child: Icon(
                        LucideIcons.x,
                        size: 18,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Flex(
                          direction: stackActions
                              ? Axis.vertical
                              : Axis.horizontal,
                          crossAxisAlignment: stackActions
                              ? CrossAxisAlignment.stretch
                              : CrossAxisAlignment.center,
                          children: [
                            Flexible(
                              flex: stackActions ? 0 : 2,
                              fit: stackActions ? FlexFit.loose : FlexFit.tight,
                              child: _QuickActionTile(
                                label: isDark ? 'Tema claro' : 'Tema escuro',
                                icon: isDark
                                    ? LucideIcons.sun
                                    : LucideIcons.moon,
                                onTap: () {
                                  (widget.onToggleTheme ??
                                      context.read<ThemeCubit>().toggleTheme)();
                                  Navigator.of(sheetContext).pop();
                                },
                              ),
                            ),
                            const SizedBox(width: 8, height: 8),
                            Flexible(
                              flex: stackActions ? 0 : 3,
                              fit: stackActions ? FlexFit.loose : FlexFit.tight,
                              child: _QuickActionTile(
                                label: 'Conta e preferências',
                                icon: widget.isAccountConnected
                                    ? LucideIcons.userCheck
                                    : LucideIcons.settings,
                                onTap: afterClosing(widget.onOpenAccountSheet),
                              ),
                            ),
                          ],
                        ),
                        for (final (i, item) in sections.indexed) ...[
                          if (i == 0 || sections[i - 1].group != item.group)
                            _SectionHeading(
                              item.adminOnly
                                  ? 'Acesso restrito'
                                  : item.group.label,
                            ),
                          _DestinationRow(
                            destination: item,
                            active: item == _activeDestination,
                            alertCount: widget.triggeredAlertsCount,
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              widget.onSelectDestination(item.index);
                            },
                          ),
                        ],

                        const _SectionHeading('Ações rápidas'),
                        const SizedBox(height: 8),
                        CntActionGroup(
                          primary: _QuickActionTile(
                            label: 'Lançar operação',
                            icon: LucideIcons.plus,
                            isPrimary: true,
                            onTap: afterClosing(widget.onOpenComposer),
                          ),
                          secondary: [
                            _QuickActionTile(
                              label: widget.quotesLoading
                                  ? 'Atualizando preços…'
                                  : 'Atualizar preços',
                              icon: LucideIcons.refreshCw,
                              onTap: widget.quotesLoading
                                  ? null
                                  : afterClosing(widget.onRefreshQuotes),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 1:1 Desktop / Tablet Sidebar (`252px` expanded / `76px` collapsed rail).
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
      decoration: BoxDecoration(
        color: c.chrome,
        border: Border(right: BorderSide(color: c.chromeBorder, width: 1)),
      ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Brand Row (64px)
        Container(
          height: AppLayoutTokens.headerHeightDesktop,
          padding: EdgeInsets.symmetric(horizontal: showRailOnly ? 12 : 16),
          decoration: const BoxDecoration(),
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
                    label: 'Comprei no Topo, ir à Visão Geral',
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
                                style: context.cntText.bodySemiBold.copyWith(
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
                    LucideIcons.chevronLeft,
                    size: 16,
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
                  LucideIcons.chevronRight,
                  size: 16,
                  color: c.chromeMuted,
                ),
              ),
            ),
          ),

        // Match the same groups in both sidebar widths.
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            children: [
              for (var g = 0; g < AppNavGroup.values.length; g++) ...[
                if (AppDestination.byGroup(
                  AppNavGroup.values[g],
                  includeAdmin: isAdmin,
                ).isNotEmpty) ...[
                  if (g > 0)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: showRailOnly ? 14 : 10,
                      ),
                      child: Divider(
                        height: showRailOnly ? 16 : 22,
                        color: c.chromeBorder,
                      ),
                    ),
                  if (!showRailOnly)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                      child: Semantics(
                        header: true,
                        child: Text(
                          AppNavGroup.values[g].label,
                          style: context.cntText.micro.copyWith(
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.35,
                            color: c.chromeMuted,
                          ),
                        ),
                      ),
                    ),
                  for (final item in AppDestination.byGroup(
                    AppNavGroup.values[g],
                    includeAdmin: isAdmin,
                  ))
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
            ],
          ),
        ),

        // Bottom Profile / Cloud Sync / Settings Footer
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.chromeBorder, width: 1)),
          ),
          child: Tooltip(
            message: 'Conta e preferências',
            child: CntPressable(
              focusColor: context.cnt.chromeAccent,
              borderRadius: BorderRadius.circular(10),
              haptic: CntHapticLevel.light,
              onTap: onOpenAccountSheet,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: showRailOnly
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    CntUserAvatar(
                      initials: profileInitials,
                      photoUrl: profilePhotoUrl,
                      size: 32,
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

/// 1:1 Top Header (`64px` Desktop/Tablet, `56px` Mobile) matching `Shell.tsx`.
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
  });

  final AppDestination destination;
  final bool isMobile;
  final int liveQuotesCount;
  final bool quotesLoading;
  final VoidCallback? onRefreshQuotes;
  final VoidCallback? onOpenComposer;
  final VoidCallback? onOpenCommandSearch;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final width = MediaQuery.sizeOf(context).width;
    final isMasked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final showSearchText = width >= 960 * textScale;
    final showQuotesText = width >= 1280 * textScale;
    final headerHeight =
        (isMobile
            ? AppLayoutTokens.headerHeightMobile
            : AppLayoutTokens.headerHeightDesktop) *
        (textScale > 1.15 ? textScale.clamp(1.0, 1.45) : 1.0);

    final stacked = isMobile && textScale > 1.3;
    final controls = Container(
      height: stacked ? 52 : headerHeight,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 14 : (width >= 1280 ? 32 : 24),
      ),
      decoration: BoxDecoration(color: c.chrome),
      child: Row(
        children: [
          if (isMobile) ...[const _ShellBrand(24), const SizedBox(width: 10)],
          if (stacked)
            const Spacer()
          else
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          isMobile && destination == AppDestination.proventos
                              ? destination.mobileLabel
                              : destination.label,
                          maxLines: isMobile ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: isMobile
                              ? context.cntText.headerTitle.copyWith(
                                  fontSize: width < 390 * textScale ? 17 : 20,
                                  height: 1.12,
                                )
                              : context.cntText.headerTitle,
                        ),
                      ),
                      if (!isMobile &&
                          destination.label != destination.group.label &&
                          width >= 1024 * textScale) ...[
                        const SizedBox(width: 8),
                        ExcludeSemantics(
                          child: Text(
                            '· ${destination.group.label}',
                            style: context.cntText.label.copyWith(
                              color: c.chromeMuted,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (!isMobile && textScale <= 1.3) ...[
                    const SizedBox(height: 1),
                    Text(
                      destination.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.cntText.label.copyWith(
                        color: c.chromeMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(width: 10),

          // 1. Global Search Button
          _HeaderControlButton(
            onTap: onOpenCommandSearch,
            tooltip: 'Buscar ativo ou seção',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.search, size: 16, color: c.chromeMuted),
                if (showSearchText) ...[
                  const SizedBox(width: 8),
                  ExcludeSemantics(
                    child: Text(
                      'Buscar ativo ou seção...',
                      style: context.cntText.label.copyWith(
                        color: c.chromeMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ExcludeSemantics(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.chrome,
                        borderRadius: CntRadius.smallCorners,
                        border: Border.all(color: c.chromeBorder),
                      ),
                      child: Text(
                        Theme.of(context).platform == TargetPlatform.macOS
                            ? '⌘K'
                            : 'Ctrl+K',
                        style: context.cntText.kbdShortcut.copyWith(
                          fontSize: 12,
                          color: c.chromeText,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // 2. Live Quotes Refresh Button (Desktop / Tablet)
          if (!isMobile) ...[
            const SizedBox(width: 8),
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
                    size: 14,
                    color: quotesLoading ? c.chromeAccent : c.chromeMuted,
                  ),
                  if (showQuotesText) ...[
                    const SizedBox(width: 6),
                    Text(
                      quotesLoading
                          ? 'Atualizando...'
                          : (liveQuotesCount > 0
                                ? 'Cotações ($liveQuotesCount)'
                                : 'Cotações'),
                      style: context.cntText.micro.copyWith(
                        color: quotesLoading ? c.chromeAccent : c.chromeMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          // 3. Privacy Toggle Button
          const SizedBox(width: 8),
          _HeaderControlButton(
            onTap: () => context.read<PrivacyCubit>().toggle(),
            tooltip: isMasked ? 'Mostrar valores' : 'Ocultar valores pessoais',
            active: isMasked,
            child: Icon(
              isMasked ? LucideIcons.eyeOff : LucideIcons.eye,
              size: 16,
              color: isMasked ? c.chromeAccent : c.chromeMuted,
            ),
          ),

          // 4. Primary CTA (+ Lançar)
          const SizedBox(width: 8),
          Tooltip(
            message: 'Lançar operação',
            excludeFromSemantics: true,
            child: FilledButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.disabled)
                      ? c.chromeElevated
                      : c.chromeButtonBg,
                ),
                foregroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.disabled)
                      ? c.chromeMuted
                      : c.primaryButtonFg,
                ),
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: isMobile ? 10 : 14),
                ),
              ),
              onPressed: onOpenComposer == null
                  ? null
                  : () {
                      CntHaptics.trigger(CntHapticLevel.medium);
                      onOpenComposer?.call();
                    },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.plus,
                    semanticLabel: isMobile ? 'Lançar' : null,
                    size: 18,
                  ),
                  if (!isMobile) ...[
                    const SizedBox(width: 6),
                    Text(
                      'Lançar',
                      style: context.cntText.labelSemiBold.copyWith(
                        color: onOpenComposer == null
                            ? c.chromeMuted
                            : c.primaryButtonFg,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (!stacked) return controls;
    return ColoredBox(
      color: c.chrome,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          controls,
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Text(
              destination.label,
              style: context.cntText.bodySemiBold.copyWith(color: c.chromeText),
            ),
          ),
        ],
      ),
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
          active: isMoreActive,
          alertCount: triggeredAlertsCount,
          onTap: onOpenMoreSheet,
        ),
      ),
    ];
    final split = mq.size.width < 310 * textScale;
    return Container(
      padding: EdgeInsets.only(left: 4, right: 4, bottom: bottomInset),
      decoration: BoxDecoration(
        color: c.chrome,
        border: Border(top: BorderSide(color: c.chromeBorder, width: 1)),
      ),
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

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.destination,
    required this.active,
    required this.railOnly,
    required this.badgeCount,
    required this.onTap,
  });

  final AppDestination destination;
  final bool active;
  final bool railOnly;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    final t = context.cntText;
    final item = Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: CntRadius.panels,
          color: active
              ? c.chromeAccent.withValues(alpha: .12)
              : Colors.transparent,
          border: active && c.highContrast
              ? Border.all(color: c.chromeAccent)
              : null,
        ),
        child: CntPressable(
          focusColor: c.chromeAccent,
          haptic: CntHapticLevel.selection,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (active)
                  PositionedDirectional(
                    start: 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.chromeAccent,
                        borderRadius: CntRadius.smallCorners,
                      ),
                      child: const SizedBox(width: 3, height: 20),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: railOnly ? 8 : 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: railOnly
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.start,
                    children: [
                      _NavIcon(
                        destination.icon,
                        size: railOnly ? 20 : 18,
                        color: active ? c.chromeAccent : c.chromeMuted,
                        hasAlerts: railOnly && badgeCount > 0,
                      ),
                      if (!railOnly) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            destination.label,
                            style: t.body.copyWith(
                              fontSize: 14,
                              fontWeight: active
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: active ? c.chromeText : c.chromeMuted,
                            ),
                          ),
                        ),
                        if (badgeCount > 0) ...[
                          const SizedBox(width: 6),
                          ExcludeSemantics(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: c.chromeAccent.withValues(alpha: .12),
                                borderRadius: CntRadius.smallCorners,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                child: Text(
                                  badgeCount > 99 ? '99+' : '$badgeCount',
                                  style: t.micro.copyWith(
                                    color: c.chromeAccent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final labeled = Semantics(
      button: true,
      selected: active,
      label: railOnly ? destination.label : null,
      hint: badgeCount > 0 ? _alertLabel(badgeCount) : null,
      child: item,
    );
    if (railOnly) {
      return Tooltip(
        excludeFromSemantics: true,
        message: badgeCount > 0
            ? '${destination.label} · ${_alertLabel(badgeCount)}'
            : '${destination.label} — ${destination.group.label}',
        child: labeled,
      );
    }
    return labeled;
  }
}

String _alertLabel(int count) =>
    count == 1 ? '1 alerta de preço' : '$count alertas de preço';

class _NavIcon extends StatelessWidget {
  const _NavIcon(
    this.icon, {
    required this.size,
    required this.color,
    required this.hasAlerts,
  });

  final IconData icon;
  final double size;
  final Color color;
  final bool hasAlerts;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(icon, size: size, color: color);
    if (!hasAlerts) return glyph;
    final c = context.cnt;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        glyph,
        PositionedDirectional(
          top: -3,
          end: -5,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: c.chromeAccent,
              shape: BoxShape.circle,
              border: Border.all(color: c.chrome, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _MobileBarTab extends StatelessWidget {
  const _MobileBarTab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.alertCount = 0,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final int alertCount;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final fg = active ? c.chromeAccent : c.chromeMuted;

    return Semantics(
      button: true,
      selected: active,
      child: CntTabButton(
        chrome: true,
        selected: active,
        onTap: onTap,
        child: SizedBox(
          height:
              56 *
              (MediaQuery.textScalerOf(context).scale(1) > 1.15
                  ? MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4)
                  : 1.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _NavIcon(icon, size: 20, color: fg, hasAlerts: alertCount > 0),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Semantics(
                    hint: alertCount > 0
                        ? '${_alertLabel(alertCount)} em Explorar Ativos'
                        : null,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: context.cntText.bottomBarLabel.copyWith(
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        color: fg,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 6),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * .85),
              child: Text(
                label,
                style: context.cntText.labelSemiBold.copyWith(
                  color: context.cnt.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Divider(color: context.cnt.borderSubtle)),
          ],
        ),
      ),
    ),
  );
}

/// The active destination stays identifiable even without color.
class _DestinationRow extends StatelessWidget {
  const _DestinationRow({
    required this.destination,
    required this.active,
    required this.alertCount,
    required this.onTap,
  });

  final AppDestination destination;
  final bool active;
  final int alertCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final alerts = destination == AppDestination.explorar && alertCount > 0;
    return Semantics(
      button: true,
      selected: active,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: active ? c.primarySoft : Colors.transparent,
            borderRadius: CntRadius.panels,
            border: active && c.highContrast
                ? Border.all(color: c.primary)
                : null,
          ),
          child: CntPressable(
            haptic: CntHapticLevel.selection,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    destination.icon,
                    size: 19,
                    color: active ? c.primary : c.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(destination.label, style: t.bodySemiBold),
                        const SizedBox(height: 2),
                        Text(destination.subtitle, style: t.label),
                        if (alerts) ...[
                          const SizedBox(height: 4),
                          Text(
                            _alertLabel(alertCount),
                            style: t.labelSemiBold.copyWith(color: c.primary),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    active ? LucideIcons.check : LucideIcons.chevronRight,
                    size: 16,
                    color: active ? c.primary : c.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final callback = onTap;
    final activate = callback == null
        ? null
        : () {
            CntHaptics.light();
            callback();
          };

    final title = Text(label, textAlign: TextAlign.center);
    return isPrimary
        ? FilledButton.icon(onPressed: activate, icon: Icon(icon), label: title)
        : OutlinedButton.icon(
            onPressed: activate,
            icon: Icon(icon),
            label: title,
          );
  }
}

class _HeaderControlButton extends StatefulWidget {
  const _HeaderControlButton({
    required this.child,
    this.onTap,
    this.tooltip,
    this.active = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool active;

  @override
  State<_HeaderControlButton> createState() => _HeaderControlButtonState();
}

class _HeaderControlButtonState extends State<_HeaderControlButton> {
  final _focus = FocusNode(debugLabel: 'Header action');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.active;
    final tooltip = widget.tooltip;
    final onTap = widget.onTap;
    final c = context.cnt;

    final button = Material(
      color: active ? c.chromeAccent.withValues(alpha: 0.15) : c.chromeElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: active ? c.chromeAccent : c.chromeBorder,
          width: 1,
        ),
      ),
      child: CntPressable(
        focusColor: context.cnt.chromeAccent,
        borderRadius: BorderRadius.circular(10),
        haptic: CntHapticLevel.light,
        focusNode: _focus,
        onTap: onTap == null
            ? null
            : () {
                // A pointer does not always focus InkWell before a modal takes focus.
                _focus.requestFocus();
                Future.microtask(() {
                  if (mounted) onTap();
                });
              },
        child: Container(
          height: 44,
          constraints: const BoxConstraints(minWidth: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          child: widget.child,
        ),
      ),
    );

    final labeled = Semantics(
      button: true,
      enabled: onTap != null,
      label: tooltip,
      selected: active,
      child: button,
    );
    if (tooltip != null) {
      return Tooltip(
        excludeFromSemantics: true,
        message: tooltip,
        child: labeled,
      );
    }
    return labeled;
  }
}

class _FlatSquareButton extends StatelessWidget {
  const _FlatSquareButton({
    required this.size,
    required this.radius,
    required this.child,
    this.onTap,
    this.tooltip,
    this.backgroundColor,
    this.borderColor,
  });

  final double size;
  final double radius;
  final Widget child;
  final VoidCallback? onTap;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final btn = Material(
      color: backgroundColor ?? Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: borderColor != null
            ? BorderSide(color: borderColor!, width: 1)
            : BorderSide.none,
      ),
      child: CntPressable(
        focusColor: backgroundColor == null
            ? context.cnt.chromeAccent
            : context.cnt.focus,
        borderRadius: BorderRadius.circular(radius),
        haptic: CntHapticLevel.light,
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Center(child: child),
        ),
      ),
    );

    final labeled = Semantics(
      button: true,
      enabled: onTap != null,
      label: tooltip,
      child: btn,
    );
    if (tooltip != null) {
      return Tooltip(
        excludeFromSemantics: true,
        message: tooltip!,
        child: labeled,
      );
    }
    return labeled;
  }
}

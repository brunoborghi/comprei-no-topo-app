import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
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

part 'app_shell_sidebar.dart';
part 'app_shell_header.dart';
part 'app_shell_navigation.dart';
part 'app_shell_actions.dart';

/// Responsive navigation shared by the Flutter app and web.
/// - Desktop (`>= 1200px`): `CntDesktopSidebar` (`252px`, collapsible to `76px`) + `CntTopHeader` (`64px`)
/// - Tablet (`768px – 1199px`): `CntDesktopSidebar` collapsed rail (`76px`) + `CntTopHeader` (`64px`)
/// - Mobile (`< 768px`): `CntTopHeader` (`56px`) + `CntMobileBottomBar` (`64px` flat 5 tabs, NO Material pill)
///   + `Mais` BottomSheet with the other sections, account and quick actions.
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
      child: CntWebRefresh(child: widget.body),
    );
    final openSearch =
        widget.onOpenCommandSearch ?? () => _openQuickJump(context);

    Widget withSearch(Widget child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (c.isDarkPalette
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
              .copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: isMobile ? c.chrome : c.canvas,
                systemNavigationBarIconBrightness: isMobile || c.isDarkPalette
                    ? Brightness.light
                    : Brightness.dark,
              ),
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.keyK, control: true):
              openSearch,
          const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
              openSearch,
        },
        child: Focus(autofocus: true, skipTraversal: true, child: child),
      ),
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
              profileInitials: protectAccount ? '' : widget.profileInitials,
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
            onToggleTheme: isMobile
                ? null
                : widget.onToggleTheme ??
                      () => context.read<ThemeCubit>().toggleTheme(),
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
                      focusColor: c.focus,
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
                            label: 'Registrar movimentação',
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

/// Both menu layouts use the same brand tint over the theme's graphite.
LinearGradient _menuGradient(CntColors c, {bool horizontal = false}) {
  Color tint(double alpha) =>
      Color.alphaBlend(c.chromeButtonBg.withValues(alpha: alpha), c.chrome);
  return LinearGradient(
    begin: horizontal ? Alignment.centerLeft : Alignment.topLeft,
    end: horizontal ? Alignment.centerRight : Alignment.bottomRight,
    colors: [tint(0.21), tint(0.05), c.chrome, tint(0.09)],
    stops: const [0, 0.38, 0.72, 1],
  );
}
